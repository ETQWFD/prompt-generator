# 豆包 / 火山方舟 API 接入说明

本项目使用火山引擎方舟（Volcengine Ark）的 **Chat Completions** 接口，兼容 OpenAI 风格的请求体与 SSE 流式返回。

## 1. 基本信息

| 项目 | 值 |
| --- | --- |
| Base URL（默认） | `https://ark.cn-beijing.volces.com/api/v3/chat/completions` |
| Method | `POST` |
| Content-Type | `application/json` |
| Authorization | `Bearer <ARK_API_KEY>` |
| 控制台 | https://console.volcengine.com/ark |

App 内部由 `Services/DoubaoService.swift` 统一封装，界面层不直接拼接请求。

## 2. 文本生成请求示例

```bash
curl -X POST "https://ark.cn-beijing.volces.com/api/v3/chat/completions" \
  -H "Authorization: Bearer $ARK_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "doubao-seed-1-6-250615",
    "messages": [
      {"role": "system", "content": "你是一名资深 AI 提示词工程师。"},
      {"role": "user", "content": "雨夜东京街头，电影感"}
    ],
    "stream": false,
    "temperature": 0.7,
    "max_tokens": 4096
  }'
```

非流式响应：

```json
{
  "id": "chatcmpl-...",
  "model": "doubao-seed-1-6-250615",
  "choices": [
    {
      "index": 0,
      "message": {
        "role": "assistant",
        "content": "雨夜的东京街头，湿润的柏油路面倒映着霓虹……"
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 42,
    "completion_tokens": 380,
    "total_tokens": 422
  }
}
```

## 3. 流式（SSE）响应

请求中设置 `"stream": true` 后，服务端返回 `text/event-stream`。每一行格式如下：

```
data: {"choices":[{"index":0,"delta":{"content":"雨夜的"}}]}

data: {"choices":[{"index":0,"delta":{"content":"东京街头"}}]}

data: [DONE]
```

客户端解析规则（见 `DoubaoService.streamChat`）：

1. 只处理以 `data:` 开头的行，去掉前缀并 `trim`。
2. `[DONE]` 表示结束。
3. 读取 `choices[0].delta.content`，追加到结果并回主线程刷新。
4. 若返回体包含 `error.message`，抛出可读错误。
5. 已经输出任意内容后不再重试，避免重复文本；未输出前允许最多 3 次指数退避重试。

## 4. 多模态图片输入

图片以 Base64 Data URL 放入 `image_url`，与文本组成内容数组：

```json
{
  "model": "doubao-seed-1-6-250615",
  "messages": [
    {
      "role": "system",
      "content": "你是一名多模态图像分析师与 AI 提示词工程师。"
    },
    {
      "role": "user",
      "content": [
        {"type": "text", "text": "请分析这张图片并生成提示语"},
        {
          "type": "image_url",
          "image_url": {"url": "data:image/jpeg;base64,/9j/4AAQSkZJRg..."}
        }
      ]
    }
  ],
  "stream": false,
  "temperature": 0.5
}
```

App 会先把图片压缩到最长边 1280 px、JPEG 质量 0.72，避免请求体过大。Vision 的标签与 OCR 结果会作为补充上下文一并发送。

## 5. 错误处理

服务端错误示例：

```json
{
  "error": {
    "code": "InvalidApiKey",
    "message": "Invalid API key provided."
  }
}
```

客户端映射：

| HTTP | 含义 | App 行为 |
| --- | --- | --- |
| 401 / 403 | Key 无效、未开通模型、无权限 | 提示检查 Key 与模型权限 |
| 404 | 地址或模型不存在 | 提示检查 Base URL / 模型 ID |
| 408 | 请求超时 | 可重试 |
| 429 | 频率限制或额度不足 | 提示稍后重试 |
| 5xx | 服务端异常 | 指数退避重试，最多 3 次 |
| 网络错误 | 断网、DNS、连接中断 | 统一转为可读中文错误 |

其他实现细节：

- 请求超时：流式 120 秒，非流式 90 秒；资源总超时 300 秒。
- 重试等待：1.2 秒、2.4 秒递增。
- 用户主动取消时抛出 `DoubaoError.cancelled`，不弹错误。
- 所有错误通过 `LocalizedError.errorDescription` 输出中文提示。

## 6. 模型与接入点

设置页内置以下模型 ID：

| 模型 ID | 说明 | 多模态 |
| --- | --- | --- |
| `doubao-seed-1-6-250615` | 旗舰模型，适合提示词创作与图片理解 | 是 |
| `doubao-seed-1-6-flash-250615` | 轻量快速版本，成本更低 | 是 |
| `doubao-1-5-pro-32k-250115` | 长上下文文本模型 | 否 |

若控制台分配的是推理接入点 ID（形如 `ep-2026xxxx`），在设置页「自定义模型 / 接入点」中填写，将优先于内置模型 ID。

模型 ID 与可用能力可能随平台调整，请以控制台文档为准。

## 7. 安全建议

- 不要把 API Key 写入代码、README、Issue 或截图。
- 本项目 Key 仅存 Keychain，使用 `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`。
- 若 Key 泄漏，立即在火山方舟控制台吊销并重新创建。
- 建议为移动端单独创建 Key，并设置最小可用模型范围。
