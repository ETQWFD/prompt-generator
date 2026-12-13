//
//  PromptTemplates.swift
//  提示语生成器 (Prompt Generator)
//
//  内置提示词百宝箱：23 个分类、100+ 精选模板，覆盖文生图、图生图、写作、
//  编程、职场、金融、教育、自媒体等场景。所有模板均可直接复制使用。
//

import Foundation

private func template(_ title: String, _ prompt: String, tags: [String] = []) -> PromptTemplate {
    PromptTemplate(title: title, prompt: prompt, tags: tags)
}

private func technique(_ title: String, _ detail: String, tag: String) -> ImageTechnique {
    ImageTechnique(title: title, detail: detail, tag: tag)
}

enum PromptLibrary {

    // MARK: - 模板分类

    static let categories: [TemplateCategory] = [
        TemplateCategory(
            id: "ai-art",
            title: "AI 绘画 · 文生图",
            subtitle: "画面、镜头、光影与画质的完整描述",
            systemImage: "photo.artframe",
            templates: [
                template("电影感人像", "电影感人像，一位年轻女性站在黄昏的天台上，侧身回望镜头，35mm 胶片质感，浅景深，暖金色逆光勾勒发丝，背景是虚化的城市天际线，自然皮肤纹理，情绪安静而克制，cinematic portrait, 35mm film, shallow depth of field, golden hour backlight, ultra detailed skin texture"),
                template("雨夜霓虹街景", "雨夜的东京街头，湿润的柏油路面倒映着霓虹灯牌，行人撑透明雨伞匆匆走过，蓝紫色与洋红色灯光交织，低机位广角，空气中带薄雾，电影感色调，cyberpunk city, rainy night, neon reflections, wet asphalt, cinematic color grading, 35mm lens"),
                template("新中式山水", "新中式山水画意境，云雾缭绕的群山与一叶扁舟，留白构图，水墨晕染结合轻微金色点缀，宣纸质感，静谧悠远，东方美学，Chinese ink painting, misty mountains, minimalist composition, rice paper texture, subtle gold accents"),
                template("超现实梦境", "超现实梦境场景，巨大的月亮悬在平静海面上，一扇孤立的门立在浅水中，门后透出温暖光线，冷蓝色环境与暖色光源对比，极简构图，magical realism, surreal dreamscape, giant moon, cinematic lighting, minimalist composition"),
                template("高端静物", "高端产品静物摄影，一只磨砂玻璃香水瓶置于米色石材台面，侧逆光穿过瓶身形成柔和折射，背景干净渐变，细微灰尘与材质纹理可见，商业广告质感，luxury product photography, frosted glass, studio lighting, soft shadows, ultra detailed"),
                template("儿童绘本插画", "儿童绘本插画，一只戴围巾的小熊在森林里寻找星星，温暖的水彩质感，柔和边缘，低饱和配色，构图留有文字空间，治愈氛围，children's book illustration, watercolor, warm palette, soft edges, cozy atmosphere")
            ]
        ),
        TemplateCategory(
            id: "img2img",
            title: "图生图 · 风格迁移",
            subtitle: "保留主体，只改想改的部分",
            systemImage: "photo.on.rectangle.angled",
            templates: [
                template("保留人物换背景", "保留参考图中人物的姿态、服装与五官，将背景替换为雨夜赛博朋克街道，霓虹灯与湿润反光，冷蓝紫色调，人物边缘光自然融合，保持原图构图与比例，img2img, preserve subject, background replacement, cyberpunk street, neon lighting"),
                template("线稿上色", "将参考线稿转换为精致日系动漫上色，干净的赛璐璐阴影，柔和渐变高光，配色清新克制，保留所有线条结构与人物比例，anime coloring, cel shading, clean line art, soft highlights"),
                template("老照片修复上色", "修复参考老照片的划痕与噪点，恢复清晰细节，自然上色，保留原始人物特征与年代感，肤色真实不过度磨皮，photo restoration, colorization, noise reduction, natural skin tone, preserve identity"),
                template("季节转换", "保持参考图的建筑、构图与视角不变，将夏季场景转换为深秋，树叶金黄、地面落叶、空气清冷，光线改为低角度暖阳，season change, autumn, golden leaves, low angle sunlight, consistent composition"),
                template("油画风格迁移", "将参考照片转换为古典油画风格，可见笔触与厚涂质感，伦勃朗式明暗对比，暖棕色调，保留原图主体结构与构图，oil painting style, visible brush strokes, chiaroscuro, warm earth tones"),
                template("服装换色不改款", "仅将参考图中服装颜色改为雾霾蓝，保留款式、褶皱、材质与光影关系，肤色和背景不变，边缘自然，garment recolor, preserve style and folds, consistent lighting")
            ]
        ),
        TemplateCategory(
            id: "photography",
            title: "摄影写真",
            subtitle: "日系、商业、街拍与风光",
            systemImage: "camera.fill",
            templates: [
                template("日系清透写真", "日系清透人像写真，年轻女孩站在浅色窗帘旁，柔和的自然侧光，低对比低饱和，肤色通透，背景简洁，85mm 人像镜头，浅景深，自然妆感，Japanese portrait, soft natural light, low contrast, 85mm lens, clean background"),
                template("商业人像布光", "商业杂志人像，男性模特穿深色西装，棚拍，主光柔光箱从前侧 45 度打光，轮廓光分离背景，深灰渐变背景，皮肤质感真实，高级时装大片，studio portrait, softbox lighting, rim light, fashion editorial"),
                template("街头纪实", "傍晚城市街头纪实摄影，老人坐在便利店门口，路人虚化走过，暖色路灯与冷色天光混合，35mm 视角，真实抓拍感，轻微颗粒，street photography, candid moment, mixed lighting, 35mm, film grain"),
                template("星空长曝光", "星空长曝光风光，雪山脚下湖泊倒映银河，前景有低矮岩石，天空深蓝渐变，星点清晰，远处山体微弱月光，广角镜头，高动态范围，astrophotography, long exposure, milky way, mountain lake, wide angle"),
                template("美食摄影", "美食摄影，一碗热气腾腾的牛肉面置于深色木桌，侧逆光突出蒸汽与汤面油光，筷子夹起面条的瞬间，浅景深，暖色调，诱人食欲，food photography, steam, side backlight, shallow depth of field, warm tone"),
                template("建筑对称", "现代建筑摄影，清水混凝土立面与规整窗格形成强烈对称，正午硬光投下清晰阴影，低机位仰拍，天空干净，极简构图，architectural photography, symmetry, concrete facade, hard shadows, minimalist")
            ]
        ),
        TemplateCategory(
            id: "ecommerce",
            title: "电商产品",
            subtitle: "主图、种草图与详情页视觉",
            systemImage: "bag.fill",
            templates: [
                template("白底电商主图", "电商白底主图，产品居中，正面微侧角度，柔和均匀的棚拍光，真实材质与细节，边缘清晰，纯净背景，适合平台首图，e-commerce product shot, white background, studio lighting, centered composition, ultra sharp"),
                template("场景种草图", "生活方式种草图，产品自然摆放在原木桌面，旁边有咖啡杯与绿植，晨间窗光，温暖惬意，轻微生活痕迹，产品为视觉焦点，lifestyle product photography, morning window light, natural props, cozy atmosphere"),
                template("详情页卖点图", "电商详情页卖点图，产品特写占据画面右侧，左侧留出干净文字区域，微距展示材质纹理与工艺细节，柔和侧光，背景低饱和，适合后期排版，detail page visual, macro texture, clean copy space, soft lighting"),
                template("服装模特图", "服装电商模特图，亚洲女性模特全身站立，穿着米色针织套装，简洁摄影棚浅灰背景，柔和正面光，自然姿态，服装版型与面料清晰，full body fashion look, studio background, soft frontal light, natural pose"),
                template("化妆品质感", "高端化妆品静物，精华瓶置于水波纹玻璃台面，背景为柔和渐变米色，侧光穿透瓶身，水珠与金属盖反光细腻，干净高级，cosmetic product, water ripple surface, side lighting, luxury minimal"),
                template("食品诱人特写", "食品广告特写，刚出炉的芝士披萨拉丝瞬间，暖色侧光，表面油光与酥脆边缘清晰，深色背景突出主体，诱人食欲，food advertising, cheese pull, warm side light, dark background, macro detail")
            ]
        ),
        TemplateCategory(
            id: "branding",
            title: "品牌与 Logo",
            subtitle: "标志、吉祥物与视觉系统",
            systemImage: "circle.hexagongrid.fill",
            templates: [
                template("极简字标", "极简中文字标设计，品牌名「山野」，纤细有力度的无衬线笔画，字间距舒展，深墨绿色单色，负空间干净，适合印在纸袋与门头上，minimal Chinese logotype, refined sans-serif, wide tracking, dark green, vector style"),
                template("几何图形标志", "几何图形品牌标志，由三个重叠圆环构成抽象山峰，线条粗细统一，单色扁平，居中构图，纯白背景，可缩放识别度高，geometric logo, overlapping circles, abstract mountain, flat vector, high legibility"),
                template("品牌吉祥物", "品牌吉祥物设计，一只圆润的白色小鹿，戴橙色围巾，友好微笑，简洁扁平插画风，正面站立，边缘干净，适合做 App 图标与周边，mascot design, cute deer, flat illustration, app icon friendly"),
                template("VI 色彩系统", "品牌视觉色彩系统展示，主色深海蓝、辅助色珊瑚橙、中性米白，以色卡形式排列，搭配少量应用示例，干净网格排版，brand color system, color swatches, grid layout, editorial presentation"),
                template("包装设计", "环保咖啡豆包装设计，牛皮纸材质，正面为简洁黑色线条插画与品牌字标，侧面留白，货架识别度高，自然质朴，sustainable coffee packaging, kraft paper, minimal line illustration, shelf impact")
            ]
        ),
        TemplateCategory(
            id: "poster",
            title: "海报与营销",
            subtitle: "活动、促销与社媒封面",
            systemImage: "rectangle.portrait.on.rectangle.portrait.fill",
            templates: [
                template("音乐节海报", "独立音乐节海报，深黑背景，中央是荧光绿色与紫色渐变的声波形，粗体无衬线标题「NEON NIGHT」，底部小字列出时间地点，高对比，年轻有冲击力，music festival poster, neon gradient, bold typography, high contrast"),
                template("招聘海报", "科技公司招聘海报，极简白底，左侧大号黑体「我们在找同路人」，右侧抽象几何插画，底部二维码区域，克制的品牌蓝点缀，clean recruiting poster, bold Chinese headline, geometric illustration, QR area"),
                template("小红书封面", "小红书知识类封面，米白背景，大号手写感标题「3 步搞定提示词」，配一只简约插画手绘箭头，右下角人物小头像，留白充足，mobile-first composition, handwritten headline, clean layout"),
                template("促销海报", "电商大促海报，红色与金色为主，中央产品悬浮，周围有放射状光效与「限时 5 折」大字，节奏紧凑，促销氛围强，e-commerce sale poster, red and gold, product hero, dynamic rays, bold discount typography"),
                template("展览海报", "当代艺术展海报，大面积留白，中央一幅抽象水墨图形，细体英文与中文并排，低饱和灰蓝色，安静克制，gallery exhibition poster, generous white space, abstract ink art, thin typography")
            ]
        ),
        TemplateCategory(
            id: "uiux",
            title: "UI / UX 设计",
            subtitle: "App、网页与数据界面",
            systemImage: "rectangle.3.group.fill",
            templates: [
                template("极简天气 App", "极简天气 App 界面，iOS 原生风格，浅色渐变背景，中央大号温度数字与天气图标，下方小时预报卡片，圆角 20，毛玻璃质感，SF Symbols 风格图标，clean weather app UI, iOS style, glassmorphism, rounded cards"),
                template("电商首页", "电商 App 首页 UI，顶部搜索栏与分类图标，中部大幅促销 Banner，下方双列商品卡片，留白舒适，品牌橙色点缀，iOS 原生组件风格，e-commerce home UI, search bar, promo banner, product grid, iOS native"),
                template("数据仪表盘", "数据分析仪表盘 UI，深色主题，顶部关键指标卡，中部折线图与柱状图，右侧活动列表，网格清晰，蓝绿色数据高亮，dark dashboard UI, KPI cards, line chart, bar chart, clean grid"),
                template("登录页", "移动端登录页 UI，浅色背景，顶部品牌标志，中部手机号输入与验证码按钮，底部主按钮与第三方登录，圆角输入框，克制的蓝色主色，login screen UI, mobile, rounded inputs, minimal blue accent"),
                template("移动端卡片", "移动端内容卡片设计，封面图占比 40%，下方标题、摘要与作者信息，圆角 18，轻阴影，留白舒适，适合资讯流，content card UI, cover image, title, metadata, soft shadow, mobile feed")
            ]
        ),
        TemplateCategory(
            id: "architecture",
            title: "建筑与室内",
            subtitle: "外观、空间与景观",
            systemImage: "building.2.fill",
            templates: [
                template("现代住宅外观", "现代极简住宅外观，白色清水混凝土体块穿插木质格栅，大面积落地玻璃，傍晚暖色室内光透出，前院有浅水池与低矮绿植，建筑摄影，modern house exterior, concrete and wood, floor-to-ceiling glass, dusk lighting"),
                template("侘寂风室内", "侘寂风客厅室内，微水泥墙面与地面，低矮原木家具，亚麻沙发，陶罐与干枝，柔和漫射光，留白与不规则质感，安静质朴，wabi-sabi interior, micro-cement, linen, ceramic vase, soft diffused light"),
                template("商业空间", "精品咖啡店商业空间，转角落地窗，吧台为不锈钢与深色木饰面，暖色轨道灯，座位区绿植点缀，干净有温度，commercial cafe interior, corner glass facade, stainless bar, warm track lighting"),
                template("景观鸟瞰", "城市公园景观鸟瞰，蜿蜒步道穿过草坪与树阵，中央镜面水池倒映天空，人群尺度自然，清晨柔和光线，规划感清晰，landscape aerial view, park, winding path, reflective pool, morning light"),
                template("建筑夜景", "高层建筑夜景摄影，玻璃幕墙透出暖色灯光，城市车流形成光轨，低机位仰拍，深蓝天空，画面干净有秩序，architectural night photography, glass facade, light trails, low angle, deep blue sky")
            ]
        ),
        TemplateCategory(
            id: "illustration",
            title: "插画与动漫",
            subtitle: "日系、国潮与绘本",
            systemImage: "paintbrush.pointed.fill",
            templates: [
                template("日系动漫场景", "日系动漫场景插画，夏日傍晚的学校天台，少女倚着栏杆望向远处烟花，暖橙色天空与蓝紫色云层，细腻逆光，干净线条，新海诚式光影，anime scenery, summer rooftop, fireworks, Makoto Shinkai style lighting"),
                template("国潮插画", "国潮风格插画，传统瑞兽与几何霓虹元素结合，红金配色，平面化构图，粗描边，年轻潮流感，适合联名海报，Chinese trend illustration, mythical beast, neon geometry, red and gold, flat composition"),
                template("儿童绘本", "儿童绘本跨页插画，森林里的小狐狸提着灯笼寻找回家的路，柔和水彩，低饱和暖色，构图左侧留出文字区，温柔治愈，children's picture book, little fox, lantern, watercolor, warm muted palette"),
                template("扁平人物", "扁平化人物插画，年轻上班族女性，短发，米色风衣，手提电脑包，正面站立，几何化形体，干净色块，少量阴影，适合品牌插画，flat character illustration, geometric shapes, clean color blocks"),
                template("水墨风", "当代水墨风插画，一只白鹤掠过雾中荷塘，墨色浓淡自然，少量朱红点缀，大面积留白，宣纸纹理，东方诗意，contemporary ink illustration, crane, lotus pond, mist, rice paper texture")
            ]
        ),
        TemplateCategory(
            id: "cg3d",
            title: "3D / CG",
            subtitle: "潮玩、产品与角色渲染",
            systemImage: "cube.transparent.fill",
            templates: [
                template("潮玩 IP 角色", "潮玩 IP 角色设计，圆头圆脑的宇航员小熊，白色哑光头盔，橙色反光面罩，短胖四肢，正面站立，柔和棚拍光，干净浅灰背景，3D 渲染，designer toy, astronaut bear, matte vinyl, soft studio lighting"),
                template("产品级渲染", "产品级 3D 渲染，一副无线耳机悬浮在浅色背景中，充电盒半开，材质为哑光白与金属银，柔和环境反射，细节清晰，商业广告质感，product rendering, wireless earbuds, matte white, studio HDRI, floating composition"),
                template("机械角色", "机甲角色概念设计，人形机械体，深灰装甲与橙色能量线条，背部推进器，站姿有力，硬表面细节丰富，工业光魔风格，mecha character design, hard surface, orange energy lines, industrial design"),
                template("等距场景", "等距视角 3D 小场景，一间迷你咖啡工作室，吧台、磨豆机、绿植与暖灯，低多边形风格，柔和阴影，干净配色，isometric diorama, mini coffee studio, low poly, soft shadows"),
                template("材质实验", "3D 材质实验图，同一球体分成四个象限，分别呈现磨砂玻璃、拉丝金属、陶瓷与半透明树脂，中性灰背景，柔和棚拍光，材质对比清晰，material study, four quadrants, frosted glass, brushed metal, ceramic, resin")
            ]
        ),
        TemplateCategory(
            id: "video",
            title: "短视频脚本",
            subtitle: "口播、探店、科普与剧情",
            systemImage: "video.fill",
            templates: [
                template("产品口播脚本", "为一款便携榨汁杯写 45 秒抖音口播脚本。开头 3 秒用痛点钩子，中段演示 3 个使用场景与核心卖点，结尾给出限时优惠与行动号召。语言口语化，标注镜头与字幕。"),
                template("探店 vlog 脚本", "写一条 60 秒探店 vlog 脚本，主题是「藏在老街里的手冲咖啡店」。包含进店第一视角、环境细节、招牌咖啡制作过程、口感描述与价格信息，结尾给出推荐指数。"),
                template("知识科普脚本", "写一条 60 秒科普短视频脚本，主题是「为什么天空是蓝色的」。用生活化比喻解释瑞利散射，开头设置反常识问题，中段用动画示意，结尾一句话总结并引导关注。"),
                template("剧情反转脚本", "写一条 30 秒剧情反转短视频脚本，主题是「加班到深夜的打工人」。前半段营造疲惫压抑，最后 5 秒用一个小细节反转情绪，台词自然，不要夸张表演。"),
                template("旅行大片旁白", "为一段 90 秒川西旅行大片写旁白，画面包括雪山、经幡、湖泊与公路。文案克制有画面感，避免堆砌形容词，节奏随镜头推进，结尾留一句有余味的话。")
            ]
        ),
        TemplateCategory(
            id: "social",
            title: "自媒体文案",
            subtitle: "小红书、公众号与直播",
            systemImage: "megaphone.fill",
            templates: [
                template("小红书种草", "为「通勤降噪耳机」写一篇小红书种草笔记。标题带具体场景与结果，正文按「痛点—体验—对比—建议」展开，语气真诚不夸张，给出 3 个可验证的细节，结尾加 5 个精准话题标签。"),
                template("公众号开头", "为一篇关于「普通人如何开始健身」的公众号文章写开头 300 字。用一个真实生活场景切入，制造共鸣，提出一个反常识观点，结尾自然引出正文，不要标题党。"),
                template("抖音标题", "为一条「3 分钟学会手机拍大片」的抖音视频写 10 个标题。要求前 3 个字抓注意力，包含具体收益，避免夸大，长度控制在 20 字内，风格口语化。"),
                template("知乎回答", "以健身教练身份回答知乎问题「每天跑步 5 公里能瘦吗」。先给明确结论，再分 3 点解释原理，补充常见误区，最后给出可执行的训练与饮食建议，语气专业但不居高临下。"),
                template("朋友圈文案", "为一家独立书店写 3 条朋友圈文案，主题是「雨天读书」。一条抒情、一条活动预告、一条读者故事，保持同一家店的语气，简短有画面感。"),
                template("直播话术", "为一场家居收纳用品直播写开场 5 分钟话术。包含欢迎、福利预告、痛点共鸣、产品引入与互动提问，语言自然，避免重复喊口号。")
            ]
        ),
        TemplateCategory(
            id: "writing",
            title: "写作辅助",
            subtitle: "小说、故事与日常写作",
            systemImage: "square.and.pencil",
            templates: [
                template("小说开篇", "写一个悬疑小说开篇 500 字。场景是凌晨的旧书店，主角收到一本没有作者的日记。用细节制造不安感，不要直接解释悬念，结尾留下一个具体钩子。"),
                template("人物小传", "为一个 28 岁的女性独立游戏开发者写人物小传。包含成长经历、性格矛盾、职业选择、一次失败与一次转折，避免脸谱化，用具体事件塑造人物。"),
                template("现代诗", "以「雨停之后」为题写一首 12 行现代诗。意象克制，避免陈词滥调，使用具体可感的生活细节，结尾不要强行升华。"),
                template("故事大纲", "为一个 12 集短剧写故事大纲。题材是「小城咖啡馆里的秘密」，每集 3 个情节点，主线清晰，包含两次反转与一个开放式结尾。"),
                template("润色改写", "润色下面这段文字，保留原意与信息，删掉空话与重复表达，调整节奏，使语言更自然具体。输出改写后的版本与 3 条修改说明。"),
                template("正式邮件", "写一封向合作方说明项目延期的正式邮件。语气诚恳、专业，说明原因与影响，给出新的时间节点与补救措施，不推卸责任。")
            ]
        ),
        TemplateCategory(
            id: "report",
            title: "文章 / 报告",
            subtitle: "分析、复盘与商业文档",
            systemImage: "doc.text.fill",
            templates: [
                template("行业分析", "写一份 2026 年 AI 图像生成行业分析报告提纲。包含市场规模、技术趋势、竞争格局、用户需求、风险与机会，每个部分列出 3–5 个关键论点与所需数据。"),
                template("项目复盘", "为一个延期交付的 App 项目写复盘报告。结构为「目标—结果—偏差—原因—改进」，区分事实与判断，给出 3 条可落地的流程改进建议。"),
                template("会议纪要", "把下面的会议记录整理成正式纪要。输出会议主题、时间、参会人、关键结论、待办事项（负责人与截止日期），语言简洁，不遗漏分歧。"),
                template("商业计划书", "为一个社区咖啡馆写商业计划书摘要。包含项目定位、目标客群、产品与服务、选址逻辑、成本结构、收入预测与风险，数据合理，避免空泛。"),
                template("学术摘要", "为一项关于「短视频使用与注意力」的研究写 250 字中文摘要。包含研究问题、方法、样本、主要发现与局限，使用学术表达，不夸大因果。")
            ]
        ),
        TemplateCategory(
            id: "english",
            title: "英语翻译 / 学习",
            subtitle: "翻译、写作与考试",
            systemImage: "character.book.closed.fill",
            templates: [
                template("中译英润色", "把下面的中文翻译成自然、地道的英文，保留专业术语与原文结构，避免中式表达。只输出译文，不要解释。"),
                template("长难句解析", "解析下面这个英文长难句：先划分句子成分，再说明主从句关系与修饰对象，最后给出自然中文翻译。"),
                template("雅思作文", "以「科技是否让人更孤独」为题写一篇雅思 Task 2 作文。包含清晰立场、两个主体段、举例与让步，字数 280 左右，使用学术连接词。"),
                template("商务邮件", "写一封英文商务邮件，向客户说明交付时间调整，表达歉意并提供新的时间表与补偿方案。语气专业、简洁，不卑不亢。"),
                template("单词记忆故事", "用 10 个雅思高频词写一个 150 词左右的连贯小故事，主题是旅行。单词用粗体标出，故事自然，不要生硬堆砌。")
            ]
        ),
        TemplateCategory(
            id: "it",
            title: "IT 编程",
            subtitle: "审查、调试、架构与测试",
            systemImage: "chevron.left.forwardslash.chevron.right",
            templates: [
                template("代码审查", "审查下面这段代码。按严重程度列出问题：正确性、边界条件、并发安全、性能、可维护性。每个问题给出具体位置、原因与修改建议，不要泛泛而谈。"),
                template("Bug 定位", "根据下面的报错日志与相关代码，推断最可能的根因，给出 3 个按概率排序的假设，并说明如何用最小实验逐一验证。"),
                template("API 设计", "为一套「提示词收藏」功能设计 REST API。给出资源模型、端点、请求/响应示例、分页与错误码，说明鉴权与版本策略，保持简洁一致。"),
                template("单元测试", "为下面的函数编写单元测试。覆盖正常路径、边界值、空输入、异常分支与并发场景，使用表驱动结构，说明每个用例验证的行为。"),
                template("架构方案", "为一个支持离线使用的笔记 App 设计架构方案。说明数据层、同步策略、冲突解决、加密与迁移，比较两种方案的取舍并给出推荐。"),
                template("SQL 优化", "分析下面这条慢查询。说明执行计划中可能的问题，给出索引建议、改写方案与预期收益，并提醒可能的副作用。")
            ]
        ),
        TemplateCategory(
            id: "workplace",
            title: "职场沟通",
            subtitle: "汇报、述职与协作",
            systemImage: "person.2.fill",
            templates: [
                template("周报", "把本周工作整理成一份周报。结构为「本周产出—关键进展—问题与风险—下周计划」，用量化结果说话，避免流水账，控制在 400 字内。"),
                template("述职报告", "写一份年度述职报告提纲，岗位是产品经理。包含核心目标、关键项目、数据结果、能力成长、不足与明年计划，突出可验证的贡献。"),
                template("绩效沟通", "准备一段与下属的绩效沟通话术。先肯定具体贡献，再说明待改进行为与影响，最后共同制定改进计划。语气直接但不伤人。"),
                template("跨部门协作", "写一封跨部门协作邮件，请求设计团队支持一个新功能上线。说明背景、目标、时间节点、所需支持与优先级，给出明确的对接方式。"),
                template("面试自我介绍", "为有 5 年经验的前端工程师写一段 90 秒面试自我介绍。突出两个可量化的项目成果、技术深度与协作能力，避免背诵简历。")
            ]
        ),
        TemplateCategory(
            id: "finance",
            title: "金融 / 商业分析",
            subtitle: "财报、估值与风险",
            systemImage: "chart.line.uptrend.xyaxis",
            templates: [
                template("财报解读", "解读一份上市公司年报。按收入结构、利润率、现金流、负债与风险五个维度分析，指出 3 个最值得关注的信号，并说明不能只看单一指标的原因。"),
                template("估值分析", "对一个 SaaS 公司做简化估值分析。说明可比公司法与国际通行估值逻辑，列出关键假设、敏感性因素与估值区间，提醒结论的局限性。"),
                template("风险清单", "为一个出海电商项目整理风险清单。按市场、合规、供应链、汇率、平台政策与技术分类，每项给出发生概率、影响程度与缓解措施。"),
                template("投资备忘录", "写一份投资备忘录摘要。包含标的、投资逻辑、关键假设、竞争壁垒、主要风险与退出路径，语言克制，区分事实与观点。"),
                template("商业模式画布", "用商业模式画布分析一家社区生鲜店。列出客户细分、价值主张、渠道、客户关系、收入来源、关键资源、关键活动、合作伙伴与成本结构。")
            ]
        ),
        TemplateCategory(
            id: "education",
            title: "教育 / 科普",
            subtitle: "教案、讲解与练习",
            systemImage: "graduationcap.fill",
            templates: [
                template("教案设计", "为初中二年级设计一堂 45 分钟的物理课，主题是「光的折射」。包含教学目标、导入、探究活动、例题、课堂小结与作业，注明时间分配与所需器材。"),
                template("科普讲解", "用 300 字向小学生解释「为什么会有四季」。使用生活化比喻，避免专业术语堆砌，结尾用一句话帮助记忆。"),
                template("练习题", "根据下面的知识点生成 10 道难度递进的练习题。包含 6 道基础、3 道应用、1 道开放题，附答案与解析，避免偏题怪题。"),
                template("家长沟通", "写一段与家长沟通孩子学习状态的话术。先说明具体观察，再解释可能原因，最后给出家庭可配合的两条建议，语气合作而非指责。"),
                template("儿童故事", "写一个 5 分钟的睡前故事，主题是「学会分享」。主角是一只小刺猬，情节简单温暖，语言适合 4–6 岁，结尾不要生硬说教。")
            ]
        ),
        TemplateCategory(
            id: "life",
            title: "生活 / 旅行",
            subtitle: "行程、健康与日常",
            systemImage: "map.fill",
            templates: [
                template("城市三日游", "为成都设计一份 3 天 2 晚行程。每天包含 2 个主要景点、1 家本地餐厅、交通方式与预计耗时，节奏松紧结合，避开过度商业化景点，给出雨天备选。"),
                template("露营清单", "为一次 2 人 1 晚的秋季露营整理装备清单。按睡眠、烹饪、照明、安全、衣物分类，标注必带与可选，控制总重量，提醒营地规则与防火要求。"),
                template("健身计划", "为一名久坐上班族制定 8 周入门健身计划。每周 3 次，每次 40 分钟，包含热身、力量、有氧与拉伸，说明动作要点与渐进方式，提醒避免受伤。"),
                template("家常菜", "写一份适合新手的番茄炖牛腩做法。包含食材用量、处理步骤、火候与时间、常见失败原因与补救，语言清楚，不省略关键细节。"),
                template("收纳方案", "为 60 平米小户型设计收纳方案。按玄关、厨房、卧室、卫生间分区，给出具体收纳工具与动线建议，控制预算，避免过度购买。")
            ]
        ),
        TemplateCategory(
            id: "game",
            title: "游戏设计",
            subtitle: "世界观、角色与关卡",
            systemImage: "gamecontroller.fill",
            templates: [
                template("世界观设定", "为一个末日废土题材的开放世界游戏写世界观设定。包含灾难起因、社会结构、三大势力、资源体系与核心矛盾，避免常见套路，留出叙事空间。"),
                template("角色设定", "设计一个可玩角色：前城市搜救队员，现为废土佣兵。包含外观、性格、动机、技能树与人物弧光，技能要与世界观逻辑一致。"),
                template("关卡设计", "设计一个 15 分钟的潜行关卡。说明地图结构、敌人巡逻路线、可选路径、失败条件与奖励，给玩家 2 种以上解法。"),
                template("数值平衡", "为一个 5 人小队副本设计数值框架。说明玩家血量、伤害、治疗与怪物强度的关系，给出 3 个难度档位的调整系数与验证方法。"),
                template("剧情任务", "写一条 30 分钟的主线任务链。包含触发条件、3 个阶段、关键 NPC、玩家选择与两种结局，对话简短有力。")
            ]
        ),
        TemplateCategory(
            id: "music",
            title: "音乐 / 音频",
            subtitle: "歌曲、配乐与播客",
            systemImage: "music.note",
            templates: [
                template("歌曲创作", "写一首关于「城市夜归人」的民谣歌词。三段主歌、一段副歌，口语化但有画面，押韵自然，副歌有一句可被记住的钩子。"),
                template("配乐氛围", "为一段 30 秒的悬疑短片设计配乐方案。说明开场、推进、转折与收尾的情绪曲线，给出乐器、节奏与音效建议，避免过度使用惊吓音。"),
                template("播客提纲", "为一期 40 分钟播客写提纲，主题是「普通人如何开始写作」。包含开场问题、3 个讨论段落、嘉宾提问、听众互动与结尾推荐。"),
                template("有声书旁白", "为一段小说片段设计旁白方案。说明语速、停顿、重音与情绪变化，标出 3 个需要特别处理的位置。"),
                template("歌词改写", "把下面这段歌词改写得更有画面感。保留原主题与结构，替换抽象形容词为具体细节，押韵可调整，避免堆砌辞藻。")
            ]
        ),
        TemplateCategory(
            id: "prompt-engineering",
            title: "提示词工程",
            subtitle: "结构化、约束与评审",
            systemImage: "text.badge.checkmark",
            templates: [
                template("结构化提示词", "把下面的需求改写成结构化提示词。包含角色、任务、上下文、约束、输出格式与验收标准，使用清晰分隔，避免歧义。"),
                template("角色设定", "为「资深产品经理」写一段系统提示词。明确专业背景、工作方法、沟通风格与禁止行为，让模型稳定地以该角色回答。"),
                template("少样本示例", "为文本分类任务设计少样本提示词。给出 4 个覆盖不同边界的示例，说明标签体系与判断规则，要求模型只输出标签与理由。"),
                template("思维链", "为一道多步骤推理题设计提示词，要求模型先列已知条件，再分步推导，最后给出结论与验算。禁止跳步与编造数据。"),
                template("输出格式约束", "写一段提示词，要求模型严格输出 JSON。给出字段定义、类型、必填项与示例，说明缺字段时如何处理，禁止输出多余文字。"),
                template("提示词评审", "评审下面这段提示词。从目标清晰度、上下文充分性、约束完整性、输出可验证性与歧义风险五个维度打分，并给出改写版本。")
            ]
        )
    ]

    // MARK: - 生图技巧

    static let imageTechniques: [ImageTechnique] = [
        technique("先主体，后修饰", "提示词顺序建议：主体 → 动作 → 环境 → 构图 → 镜头 → 光线 → 色彩 → 材质 → 风格 → 画质。模型对靠前的词更敏感。", tag: "结构"),
        technique("镜头语言具体化", "不要只写「好看」，写清 24mm 广角、50mm 标准、85mm 人像、微距或航拍，画面透视会明显不同。", tag: "镜头"),
        technique("光源方向决定质感", "写清顺光、侧光、逆光、顶光或窗光，以及色温（暖金、冷蓝），比堆砌「电影感」更有效。", tag: "光影"),
        technique("给材质一个形容词", "哑光、拉丝金属、磨砂玻璃、湿润沥青、粗糙亚麻，材质词能显著提升真实感。", tag: "材质"),
        technique("构图用三分法", "主体放在三分线交点，前景中景背景分层，比居中构图更有叙事感。", tag: "构图"),
        technique("景深控制", "浅景深突出主体、虚化背景；深景深适合风光与建筑。用「shallow depth of field」明确表达。", tag: "镜头"),
        technique("比例与画幅", "人像常用 3:4 或 4:5，风光用 16:9，海报用 2:3。生成前先确定画幅，再写构图。", tag: "参数"),
        technique("负面提示词必写", "至少覆盖低质量、模糊、多余手指、畸形手、扭曲五官、水印与文字，能明显降低崩坏率。", tag: "防崩"),
        technique("人物结构兜底", "加入 natural body proportions、five fingers、symmetrical face、detailed hands，减少解剖错误。", tag: "防崩"),
        technique("权重语法", "在 Stable Diffusion 中用 (keyword:1.2) 强调，1.0 为中性，超过 1.5 容易过曝或失真。", tag: "参数"),
        technique("风格一致性", "整段提示词只保留一种主风格，避免同时要求「写实摄影」和「水彩插画」。", tag: "风格"),
        technique("参考图控制", "图生图时写明「保留什么、替换什么、改动强度」，比只写「改成油画」稳定得多。", tag: "图生图"),
        technique("局部重绘", "先锁定构图，再只重绘手部、面部或背景。局部重绘比整图重生成更容易修好细节。", tag: "工作流"),
        technique("种子复用", "固定 seed 再微调提示词，可以对比单一变量的影响，快速找到有效描述。", tag: "工作流"),
        technique("高清修复", "先低分辨率确定构图，再放大修复。直接生成超大图容易出现重复纹理与畸形。", tag: "工作流"),
        technique("文字排版", "需要画面文字时，明确字体风格、位置与语言，并把文字内容加引号；生成后通常仍需后期排版。", tag: "文字"),
        technique("产品布光", "电商产品用大面积柔光 + 侧逆光勾边，背景干净渐变，材质细节比滤镜更重要。", tag: "电商"),
        technique("美食三要素", "蒸汽、油光、截面或拉丝，是让食物看起来诱人的三个关键细节。", tag: "美食"),
        technique("建筑对称", "建筑摄影强调垂直线、对称与重复节奏；用低机位可增强体量感。", tag: "建筑"),
        technique("色彩不超过三种", "主色 + 辅助色 + 中性色，画面更高级；颜色过多会显得杂乱廉价。", tag: "色彩"),
        technique("胶片质感", "加入 35mm film、Kodak Portra、fine grain、halation，比直接写「复古」更可控。", tag: "风格"),
        technique("动态模糊", "运动场景加入 motion blur、panning shot，能增强速度感，但要避免主体糊掉。", tag: "动感"),
        technique("三视图角色", "角色设计用 front view、side view、back view 三视图，保持同一角色设定与服装细节。", tag: "角色"),
        technique("先中文后英文", "用中文写清画面逻辑，再追加英文质量词与风格词，兼顾可读性与模型识别率。", tag: "结构")
    ]

    static var allTemplates: [PromptTemplate] {
        categories.flatMap(\.templates)
    }

    static var totalTemplateCount: Int {
        allTemplates.count
    }
}
