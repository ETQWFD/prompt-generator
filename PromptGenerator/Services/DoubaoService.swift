//
//  DoubaoService.swift
//  提示语生成器 (Prompt Generator)
//
//  火山引擎方舟（Volcengine Ark）Chat Completions 客户端。
//  支持 SSE 流式输出、超时重试、多模态图片输入与统一错误处理。
//  文档：https://www.volcengine.com/docs/82379
//

import Foundation

// MARK: - 对话消息

struct ChatTurn {
    let role: String
    let text: String
    let imageBase64: String?

    init(role: String, text: String, imageBase64: String? = nil) {
        self.role = role
        self.text = text
        self.imageBase64 = imageBase64
    }
}

// MARK: - 错误

enum DoubaoError: LocalizedError {
    case missingAPIKey
    case invalidBaseURL
    case http(status: Int, message: String)
    case emptyResponse
    case decoding(String)
    case cancelled
    case underlying(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "尚未配置 API Key，请先前往「我的 → 设置」填写火山方舟 API Key。"
        case .invalidBaseURL:
            return "API 地址格式不正确，请检查设置中的 Base URL。"
        case .http(let status, let message):
            switch status {
            case 401, 403:
                return "API Key 无效或没有权限（HTTP \(status)）。请检查 Key 是否填写正确、是否已开通对应模型。\n\(message)"
            case 429:
                return "请求过于频繁或额度不足（HTTP 429）。请稍后重试。\n\(message)"
            default:
                return "服务返回错误（HTTP \(status)）。\n\(message)"
            }
        case .emptyResponse:
            return "模型没有返回内容，请稍后重试或更换模型。"
        case .decoding(let message):
            return "返回数据解析失败：\(message)"
        case .cancelled:
            return "请求已取消。"
        case .underlying(let message):
            return "网络请求失败：\(message)"
        }
    }
}

// MARK: - 客户端

final class DoubaoService: @unchecked Sendable {
    static let shared = DoubaoService()

    private let session: URLSession

    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 90
        configuration.timeoutIntervalForResource = 300
        configuration.waitsForConnectivity = true
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        session = URLSession(configuration: configuration)
    }

    // MARK: 流式

    func streamChat(
        apiKey: String,
        baseURL: String,
        model: String,
        turns: [ChatTurn],
        temperature: Double = 0.7,
        maxTokens: Int = 4096
    ) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { continuation in
            let task = Task { [weak self] in
                guard let self else {
                    continuation.finish(throwing: DoubaoError.cancelled)
                    return
                }
                guard !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                    continuation.finish(throwing: DoubaoError.missingAPIKey)
                    return
                }

                var receivedAny = false
                for attempt in 0..<3 {
                    if Task.isCancelled {
                        continuation.finish(throwing: DoubaoError.cancelled)
                        return
                    }
                    do {
                        let request = try self.makeRequest(
                            apiKey: apiKey,
                            baseURL: baseURL,
                            model: model,
                            turns: turns,
                            stream: true,
                            temperature: temperature,
                            maxTokens: maxTokens
                        )
                        let (bytes, response) = try await self.session.bytes(for: request)
                        guard let http = response as? HTTPURLResponse else {
                            throw DoubaoError.http(status: -1, message: "无效的服务响应")
                        }
                        guard (200..<300).contains(http.statusCode) else {
                            let message = try await Self.readErrorBody(bytes)
                            throw DoubaoError.http(status: http.statusCode, message: message)
                        }

                        for try await line in bytes.lines {
                            if Task.isCancelled { throw DoubaoError.cancelled }
                            guard line.hasPrefix("data:") else { continue }
                            let payload = String(line.dropFirst(5)).trimmingCharacters(in: .whitespaces)
                            if payload == "[DONE]" {
                                continuation.finish()
                                return
                            }
                            guard let data = payload.data(using: .utf8),
                                  let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
                            else { continue }

                            if let error = object["error"] as? [String: Any] {
                                let message = error["message"] as? String ?? "流式返回错误"
                                throw DoubaoError.decoding(message)
                            }

                            guard let choices = object["choices"] as? [[String: Any]],
                                  let first = choices.first
                            else { continue }

                            if let delta = first["delta"] as? [String: Any],
                               let content = delta["content"] as? String,
                               !content.isEmpty {
                                receivedAny = true
                                continuation.yield(content)
                            } else if let message = first["message"] as? [String: Any],
                                      let content = message["content"] as? String,
                                      !content.isEmpty {
                                receivedAny = true
                                continuation.yield(content)
                            }
                        }

                        if !receivedAny { throw DoubaoError.emptyResponse }
                        continuation.finish()
                        return
                    } catch {
                        if Task.isCancelled {
                            continuation.finish(throwing: DoubaoError.cancelled)
                            return
                        }
                        // 已经输出过内容时不再重试，避免重复文本。
                        if receivedAny || !Self.isRetryable(error) || attempt == 2 {
                            continuation.finish(throwing: Self.map(error))
                            return
                        }
                        let delay = UInt64(1_200_000_000 * (attempt + 1))
                        try? await Task.sleep(nanoseconds: delay)
                    }
                }
                continuation.finish(throwing: DoubaoError.underlying("请求失败，请稍后重试"))
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }

    // MARK: 非流式

    func complete(
        apiKey: String,
        baseURL: String,
        model: String,
        turns: [ChatTurn],
        temperature: Double = 0.4,
        maxTokens: Int = 4096
    ) async throws -> String {
        guard !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw DoubaoError.missingAPIKey
        }

        var lastError: Error?
        for attempt in 0..<3 {
            do {
                let request = try makeRequest(
                    apiKey: apiKey,
                    baseURL: baseURL,
                    model: model,
                    turns: turns,
                    stream: false,
                    temperature: temperature,
                    maxTokens: maxTokens
                )
                let (data, response) = try await session.data(for: request)
                guard let http = response as? HTTPURLResponse else {
                    throw DoubaoError.http(status: -1, message: "无效的服务响应")
                }
                guard (200..<300).contains(http.statusCode) else {
                    throw DoubaoError.http(status: http.statusCode, message: Self.errorMessage(from: data))
                }
                guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                    throw DoubaoError.decoding("无法解析 JSON")
                }
                if let error = object["error"] as? [String: Any] {
                    throw DoubaoError.decoding(error["message"] as? String ?? "服务返回错误")
                }
                guard let choices = object["choices"] as? [[String: Any]],
                      let first = choices.first,
                      let message = first["message"] as? [String: Any],
                      let content = message["content"] as? String
                else {
                    throw DoubaoError.emptyResponse
                }
                let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { throw DoubaoError.emptyResponse }
                return trimmed
            } catch {
                lastError = error
                if Task.isCancelled { throw DoubaoError.cancelled }
                if !Self.isRetryable(error) || attempt == 2 { break }
                try? await Task.sleep(nanoseconds: UInt64(1_200_000_000 * (attempt + 1)))
            }
        }
        throw Self.map(lastError ?? DoubaoError.emptyResponse)
    }

    // MARK: 连接测试

    func verify(apiKey: String, baseURL: String, model: String) async throws -> String {
        try await complete(
            apiKey: apiKey,
            baseURL: baseURL,
            model: model,
            turns: [
                ChatTurn(role: "system", text: "你是连通性测试助手。只回复：连接成功"),
                ChatTurn(role: "user", text: "请回复：连接成功")
            ],
            temperature: 0.1,
            maxTokens: 32
        )
    }

    // MARK: 请求构建

    private func makeRequest(
        apiKey: String,
        baseURL: String,
        model: String,
        turns: [ChatTurn],
        stream: Bool,
        temperature: Double,
        maxTokens: Int
    ) throws -> URLRequest {
        let normalized = Self.normalizedEndpoint(baseURL)
        guard let url = URL(string: normalized) else { throw DoubaoError.invalidBaseURL }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = stream ? 120 : 90
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey.trimmingCharacters(in: .whitespacesAndNewlines))", forHTTPHeaderField: "Authorization")
        request.setValue("PromptGenerator/1.0.0", forHTTPHeaderField: "User-Agent")

        var messages: [[String: Any]] = []
        for turn in turns {
            if let image = turn.imageBase64, !image.isEmpty {
                let content: [[String: Any]] = [
                    ["type": "text", "text": turn.text],
                    [
                        "type": "image_url",
                        "image_url": ["url": "data:image/jpeg;base64,\(image)"]
                    ]
                ]
                messages.append(["role": turn.role, "content": content])
            } else {
                messages.append(["role": turn.role, "content": turn.text])
            }
        }

        let body: [String: Any] = [
            "model": model,
            "messages": messages,
            "stream": stream,
            "temperature": temperature,
            "max_tokens": maxTokens
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        return request
    }

    static func normalizedEndpoint(_ raw: String) -> String {
        var value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.isEmpty { value = AppConfig.defaultBaseURL }
        if value.hasSuffix("/chat/completions") { return value }
        if value.hasSuffix("/") { value += "chat/completions" }
        else { value += "/chat/completions" }
        return value
    }

    // MARK: 错误工具

    private static func readErrorBody(_ bytes: URLSession.AsyncBytes) async throws -> String {
        var data = Data()
        for try await byte in bytes {
            data.append(byte)
            if data.count > 32_768 { break }
        }
        return errorMessage(from: data)
    }

    static func errorMessage(from data: Data) -> String {
        guard !data.isEmpty else { return "无错误详情" }
        if let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            if let error = object["error"] as? [String: Any],
               let message = error["message"] as? String {
                return message
            }
            if let message = object["message"] as? String { return message }
        }
        let raw = String(data: data.prefix(600), encoding: .utf8) ?? "无法读取错误内容"
        return raw
    }

    private static func isRetryable(_ error: Error) -> Bool {
        if let doubao = error as? DoubaoError {
            switch doubao {
            case .http(let status, _):
                return status == 408 || status == 429 || (500...599).contains(status)
            case .underlying, .emptyResponse:
                return true
            default:
                return false
            }
        }
        if let urlError = error as? URLError {
            switch urlError.code {
            case .timedOut, .networkConnectionLost, .cannotConnectToHost, .dnsLookupFailed:
                return true
            default:
                return false
            }
        }
        return false
    }

    private static func map(_ error: Error) -> Error {
        if let doubao = error as? DoubaoError { return doubao }
        if let urlError = error as? URLError {
            switch urlError.code {
            case .cancelled: return DoubaoError.cancelled
            case .timedOut: return DoubaoError.underlying("请求超时，请检查网络后重试。")
            case .notConnectedToInternet: return DoubaoError.underlying("当前没有网络连接。")
            default: return DoubaoError.underlying(urlError.localizedDescription)
            }
        }
        return DoubaoError.underlying(error.localizedDescription)
    }
}
