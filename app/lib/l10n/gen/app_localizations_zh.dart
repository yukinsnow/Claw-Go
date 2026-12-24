// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class L10nZh extends L10n {
  L10nZh([String locale = 'zh']) : super(locale);

  @override
  String get activitySecretHide => '隐藏密钥';

  @override
  String get activitySecretShow => '显示密钥';

  @override
  String get activityToolRead => '读取';

  @override
  String get activityToolWrite => '写入';

  @override
  String get activityToolCall => '调用工具';

  @override
  String get activitySummaryTodo => '更新了待办';

  @override
  String activitySummaryCommands(int count) {
    return '执行 $count 条命令';
  }

  @override
  String activitySummaryEditedFiles(int count) {
    return '改了 $count 个文件';
  }

  @override
  String activitySummaryReadFiles(int count) {
    return '读了 $count 个文件';
  }

  @override
  String activitySummarySearches(int count) {
    return '搜索 $count 次';
  }

  @override
  String activitySummaryWeb(int count) {
    return '联网 $count 次';
  }

  @override
  String activitySummarySubagents(int count) {
    return '调用子代理 $count 次';
  }

  @override
  String activitySummaryOther(int count) {
    return '其他工具 $count 次';
  }

  @override
  String activitySummaryTotal(int count) {
    return '使用了 $count 个工具';
  }

  @override
  String activityDiffBlockMarker(int index, int total) {
    return '@@ 第 $index/$total 处修改 @@';
  }

  @override
  String get activityToolListSeparator => '、';

  @override
  String get botsDiscardTitle => '放弃修改？';

  @override
  String get botsKeepEditing => '继续编辑';

  @override
  String get botsDiscard => '放弃';

  @override
  String get botsGlyphRun => '运行';

  @override
  String get botsGlyphJobOutput => '查看后台任务';

  @override
  String get botsGlyphJobs => '后台任务';

  @override
  String get botsGlyphStopJob => '停止后台任务';

  @override
  String get botsGlyphRead => '读取';

  @override
  String get botsGlyphImage => '查看图片';

  @override
  String get botsGlyphDeliver => '交付文件';

  @override
  String get botsGlyphWrite => '写入';

  @override
  String get botsGlyphSearch => '搜索';

  @override
  String get botsGlyphFindFiles => '查找文件';

  @override
  String get botsGlyphOpenWeb => '打开网页';

  @override
  String get botsGlyphMessageAgent => '发消息给子代理';

  @override
  String get botsGlyphInterruptAgent => '打断子代理';

  @override
  String get botsGlyphListModels => '列出子代理模型';

  @override
  String get botsGlyphWorkflow => '工作流';

  @override
  String get botsGlyphLoop => '循环任务';

  @override
  String get botsGlyphSkill => '使用技能';

  @override
  String get botsGlyphTodo => '更新待办';

  @override
  String get botsGlyphSetGoal => '设定目标';

  @override
  String get botsGlyphViewGoal => '查看目标';

  @override
  String get botsGlyphUpdateGoal => '更新目标';

  @override
  String get botsGlyphAsk => '提问';

  @override
  String get botsGlyphSubagent => '子代理';

  @override
  String get botsGlyphWebSearch => '联网搜索';

  @override
  String get catalogCurrentChat => '当前对话';

  @override
  String get catalogChatDetails => '对话详情';

  @override
  String get catalogArtifacts => '产出的文件';

  @override
  String get catalogFiles => '文件';

  @override
  String get catalogFilesSummary => '浏览与预览';

  @override
  String get catalogExport => '导出对话日志';

  @override
  String get catalogPlanGoal => '计划与目标';

  @override
  String get catalogSkills => '技能';

  @override
  String get catalogAutomationSection => '自动化';

  @override
  String get catalogSchedules => '自动化任务';

  @override
  String get catalogModels => '模型';

  @override
  String get catalogPlugins => '插件';

  @override
  String get catalogSearch => '搜索对话';

  @override
  String get catalogNotifications => '通知';

  @override
  String get catalogNotificationsSummary => '完成与待确认提醒';

  @override
  String get catalogWorkspaces => '工作区';

  @override
  String get catalogRemoteSummary => '连接电脑或服务器';

  @override
  String get catalogAllFeatures => '全部功能';

  @override
  String get catalogOpenChatFirst => '先打开一个对话';

  @override
  String get catalogNoOpenChat => '还没打开对话';

  @override
  String get catalogOpenChat => '当前打开的对话';

  @override
  String get catalogOpenOrCreateChat => '先在聊天里打开或新建一个';

  @override
  String get catalogAllSettings => '全部设置';

  @override
  String get chatChats => '对话列表';

  @override
  String get chatViewChatDetails => '查看对话详情';

  @override
  String get chatSending => '发送中';

  @override
  String chatAttachmentLimit(int count) {
    return '每条消息最多 $count 个附件';
  }

  @override
  String get chatOpenAttachmentFailed => '没能打开附件';

  @override
  String get chatGoToSettings => '去设置';

  @override
  String get chatConnectToSend => '连接引擎后即可发送';

  @override
  String get chatGeneratingSteerHint => '生成中 · 可直接插话';

  @override
  String get chatComposerHint => '给 DSH 发消息…';

  @override
  String get chatStopGenerating => '停止生成';

  @override
  String get chatFile => '文件';

  @override
  String get chatFolder => '文件夹';

  @override
  String get chatChat => '对话';

  @override
  String get chatQuote => '引用';

  @override
  String get chatMermaidChart => 'Mermaid 图表';

  @override
  String get chatPreview => '预览';

  @override
  String get chatUnwrapLines => '不换行';

  @override
  String get chatWrapLines => '自动换行';

  @override
  String get chatAlertNote => '注意';

  @override
  String get chatAlertTip => '提示';

  @override
  String get chatAlertImportant => '重要';

  @override
  String get chatAlertWarning => '警告';

  @override
  String get chatAlertCaution => '小心';

  @override
  String get chatImage => '图片';

  @override
  String get chatMermaidNeedsNetwork => '需要联网';

  @override
  String get chatMermaidSyntaxError => '图表语法有误';

  @override
  String get chatChartPreview => '图表预览';

  @override
  String get chatCopyCode => '复制代码';

  @override
  String get chatReplying => '正在回复';

  @override
  String get chatTakePhoto => '拍照';

  @override
  String get chatImageStorageDenied => '没有存储权限，未能保存';

  @override
  String get chatImageCannotSave => '这张图片无法保存';

  @override
  String get chatImageDownloadFailed => '图片下载失败，请重试';

  @override
  String get chatImageSaveFailed => '保存失败，请重试';

  @override
  String get chatImageSavedToPhotos => '已保存到相册';

  @override
  String get chatSelectText => '选择文字';

  @override
  String get chatRegenerate => '重新回答';

  @override
  String get chatBranchFromHere => '从这里分叉';

  @override
  String get chatEditAndResend => '编辑后重发';

  @override
  String get chatRegenerateHint => '保留原回答，在同一对话里切换版本';

  @override
  String get chatBranchHint => '在新对话中继续，原对话不变';

  @override
  String get chatEditResendHint => '在输入框修改，重发后可切换版本；附件需重新添加';

  @override
  String get chatSaveToPhotos => '保存到相册';

  @override
  String get chatCopyAll => '全部复制';

  @override
  String chatQuoteSemantics(String text) {
    return '引用：$text';
  }

  @override
  String get chatThinkingActive => '思考中';

  @override
  String get chatThinking => '思考';

  @override
  String chatToolFailures(String label, int count) {
    return '$label，$count 个失败';
  }

  @override
  String get chatToolNeedsApproval => '需要授权后才能执行';

  @override
  String get chatCommand => '命令';

  @override
  String chatToolLineRange(int first, int last) {
    return ' · 第 $first⁠–⁠$last 行';
  }

  @override
  String get chatParameters => '参数';

  @override
  String get chatOutput => '输出';

  @override
  String get chatResult => '结果';

  @override
  String get chatError => '错误';

  @override
  String get chatChanges => '改动';

  @override
  String get chatContent => '内容';

  @override
  String get chatNoOutput => '没有输出';

  @override
  String get chatSearchIncomplete => '部分目录读不了，结果可能不全';

  @override
  String get chatToolDeclined => '已拒绝这次调用';

  @override
  String get chatToolRunning => '正在执行…';

  @override
  String get chatNoDetails => '暂无详情';

  @override
  String chatOutputHiddenLines(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '中间省略 $shown 行');
    return '$_temp0';
  }

  @override
  String chatOutputHiddenChars(String count) {
    return '中间省略 $count 字';
  }

  @override
  String chatOutputSummary(int count, String lines, String chars) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '共 $lines 行');
    return '$_temp0 · $chars 字';
  }

  @override
  String get chatOutputViewAll => '查看全部';

  @override
  String get chatOutputCopyAll => '复制全文';

  @override
  String get chatOutputCopied => '已复制全文';

  @override
  String get chatOutputToEnd => '跳到末尾';

  @override
  String get chatOutputToStart => '回到开头';

  @override
  String chatMentionSemantics(String kind, String label) {
    return '$kind：$label';
  }

  @override
  String get commonCancel => '取消';

  @override
  String get commonRetry => '重试';

  @override
  String get commonClose => '关闭';

  @override
  String get commonCopied => '已复制';

  @override
  String get commonSave => '保存';

  @override
  String get commonSettings => '设置';

  @override
  String get commonBack => '返回';

  @override
  String get commonCopy => '复制';

  @override
  String get commonDone => '完成';

  @override
  String get commonDelete => '删除';

  @override
  String get commonShare => '分享';

  @override
  String get commonEdit => '编辑';

  @override
  String get commonCollapse => '收起';

  @override
  String get commonDetails => '详情';

  @override
  String get commonMore => '更多';

  @override
  String get commonSend => '发送';

  @override
  String get commonPaste => '粘贴';

  @override
  String get commonHide => '隐藏';

  @override
  String get commonSaved => '已保存';

  @override
  String get commonSaveFailed => '没能保存';

  @override
  String get commonFailedTryAgain => '没能完成，再试一次';

  @override
  String get commonConnectionFailed => '连接失败';

  @override
  String get commonNewChat => '新对话';

  @override
  String get commonSignIn => '登录';

  @override
  String get commonRemoteHost => '远程主机';

  @override
  String get commonWeb => '网页版';

  @override
  String get commonFollowSystem => '跟随系统';

  @override
  String get commonCompleted => '已完成';

  @override
  String get commonStopped => '已停止';

  @override
  String get commonCancelled => '已取消';

  @override
  String get commonDeclined => '已拒绝';

  @override
  String get commonStopping => '正在停止';

  @override
  String get commonWaitingApproval => '等你确认';

  @override
  String get commonNotConnected => '未连接';

  @override
  String get commonName => '名称';

  @override
  String get commonStatus => '状态';

  @override
  String commonItemCount(int count) {
    return '$count 项';
  }

  @override
  String get featuresDeleteFailed => '没能删除';

  @override
  String get fileImageName => '图片';

  @override
  String get harmonyReminderSet => '已设提醒';

  @override
  String get harmonyReminderRefused => '系统未接受提醒，未设置（可能达上限或本版未开通）。';

  @override
  String get hubSettingsAppearance => '外观';

  @override
  String get hubSettingsEngineExtensions => '引擎与扩展';

  @override
  String get hubSettingsAllFeatures => '全部功能';

  @override
  String get iosPhotosDenied => '没有相册权限，未能保存';

  @override
  String get mediaKindImage => '图像';

  @override
  String get mediaKindVideo => '视频';

  @override
  String mediaCount(int count) {
    return '$count 张';
  }

  @override
  String mediaSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get ocRemoteHostsIntro => '连接 OpenClaw Gateway 或 SSH 主机';

  @override
  String get ocConnect => '连接 OpenClaw';

  @override
  String get ocAddress => 'Gateway 地址（ws:// 或 wss://）';

  @override
  String get ocToken => 'Gateway 令牌';

  @override
  String get ocPairHelp => '首次连接需在 OpenClaw 中批准此设备；批准后重新连接。凭据仅存入本机安全存储。';

  @override
  String get ocNew => '新会话';

  @override
  String get ocSettings => '连接与设置';

  @override
  String get ocHint => '给 Agent 发消息…';

  @override
  String get ocWelcome => '把 OpenClaw 装进口袋';

  @override
  String get ocWelcomeHint => '连接你的 Gateway，继续电脑上的会话。';

  @override
  String get ocReconnect => '重新连接';

  @override
  String get ocTools => '工具活动';

  @override
  String get ocModels => '选择模型';

  @override
  String get ocAttach => '添加图片';

  @override
  String get ocRemove => '移除';

  @override
  String get ocQueue => '排队';

  @override
  String get ocSteer => '插话';

  @override
  String get ocInterrupt => '打断并发送';

  @override
  String get ocRefresh => '刷新';

  @override
  String get ocCopy => '复制';

  @override
  String get ocDisconnected => '未连接';

  @override
  String get ocConnected => '已连接';

  @override
  String get ocHideKeyboard => '收起键盘';

  @override
  String get ocCachedHistory => '正在显示本地缓存，连接后自动更新';

  @override
  String get ocAddGateway => '添加 OpenClaw 主机';

  @override
  String get ocRemoveGatewayHelp => '从此手机删除连接地址和令牌并断开连接。服务器和对话不会删除。';

  @override
  String get ocRemoveGatewayFailed => '未能删除连接，请重试。';

  @override
  String get ocTransport => '连接方式';

  @override
  String get ocDirect => '直接连接';

  @override
  String get ocAddSsh => '添加 SSH 连接';

  @override
  String get ocExportCurrent => '导出当前会话';

  @override
  String get ocSshGatewayHelp => 'Gateway 地址填写 SSH 主机可访问的 ws:// 地址，例如 ws://127.0.0.1:18789。SSH 隧道已加密。';

  @override
  String get ocSshMissing => 'SSH 配置已删除，请编辑 OpenClaw 连接。';

  @override
  String get ocSshTestFailed => 'SSH 连接失败，请检查地址、凭据与主机指纹。';

  @override
  String get ocAppearanceMode => '显示模式';

  @override
  String get ocDayMode => '日间';

  @override
  String get ocNightMode => '夜间';

  @override
  String get ocLobsterMascot => 'OpenClaw 小龙虾';

  @override
  String get ocMascotHint => '显示在原生对话输入栏上方，点击跳一下';

  @override
  String get ocAddGatewaySsh => '通过 SSH 添加 OpenClaw 主机';

  @override
  String get ocHostLoadFailed => '无法读取已保存的 OpenClaw 主机，请重新打开应用。';

  @override
  String ocRemoveGatewayFailedCode(String code) {
    return '未能删除连接，请重试。错误代码：$code';
  }

  @override
  String get ocSelectMultipleImages => '多选图片';

  @override
  String ocAttachSelectedImages(int count) {
    return '添加所选图片（$count）';
  }

  @override
  String get ocNotifications => 'iOS 系统通知';

  @override
  String get ocNotificationDone => '任务已完成，点击查看会话。';

  @override
  String get ocNotificationFailed => '任务失败或已停止，点击查看。';

  @override
  String get ocNotificationAttention => '收到新提醒，需要你确认或回答。';

  @override
  String get ocNotificationLimit => '仅对设备实际收到的事件发通知。iOS 挂起或退出 App 后无法保证实时接收；未接入 APNs 远程推送。';

  @override
  String get ocNotificationPrivacy => '任务完成、失败及待确认提醒；锁屏不显示对话内容、主机地址或凭据。';

  @override
  String get ocNotificationPermission => '打开系统通知设置';

  @override
  String get ocNotificationPermissionHint => '请在 iOS 设置中允许 Claw-Go 通知。横幅与声音仍受专注模式和系统设置控制。';

  @override
  String get ocNotificationTest => '发送测试通知';

  @override
  String get ocNotificationTestBody => '通知测试：Claw-Go 已可发送本地通知。';

  @override
  String get ocPhotosVideos => '图片／视频';

  @override
  String ocAttachSelectedFiles(int count) {
    return '添加所选附件（$count）';
  }

  @override
  String ocAttachmentTooLarge(String name, String limit) {
    return '$name 超过附件或消息大小限制（$limit）。';
  }

  @override
  String get ocWorkspaceHint => 'OpenClaw 工作区使用服务端会话分组：分组用于筛选对话；可选目录仅用于新对话，不改变已有对话的工作目录。';

  @override
  String get ocWorkspaceReadOnly => '管理分组需要连接支持分组接口的 Gateway 并具备写入权限。已有分组仍可筛选。';

  @override
  String get ocMoveToGroup => '将对话移至分组';

  @override
  String get ocWorkspaceDirectory => '新对话工作目录';

  @override
  String get ocWorkspaceDirectoryHint =>
      '填写 Gateway 上的绝对目录，不是手机路径。留空使用助手默认目录。保存后使用当前目录（不新建 worktree）；由 Gateway 校验权限，不移动已有对话。';

  @override
  String get ocGroupRemoveBody => '仅移除分组，对话保留并移至未分组；不会删除目录或文件。';

  @override
  String get ocFeatureHubSubtitle => 'OpenClaw 的对话与工具功能，都在这里';

  @override
  String get ocFeatureScopeChanged => '连接或当前对话已变化，请返回后重新打开此页面。';

  @override
  String get ocFeatureUnavailable => 'Gateway 可能不支持此接口，或当前账号缺少权限。未执行修改。';

  @override
  String get ocFeatureEmpty => '当前范围暂无数据';

  @override
  String get ocFeaturePreviewUnavailable => '此格式或大小暂不支持原生预览，请使用 Gateway 网页版。';

  @override
  String get ocFeatureDetailsSummary => '模型、状态、目录与用量';

  @override
  String get ocFeatureArtifactsSummary => '查看助手交付的产出文件';

  @override
  String get ocFeatureArtifactsNote => '仅列出助手交付的产出；点击可查看信息、加载字节型附件、预览支持的格式并通过系统分享。仅 URL 型下载请用 Gateway 网页版。';

  @override
  String get ocFeatureFilesNote => '只读展示当前对话涉及的文件，点击可预览；不是整台设备的文件管理器。';

  @override
  String get ocFeatureExportSummary => '以 JSON 分享近期显示记录';

  @override
  String get ocFeatureExportNote => '导出 Gateway 返回的最近最多 150 条显示消息，不是完整会话或 ZIP 备份。可能包含私密对话与附件；确认需要后点击下方按钮打开系统分享。';

  @override
  String get ocFeatureExportAction => '导出 JSON 并打开分享';

  @override
  String get ocFeatureProgressSummary => '查看当前进度卡与计划';

  @override
  String get ocFeatureSkillsSummary => '可用技能与缺少的依赖';

  @override
  String get ocFeatureCronSummary => '查看定时与周期任务';

  @override
  String get ocFeatureReadOnly => '当前为只读清单，不会安装、修改、运行或删除项目；管理操作请用 Gateway 网页版。自动化清单显示前 100 项。';

  @override
  String get ocFeaturePluginsSummary => '插件清单与状态';

  @override
  String get ocFeatureAgentsSummary => 'Gateway 中已配置的助手';

  @override
  String get ocFeatureTools => '工具';

  @override
  String get ocFeatureSearchSummary => '按标题查找对话';

  @override
  String get ocFeatureWorkspaceSummary => '筛选分组与设置新对话目录';

  @override
  String get ocFeatureGatewayWeb => 'Gateway 官方界面，可能需要登录';

  @override
  String get ocFeatureModelsSummary => '切换当前对话使用的模型';

  @override
  String get ocFeatureArtifactDownloadNote => '仅从当前 Gateway 加载最多 20 MB 的字节附件，不自动请求 URL 型或不支持的下载。图片与文本可预览，分享／保存需另点分享。';

  @override
  String get ocFeatureLoadArtifact => '加载附件';

  @override
  String get ocFeatureShareArtifact => '分享／保存到文件';

  @override
  String get ocApiQuota => 'API 额度';

  @override
  String get ocRunningChats => '进行中';

  @override
  String get ocUntitledChat => '未命名会话';

  @override
  String get ocEffort => '推理强度';

  @override
  String get ocEffortDefault => '跟随默认';

  @override
  String get ocEffortOff => '关闭';

  @override
  String get ocEffortOn => '开启';

  @override
  String get ocEffortMinimal => '最低';

  @override
  String get ocEffortLow => '低';

  @override
  String get ocEffortMedium => '中';

  @override
  String get ocEffortHigh => '高';

  @override
  String get ocEffortXhigh => '超高';

  @override
  String get ocEffortAdaptive => '自适应';

  @override
  String get ocEffortMax => '最大';

  @override
  String get ocEffortUltra => 'Ultra';

  @override
  String get ocEffortPersistent => '持续推理';

  @override
  String get ocThemePacks => '主题与配色';

  @override
  String get ocMistGlass => '晨雾玻璃（默认）';

  @override
  String get ocBaseColors => '基础配色';

  @override
  String get ocBaseColorHint => '选择基础色会切回玻璃样式';

  @override
  String get ocChannels => '访问通道';

  @override
  String get ocChannelsExplain =>
      '同一台 Gateway 可以通过多个地址访问。自动模式下，每次连接和重连都会同时测量各通道延迟，优先使用最快的一个；连接失败时自动改用下一个。设备身份、令牌和缓存仍按主地址保存，切换通道不需要重新配对。';

  @override
  String get ocChannelsMode => '连接方式';

  @override
  String get ocChannelsAuto => '按延迟自动选择最快通道';

  @override
  String get ocChannelsModeAuto => '按延迟自动选择';

  @override
  String get ocChannelsModeFixed => '固定通道';

  @override
  String get ocChannelsFixed => '固定使用';

  @override
  String get ocChannelsMain => '主地址';

  @override
  String get ocChannelsBackup => '备用通道';

  @override
  String get ocChannelsInUse => '当前使用';

  @override
  String get ocChannelsUntested => '未测速';

  @override
  String get ocChannelsUnreachable => '不可达';

  @override
  String ocChannelsHttp(int code) {
    return 'HTTP $code';
  }

  @override
  String get ocChannelsMeasure => '重新测速';

  @override
  String get ocChannelsReconnect => '重新连接';

  @override
  String get ocChannelsAdd => '添加';

  @override
  String get ocChannelsAddHint => '添加备用地址，例如 wss://edge.example.com';

  @override
  String get ocChannelsInvalid => '请填写有效的 wss:// 地址（本机可用 ws://）。';

  @override
  String get ocChannelsExists => '这个通道已经存在。';

  @override
  String get ocChannelsFull => '最多 8 个通道。';

  @override
  String get ocChannelsRemove => '移除通道';

  @override
  String get ocChannelsWarning => '只添加你信任、且指向同一台 Gateway 的地址：连接时会把本机的设备凭据发送给所用通道。';

  @override
  String get ocChannelsSshNotice => 'SSH 隧道模式下只使用主地址（经隧道连接），不会连接备用通道。';

  @override
  String ocChannelsCount(int count) {
    return '$count 个通道';
  }

  @override
  String get ocChannelsNoBackup => '只有主地址 · 可添加备用通道';

  @override
  String get ocCacheSection => '存储';

  @override
  String get ocCacheTitle => '媒体缓存';

  @override
  String ocCacheSummary(int count, String size) {
    return '$count 个文件 · $size';
  }

  @override
  String get ocCacheCalculating => '正在统计缓存…';

  @override
  String get ocCacheEmpty => '还没有缓存文件';

  @override
  String get ocCacheEmptyHint => '聊天中下载的图片、视频和音频会自动保存在这里。';

  @override
  String get ocCacheAll => '全部';

  @override
  String get ocCacheImages => '图片';

  @override
  String get ocCacheVideos => '视频';

  @override
  String get ocCacheAudios => '音频';

  @override
  String get ocCacheOther => '其他';

  @override
  String get ocCacheClear => '清空缓存';

  @override
  String get ocCacheClearConfirm => '清空';

  @override
  String get ocCacheClearTitle => '清空媒体缓存？';

  @override
  String get ocCacheClearBody => '会删除所有缓存的图片、视频、音频等文件；聊天中的图片下次显示时会重新下载。';

  @override
  String get ocCacheRemoved => '已清理缓存';

  @override
  String get ocCacheDeleted => '已删除';

  @override
  String get ocCacheOpenFailed => '无法打开这个文件';

  @override
  String get ocEffortHint => '仅对当前会话的后续消息生效';

  @override
  String get ocEffortFailed => '无法保存推理强度，请检查模型支持和写入权限。';

  @override
  String get ocEffortUnavailable => '当前模型未提供可选档位';

  @override
  String get ocSessionDisplay => '会话显示';

  @override
  String get ocHideAutomationSessions => '隐藏自动化会话';

  @override
  String get ocHideChildSessions => '隐藏子会话';

  @override
  String get ocHideUnnamedSessions => '隐藏未命名会话';

  @override
  String get ocFeatureConfiguredAgents => '已配置助手';

  @override
  String get ocOracleAccount => '账号概览';

  @override
  String get ocOracleHost => '当前实例';

  @override
  String get ocOracleMemory => '内存';

  @override
  String get ocOracleRx => '本月入站';

  @override
  String get ocOracleTx => '本月出站';

  @override
  String get ocOracleCost => '本月费用';

  @override
  String get ocOracleInstances => '实例数';

  @override
  String get ocOracleStorage => '引导卷合计';

  @override
  String get ocUsageTitle => '模型用量';

  @override
  String get ocUsageSummary => 'API 余额、订阅额度与各模型用量';

  @override
  String get ocUsageScope => '仅当前 Gateway 中有权查看的全部助手与模型；Token / 估算费用不等于供应商账单，API 钱包与订阅额度分别展示。';

  @override
  String get ocUsageWallets => 'API 钱包与订阅';

  @override
  String get ocUsageModels => 'Gateway 各模型统计';

  @override
  String get ocUsagePluginMissing => '此 Gateway 未启用 API Usage 插件，或当前账号无权读取；不影响下方 Gateway 用量统计。';

  @override
  String get ocUsageUnknown => '未提供';

  @override
  String get ocUsageBalance => '余额';

  @override
  String get ocUsageToday => '今日';

  @override
  String get ocUsageTotal => '累计';

  @override
  String get ocUsageRequests => '请求';

  @override
  String get ocUsageInput => '输入';

  @override
  String get ocUsageOutput => '输出';

  @override
  String get ocUsageCache => '缓存读取';

  @override
  String get ocUsageCost => '估算费用（USD）';

  @override
  String get ocUsageRefresh => '刷新';

  @override
  String get ocUsageUpdated => '数据时间';

  @override
  String get ocUsage7d => '近 7 天';

  @override
  String get ocUsage30d => '近 30 天';

  @override
  String get ocUsage90d => '近 90 天';

  @override
  String get ocUsagePartial => '数据仍在统计、缓存过期或缺失，当前不是完整结果；请稍后刷新。';

  @override
  String get ocUsageMissingCost => '部分费用无法估算，不代表免费。';

  @override
  String get ocUsageReset => '重置（设备本地时间）';

  @override
  String get ocUsageUsed => '已用';

  @override
  String get ocUsageNoDetail => '此供应商只提供余额，没有用量明细。';

  @override
  String get ocUsageSubscription => '订阅额度（非 API 钱包）';

  @override
  String get ocUsageBlocked => '账号当前不可用或额度受限';

  @override
  String get ocUsageEmpty => '此时间范围没有模型用量记录。';

  @override
  String get ocUsagePeriod => '统计日期（UTC）';

  @override
  String get ocUsageFailed => '读取失败，请重试或检查 Gateway 权限 / 插件。';

  @override
  String get ocReceivedFileNote =>
      '先下载附件，再预览、在 iOS 保存到“文件”的 Claw-Go 目录，或使用系统分享菜单。最多 100 MB；不自动安装或解压。文件名遵循 Gateway 返回值，若 IPA 被命名为 ZIP，请手动改回 .ipa。';

  @override
  String get ocReceivedFileFailed => '附件下载、保存或分享失败：请重试、确认会话权限，或检查是否超过 100 MB。';

  @override
  String get ocReceivedFileSave => '保存到文件 / 分享';

  @override
  String get ocReceivedFileNativeSave => '保存到“文件”的 Claw-Go 目录';

  @override
  String get ocReceivedFilePreview => '预览 / 打开';

  @override
  String get ocResync => '重新同步';

  @override
  String get ocSyncFailed => '对话同步失败';

  @override
  String get ocModelsEmpty => '暂无可用模型';

  @override
  String get ocDetailsTurns => '已记录轮次';

  @override
  String get ocDetailsSteps => '步骤';

  @override
  String get ocDetailsChangedFiles => '改动文件';

  @override
  String get ocDetailsUnavailable => '暂无数据';

  @override
  String get ocDetailsTrajectory => '轨迹';

  @override
  String get ocDetailsChanges => '改动';

  @override
  String get ocDetailsFiles => '文件';

  @override
  String get ocDetailsProgress => '进度';

  @override
  String get ocDetailsContext => '上下文';

  @override
  String get ocDetailsAssistant => '助手';

  @override
  String get ocDetailsAttachment => '附件';

  @override
  String get ocDetailsBytes => '字节';

  @override
  String get ocDetailsCacheRead => '缓存读取 Token';

  @override
  String get ocDetailsCacheWrite => '缓存写入 Token';

  @override
  String get ocDetailsCachedHistory => '当前为缓存历史，可能不完整。';

  @override
  String get ocDetailsChangesNote => '仅展示历史中工具结果明确记录的差异，不代表工作区当前状态。';

  @override
  String get ocDetailsChangesUnavailable => '历史未提供可展示的文件差异。';

  @override
  String get ocDetailsContextLimit => '上下文上限';

  @override
  String get ocDetailsContextNote => '显示 Gateway 提供的会话元数据。';

  @override
  String get ocDetailsContextUnavailable => '未提供完整上下文内容及其占用明细。';

  @override
  String get ocDetailsDuration => '记录用时';

  @override
  String get ocDetailsEarlierHistory => '较早的历史片段';

  @override
  String get ocDetailsFilesNote => '仅列出历史中明确引用的文件；不是工作区文件浏览器。';

  @override
  String get ocDetailsFilesUnavailable => '历史未提供文件记录。';

  @override
  String get ocDetailsGroup => '分组';

  @override
  String get ocDetailsHistoryEmpty => '暂无可展示的历史。';

  @override
  String get ocDetailsHistoryNote => '由当前已加载历史整理，可能仅包含最近部分；未记录的耗时和调用不作推断。';

  @override
  String get ocDetailsInputTokens => '输入 Token';

  @override
  String get ocDetailsMessage => '消息';

  @override
  String get ocDetailsMimeType => '文件类型';

  @override
  String get ocDetailsModel => '模型';

  @override
  String get ocDetailsOutputTokens => '输出 Token';

  @override
  String get ocDetailsPath => '路径';

  @override
  String get ocDetailsPermission => '权限';

  @override
  String get ocDetailsProgressNote => '显示 Gateway 的进度卡记录。';

  @override
  String get ocDetailsProgressUnavailable => '暂无可用进度卡。';

  @override
  String get ocDetailsProvider => '供应商';

  @override
  String get ocDetailsRecordedDiff => '已记录差异';

  @override
  String get ocDetailsResultMissing => '未记录结果';

  @override
  String get ocDetailsResultRecorded => '已记录结果';

  @override
  String get ocDetailsSensitiveFile => '敏感文件内容已隐藏';

  @override
  String get ocDetailsSession => '会话';

  @override
  String get ocDetailsSessionId => '会话 ID';

  @override
  String get ocDetailsSessionKey => '会话键';

  @override
  String get ocDetailsStatus => '状态';

  @override
  String get ocDetailsToolError => '工具出错';

  @override
  String get ocDetailsToolPrivacy => '仅展示工具名称和元数据，不展示原始参数及输出。';

  @override
  String get ocDetailsToolReference => '工具引用';

  @override
  String get ocDetailsTotalTokens => '总 Token';

  @override
  String get ocDetailsUpdated => '更新时间';

  @override
  String get ocDetailsUser => '用户';

  @override
  String get ocDetailsWorkspace => '工作区';

  @override
  String ocDetailsTurn(int number) {
    return '第 $number 轮';
  }

  @override
  String ocDetailsStepCount(int steps, int tools) {
    return '$steps 步 · $tools 次工具调用';
  }

  @override
  String get phoneDecisionContinued => '你点了继续';

  @override
  String get phoneDecisionDone => '已执行';

  @override
  String get phoneDecisionTimeout => '超时';

  @override
  String get phoneAccentMist => '雾蓝';

  @override
  String get phoneAccentDaiqing => '黛青';

  @override
  String get phoneAccentDusk => '暮紫';

  @override
  String get phoneAccentTurquoise => '松石';

  @override
  String get phoneAccentAmber => '琥珀';

  @override
  String get phoneAccentGraphite => '石墨';

  @override
  String get phoneAccentCustom => '自定义';

  @override
  String get remoteDshMode => '实例管理';

  @override
  String get remoteManaged => '托管启动';

  @override
  String get remoteAttachOnly => '只连接';

  @override
  String get remoteManagedHelp => '自动启动或复用托管 DSH；若已有实例无法复用，不会自动替换。';

  @override
  String get remoteAttachOnlyHelp => '仅转发到远端 127.0.0.1 指定端口，不启停或重启 DSH。';

  @override
  String get remoteDshPort => '远端 DSH 端口';

  @override
  String get remoteDshToken => 'DSH 登录令牌';

  @override
  String get remoteDshTokenHelp => '填入既有实例启动链接中的 token，仅存于本机安全存储。';

  @override
  String get remoteAttachWorkingDirectoryHelp => '既有实例不自动探测目录；请填远端绝对路径，留空则用 DSH 默认目录。';

  @override
  String get remoteSshCompression => 'SSH 压缩';

  @override
  String get remoteSshCompressionHelp => '默认开启；认证后协商压缩，服务器不支持时自动回退无压缩。';

  @override
  String get remoteRestartManaged => '重启托管 DSH';

  @override
  String get remoteRestartManagedWarning => '将停止并重启 App 记录的远端 DSH，可能中断其他客户端和进行中的对话。\n\n请确认无人使用后再继续。普通测试连接不会触发此操作。';

  @override
  String get remoteErrSharedInstance =>
      '远端托管 DSH 仍在运行，但启动命令不一致或缺少启动日志。\n\n为保护共享实例未自动重启。请核对配置、改用「只连接」，或在「编辑主机」中手动选择「重启托管 DSH」。';

  @override
  String get remoteErrAttachSettings => '请填写有效的远端 DSH 端口和登录令牌';

  @override
  String get remoteDshAttached => '已连接既有 DSH';

  @override
  String get remoteStepConnect => '连接服务器';

  @override
  String get remoteStepVerifyHostKey => '验证主机指纹';

  @override
  String get remoteStepStartDsh => '启动 DSH';

  @override
  String get remoteStepTunnel => '建立隧道';

  @override
  String get remoteConnecting => '正在连接';

  @override
  String get remoteConnected => '已连接';

  @override
  String get remoteReconnecting => '重新连接中';

  @override
  String remoteReconnectAttempt(int count) {
    return '重新连接中 · 第 $count 次';
  }

  @override
  String remoteBootstrapReusePort(int port) {
    return '复用已在运行的 DSH（端口 $port）';
  }

  @override
  String get remoteBootstrapStarting => '正在远端启动 DSH…';

  @override
  String remoteErrCommandNotFound(String command) {
    return '远端找不到「$command」';
  }

  @override
  String get remoteErrDshMissing => '主机未安装 dsh，请安装后重试，或在启动命令填完整路径';

  @override
  String get remoteStartCommandExample => '启动命令示例：~/.nvm/versions/node/v22.0.0/bin/dsh web';

  @override
  String get remoteErrDshStartTimeout => '远端 DSH 启动超时';

  @override
  String get remoteErrDshExited => '远端 DSH 启动后立即退出';

  @override
  String get remoteErrDshStart => '没能在远端启动 DSH';

  @override
  String remoteExitCode(int code) {
    return '退出码 $code';
  }

  @override
  String get remoteErrNoShell => '主机上没有 sh，只支持 Linux 和 macOS';

  @override
  String get remoteErrFingerprintChanged => '主机指纹和上次不一致，已断开';

  @override
  String get remoteErrFingerprintUnconfirmed => '还没有确认主机指纹';

  @override
  String get remoteHostTrustCancelled => '已取消信任主机';

  @override
  String get remoteCheckingDsh => '检查远端的 DSH…';

  @override
  String get remoteErrDshPort => '远端 DSH 端口连不上';

  @override
  String get remoteDshReused => '复用了远端已在运行的 DSH';

  @override
  String get remoteDshStarted => '已在远端启动 DSH';

  @override
  String get remoteErrDshTokenRejected => '远端 DSH 拒绝了登录令牌，未自动重启。请检查令牌，或在「编辑主机」中手动重启托管实例';

  @override
  String get remoteErrDshSignIn => '没能登录远端 DSH';

  @override
  String get remoteErrDshTunnel => '没能通过隧道连接 DSH';

  @override
  String get remoteErrDshSignInExpired => '远端 DSH 登录已失效';

  @override
  String get remoteErrDshStopped => '远端 DSH 已停止运行';

  @override
  String get remoteErrSshDisconnected => 'SSH 连接已断开';

  @override
  String get remoteErrSshUnresponsive => 'SSH 连接没有响应';

  @override
  String remoteRetryCount(int count) {
    return '已重试 $count 次';
  }

  @override
  String get remoteErrSshNetworkChanged => '网络变化后 SSH 连接已断开';

  @override
  String get remoteErrPasswordMissing => '还没有填写密码';

  @override
  String remoteErrAddressUnresponsive(String host, int port) {
    return '$host:$port 没有响应';
  }

  @override
  String get remoteErrPrivateKeyMissing => '还没有填写私钥';

  @override
  String get remoteErrKeyNeedsPassword => '这把私钥需要密码';

  @override
  String get remoteErrKeyPassword => '私钥密码不对';

  @override
  String get remoteErrKeyUnreadable => '私钥无法读取';

  @override
  String remotePrivateKeyFormats(String error) {
    return '支持 OpenSSH 与 PEM 格式的 Ed25519、RSA、ECDSA 私钥。\n$error';
  }

  @override
  String remoteErrAddressRejected(String address) {
    return '$address 拒绝了连接';
  }

  @override
  String remoteErrSshHostNotFound(String host) {
    return '找不到主机 $host';
  }

  @override
  String remoteErrSshAddressUnresponsive(String address) {
    return '$address 没有响应';
  }

  @override
  String get remoteErrUsernamePassword => '用户名或密码不对';

  @override
  String get remoteErrPrivateKeyRejected => '服务器不接受这把私钥';

  @override
  String remoteAuthorizedKeysHelp(String username, String error) {
    return '确认公钥已加入 $username 的 ~/.ssh/authorized_keys。\n$error';
  }

  @override
  String get remoteErrFingerprintUntrusted => '主机指纹未被信任';

  @override
  String get remoteErrSshHandshakeTimeout => 'SSH 握手超时';

  @override
  String get remoteErrSshInterrupted => 'SSH 连接已中断';

  @override
  String get remoteErrSshConnection => 'SSH 连接失败';

  @override
  String get remoteErrCommandTimeout => '远端命令超时';

  @override
  String get remoteHostKeyTrustTitle => '信任这台主机？';

  @override
  String remoteHostKeyFirstConnection(String name, String address) {
    return '首次连接「$name」（$address），请核对指纹确认是你的主机。';
  }

  @override
  String get remoteHostKeyTrustConnect => '信任并连接';

  @override
  String get remoteSwitchHost => '切换主机';

  @override
  String get remoteConnectComputer => '连接电脑或服务器';

  @override
  String get remoteManageHosts => '管理远程主机';

  @override
  String get remotePassword => '密码';

  @override
  String get remoteAddSshHost => '添加 SSH 主机';

  @override
  String get remotePathDirect => '直连';

  @override
  String get remotePathTurn => 'TURN';

  @override
  String get remotePathRelay => 'Relay 中继';

  @override
  String get remoteSshAddressRequired => '填写主机地址（IP 或域名）';

  @override
  String get remoteSshUsernameRequired => '填写登录用户名';

  @override
  String get remoteSshPasswordRequired => '填写 SSH 密码，或改用私钥';

  @override
  String get remoteSshKeyRequired => '粘贴私钥（以 -----BEGIN 开头的整段文本）';

  @override
  String get remoteHostKeyResetTitle => '重置主机指纹？';

  @override
  String get remoteHostKeyResetBody => '仅在主机重装或更换后使用；下次连接将重新核对指纹。';

  @override
  String get remoteReset => '重置';

  @override
  String remoteDeleteHostTitle(String name) {
    return '删除「$name」？';
  }

  @override
  String get remoteDeleteHostBody => '将删除这台主机的配置及手机上保存的密码与私钥；主机上的 DSH 和对话不受影响。';

  @override
  String remoteErrReadKey(String error) {
    return '没能读取：$error';
  }

  @override
  String get remoteErrPublicKeyFile => '这不是私钥文件，请选不带 .pub 的那个（例如 id_ed25519）';

  @override
  String get remotePrivateKeyImported => '已导入私钥，原文件可以删掉了';

  @override
  String get remoteEditHost => '编辑主机';

  @override
  String get remoteSshHostIntro => '连接你电脑或服务器上的 DSH';

  @override
  String get remoteHostBasicInfo => '基本信息';

  @override
  String get remoteHostNameHint => '比如：电脑、家里的 Mac';

  @override
  String get remoteHost => '主机';

  @override
  String get remoteHostAddressHint => '192.168.1.20 或 example.com';

  @override
  String get remoteUsername => '用户名';

  @override
  String get remotePort => '端口';

  @override
  String get remoteAuthentication => '登录方式';

  @override
  String get remotePasswordStorageHelp => '只保存在这台手机上，由 Android Keystore 加密';

  @override
  String get remoteKeyStorageHelp => '只保存在这台手机上，由 Android Keystore 加密。支持 Ed25519、RSA、ECDSA';

  @override
  String get remotePrivateKey => '私钥';

  @override
  String get remoteShow => '显示';

  @override
  String get remoteImportKeyFile => '从文件导入';

  @override
  String get remotePrivateKeyPassword => '私钥密码（可选）';

  @override
  String get remoteStartCommand => '启动命令';

  @override
  String get remoteStartCommandHelp => '用 nvm 安装的可以填完整路径';

  @override
  String get remoteWorkingDirectory => '工作目录（可选）';

  @override
  String get remoteWorkingDirectoryHelp => '新对话默认在这里，支持 ~/';

  @override
  String get remoteHostFingerprint => '主机指纹';

  @override
  String get remoteHostKeyNotConfirmed => '还没有确认';

  @override
  String get remoteHostKeyFirstCheck => '首次连接时会请你核对指纹';

  @override
  String get remoteDeleteHost => '删除这台主机';

  @override
  String get remoteTesting => '正在测试';

  @override
  String get remoteTestConnection => '测试连接';

  @override
  String get remoteWorkspaceAdd => '添加工作区';

  @override
  String get remoteWorkspaceNoChats => '没有对话';

  @override
  String get remoteWorkspaceRename => '重命名工作区';

  @override
  String get remoteWorkspaceName => '工作区名称';

  @override
  String remoteWorkspaceRemoveTitle(String name) {
    return '移除「$name」？';
  }

  @override
  String get remoteWorkspace => '工作区';

  @override
  String get remoteWorkspaceUngrouped => '未分组';

  @override
  String get remoteWorkspaceRemoveAction => '移除工作区';

  @override
  String get remoteWorkspaceAllChats => '全部对话';

  @override
  String get remoteWorkspaceManage => '管理工作区';

  @override
  String remoteHostKeyMismatchDetail(String saved, String received, String type) {
    return '确认主机重装或更换后，可在主机设置中重置指纹。\n已记住：$saved\n这次收到：$received（$type）';
  }

  @override
  String remoteHostKeyVerifyCommand(String command) {
    return '在主机运行 $command 可核对同一指纹。此后指纹若有变化，App 会拒绝连接。';
  }

  @override
  String remoteSshInstallCommand(String command) {
    return '还没装 DSH？在主机上运行 $command';
  }

  @override
  String remoteErrorDetail(String message, String detail) {
    return '$message（$detail）';
  }

  @override
  String get remotePathLan => 'LAN 局域网';

  @override
  String get remotePathP2p => 'P2P 点对点';

  @override
  String get remoteAboutTitle => '关于 Claw-Go';

  @override
  String get remoteAboutDescription => 'OpenClaw 远程客户端。连接你自己的 Gateway。';

  @override
  String get remoteAboutProject => '本项目';

  @override
  String get remoteAboutVersion => '版本';

  @override
  String get remoteAboutHomepage => '项目主页';

  @override
  String remoteAboutAuthor(String name) {
    return '作者：$name';
  }

  @override
  String get remoteAboutUpstream => '上游项目';

  @override
  String remoteAboutUpstreamAuthor(String name) {
    return '上游作者：$name';
  }

  @override
  String get remoteAboutAttribution =>
      'Claw-Go 基于 ccch1mneyyy 的 DSH Go 修改而来。应用代码以 AGPL-3.0 授权；第三方代码、名称与素材仍遵循各自的许可及使用条款。本项目不是 DeepSeek 官方产品。';

  @override
  String get remoteAboutLinkFailed => '无法打开链接，请使用浏览器重试。';

  @override
  String get returnKeySendsTitle => '换行键发送';

  @override
  String get returnKeySendsHint => '关闭时，软键盘换行键插入换行；开启后直接发送。外接键盘 Shift+Enter 仍可换行。';

  @override
  String get searchNeedsLocal => '连接本机时可用';

  @override
  String get searchNeedsPhoneControl => '开启手机操控后可用';

  @override
  String get searchNeedsNativeUi => '原生界面可用';

  @override
  String get searchNeedsEngineField => '当前主机提供时可用';

  @override
  String get searchNeedsAnimations => '开启动画时可用';

  @override
  String get searchNeedsWorkshop => '这个版本没有带创意工坊';

  @override
  String get searchNeedsChat => '打开对话时可用';

  @override
  String get searchNeedsSlimShown => '已在精简模式里收起';

  @override
  String get shellSearchChats => '搜索对话';

  @override
  String get shellCollapseChatList => '收起对话列表';

  @override
  String get shellExpandChatList => '展开对话列表';

  @override
  String get shellChatList => '对话列表';

  @override
  String get shellCurrentlyRunning => '正在运行';

  @override
  String get shellUnread => '未读';

  @override
  String get shellPinned => '已置顶';

  @override
  String shellCurrentHostLabel(String name, String view) {
    return '当前主机：$name，$view。切换主机';
  }

  @override
  String get shellSemanticsSeparator => '，';

  @override
  String get speechReadAloud => '朗读';

  @override
  String get speechCallTile => '语音通话';

  @override
  String get stateAppDisclaimer => '基于 DeepSeek Harness 构建 · 非 DeepSeek 官方应用';

  @override
  String get statePrivateKeyTooLarge => '文件太大，不像是私钥';

  @override
  String get stateChatSynchronizing => '正在同步对话';

  @override
  String get stateCordisPending => '待确认';

  @override
  String get statePlanPending => '计划待审';

  @override
  String get stateQuestionPending => '待回答';

  @override
  String get stateTileDuotone => '扁平双色';

  @override
  String get stateTileGeometric => '极简几何';

  @override
  String get stateTileGlassy => '玻璃渐变';

  @override
  String get stateUiNative => '原生';

  @override
  String stateAttachmentEmpty(String name) {
    return '「$name」是空文件';
  }

  @override
  String stateAttachmentImageLimit(String name) {
    return '图片「$name」超过 20 MB';
  }

  @override
  String stateAttachmentFileLimit(String name) {
    return '文件「$name」超过 200 MB';
  }

  @override
  String get stateAttachmentTotalLimit => '附件总大小超过 400 MB';

  @override
  String stateShareReadFailed(String name) {
    return '没能读取「$name」';
  }

  @override
  String get stateUiWeb => '网页';

  @override
  String get appSlogan => '随时随刻，想go就Go！';

  @override
  String get systemActionsOpenedUi => '已打开界面';

  @override
  String get systemActionsResultUnknown => '结果未知';

  @override
  String get systemActionsNotSupported => '不支持';

  @override
  String get systemActionsNotRun => '没有执行';

  @override
  String get systemActionsResultOpened => '已打开界面，但无法确认后续是否办完。';

  @override
  String get systemActionsResultContinued => '你点了「继续」——仅表示你已确认，不代表其他应用里的步骤已完成。';

  @override
  String get systemActionsResultNotified => '通知已发出，不确定你有没有看到。';

  @override
  String get systemActionsResultReminder => '已交给系统提醒，到点由系统触发，不会唤醒引擎。';

  @override
  String get systemActionsResultClipboard => '文字已写入剪贴板。';

  @override
  String get systemActionsResultUnknownDetail => '调用可能已发出但结果未知。不会自动重试，请自行确认实际状态。';

  @override
  String get systemActionsResultUnsupported => '鸿蒙版不支持这个动作，没有执行。';

  @override
  String get systemActionsResultOffScreen => 'DSH Go 不在屏幕上，没有执行。';

  @override
  String get systemActionsResultUnavailable => '系统操作未开或暂连不上，未执行。请到「设置 → 系统操作」查看。';

  @override
  String get systemActionsResultStopped => '已停止。';

  @override
  String get systemActionsResultTimeout => '等待超时，没有结果。';

  @override
  String get systemActionsResultNotRun => '没有执行。';

  @override
  String get viewArtifactImageFailed => '无法显示这张图片';

  @override
  String get webSwitchToWeb => '切换到网页界面';

  @override
  String get ocMainChats => '主会话';

  @override
  String get ocLanguage => '语言';

  @override
  String get ocLicenses => '开源许可';
}
