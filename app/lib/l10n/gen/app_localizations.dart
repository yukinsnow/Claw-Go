import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('zh')];

  /// No description provided for @activitySecretHide.
  ///
  /// In zh, this message translates to:
  /// **'隐藏密钥'**
  String get activitySecretHide;

  /// No description provided for @activitySecretShow.
  ///
  /// In zh, this message translates to:
  /// **'显示密钥'**
  String get activitySecretShow;

  /// No description provided for @activityToolRead.
  ///
  /// In zh, this message translates to:
  /// **'读取'**
  String get activityToolRead;

  /// No description provided for @activityToolWrite.
  ///
  /// In zh, this message translates to:
  /// **'写入'**
  String get activityToolWrite;

  /// No description provided for @activityToolCall.
  ///
  /// In zh, this message translates to:
  /// **'调用工具'**
  String get activityToolCall;

  /// No description provided for @activitySummaryTodo.
  ///
  /// In zh, this message translates to:
  /// **'更新了待办'**
  String get activitySummaryTodo;

  /// No description provided for @activitySummaryCommands.
  ///
  /// In zh, this message translates to:
  /// **'执行 {count} 条命令'**
  String activitySummaryCommands(int count);

  /// No description provided for @activitySummaryEditedFiles.
  ///
  /// In zh, this message translates to:
  /// **'改了 {count} 个文件'**
  String activitySummaryEditedFiles(int count);

  /// No description provided for @activitySummaryReadFiles.
  ///
  /// In zh, this message translates to:
  /// **'读了 {count} 个文件'**
  String activitySummaryReadFiles(int count);

  /// No description provided for @activitySummarySearches.
  ///
  /// In zh, this message translates to:
  /// **'搜索 {count} 次'**
  String activitySummarySearches(int count);

  /// No description provided for @activitySummaryWeb.
  ///
  /// In zh, this message translates to:
  /// **'联网 {count} 次'**
  String activitySummaryWeb(int count);

  /// No description provided for @activitySummarySubagents.
  ///
  /// In zh, this message translates to:
  /// **'调用子代理 {count} 次'**
  String activitySummarySubagents(int count);

  /// No description provided for @activitySummaryOther.
  ///
  /// In zh, this message translates to:
  /// **'其他工具 {count} 次'**
  String activitySummaryOther(int count);

  /// No description provided for @activitySummaryTotal.
  ///
  /// In zh, this message translates to:
  /// **'使用了 {count} 个工具'**
  String activitySummaryTotal(int count);

  /// No description provided for @activityDiffBlockMarker.
  ///
  /// In zh, this message translates to:
  /// **'@@ 第 {index}/{total} 处修改 @@'**
  String activityDiffBlockMarker(int index, int total);

  /// No description provided for @activityToolListSeparator.
  ///
  /// In zh, this message translates to:
  /// **'、'**
  String get activityToolListSeparator;

  /// No description provided for @botsDiscardTitle.
  ///
  /// In zh, this message translates to:
  /// **'放弃修改？'**
  String get botsDiscardTitle;

  /// No description provided for @botsKeepEditing.
  ///
  /// In zh, this message translates to:
  /// **'继续编辑'**
  String get botsKeepEditing;

  /// No description provided for @botsDiscard.
  ///
  /// In zh, this message translates to:
  /// **'放弃'**
  String get botsDiscard;

  /// No description provided for @botsGlyphRun.
  ///
  /// In zh, this message translates to:
  /// **'运行'**
  String get botsGlyphRun;

  /// No description provided for @botsGlyphJobOutput.
  ///
  /// In zh, this message translates to:
  /// **'查看后台任务'**
  String get botsGlyphJobOutput;

  /// No description provided for @botsGlyphJobs.
  ///
  /// In zh, this message translates to:
  /// **'后台任务'**
  String get botsGlyphJobs;

  /// No description provided for @botsGlyphStopJob.
  ///
  /// In zh, this message translates to:
  /// **'停止后台任务'**
  String get botsGlyphStopJob;

  /// No description provided for @botsGlyphRead.
  ///
  /// In zh, this message translates to:
  /// **'读取'**
  String get botsGlyphRead;

  /// No description provided for @botsGlyphImage.
  ///
  /// In zh, this message translates to:
  /// **'查看图片'**
  String get botsGlyphImage;

  /// No description provided for @botsGlyphDeliver.
  ///
  /// In zh, this message translates to:
  /// **'交付文件'**
  String get botsGlyphDeliver;

  /// No description provided for @botsGlyphWrite.
  ///
  /// In zh, this message translates to:
  /// **'写入'**
  String get botsGlyphWrite;

  /// No description provided for @botsGlyphSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get botsGlyphSearch;

  /// No description provided for @botsGlyphFindFiles.
  ///
  /// In zh, this message translates to:
  /// **'查找文件'**
  String get botsGlyphFindFiles;

  /// No description provided for @botsGlyphOpenWeb.
  ///
  /// In zh, this message translates to:
  /// **'打开网页'**
  String get botsGlyphOpenWeb;

  /// No description provided for @botsGlyphMessageAgent.
  ///
  /// In zh, this message translates to:
  /// **'发消息给子代理'**
  String get botsGlyphMessageAgent;

  /// No description provided for @botsGlyphInterruptAgent.
  ///
  /// In zh, this message translates to:
  /// **'打断子代理'**
  String get botsGlyphInterruptAgent;

  /// No description provided for @botsGlyphListModels.
  ///
  /// In zh, this message translates to:
  /// **'列出子代理模型'**
  String get botsGlyphListModels;

  /// No description provided for @botsGlyphWorkflow.
  ///
  /// In zh, this message translates to:
  /// **'工作流'**
  String get botsGlyphWorkflow;

  /// No description provided for @botsGlyphLoop.
  ///
  /// In zh, this message translates to:
  /// **'循环任务'**
  String get botsGlyphLoop;

  /// No description provided for @botsGlyphSkill.
  ///
  /// In zh, this message translates to:
  /// **'使用技能'**
  String get botsGlyphSkill;

  /// No description provided for @botsGlyphTodo.
  ///
  /// In zh, this message translates to:
  /// **'更新待办'**
  String get botsGlyphTodo;

  /// No description provided for @botsGlyphSetGoal.
  ///
  /// In zh, this message translates to:
  /// **'设定目标'**
  String get botsGlyphSetGoal;

  /// No description provided for @botsGlyphViewGoal.
  ///
  /// In zh, this message translates to:
  /// **'查看目标'**
  String get botsGlyphViewGoal;

  /// No description provided for @botsGlyphUpdateGoal.
  ///
  /// In zh, this message translates to:
  /// **'更新目标'**
  String get botsGlyphUpdateGoal;

  /// No description provided for @botsGlyphAsk.
  ///
  /// In zh, this message translates to:
  /// **'提问'**
  String get botsGlyphAsk;

  /// No description provided for @botsGlyphSubagent.
  ///
  /// In zh, this message translates to:
  /// **'子代理'**
  String get botsGlyphSubagent;

  /// No description provided for @botsGlyphWebSearch.
  ///
  /// In zh, this message translates to:
  /// **'联网搜索'**
  String get botsGlyphWebSearch;

  /// No description provided for @catalogCurrentChat.
  ///
  /// In zh, this message translates to:
  /// **'当前对话'**
  String get catalogCurrentChat;

  /// No description provided for @catalogChatDetails.
  ///
  /// In zh, this message translates to:
  /// **'对话详情'**
  String get catalogChatDetails;

  /// No description provided for @catalogArtifacts.
  ///
  /// In zh, this message translates to:
  /// **'产出的文件'**
  String get catalogArtifacts;

  /// No description provided for @catalogFiles.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get catalogFiles;

  /// No description provided for @catalogFilesSummary.
  ///
  /// In zh, this message translates to:
  /// **'浏览与预览'**
  String get catalogFilesSummary;

  /// No description provided for @catalogExport.
  ///
  /// In zh, this message translates to:
  /// **'导出对话日志'**
  String get catalogExport;

  /// No description provided for @catalogPlanGoal.
  ///
  /// In zh, this message translates to:
  /// **'计划与目标'**
  String get catalogPlanGoal;

  /// No description provided for @catalogSkills.
  ///
  /// In zh, this message translates to:
  /// **'技能'**
  String get catalogSkills;

  /// No description provided for @catalogAutomationSection.
  ///
  /// In zh, this message translates to:
  /// **'自动化'**
  String get catalogAutomationSection;

  /// No description provided for @catalogSchedules.
  ///
  /// In zh, this message translates to:
  /// **'自动化任务'**
  String get catalogSchedules;

  /// No description provided for @catalogModels.
  ///
  /// In zh, this message translates to:
  /// **'模型'**
  String get catalogModels;

  /// No description provided for @catalogPlugins.
  ///
  /// In zh, this message translates to:
  /// **'插件'**
  String get catalogPlugins;

  /// No description provided for @catalogSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索对话'**
  String get catalogSearch;

  /// No description provided for @catalogNotifications.
  ///
  /// In zh, this message translates to:
  /// **'通知'**
  String get catalogNotifications;

  /// No description provided for @catalogNotificationsSummary.
  ///
  /// In zh, this message translates to:
  /// **'完成与待确认提醒'**
  String get catalogNotificationsSummary;

  /// No description provided for @catalogWorkspaces.
  ///
  /// In zh, this message translates to:
  /// **'工作区'**
  String get catalogWorkspaces;

  /// No description provided for @catalogRemoteSummary.
  ///
  /// In zh, this message translates to:
  /// **'连接电脑或服务器'**
  String get catalogRemoteSummary;

  /// No description provided for @catalogAllFeatures.
  ///
  /// In zh, this message translates to:
  /// **'全部功能'**
  String get catalogAllFeatures;

  /// No description provided for @catalogOpenChatFirst.
  ///
  /// In zh, this message translates to:
  /// **'先打开一个对话'**
  String get catalogOpenChatFirst;

  /// No description provided for @catalogNoOpenChat.
  ///
  /// In zh, this message translates to:
  /// **'还没打开对话'**
  String get catalogNoOpenChat;

  /// No description provided for @catalogOpenChat.
  ///
  /// In zh, this message translates to:
  /// **'当前打开的对话'**
  String get catalogOpenChat;

  /// No description provided for @catalogOpenOrCreateChat.
  ///
  /// In zh, this message translates to:
  /// **'先在聊天里打开或新建一个'**
  String get catalogOpenOrCreateChat;

  /// No description provided for @catalogAllSettings.
  ///
  /// In zh, this message translates to:
  /// **'全部设置'**
  String get catalogAllSettings;

  /// No description provided for @chatChats.
  ///
  /// In zh, this message translates to:
  /// **'对话列表'**
  String get chatChats;

  /// No description provided for @chatViewChatDetails.
  ///
  /// In zh, this message translates to:
  /// **'查看对话详情'**
  String get chatViewChatDetails;

  /// No description provided for @chatSending.
  ///
  /// In zh, this message translates to:
  /// **'发送中'**
  String get chatSending;

  /// No description provided for @chatAttachmentLimit.
  ///
  /// In zh, this message translates to:
  /// **'每条消息最多 {count} 个附件'**
  String chatAttachmentLimit(int count);

  /// No description provided for @chatOpenAttachmentFailed.
  ///
  /// In zh, this message translates to:
  /// **'没能打开附件'**
  String get chatOpenAttachmentFailed;

  /// No description provided for @chatGoToSettings.
  ///
  /// In zh, this message translates to:
  /// **'去设置'**
  String get chatGoToSettings;

  /// No description provided for @chatConnectToSend.
  ///
  /// In zh, this message translates to:
  /// **'连接引擎后即可发送'**
  String get chatConnectToSend;

  /// No description provided for @chatGeneratingSteerHint.
  ///
  /// In zh, this message translates to:
  /// **'生成中 · 可直接插话'**
  String get chatGeneratingSteerHint;

  /// No description provided for @chatComposerHint.
  ///
  /// In zh, this message translates to:
  /// **'给 DSH 发消息…'**
  String get chatComposerHint;

  /// No description provided for @chatStopGenerating.
  ///
  /// In zh, this message translates to:
  /// **'停止生成'**
  String get chatStopGenerating;

  /// No description provided for @chatFile.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get chatFile;

  /// No description provided for @chatFolder.
  ///
  /// In zh, this message translates to:
  /// **'文件夹'**
  String get chatFolder;

  /// No description provided for @chatChat.
  ///
  /// In zh, this message translates to:
  /// **'对话'**
  String get chatChat;

  /// No description provided for @chatQuote.
  ///
  /// In zh, this message translates to:
  /// **'引用'**
  String get chatQuote;

  /// No description provided for @chatMermaidChart.
  ///
  /// In zh, this message translates to:
  /// **'Mermaid 图表'**
  String get chatMermaidChart;

  /// No description provided for @chatPreview.
  ///
  /// In zh, this message translates to:
  /// **'预览'**
  String get chatPreview;

  /// No description provided for @chatUnwrapLines.
  ///
  /// In zh, this message translates to:
  /// **'不换行'**
  String get chatUnwrapLines;

  /// No description provided for @chatWrapLines.
  ///
  /// In zh, this message translates to:
  /// **'自动换行'**
  String get chatWrapLines;

  /// No description provided for @chatAlertNote.
  ///
  /// In zh, this message translates to:
  /// **'注意'**
  String get chatAlertNote;

  /// No description provided for @chatAlertTip.
  ///
  /// In zh, this message translates to:
  /// **'提示'**
  String get chatAlertTip;

  /// No description provided for @chatAlertImportant.
  ///
  /// In zh, this message translates to:
  /// **'重要'**
  String get chatAlertImportant;

  /// No description provided for @chatAlertWarning.
  ///
  /// In zh, this message translates to:
  /// **'警告'**
  String get chatAlertWarning;

  /// No description provided for @chatAlertCaution.
  ///
  /// In zh, this message translates to:
  /// **'小心'**
  String get chatAlertCaution;

  /// No description provided for @chatImage.
  ///
  /// In zh, this message translates to:
  /// **'图片'**
  String get chatImage;

  /// No description provided for @chatMermaidNeedsNetwork.
  ///
  /// In zh, this message translates to:
  /// **'需要联网'**
  String get chatMermaidNeedsNetwork;

  /// No description provided for @chatMermaidSyntaxError.
  ///
  /// In zh, this message translates to:
  /// **'图表语法有误'**
  String get chatMermaidSyntaxError;

  /// No description provided for @chatChartPreview.
  ///
  /// In zh, this message translates to:
  /// **'图表预览'**
  String get chatChartPreview;

  /// No description provided for @chatCopyCode.
  ///
  /// In zh, this message translates to:
  /// **'复制代码'**
  String get chatCopyCode;

  /// No description provided for @chatReplying.
  ///
  /// In zh, this message translates to:
  /// **'正在回复'**
  String get chatReplying;

  /// No description provided for @chatTakePhoto.
  ///
  /// In zh, this message translates to:
  /// **'拍照'**
  String get chatTakePhoto;

  /// No description provided for @chatImageStorageDenied.
  ///
  /// In zh, this message translates to:
  /// **'没有存储权限，未能保存'**
  String get chatImageStorageDenied;

  /// No description provided for @chatImageCannotSave.
  ///
  /// In zh, this message translates to:
  /// **'这张图片无法保存'**
  String get chatImageCannotSave;

  /// No description provided for @chatImageDownloadFailed.
  ///
  /// In zh, this message translates to:
  /// **'图片下载失败，请重试'**
  String get chatImageDownloadFailed;

  /// No description provided for @chatImageSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存失败，请重试'**
  String get chatImageSaveFailed;

  /// No description provided for @chatImageSavedToPhotos.
  ///
  /// In zh, this message translates to:
  /// **'已保存到相册'**
  String get chatImageSavedToPhotos;

  /// No description provided for @chatSelectText.
  ///
  /// In zh, this message translates to:
  /// **'选择文字'**
  String get chatSelectText;

  /// No description provided for @chatRegenerate.
  ///
  /// In zh, this message translates to:
  /// **'重新回答'**
  String get chatRegenerate;

  /// No description provided for @chatBranchFromHere.
  ///
  /// In zh, this message translates to:
  /// **'从这里分叉'**
  String get chatBranchFromHere;

  /// No description provided for @chatEditAndResend.
  ///
  /// In zh, this message translates to:
  /// **'编辑后重发'**
  String get chatEditAndResend;

  /// No description provided for @chatRegenerateHint.
  ///
  /// In zh, this message translates to:
  /// **'保留原回答，在同一对话里切换版本'**
  String get chatRegenerateHint;

  /// No description provided for @chatBranchHint.
  ///
  /// In zh, this message translates to:
  /// **'在新对话中继续，原对话不变'**
  String get chatBranchHint;

  /// No description provided for @chatEditResendHint.
  ///
  /// In zh, this message translates to:
  /// **'在输入框修改，重发后可切换版本；附件需重新添加'**
  String get chatEditResendHint;

  /// No description provided for @chatSaveToPhotos.
  ///
  /// In zh, this message translates to:
  /// **'保存到相册'**
  String get chatSaveToPhotos;

  /// No description provided for @chatCopyAll.
  ///
  /// In zh, this message translates to:
  /// **'全部复制'**
  String get chatCopyAll;

  /// No description provided for @chatQuoteSemantics.
  ///
  /// In zh, this message translates to:
  /// **'引用：{text}'**
  String chatQuoteSemantics(String text);

  /// No description provided for @chatThinkingActive.
  ///
  /// In zh, this message translates to:
  /// **'思考中'**
  String get chatThinkingActive;

  /// No description provided for @chatThinking.
  ///
  /// In zh, this message translates to:
  /// **'思考'**
  String get chatThinking;

  /// No description provided for @chatToolFailures.
  ///
  /// In zh, this message translates to:
  /// **'{label}，{count} 个失败'**
  String chatToolFailures(String label, int count);

  /// No description provided for @chatToolNeedsApproval.
  ///
  /// In zh, this message translates to:
  /// **'需要授权后才能执行'**
  String get chatToolNeedsApproval;

  /// No description provided for @chatCommand.
  ///
  /// In zh, this message translates to:
  /// **'命令'**
  String get chatCommand;

  /// No description provided for @chatToolLineRange.
  ///
  /// In zh, this message translates to:
  /// **' · 第 {first}⁠–⁠{last} 行'**
  String chatToolLineRange(int first, int last);

  /// No description provided for @chatParameters.
  ///
  /// In zh, this message translates to:
  /// **'参数'**
  String get chatParameters;

  /// No description provided for @chatOutput.
  ///
  /// In zh, this message translates to:
  /// **'输出'**
  String get chatOutput;

  /// No description provided for @chatResult.
  ///
  /// In zh, this message translates to:
  /// **'结果'**
  String get chatResult;

  /// No description provided for @chatError.
  ///
  /// In zh, this message translates to:
  /// **'错误'**
  String get chatError;

  /// No description provided for @chatChanges.
  ///
  /// In zh, this message translates to:
  /// **'改动'**
  String get chatChanges;

  /// No description provided for @chatContent.
  ///
  /// In zh, this message translates to:
  /// **'内容'**
  String get chatContent;

  /// No description provided for @chatNoOutput.
  ///
  /// In zh, this message translates to:
  /// **'没有输出'**
  String get chatNoOutput;

  /// No description provided for @chatSearchIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'部分目录读不了，结果可能不全'**
  String get chatSearchIncomplete;

  /// No description provided for @chatToolDeclined.
  ///
  /// In zh, this message translates to:
  /// **'已拒绝这次调用'**
  String get chatToolDeclined;

  /// No description provided for @chatToolRunning.
  ///
  /// In zh, this message translates to:
  /// **'正在执行…'**
  String get chatToolRunning;

  /// No description provided for @chatNoDetails.
  ///
  /// In zh, this message translates to:
  /// **'暂无详情'**
  String get chatNoDetails;

  /// No description provided for @chatOutputHiddenLines.
  ///
  /// In zh, this message translates to:
  /// **'{count, plural, other{中间省略 {shown} 行}}'**
  String chatOutputHiddenLines(int count, String shown);

  /// No description provided for @chatOutputHiddenChars.
  ///
  /// In zh, this message translates to:
  /// **'中间省略 {count} 字'**
  String chatOutputHiddenChars(String count);

  /// No description provided for @chatOutputSummary.
  ///
  /// In zh, this message translates to:
  /// **'{count, plural, other{共 {lines} 行}} · {chars} 字'**
  String chatOutputSummary(int count, String lines, String chars);

  /// No description provided for @chatOutputViewAll.
  ///
  /// In zh, this message translates to:
  /// **'查看全部'**
  String get chatOutputViewAll;

  /// No description provided for @chatOutputCopyAll.
  ///
  /// In zh, this message translates to:
  /// **'复制全文'**
  String get chatOutputCopyAll;

  /// No description provided for @chatOutputCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制全文'**
  String get chatOutputCopied;

  /// No description provided for @chatOutputToEnd.
  ///
  /// In zh, this message translates to:
  /// **'跳到末尾'**
  String get chatOutputToEnd;

  /// No description provided for @chatOutputToStart.
  ///
  /// In zh, this message translates to:
  /// **'回到开头'**
  String get chatOutputToStart;

  /// No description provided for @chatMentionSemantics.
  ///
  /// In zh, this message translates to:
  /// **'{kind}：{label}'**
  String chatMentionSemantics(String kind, String label);

  /// No description provided for @commonCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get commonCancel;

  /// No description provided for @commonRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get commonRetry;

  /// No description provided for @commonClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get commonClose;

  /// No description provided for @commonCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制'**
  String get commonCopied;

  /// No description provided for @commonSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get commonSave;

  /// No description provided for @commonSettings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get commonSettings;

  /// No description provided for @commonBack.
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get commonBack;

  /// No description provided for @commonCopy.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get commonCopy;

  /// No description provided for @commonDone.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get commonDone;

  /// No description provided for @commonDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get commonDelete;

  /// No description provided for @commonShare.
  ///
  /// In zh, this message translates to:
  /// **'分享'**
  String get commonShare;

  /// No description provided for @commonEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get commonEdit;

  /// No description provided for @commonCollapse.
  ///
  /// In zh, this message translates to:
  /// **'收起'**
  String get commonCollapse;

  /// No description provided for @commonDetails.
  ///
  /// In zh, this message translates to:
  /// **'详情'**
  String get commonDetails;

  /// No description provided for @commonMore.
  ///
  /// In zh, this message translates to:
  /// **'更多'**
  String get commonMore;

  /// No description provided for @commonSend.
  ///
  /// In zh, this message translates to:
  /// **'发送'**
  String get commonSend;

  /// No description provided for @commonPaste.
  ///
  /// In zh, this message translates to:
  /// **'粘贴'**
  String get commonPaste;

  /// No description provided for @commonHide.
  ///
  /// In zh, this message translates to:
  /// **'隐藏'**
  String get commonHide;

  /// No description provided for @commonSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存'**
  String get commonSaved;

  /// No description provided for @commonSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'没能保存'**
  String get commonSaveFailed;

  /// No description provided for @commonFailedTryAgain.
  ///
  /// In zh, this message translates to:
  /// **'没能完成，再试一次'**
  String get commonFailedTryAgain;

  /// No description provided for @commonConnectionFailed.
  ///
  /// In zh, this message translates to:
  /// **'连接失败'**
  String get commonConnectionFailed;

  /// No description provided for @commonNewChat.
  ///
  /// In zh, this message translates to:
  /// **'新对话'**
  String get commonNewChat;

  /// No description provided for @commonSignIn.
  ///
  /// In zh, this message translates to:
  /// **'登录'**
  String get commonSignIn;

  /// No description provided for @commonRemoteHost.
  ///
  /// In zh, this message translates to:
  /// **'远程主机'**
  String get commonRemoteHost;

  /// No description provided for @commonWeb.
  ///
  /// In zh, this message translates to:
  /// **'网页版'**
  String get commonWeb;

  /// No description provided for @commonFollowSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get commonFollowSystem;

  /// No description provided for @commonCompleted.
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get commonCompleted;

  /// No description provided for @commonStopped.
  ///
  /// In zh, this message translates to:
  /// **'已停止'**
  String get commonStopped;

  /// No description provided for @commonCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消'**
  String get commonCancelled;

  /// No description provided for @commonDeclined.
  ///
  /// In zh, this message translates to:
  /// **'已拒绝'**
  String get commonDeclined;

  /// No description provided for @commonStopping.
  ///
  /// In zh, this message translates to:
  /// **'正在停止'**
  String get commonStopping;

  /// No description provided for @commonWaitingApproval.
  ///
  /// In zh, this message translates to:
  /// **'等你确认'**
  String get commonWaitingApproval;

  /// No description provided for @commonNotConnected.
  ///
  /// In zh, this message translates to:
  /// **'未连接'**
  String get commonNotConnected;

  /// No description provided for @commonName.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get commonName;

  /// No description provided for @commonStatus.
  ///
  /// In zh, this message translates to:
  /// **'状态'**
  String get commonStatus;

  /// No description provided for @commonItemCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 项'**
  String commonItemCount(int count);

  /// No description provided for @featuresDeleteFailed.
  ///
  /// In zh, this message translates to:
  /// **'没能删除'**
  String get featuresDeleteFailed;

  /// No description provided for @fileImageName.
  ///
  /// In zh, this message translates to:
  /// **'图片'**
  String get fileImageName;

  /// No description provided for @harmonyReminderSet.
  ///
  /// In zh, this message translates to:
  /// **'已设提醒'**
  String get harmonyReminderSet;

  /// No description provided for @harmonyReminderRefused.
  ///
  /// In zh, this message translates to:
  /// **'系统未接受提醒，未设置（可能达上限或本版未开通）。'**
  String get harmonyReminderRefused;

  /// No description provided for @hubSettingsAppearance.
  ///
  /// In zh, this message translates to:
  /// **'外观'**
  String get hubSettingsAppearance;

  /// No description provided for @hubSettingsEngineExtensions.
  ///
  /// In zh, this message translates to:
  /// **'引擎与扩展'**
  String get hubSettingsEngineExtensions;

  /// No description provided for @hubSettingsAllFeatures.
  ///
  /// In zh, this message translates to:
  /// **'全部功能'**
  String get hubSettingsAllFeatures;

  /// No description provided for @iosPhotosDenied.
  ///
  /// In zh, this message translates to:
  /// **'没有相册权限，未能保存'**
  String get iosPhotosDenied;

  /// No description provided for @mediaKindImage.
  ///
  /// In zh, this message translates to:
  /// **'图像'**
  String get mediaKindImage;

  /// No description provided for @mediaKindVideo.
  ///
  /// In zh, this message translates to:
  /// **'视频'**
  String get mediaKindVideo;

  /// No description provided for @mediaCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 张'**
  String mediaCount(int count);

  /// No description provided for @mediaSeconds.
  ///
  /// In zh, this message translates to:
  /// **'{seconds} 秒'**
  String mediaSeconds(int seconds);

  /// No description provided for @ocRemoteHostsIntro.
  ///
  /// In zh, this message translates to:
  /// **'连接 OpenClaw Gateway 或 SSH 主机'**
  String get ocRemoteHostsIntro;

  /// No description provided for @ocConnect.
  ///
  /// In zh, this message translates to:
  /// **'连接 OpenClaw'**
  String get ocConnect;

  /// No description provided for @ocAddress.
  ///
  /// In zh, this message translates to:
  /// **'Gateway 地址（ws:// 或 wss://）'**
  String get ocAddress;

  /// No description provided for @ocToken.
  ///
  /// In zh, this message translates to:
  /// **'Gateway 令牌'**
  String get ocToken;

  /// No description provided for @ocPairHelp.
  ///
  /// In zh, this message translates to:
  /// **'首次连接需在 OpenClaw 中批准此设备；批准后重新连接。凭据仅存入本机安全存储。'**
  String get ocPairHelp;

  /// No description provided for @ocNew.
  ///
  /// In zh, this message translates to:
  /// **'新会话'**
  String get ocNew;

  /// No description provided for @ocSettings.
  ///
  /// In zh, this message translates to:
  /// **'连接与设置'**
  String get ocSettings;

  /// No description provided for @ocHint.
  ///
  /// In zh, this message translates to:
  /// **'给 Agent 发消息…'**
  String get ocHint;

  /// No description provided for @ocWelcome.
  ///
  /// In zh, this message translates to:
  /// **'把 OpenClaw 装进口袋'**
  String get ocWelcome;

  /// No description provided for @ocWelcomeHint.
  ///
  /// In zh, this message translates to:
  /// **'连接你的 Gateway，继续电脑上的会话。'**
  String get ocWelcomeHint;

  /// No description provided for @ocReconnect.
  ///
  /// In zh, this message translates to:
  /// **'重新连接'**
  String get ocReconnect;

  /// No description provided for @ocTools.
  ///
  /// In zh, this message translates to:
  /// **'工具活动'**
  String get ocTools;

  /// No description provided for @ocModels.
  ///
  /// In zh, this message translates to:
  /// **'选择模型'**
  String get ocModels;

  /// No description provided for @ocAttach.
  ///
  /// In zh, this message translates to:
  /// **'添加图片'**
  String get ocAttach;

  /// No description provided for @ocRemove.
  ///
  /// In zh, this message translates to:
  /// **'移除'**
  String get ocRemove;

  /// No description provided for @ocQueue.
  ///
  /// In zh, this message translates to:
  /// **'排队'**
  String get ocQueue;

  /// No description provided for @ocSteer.
  ///
  /// In zh, this message translates to:
  /// **'插话'**
  String get ocSteer;

  /// No description provided for @ocInterrupt.
  ///
  /// In zh, this message translates to:
  /// **'打断并发送'**
  String get ocInterrupt;

  /// No description provided for @ocRefresh.
  ///
  /// In zh, this message translates to:
  /// **'刷新'**
  String get ocRefresh;

  /// No description provided for @ocCopy.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get ocCopy;

  /// No description provided for @ocDisconnected.
  ///
  /// In zh, this message translates to:
  /// **'未连接'**
  String get ocDisconnected;

  /// No description provided for @ocConnected.
  ///
  /// In zh, this message translates to:
  /// **'已连接'**
  String get ocConnected;

  /// No description provided for @ocHideKeyboard.
  ///
  /// In zh, this message translates to:
  /// **'收起键盘'**
  String get ocHideKeyboard;

  /// No description provided for @ocCachedHistory.
  ///
  /// In zh, this message translates to:
  /// **'正在显示本地缓存，连接后自动更新'**
  String get ocCachedHistory;

  /// No description provided for @ocAddGateway.
  ///
  /// In zh, this message translates to:
  /// **'添加 OpenClaw 主机'**
  String get ocAddGateway;

  /// No description provided for @ocRemoveGatewayHelp.
  ///
  /// In zh, this message translates to:
  /// **'从此手机删除连接地址和令牌并断开连接。服务器和对话不会删除。'**
  String get ocRemoveGatewayHelp;

  /// No description provided for @ocRemoveGatewayFailed.
  ///
  /// In zh, this message translates to:
  /// **'未能删除连接，请重试。'**
  String get ocRemoveGatewayFailed;

  /// No description provided for @ocTransport.
  ///
  /// In zh, this message translates to:
  /// **'连接方式'**
  String get ocTransport;

  /// No description provided for @ocDirect.
  ///
  /// In zh, this message translates to:
  /// **'直接连接'**
  String get ocDirect;

  /// No description provided for @ocAddSsh.
  ///
  /// In zh, this message translates to:
  /// **'添加 SSH 连接'**
  String get ocAddSsh;

  /// No description provided for @ocExportCurrent.
  ///
  /// In zh, this message translates to:
  /// **'导出当前会话'**
  String get ocExportCurrent;

  /// No description provided for @ocSshGatewayHelp.
  ///
  /// In zh, this message translates to:
  /// **'Gateway 地址填写 SSH 主机可访问的 ws:// 地址，例如 ws://127.0.0.1:18789。SSH 隧道已加密。'**
  String get ocSshGatewayHelp;

  /// No description provided for @ocSshMissing.
  ///
  /// In zh, this message translates to:
  /// **'SSH 配置已删除，请编辑 OpenClaw 连接。'**
  String get ocSshMissing;

  /// No description provided for @ocSshTestFailed.
  ///
  /// In zh, this message translates to:
  /// **'SSH 连接失败，请检查地址、凭据与主机指纹。'**
  String get ocSshTestFailed;

  /// No description provided for @ocAppearanceMode.
  ///
  /// In zh, this message translates to:
  /// **'显示模式'**
  String get ocAppearanceMode;

  /// No description provided for @ocDayMode.
  ///
  /// In zh, this message translates to:
  /// **'日间'**
  String get ocDayMode;

  /// No description provided for @ocNightMode.
  ///
  /// In zh, this message translates to:
  /// **'夜间'**
  String get ocNightMode;

  /// No description provided for @ocLobsterMascot.
  ///
  /// In zh, this message translates to:
  /// **'OpenClaw 小龙虾'**
  String get ocLobsterMascot;

  /// No description provided for @ocMascotHint.
  ///
  /// In zh, this message translates to:
  /// **'显示在原生对话输入栏上方，点击跳一下'**
  String get ocMascotHint;

  /// No description provided for @ocAddGatewaySsh.
  ///
  /// In zh, this message translates to:
  /// **'通过 SSH 添加 OpenClaw 主机'**
  String get ocAddGatewaySsh;

  /// No description provided for @ocHostLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法读取已保存的 OpenClaw 主机，请重新打开应用。'**
  String get ocHostLoadFailed;

  /// No description provided for @ocRemoveGatewayFailedCode.
  ///
  /// In zh, this message translates to:
  /// **'未能删除连接，请重试。错误代码：{code}'**
  String ocRemoveGatewayFailedCode(String code);

  /// No description provided for @ocSelectMultipleImages.
  ///
  /// In zh, this message translates to:
  /// **'多选图片'**
  String get ocSelectMultipleImages;

  /// No description provided for @ocAttachSelectedImages.
  ///
  /// In zh, this message translates to:
  /// **'添加所选图片（{count}）'**
  String ocAttachSelectedImages(int count);

  /// No description provided for @ocNotifications.
  ///
  /// In zh, this message translates to:
  /// **'iOS 系统通知'**
  String get ocNotifications;

  /// No description provided for @ocNotificationDone.
  ///
  /// In zh, this message translates to:
  /// **'任务已完成，点击查看会话。'**
  String get ocNotificationDone;

  /// No description provided for @ocNotificationFailed.
  ///
  /// In zh, this message translates to:
  /// **'任务失败或已停止，点击查看。'**
  String get ocNotificationFailed;

  /// No description provided for @ocNotificationAttention.
  ///
  /// In zh, this message translates to:
  /// **'收到新提醒，需要你确认或回答。'**
  String get ocNotificationAttention;

  /// No description provided for @ocNotificationLimit.
  ///
  /// In zh, this message translates to:
  /// **'仅对设备实际收到的事件发通知。iOS 挂起或退出 App 后无法保证实时接收；未接入 APNs 远程推送。'**
  String get ocNotificationLimit;

  /// No description provided for @ocNotificationPrivacy.
  ///
  /// In zh, this message translates to:
  /// **'任务完成、失败及待确认提醒；锁屏不显示对话内容、主机地址或凭据。'**
  String get ocNotificationPrivacy;

  /// No description provided for @ocNotificationPermission.
  ///
  /// In zh, this message translates to:
  /// **'打开系统通知设置'**
  String get ocNotificationPermission;

  /// No description provided for @ocNotificationPermissionHint.
  ///
  /// In zh, this message translates to:
  /// **'请在 iOS 设置中允许 Claw-Go 通知。横幅与声音仍受专注模式和系统设置控制。'**
  String get ocNotificationPermissionHint;

  /// No description provided for @ocNotificationTest.
  ///
  /// In zh, this message translates to:
  /// **'发送测试通知'**
  String get ocNotificationTest;

  /// No description provided for @ocNotificationTestBody.
  ///
  /// In zh, this message translates to:
  /// **'通知测试：Claw-Go 已可发送本地通知。'**
  String get ocNotificationTestBody;

  /// No description provided for @ocPhotosVideos.
  ///
  /// In zh, this message translates to:
  /// **'图片／视频'**
  String get ocPhotosVideos;

  /// No description provided for @ocAttachSelectedFiles.
  ///
  /// In zh, this message translates to:
  /// **'添加所选附件（{count}）'**
  String ocAttachSelectedFiles(int count);

  /// No description provided for @ocAttachmentTooLarge.
  ///
  /// In zh, this message translates to:
  /// **'{name} 超过附件或消息大小限制（{limit}）。'**
  String ocAttachmentTooLarge(String name, String limit);

  /// No description provided for @ocWorkspaceHint.
  ///
  /// In zh, this message translates to:
  /// **'OpenClaw 工作区使用服务端会话分组：分组用于筛选对话；可选目录仅用于新对话，不改变已有对话的工作目录。'**
  String get ocWorkspaceHint;

  /// No description provided for @ocWorkspaceReadOnly.
  ///
  /// In zh, this message translates to:
  /// **'管理分组需要连接支持分组接口的 Gateway 并具备写入权限。已有分组仍可筛选。'**
  String get ocWorkspaceReadOnly;

  /// No description provided for @ocMoveToGroup.
  ///
  /// In zh, this message translates to:
  /// **'将对话移至分组'**
  String get ocMoveToGroup;

  /// No description provided for @ocWorkspaceDirectory.
  ///
  /// In zh, this message translates to:
  /// **'新对话工作目录'**
  String get ocWorkspaceDirectory;

  /// No description provided for @ocWorkspaceDirectoryHint.
  ///
  /// In zh, this message translates to:
  /// **'填写 Gateway 上的绝对目录，不是手机路径。留空使用助手默认目录。保存后使用当前目录（不新建 worktree）；由 Gateway 校验权限，不移动已有对话。'**
  String get ocWorkspaceDirectoryHint;

  /// No description provided for @ocGroupRemoveBody.
  ///
  /// In zh, this message translates to:
  /// **'仅移除分组，对话保留并移至未分组；不会删除目录或文件。'**
  String get ocGroupRemoveBody;

  /// No description provided for @ocFeatureHubSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'OpenClaw 的对话与工具功能，都在这里'**
  String get ocFeatureHubSubtitle;

  /// No description provided for @ocFeatureScopeChanged.
  ///
  /// In zh, this message translates to:
  /// **'连接或当前对话已变化，请返回后重新打开此页面。'**
  String get ocFeatureScopeChanged;

  /// No description provided for @ocFeatureUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'Gateway 可能不支持此接口，或当前账号缺少权限。未执行修改。'**
  String get ocFeatureUnavailable;

  /// No description provided for @ocFeatureEmpty.
  ///
  /// In zh, this message translates to:
  /// **'当前范围暂无数据'**
  String get ocFeatureEmpty;

  /// No description provided for @ocFeaturePreviewUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'此格式或大小暂不支持原生预览，请使用 Gateway 网页版。'**
  String get ocFeaturePreviewUnavailable;

  /// No description provided for @ocFeatureDetailsSummary.
  ///
  /// In zh, this message translates to:
  /// **'模型、状态、目录与用量'**
  String get ocFeatureDetailsSummary;

  /// No description provided for @ocFeatureArtifactsSummary.
  ///
  /// In zh, this message translates to:
  /// **'查看助手交付的产出文件'**
  String get ocFeatureArtifactsSummary;

  /// No description provided for @ocFeatureArtifactsNote.
  ///
  /// In zh, this message translates to:
  /// **'仅列出助手交付的产出；点击可查看信息、加载字节型附件、预览支持的格式并通过系统分享。仅 URL 型下载请用 Gateway 网页版。'**
  String get ocFeatureArtifactsNote;

  /// No description provided for @ocFeatureFilesNote.
  ///
  /// In zh, this message translates to:
  /// **'只读展示当前对话涉及的文件，点击可预览；不是整台设备的文件管理器。'**
  String get ocFeatureFilesNote;

  /// No description provided for @ocFeatureExportSummary.
  ///
  /// In zh, this message translates to:
  /// **'以 JSON 分享近期显示记录'**
  String get ocFeatureExportSummary;

  /// No description provided for @ocFeatureExportNote.
  ///
  /// In zh, this message translates to:
  /// **'导出 Gateway 返回的最近最多 150 条显示消息，不是完整会话或 ZIP 备份。可能包含私密对话与附件；确认需要后点击下方按钮打开系统分享。'**
  String get ocFeatureExportNote;

  /// No description provided for @ocFeatureExportAction.
  ///
  /// In zh, this message translates to:
  /// **'导出 JSON 并打开分享'**
  String get ocFeatureExportAction;

  /// No description provided for @ocFeatureProgressSummary.
  ///
  /// In zh, this message translates to:
  /// **'查看当前进度卡与计划'**
  String get ocFeatureProgressSummary;

  /// No description provided for @ocFeatureSkillsSummary.
  ///
  /// In zh, this message translates to:
  /// **'可用技能与缺少的依赖'**
  String get ocFeatureSkillsSummary;

  /// No description provided for @ocFeatureCronSummary.
  ///
  /// In zh, this message translates to:
  /// **'查看定时与周期任务'**
  String get ocFeatureCronSummary;

  /// No description provided for @ocFeatureReadOnly.
  ///
  /// In zh, this message translates to:
  /// **'当前为只读清单，不会安装、修改、运行或删除项目；管理操作请用 Gateway 网页版。自动化清单显示前 100 项。'**
  String get ocFeatureReadOnly;

  /// No description provided for @ocFeaturePluginsSummary.
  ///
  /// In zh, this message translates to:
  /// **'插件清单与状态'**
  String get ocFeaturePluginsSummary;

  /// No description provided for @ocFeatureAgentsSummary.
  ///
  /// In zh, this message translates to:
  /// **'Gateway 中已配置的助手'**
  String get ocFeatureAgentsSummary;

  /// No description provided for @ocFeatureTools.
  ///
  /// In zh, this message translates to:
  /// **'工具'**
  String get ocFeatureTools;

  /// No description provided for @ocFeatureSearchSummary.
  ///
  /// In zh, this message translates to:
  /// **'按标题查找对话'**
  String get ocFeatureSearchSummary;

  /// No description provided for @ocFeatureWorkspaceSummary.
  ///
  /// In zh, this message translates to:
  /// **'筛选分组与设置新对话目录'**
  String get ocFeatureWorkspaceSummary;

  /// No description provided for @ocFeatureGatewayWeb.
  ///
  /// In zh, this message translates to:
  /// **'Gateway 官方界面，可能需要登录'**
  String get ocFeatureGatewayWeb;

  /// No description provided for @ocFeatureModelsSummary.
  ///
  /// In zh, this message translates to:
  /// **'切换当前对话使用的模型'**
  String get ocFeatureModelsSummary;

  /// No description provided for @ocFeatureArtifactDownloadNote.
  ///
  /// In zh, this message translates to:
  /// **'仅从当前 Gateway 加载最多 20 MB 的字节附件，不自动请求 URL 型或不支持的下载。图片与文本可预览，分享／保存需另点分享。'**
  String get ocFeatureArtifactDownloadNote;

  /// No description provided for @ocFeatureLoadArtifact.
  ///
  /// In zh, this message translates to:
  /// **'加载附件'**
  String get ocFeatureLoadArtifact;

  /// No description provided for @ocFeatureShareArtifact.
  ///
  /// In zh, this message translates to:
  /// **'分享／保存到文件'**
  String get ocFeatureShareArtifact;

  /// No description provided for @ocApiQuota.
  ///
  /// In zh, this message translates to:
  /// **'API 额度'**
  String get ocApiQuota;

  /// No description provided for @ocRunningChats.
  ///
  /// In zh, this message translates to:
  /// **'进行中'**
  String get ocRunningChats;

  /// No description provided for @ocUntitledChat.
  ///
  /// In zh, this message translates to:
  /// **'未命名会话'**
  String get ocUntitledChat;

  /// No description provided for @ocEffort.
  ///
  /// In zh, this message translates to:
  /// **'推理强度'**
  String get ocEffort;

  /// No description provided for @ocEffortDefault.
  ///
  /// In zh, this message translates to:
  /// **'跟随默认'**
  String get ocEffortDefault;

  /// No description provided for @ocEffortOff.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get ocEffortOff;

  /// No description provided for @ocEffortOn.
  ///
  /// In zh, this message translates to:
  /// **'开启'**
  String get ocEffortOn;

  /// No description provided for @ocEffortMinimal.
  ///
  /// In zh, this message translates to:
  /// **'最低'**
  String get ocEffortMinimal;

  /// No description provided for @ocEffortLow.
  ///
  /// In zh, this message translates to:
  /// **'低'**
  String get ocEffortLow;

  /// No description provided for @ocEffortMedium.
  ///
  /// In zh, this message translates to:
  /// **'中'**
  String get ocEffortMedium;

  /// No description provided for @ocEffortHigh.
  ///
  /// In zh, this message translates to:
  /// **'高'**
  String get ocEffortHigh;

  /// No description provided for @ocEffortXhigh.
  ///
  /// In zh, this message translates to:
  /// **'超高'**
  String get ocEffortXhigh;

  /// No description provided for @ocEffortAdaptive.
  ///
  /// In zh, this message translates to:
  /// **'自适应'**
  String get ocEffortAdaptive;

  /// No description provided for @ocEffortMax.
  ///
  /// In zh, this message translates to:
  /// **'最大'**
  String get ocEffortMax;

  /// No description provided for @ocEffortUltra.
  ///
  /// In zh, this message translates to:
  /// **'Ultra'**
  String get ocEffortUltra;

  /// No description provided for @ocEffortPersistent.
  ///
  /// In zh, this message translates to:
  /// **'持续推理'**
  String get ocEffortPersistent;

  /// No description provided for @ocThemePacks.
  ///
  /// In zh, this message translates to:
  /// **'主题与配色'**
  String get ocThemePacks;

  /// No description provided for @ocMistGlass.
  ///
  /// In zh, this message translates to:
  /// **'晨雾玻璃（默认）'**
  String get ocMistGlass;

  /// No description provided for @ocBaseColors.
  ///
  /// In zh, this message translates to:
  /// **'基础配色'**
  String get ocBaseColors;

  /// No description provided for @ocBaseColorHint.
  ///
  /// In zh, this message translates to:
  /// **'选择基础色会切回玻璃样式'**
  String get ocBaseColorHint;

  /// No description provided for @ocChannels.
  ///
  /// In zh, this message translates to:
  /// **'访问通道'**
  String get ocChannels;

  /// No description provided for @ocChannelsExplain.
  ///
  /// In zh, this message translates to:
  /// **'同一台 Gateway 可以通过多个地址访问。自动模式下，每次连接和重连都会同时测量各通道延迟，优先使用最快的一个；连接失败时自动改用下一个。设备身份、令牌和缓存仍按主地址保存，切换通道不需要重新配对。'**
  String get ocChannelsExplain;

  /// No description provided for @ocChannelsMode.
  ///
  /// In zh, this message translates to:
  /// **'连接方式'**
  String get ocChannelsMode;

  /// No description provided for @ocChannelsAuto.
  ///
  /// In zh, this message translates to:
  /// **'按延迟自动选择最快通道'**
  String get ocChannelsAuto;

  /// No description provided for @ocChannelsModeAuto.
  ///
  /// In zh, this message translates to:
  /// **'按延迟自动选择'**
  String get ocChannelsModeAuto;

  /// No description provided for @ocChannelsModeFixed.
  ///
  /// In zh, this message translates to:
  /// **'固定通道'**
  String get ocChannelsModeFixed;

  /// No description provided for @ocChannelsFixed.
  ///
  /// In zh, this message translates to:
  /// **'固定使用'**
  String get ocChannelsFixed;

  /// No description provided for @ocChannelsMain.
  ///
  /// In zh, this message translates to:
  /// **'主地址'**
  String get ocChannelsMain;

  /// No description provided for @ocChannelsBackup.
  ///
  /// In zh, this message translates to:
  /// **'备用通道'**
  String get ocChannelsBackup;

  /// No description provided for @ocChannelsInUse.
  ///
  /// In zh, this message translates to:
  /// **'当前使用'**
  String get ocChannelsInUse;

  /// No description provided for @ocChannelsUntested.
  ///
  /// In zh, this message translates to:
  /// **'未测速'**
  String get ocChannelsUntested;

  /// No description provided for @ocChannelsUnreachable.
  ///
  /// In zh, this message translates to:
  /// **'不可达'**
  String get ocChannelsUnreachable;

  /// No description provided for @ocChannelsHttp.
  ///
  /// In zh, this message translates to:
  /// **'HTTP {code}'**
  String ocChannelsHttp(int code);

  /// No description provided for @ocChannelsMeasure.
  ///
  /// In zh, this message translates to:
  /// **'重新测速'**
  String get ocChannelsMeasure;

  /// No description provided for @ocChannelsReconnect.
  ///
  /// In zh, this message translates to:
  /// **'重新连接'**
  String get ocChannelsReconnect;

  /// No description provided for @ocChannelsAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get ocChannelsAdd;

  /// No description provided for @ocChannelsAddHint.
  ///
  /// In zh, this message translates to:
  /// **'添加备用地址，例如 wss://edge.example.com'**
  String get ocChannelsAddHint;

  /// No description provided for @ocChannelsInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请填写有效的 wss:// 地址（本机可用 ws://）。'**
  String get ocChannelsInvalid;

  /// No description provided for @ocChannelsExists.
  ///
  /// In zh, this message translates to:
  /// **'这个通道已经存在。'**
  String get ocChannelsExists;

  /// No description provided for @ocChannelsFull.
  ///
  /// In zh, this message translates to:
  /// **'最多 8 个通道。'**
  String get ocChannelsFull;

  /// No description provided for @ocChannelsRemove.
  ///
  /// In zh, this message translates to:
  /// **'移除通道'**
  String get ocChannelsRemove;

  /// No description provided for @ocChannelsWarning.
  ///
  /// In zh, this message translates to:
  /// **'只添加你信任、且指向同一台 Gateway 的地址：连接时会把本机的设备凭据发送给所用通道。'**
  String get ocChannelsWarning;

  /// No description provided for @ocChannelsSshNotice.
  ///
  /// In zh, this message translates to:
  /// **'SSH 隧道模式下只使用主地址（经隧道连接），不会连接备用通道。'**
  String get ocChannelsSshNotice;

  /// No description provided for @ocChannelsCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个通道'**
  String ocChannelsCount(int count);

  /// No description provided for @ocChannelsNoBackup.
  ///
  /// In zh, this message translates to:
  /// **'只有主地址 · 可添加备用通道'**
  String get ocChannelsNoBackup;

  /// No description provided for @ocCacheSection.
  ///
  /// In zh, this message translates to:
  /// **'存储'**
  String get ocCacheSection;

  /// No description provided for @ocCacheTitle.
  ///
  /// In zh, this message translates to:
  /// **'媒体缓存'**
  String get ocCacheTitle;

  /// No description provided for @ocCacheSummary.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个文件 · {size}'**
  String ocCacheSummary(int count, String size);

  /// No description provided for @ocCacheCalculating.
  ///
  /// In zh, this message translates to:
  /// **'正在统计缓存…'**
  String get ocCacheCalculating;

  /// No description provided for @ocCacheEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有缓存文件'**
  String get ocCacheEmpty;

  /// No description provided for @ocCacheEmptyHint.
  ///
  /// In zh, this message translates to:
  /// **'聊天中下载的图片、视频和音频会自动保存在这里。'**
  String get ocCacheEmptyHint;

  /// No description provided for @ocCacheAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get ocCacheAll;

  /// No description provided for @ocCacheImages.
  ///
  /// In zh, this message translates to:
  /// **'图片'**
  String get ocCacheImages;

  /// No description provided for @ocCacheVideos.
  ///
  /// In zh, this message translates to:
  /// **'视频'**
  String get ocCacheVideos;

  /// No description provided for @ocCacheAudios.
  ///
  /// In zh, this message translates to:
  /// **'音频'**
  String get ocCacheAudios;

  /// No description provided for @ocCacheOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get ocCacheOther;

  /// No description provided for @ocCacheClear.
  ///
  /// In zh, this message translates to:
  /// **'清空缓存'**
  String get ocCacheClear;

  /// No description provided for @ocCacheClearConfirm.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get ocCacheClearConfirm;

  /// No description provided for @ocCacheClearTitle.
  ///
  /// In zh, this message translates to:
  /// **'清空媒体缓存？'**
  String get ocCacheClearTitle;

  /// No description provided for @ocCacheClearBody.
  ///
  /// In zh, this message translates to:
  /// **'会删除所有缓存的图片、视频、音频等文件；聊天中的图片下次显示时会重新下载。'**
  String get ocCacheClearBody;

  /// No description provided for @ocCacheRemoved.
  ///
  /// In zh, this message translates to:
  /// **'已清理缓存'**
  String get ocCacheRemoved;

  /// No description provided for @ocCacheDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除'**
  String get ocCacheDeleted;

  /// No description provided for @ocCacheOpenFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法打开这个文件'**
  String get ocCacheOpenFailed;

  /// No description provided for @ocEffortHint.
  ///
  /// In zh, this message translates to:
  /// **'仅对当前会话的后续消息生效'**
  String get ocEffortHint;

  /// No description provided for @ocEffortFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法保存推理强度，请检查模型支持和写入权限。'**
  String get ocEffortFailed;

  /// No description provided for @ocEffortUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'当前模型未提供可选档位'**
  String get ocEffortUnavailable;

  /// No description provided for @ocSessionDisplay.
  ///
  /// In zh, this message translates to:
  /// **'会话显示'**
  String get ocSessionDisplay;

  /// No description provided for @ocHideAutomationSessions.
  ///
  /// In zh, this message translates to:
  /// **'隐藏自动化会话'**
  String get ocHideAutomationSessions;

  /// No description provided for @ocHideChildSessions.
  ///
  /// In zh, this message translates to:
  /// **'隐藏子会话'**
  String get ocHideChildSessions;

  /// No description provided for @ocHideUnnamedSessions.
  ///
  /// In zh, this message translates to:
  /// **'隐藏未命名会话'**
  String get ocHideUnnamedSessions;

  /// No description provided for @ocFeatureConfiguredAgents.
  ///
  /// In zh, this message translates to:
  /// **'已配置助手'**
  String get ocFeatureConfiguredAgents;

  /// No description provided for @ocOracleAccount.
  ///
  /// In zh, this message translates to:
  /// **'账号概览'**
  String get ocOracleAccount;

  /// No description provided for @ocOracleHost.
  ///
  /// In zh, this message translates to:
  /// **'当前实例'**
  String get ocOracleHost;

  /// No description provided for @ocOracleMemory.
  ///
  /// In zh, this message translates to:
  /// **'内存'**
  String get ocOracleMemory;

  /// No description provided for @ocOracleRx.
  ///
  /// In zh, this message translates to:
  /// **'本月入站'**
  String get ocOracleRx;

  /// No description provided for @ocOracleTx.
  ///
  /// In zh, this message translates to:
  /// **'本月出站'**
  String get ocOracleTx;

  /// No description provided for @ocOracleCost.
  ///
  /// In zh, this message translates to:
  /// **'本月费用'**
  String get ocOracleCost;

  /// No description provided for @ocOracleInstances.
  ///
  /// In zh, this message translates to:
  /// **'实例数'**
  String get ocOracleInstances;

  /// No description provided for @ocOracleStorage.
  ///
  /// In zh, this message translates to:
  /// **'引导卷合计'**
  String get ocOracleStorage;

  /// No description provided for @ocUsageTitle.
  ///
  /// In zh, this message translates to:
  /// **'模型用量'**
  String get ocUsageTitle;

  /// No description provided for @ocUsageSummary.
  ///
  /// In zh, this message translates to:
  /// **'API 余额、订阅额度与各模型用量'**
  String get ocUsageSummary;

  /// No description provided for @ocUsageScope.
  ///
  /// In zh, this message translates to:
  /// **'仅当前 Gateway 中有权查看的全部助手与模型；Token / 估算费用不等于供应商账单，API 钱包与订阅额度分别展示。'**
  String get ocUsageScope;

  /// No description provided for @ocUsageWallets.
  ///
  /// In zh, this message translates to:
  /// **'API 钱包与订阅'**
  String get ocUsageWallets;

  /// No description provided for @ocUsageModels.
  ///
  /// In zh, this message translates to:
  /// **'Gateway 各模型统计'**
  String get ocUsageModels;

  /// No description provided for @ocUsagePluginMissing.
  ///
  /// In zh, this message translates to:
  /// **'此 Gateway 未启用 API Usage 插件，或当前账号无权读取；不影响下方 Gateway 用量统计。'**
  String get ocUsagePluginMissing;

  /// No description provided for @ocUsageUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未提供'**
  String get ocUsageUnknown;

  /// No description provided for @ocUsageBalance.
  ///
  /// In zh, this message translates to:
  /// **'余额'**
  String get ocUsageBalance;

  /// No description provided for @ocUsageToday.
  ///
  /// In zh, this message translates to:
  /// **'今日'**
  String get ocUsageToday;

  /// No description provided for @ocUsageTotal.
  ///
  /// In zh, this message translates to:
  /// **'累计'**
  String get ocUsageTotal;

  /// No description provided for @ocUsageRequests.
  ///
  /// In zh, this message translates to:
  /// **'请求'**
  String get ocUsageRequests;

  /// No description provided for @ocUsageInput.
  ///
  /// In zh, this message translates to:
  /// **'输入'**
  String get ocUsageInput;

  /// No description provided for @ocUsageOutput.
  ///
  /// In zh, this message translates to:
  /// **'输出'**
  String get ocUsageOutput;

  /// No description provided for @ocUsageCache.
  ///
  /// In zh, this message translates to:
  /// **'缓存读取'**
  String get ocUsageCache;

  /// No description provided for @ocUsageCost.
  ///
  /// In zh, this message translates to:
  /// **'估算费用（USD）'**
  String get ocUsageCost;

  /// No description provided for @ocUsageRefresh.
  ///
  /// In zh, this message translates to:
  /// **'刷新'**
  String get ocUsageRefresh;

  /// No description provided for @ocUsageUpdated.
  ///
  /// In zh, this message translates to:
  /// **'数据时间'**
  String get ocUsageUpdated;

  /// No description provided for @ocUsage7d.
  ///
  /// In zh, this message translates to:
  /// **'近 7 天'**
  String get ocUsage7d;

  /// No description provided for @ocUsage30d.
  ///
  /// In zh, this message translates to:
  /// **'近 30 天'**
  String get ocUsage30d;

  /// No description provided for @ocUsage90d.
  ///
  /// In zh, this message translates to:
  /// **'近 90 天'**
  String get ocUsage90d;

  /// No description provided for @ocUsagePartial.
  ///
  /// In zh, this message translates to:
  /// **'数据仍在统计、缓存过期或缺失，当前不是完整结果；请稍后刷新。'**
  String get ocUsagePartial;

  /// No description provided for @ocUsageMissingCost.
  ///
  /// In zh, this message translates to:
  /// **'部分费用无法估算，不代表免费。'**
  String get ocUsageMissingCost;

  /// No description provided for @ocUsageReset.
  ///
  /// In zh, this message translates to:
  /// **'重置（设备本地时间）'**
  String get ocUsageReset;

  /// No description provided for @ocUsageUsed.
  ///
  /// In zh, this message translates to:
  /// **'已用'**
  String get ocUsageUsed;

  /// No description provided for @ocUsageNoDetail.
  ///
  /// In zh, this message translates to:
  /// **'此供应商只提供余额，没有用量明细。'**
  String get ocUsageNoDetail;

  /// No description provided for @ocUsageSubscription.
  ///
  /// In zh, this message translates to:
  /// **'订阅额度（非 API 钱包）'**
  String get ocUsageSubscription;

  /// No description provided for @ocUsageBlocked.
  ///
  /// In zh, this message translates to:
  /// **'账号当前不可用或额度受限'**
  String get ocUsageBlocked;

  /// No description provided for @ocUsageEmpty.
  ///
  /// In zh, this message translates to:
  /// **'此时间范围没有模型用量记录。'**
  String get ocUsageEmpty;

  /// No description provided for @ocUsagePeriod.
  ///
  /// In zh, this message translates to:
  /// **'统计日期（UTC）'**
  String get ocUsagePeriod;

  /// No description provided for @ocUsageFailed.
  ///
  /// In zh, this message translates to:
  /// **'读取失败，请重试或检查 Gateway 权限 / 插件。'**
  String get ocUsageFailed;

  /// No description provided for @ocReceivedFileNote.
  ///
  /// In zh, this message translates to:
  /// **'先下载附件，再预览、在 iOS 保存到“文件”的 Claw-Go 目录，或使用系统分享菜单。最多 100 MB；不自动安装或解压。文件名遵循 Gateway 返回值，若 IPA 被命名为 ZIP，请手动改回 .ipa。'**
  String get ocReceivedFileNote;

  /// No description provided for @ocReceivedFileFailed.
  ///
  /// In zh, this message translates to:
  /// **'附件下载、保存或分享失败：请重试、确认会话权限，或检查是否超过 100 MB。'**
  String get ocReceivedFileFailed;

  /// No description provided for @ocReceivedFileSave.
  ///
  /// In zh, this message translates to:
  /// **'保存到文件 / 分享'**
  String get ocReceivedFileSave;

  /// No description provided for @ocReceivedFileNativeSave.
  ///
  /// In zh, this message translates to:
  /// **'保存到“文件”的 Claw-Go 目录'**
  String get ocReceivedFileNativeSave;

  /// No description provided for @ocReceivedFilePreview.
  ///
  /// In zh, this message translates to:
  /// **'预览 / 打开'**
  String get ocReceivedFilePreview;

  /// No description provided for @ocResync.
  ///
  /// In zh, this message translates to:
  /// **'重新同步'**
  String get ocResync;

  /// No description provided for @ocSyncFailed.
  ///
  /// In zh, this message translates to:
  /// **'对话同步失败'**
  String get ocSyncFailed;

  /// No description provided for @ocModelsEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无可用模型'**
  String get ocModelsEmpty;

  /// No description provided for @ocDetailsTurns.
  ///
  /// In zh, this message translates to:
  /// **'已记录轮次'**
  String get ocDetailsTurns;

  /// No description provided for @ocDetailsSteps.
  ///
  /// In zh, this message translates to:
  /// **'步骤'**
  String get ocDetailsSteps;

  /// No description provided for @ocDetailsChangedFiles.
  ///
  /// In zh, this message translates to:
  /// **'改动文件'**
  String get ocDetailsChangedFiles;

  /// No description provided for @ocDetailsUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'暂无数据'**
  String get ocDetailsUnavailable;

  /// No description provided for @ocDetailsTrajectory.
  ///
  /// In zh, this message translates to:
  /// **'轨迹'**
  String get ocDetailsTrajectory;

  /// No description provided for @ocDetailsChanges.
  ///
  /// In zh, this message translates to:
  /// **'改动'**
  String get ocDetailsChanges;

  /// No description provided for @ocDetailsFiles.
  ///
  /// In zh, this message translates to:
  /// **'文件'**
  String get ocDetailsFiles;

  /// No description provided for @ocDetailsProgress.
  ///
  /// In zh, this message translates to:
  /// **'进度'**
  String get ocDetailsProgress;

  /// No description provided for @ocDetailsContext.
  ///
  /// In zh, this message translates to:
  /// **'上下文'**
  String get ocDetailsContext;

  /// No description provided for @ocDetailsAssistant.
  ///
  /// In zh, this message translates to:
  /// **'助手'**
  String get ocDetailsAssistant;

  /// No description provided for @ocDetailsAttachment.
  ///
  /// In zh, this message translates to:
  /// **'附件'**
  String get ocDetailsAttachment;

  /// No description provided for @ocDetailsBytes.
  ///
  /// In zh, this message translates to:
  /// **'字节'**
  String get ocDetailsBytes;

  /// No description provided for @ocDetailsCacheRead.
  ///
  /// In zh, this message translates to:
  /// **'缓存读取 Token'**
  String get ocDetailsCacheRead;

  /// No description provided for @ocDetailsCacheWrite.
  ///
  /// In zh, this message translates to:
  /// **'缓存写入 Token'**
  String get ocDetailsCacheWrite;

  /// No description provided for @ocDetailsCachedHistory.
  ///
  /// In zh, this message translates to:
  /// **'当前为缓存历史，可能不完整。'**
  String get ocDetailsCachedHistory;

  /// No description provided for @ocDetailsChangesNote.
  ///
  /// In zh, this message translates to:
  /// **'仅展示历史中工具结果明确记录的差异，不代表工作区当前状态。'**
  String get ocDetailsChangesNote;

  /// No description provided for @ocDetailsChangesUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'历史未提供可展示的文件差异。'**
  String get ocDetailsChangesUnavailable;

  /// No description provided for @ocDetailsContextLimit.
  ///
  /// In zh, this message translates to:
  /// **'上下文上限'**
  String get ocDetailsContextLimit;

  /// No description provided for @ocDetailsContextNote.
  ///
  /// In zh, this message translates to:
  /// **'显示 Gateway 提供的会话元数据。'**
  String get ocDetailsContextNote;

  /// No description provided for @ocDetailsContextUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'未提供完整上下文内容及其占用明细。'**
  String get ocDetailsContextUnavailable;

  /// No description provided for @ocDetailsDuration.
  ///
  /// In zh, this message translates to:
  /// **'记录用时'**
  String get ocDetailsDuration;

  /// No description provided for @ocDetailsEarlierHistory.
  ///
  /// In zh, this message translates to:
  /// **'较早的历史片段'**
  String get ocDetailsEarlierHistory;

  /// No description provided for @ocDetailsFilesNote.
  ///
  /// In zh, this message translates to:
  /// **'仅列出历史中明确引用的文件；不是工作区文件浏览器。'**
  String get ocDetailsFilesNote;

  /// No description provided for @ocDetailsFilesUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'历史未提供文件记录。'**
  String get ocDetailsFilesUnavailable;

  /// No description provided for @ocDetailsGroup.
  ///
  /// In zh, this message translates to:
  /// **'分组'**
  String get ocDetailsGroup;

  /// No description provided for @ocDetailsHistoryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无可展示的历史。'**
  String get ocDetailsHistoryEmpty;

  /// No description provided for @ocDetailsHistoryNote.
  ///
  /// In zh, this message translates to:
  /// **'由当前已加载历史整理，可能仅包含最近部分；未记录的耗时和调用不作推断。'**
  String get ocDetailsHistoryNote;

  /// No description provided for @ocDetailsInputTokens.
  ///
  /// In zh, this message translates to:
  /// **'输入 Token'**
  String get ocDetailsInputTokens;

  /// No description provided for @ocDetailsMessage.
  ///
  /// In zh, this message translates to:
  /// **'消息'**
  String get ocDetailsMessage;

  /// No description provided for @ocDetailsMimeType.
  ///
  /// In zh, this message translates to:
  /// **'文件类型'**
  String get ocDetailsMimeType;

  /// No description provided for @ocDetailsModel.
  ///
  /// In zh, this message translates to:
  /// **'模型'**
  String get ocDetailsModel;

  /// No description provided for @ocDetailsOutputTokens.
  ///
  /// In zh, this message translates to:
  /// **'输出 Token'**
  String get ocDetailsOutputTokens;

  /// No description provided for @ocDetailsPath.
  ///
  /// In zh, this message translates to:
  /// **'路径'**
  String get ocDetailsPath;

  /// No description provided for @ocDetailsPermission.
  ///
  /// In zh, this message translates to:
  /// **'权限'**
  String get ocDetailsPermission;

  /// No description provided for @ocDetailsProgressNote.
  ///
  /// In zh, this message translates to:
  /// **'显示 Gateway 的进度卡记录。'**
  String get ocDetailsProgressNote;

  /// No description provided for @ocDetailsProgressUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'暂无可用进度卡。'**
  String get ocDetailsProgressUnavailable;

  /// No description provided for @ocDetailsProvider.
  ///
  /// In zh, this message translates to:
  /// **'供应商'**
  String get ocDetailsProvider;

  /// No description provided for @ocDetailsRecordedDiff.
  ///
  /// In zh, this message translates to:
  /// **'已记录差异'**
  String get ocDetailsRecordedDiff;

  /// No description provided for @ocDetailsResultMissing.
  ///
  /// In zh, this message translates to:
  /// **'未记录结果'**
  String get ocDetailsResultMissing;

  /// No description provided for @ocDetailsResultRecorded.
  ///
  /// In zh, this message translates to:
  /// **'已记录结果'**
  String get ocDetailsResultRecorded;

  /// No description provided for @ocDetailsSensitiveFile.
  ///
  /// In zh, this message translates to:
  /// **'敏感文件内容已隐藏'**
  String get ocDetailsSensitiveFile;

  /// No description provided for @ocDetailsSession.
  ///
  /// In zh, this message translates to:
  /// **'会话'**
  String get ocDetailsSession;

  /// No description provided for @ocDetailsSessionId.
  ///
  /// In zh, this message translates to:
  /// **'会话 ID'**
  String get ocDetailsSessionId;

  /// No description provided for @ocDetailsSessionKey.
  ///
  /// In zh, this message translates to:
  /// **'会话键'**
  String get ocDetailsSessionKey;

  /// No description provided for @ocDetailsStatus.
  ///
  /// In zh, this message translates to:
  /// **'状态'**
  String get ocDetailsStatus;

  /// No description provided for @ocDetailsToolError.
  ///
  /// In zh, this message translates to:
  /// **'工具出错'**
  String get ocDetailsToolError;

  /// No description provided for @ocDetailsToolPrivacy.
  ///
  /// In zh, this message translates to:
  /// **'仅展示工具名称和元数据，不展示原始参数及输出。'**
  String get ocDetailsToolPrivacy;

  /// No description provided for @ocDetailsToolReference.
  ///
  /// In zh, this message translates to:
  /// **'工具引用'**
  String get ocDetailsToolReference;

  /// No description provided for @ocDetailsTotalTokens.
  ///
  /// In zh, this message translates to:
  /// **'总 Token'**
  String get ocDetailsTotalTokens;

  /// No description provided for @ocDetailsUpdated.
  ///
  /// In zh, this message translates to:
  /// **'更新时间'**
  String get ocDetailsUpdated;

  /// No description provided for @ocDetailsUser.
  ///
  /// In zh, this message translates to:
  /// **'用户'**
  String get ocDetailsUser;

  /// No description provided for @ocDetailsWorkspace.
  ///
  /// In zh, this message translates to:
  /// **'工作区'**
  String get ocDetailsWorkspace;

  /// No description provided for @ocDetailsTurn.
  ///
  /// In zh, this message translates to:
  /// **'第 {number} 轮'**
  String ocDetailsTurn(int number);

  /// No description provided for @ocDetailsStepCount.
  ///
  /// In zh, this message translates to:
  /// **'{steps} 步 · {tools} 次工具调用'**
  String ocDetailsStepCount(int steps, int tools);

  /// No description provided for @phoneDecisionContinued.
  ///
  /// In zh, this message translates to:
  /// **'你点了继续'**
  String get phoneDecisionContinued;

  /// No description provided for @phoneDecisionDone.
  ///
  /// In zh, this message translates to:
  /// **'已执行'**
  String get phoneDecisionDone;

  /// No description provided for @phoneDecisionTimeout.
  ///
  /// In zh, this message translates to:
  /// **'超时'**
  String get phoneDecisionTimeout;

  /// No description provided for @phoneAccentMist.
  ///
  /// In zh, this message translates to:
  /// **'雾蓝'**
  String get phoneAccentMist;

  /// No description provided for @phoneAccentDaiqing.
  ///
  /// In zh, this message translates to:
  /// **'黛青'**
  String get phoneAccentDaiqing;

  /// No description provided for @phoneAccentDusk.
  ///
  /// In zh, this message translates to:
  /// **'暮紫'**
  String get phoneAccentDusk;

  /// No description provided for @phoneAccentTurquoise.
  ///
  /// In zh, this message translates to:
  /// **'松石'**
  String get phoneAccentTurquoise;

  /// No description provided for @phoneAccentAmber.
  ///
  /// In zh, this message translates to:
  /// **'琥珀'**
  String get phoneAccentAmber;

  /// No description provided for @phoneAccentGraphite.
  ///
  /// In zh, this message translates to:
  /// **'石墨'**
  String get phoneAccentGraphite;

  /// No description provided for @phoneAccentCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get phoneAccentCustom;

  /// No description provided for @remoteDshMode.
  ///
  /// In zh, this message translates to:
  /// **'实例管理'**
  String get remoteDshMode;

  /// No description provided for @remoteManaged.
  ///
  /// In zh, this message translates to:
  /// **'托管启动'**
  String get remoteManaged;

  /// No description provided for @remoteAttachOnly.
  ///
  /// In zh, this message translates to:
  /// **'只连接'**
  String get remoteAttachOnly;

  /// No description provided for @remoteManagedHelp.
  ///
  /// In zh, this message translates to:
  /// **'自动启动或复用托管 DSH；若已有实例无法复用，不会自动替换。'**
  String get remoteManagedHelp;

  /// No description provided for @remoteAttachOnlyHelp.
  ///
  /// In zh, this message translates to:
  /// **'仅转发到远端 127.0.0.1 指定端口，不启停或重启 DSH。'**
  String get remoteAttachOnlyHelp;

  /// No description provided for @remoteDshPort.
  ///
  /// In zh, this message translates to:
  /// **'远端 DSH 端口'**
  String get remoteDshPort;

  /// No description provided for @remoteDshToken.
  ///
  /// In zh, this message translates to:
  /// **'DSH 登录令牌'**
  String get remoteDshToken;

  /// No description provided for @remoteDshTokenHelp.
  ///
  /// In zh, this message translates to:
  /// **'填入既有实例启动链接中的 token，仅存于本机安全存储。'**
  String get remoteDshTokenHelp;

  /// No description provided for @remoteAttachWorkingDirectoryHelp.
  ///
  /// In zh, this message translates to:
  /// **'既有实例不自动探测目录；请填远端绝对路径，留空则用 DSH 默认目录。'**
  String get remoteAttachWorkingDirectoryHelp;

  /// No description provided for @remoteSshCompression.
  ///
  /// In zh, this message translates to:
  /// **'SSH 压缩'**
  String get remoteSshCompression;

  /// No description provided for @remoteSshCompressionHelp.
  ///
  /// In zh, this message translates to:
  /// **'默认开启；认证后协商压缩，服务器不支持时自动回退无压缩。'**
  String get remoteSshCompressionHelp;

  /// No description provided for @remoteRestartManaged.
  ///
  /// In zh, this message translates to:
  /// **'重启托管 DSH'**
  String get remoteRestartManaged;

  /// No description provided for @remoteRestartManagedWarning.
  ///
  /// In zh, this message translates to:
  /// **'将停止并重启 App 记录的远端 DSH，可能中断其他客户端和进行中的对话。\n\n请确认无人使用后再继续。普通测试连接不会触发此操作。'**
  String get remoteRestartManagedWarning;

  /// No description provided for @remoteErrSharedInstance.
  ///
  /// In zh, this message translates to:
  /// **'远端托管 DSH 仍在运行，但启动命令不一致或缺少启动日志。\n\n为保护共享实例未自动重启。请核对配置、改用「只连接」，或在「编辑主机」中手动选择「重启托管 DSH」。'**
  String get remoteErrSharedInstance;

  /// No description provided for @remoteErrAttachSettings.
  ///
  /// In zh, this message translates to:
  /// **'请填写有效的远端 DSH 端口和登录令牌'**
  String get remoteErrAttachSettings;

  /// No description provided for @remoteDshAttached.
  ///
  /// In zh, this message translates to:
  /// **'已连接既有 DSH'**
  String get remoteDshAttached;

  /// No description provided for @remoteStepConnect.
  ///
  /// In zh, this message translates to:
  /// **'连接服务器'**
  String get remoteStepConnect;

  /// No description provided for @remoteStepVerifyHostKey.
  ///
  /// In zh, this message translates to:
  /// **'验证主机指纹'**
  String get remoteStepVerifyHostKey;

  /// No description provided for @remoteStepStartDsh.
  ///
  /// In zh, this message translates to:
  /// **'启动 DSH'**
  String get remoteStepStartDsh;

  /// No description provided for @remoteStepTunnel.
  ///
  /// In zh, this message translates to:
  /// **'建立隧道'**
  String get remoteStepTunnel;

  /// No description provided for @remoteConnecting.
  ///
  /// In zh, this message translates to:
  /// **'正在连接'**
  String get remoteConnecting;

  /// No description provided for @remoteConnected.
  ///
  /// In zh, this message translates to:
  /// **'已连接'**
  String get remoteConnected;

  /// No description provided for @remoteReconnecting.
  ///
  /// In zh, this message translates to:
  /// **'重新连接中'**
  String get remoteReconnecting;

  /// No description provided for @remoteReconnectAttempt.
  ///
  /// In zh, this message translates to:
  /// **'重新连接中 · 第 {count} 次'**
  String remoteReconnectAttempt(int count);

  /// No description provided for @remoteBootstrapReusePort.
  ///
  /// In zh, this message translates to:
  /// **'复用已在运行的 DSH（端口 {port}）'**
  String remoteBootstrapReusePort(int port);

  /// No description provided for @remoteBootstrapStarting.
  ///
  /// In zh, this message translates to:
  /// **'正在远端启动 DSH…'**
  String get remoteBootstrapStarting;

  /// No description provided for @remoteErrCommandNotFound.
  ///
  /// In zh, this message translates to:
  /// **'远端找不到「{command}」'**
  String remoteErrCommandNotFound(String command);

  /// No description provided for @remoteErrDshMissing.
  ///
  /// In zh, this message translates to:
  /// **'主机未安装 dsh，请安装后重试，或在启动命令填完整路径'**
  String get remoteErrDshMissing;

  /// No description provided for @remoteStartCommandExample.
  ///
  /// In zh, this message translates to:
  /// **'启动命令示例：~/.nvm/versions/node/v22.0.0/bin/dsh web'**
  String get remoteStartCommandExample;

  /// No description provided for @remoteErrDshStartTimeout.
  ///
  /// In zh, this message translates to:
  /// **'远端 DSH 启动超时'**
  String get remoteErrDshStartTimeout;

  /// No description provided for @remoteErrDshExited.
  ///
  /// In zh, this message translates to:
  /// **'远端 DSH 启动后立即退出'**
  String get remoteErrDshExited;

  /// No description provided for @remoteErrDshStart.
  ///
  /// In zh, this message translates to:
  /// **'没能在远端启动 DSH'**
  String get remoteErrDshStart;

  /// No description provided for @remoteExitCode.
  ///
  /// In zh, this message translates to:
  /// **'退出码 {code}'**
  String remoteExitCode(int code);

  /// No description provided for @remoteErrNoShell.
  ///
  /// In zh, this message translates to:
  /// **'主机上没有 sh，只支持 Linux 和 macOS'**
  String get remoteErrNoShell;

  /// No description provided for @remoteErrFingerprintChanged.
  ///
  /// In zh, this message translates to:
  /// **'主机指纹和上次不一致，已断开'**
  String get remoteErrFingerprintChanged;

  /// No description provided for @remoteErrFingerprintUnconfirmed.
  ///
  /// In zh, this message translates to:
  /// **'还没有确认主机指纹'**
  String get remoteErrFingerprintUnconfirmed;

  /// No description provided for @remoteHostTrustCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消信任主机'**
  String get remoteHostTrustCancelled;

  /// No description provided for @remoteCheckingDsh.
  ///
  /// In zh, this message translates to:
  /// **'检查远端的 DSH…'**
  String get remoteCheckingDsh;

  /// No description provided for @remoteErrDshPort.
  ///
  /// In zh, this message translates to:
  /// **'远端 DSH 端口连不上'**
  String get remoteErrDshPort;

  /// No description provided for @remoteDshReused.
  ///
  /// In zh, this message translates to:
  /// **'复用了远端已在运行的 DSH'**
  String get remoteDshReused;

  /// No description provided for @remoteDshStarted.
  ///
  /// In zh, this message translates to:
  /// **'已在远端启动 DSH'**
  String get remoteDshStarted;

  /// No description provided for @remoteErrDshTokenRejected.
  ///
  /// In zh, this message translates to:
  /// **'远端 DSH 拒绝了登录令牌，未自动重启。请检查令牌，或在「编辑主机」中手动重启托管实例'**
  String get remoteErrDshTokenRejected;

  /// No description provided for @remoteErrDshSignIn.
  ///
  /// In zh, this message translates to:
  /// **'没能登录远端 DSH'**
  String get remoteErrDshSignIn;

  /// No description provided for @remoteErrDshTunnel.
  ///
  /// In zh, this message translates to:
  /// **'没能通过隧道连接 DSH'**
  String get remoteErrDshTunnel;

  /// No description provided for @remoteErrDshSignInExpired.
  ///
  /// In zh, this message translates to:
  /// **'远端 DSH 登录已失效'**
  String get remoteErrDshSignInExpired;

  /// No description provided for @remoteErrDshStopped.
  ///
  /// In zh, this message translates to:
  /// **'远端 DSH 已停止运行'**
  String get remoteErrDshStopped;

  /// No description provided for @remoteErrSshDisconnected.
  ///
  /// In zh, this message translates to:
  /// **'SSH 连接已断开'**
  String get remoteErrSshDisconnected;

  /// No description provided for @remoteErrSshUnresponsive.
  ///
  /// In zh, this message translates to:
  /// **'SSH 连接没有响应'**
  String get remoteErrSshUnresponsive;

  /// No description provided for @remoteRetryCount.
  ///
  /// In zh, this message translates to:
  /// **'已重试 {count} 次'**
  String remoteRetryCount(int count);

  /// No description provided for @remoteErrSshNetworkChanged.
  ///
  /// In zh, this message translates to:
  /// **'网络变化后 SSH 连接已断开'**
  String get remoteErrSshNetworkChanged;

  /// No description provided for @remoteErrPasswordMissing.
  ///
  /// In zh, this message translates to:
  /// **'还没有填写密码'**
  String get remoteErrPasswordMissing;

  /// No description provided for @remoteErrAddressUnresponsive.
  ///
  /// In zh, this message translates to:
  /// **'{host}:{port} 没有响应'**
  String remoteErrAddressUnresponsive(String host, int port);

  /// No description provided for @remoteErrPrivateKeyMissing.
  ///
  /// In zh, this message translates to:
  /// **'还没有填写私钥'**
  String get remoteErrPrivateKeyMissing;

  /// No description provided for @remoteErrKeyNeedsPassword.
  ///
  /// In zh, this message translates to:
  /// **'这把私钥需要密码'**
  String get remoteErrKeyNeedsPassword;

  /// No description provided for @remoteErrKeyPassword.
  ///
  /// In zh, this message translates to:
  /// **'私钥密码不对'**
  String get remoteErrKeyPassword;

  /// No description provided for @remoteErrKeyUnreadable.
  ///
  /// In zh, this message translates to:
  /// **'私钥无法读取'**
  String get remoteErrKeyUnreadable;

  /// No description provided for @remotePrivateKeyFormats.
  ///
  /// In zh, this message translates to:
  /// **'支持 OpenSSH 与 PEM 格式的 Ed25519、RSA、ECDSA 私钥。\n{error}'**
  String remotePrivateKeyFormats(String error);

  /// No description provided for @remoteErrAddressRejected.
  ///
  /// In zh, this message translates to:
  /// **'{address} 拒绝了连接'**
  String remoteErrAddressRejected(String address);

  /// No description provided for @remoteErrSshHostNotFound.
  ///
  /// In zh, this message translates to:
  /// **'找不到主机 {host}'**
  String remoteErrSshHostNotFound(String host);

  /// No description provided for @remoteErrSshAddressUnresponsive.
  ///
  /// In zh, this message translates to:
  /// **'{address} 没有响应'**
  String remoteErrSshAddressUnresponsive(String address);

  /// No description provided for @remoteErrUsernamePassword.
  ///
  /// In zh, this message translates to:
  /// **'用户名或密码不对'**
  String get remoteErrUsernamePassword;

  /// No description provided for @remoteErrPrivateKeyRejected.
  ///
  /// In zh, this message translates to:
  /// **'服务器不接受这把私钥'**
  String get remoteErrPrivateKeyRejected;

  /// No description provided for @remoteAuthorizedKeysHelp.
  ///
  /// In zh, this message translates to:
  /// **'确认公钥已加入 {username} 的 ~/.ssh/authorized_keys。\n{error}'**
  String remoteAuthorizedKeysHelp(String username, String error);

  /// No description provided for @remoteErrFingerprintUntrusted.
  ///
  /// In zh, this message translates to:
  /// **'主机指纹未被信任'**
  String get remoteErrFingerprintUntrusted;

  /// No description provided for @remoteErrSshHandshakeTimeout.
  ///
  /// In zh, this message translates to:
  /// **'SSH 握手超时'**
  String get remoteErrSshHandshakeTimeout;

  /// No description provided for @remoteErrSshInterrupted.
  ///
  /// In zh, this message translates to:
  /// **'SSH 连接已中断'**
  String get remoteErrSshInterrupted;

  /// No description provided for @remoteErrSshConnection.
  ///
  /// In zh, this message translates to:
  /// **'SSH 连接失败'**
  String get remoteErrSshConnection;

  /// No description provided for @remoteErrCommandTimeout.
  ///
  /// In zh, this message translates to:
  /// **'远端命令超时'**
  String get remoteErrCommandTimeout;

  /// No description provided for @remoteHostKeyTrustTitle.
  ///
  /// In zh, this message translates to:
  /// **'信任这台主机？'**
  String get remoteHostKeyTrustTitle;

  /// No description provided for @remoteHostKeyFirstConnection.
  ///
  /// In zh, this message translates to:
  /// **'首次连接「{name}」（{address}），请核对指纹确认是你的主机。'**
  String remoteHostKeyFirstConnection(String name, String address);

  /// No description provided for @remoteHostKeyTrustConnect.
  ///
  /// In zh, this message translates to:
  /// **'信任并连接'**
  String get remoteHostKeyTrustConnect;

  /// No description provided for @remoteSwitchHost.
  ///
  /// In zh, this message translates to:
  /// **'切换主机'**
  String get remoteSwitchHost;

  /// No description provided for @remoteConnectComputer.
  ///
  /// In zh, this message translates to:
  /// **'连接电脑或服务器'**
  String get remoteConnectComputer;

  /// No description provided for @remoteManageHosts.
  ///
  /// In zh, this message translates to:
  /// **'管理远程主机'**
  String get remoteManageHosts;

  /// No description provided for @remotePassword.
  ///
  /// In zh, this message translates to:
  /// **'密码'**
  String get remotePassword;

  /// No description provided for @remoteAddSshHost.
  ///
  /// In zh, this message translates to:
  /// **'添加 SSH 主机'**
  String get remoteAddSshHost;

  /// No description provided for @remotePathDirect.
  ///
  /// In zh, this message translates to:
  /// **'直连'**
  String get remotePathDirect;

  /// No description provided for @remotePathTurn.
  ///
  /// In zh, this message translates to:
  /// **'TURN'**
  String get remotePathTurn;

  /// No description provided for @remotePathRelay.
  ///
  /// In zh, this message translates to:
  /// **'Relay 中继'**
  String get remotePathRelay;

  /// No description provided for @remoteSshAddressRequired.
  ///
  /// In zh, this message translates to:
  /// **'填写主机地址（IP 或域名）'**
  String get remoteSshAddressRequired;

  /// No description provided for @remoteSshUsernameRequired.
  ///
  /// In zh, this message translates to:
  /// **'填写登录用户名'**
  String get remoteSshUsernameRequired;

  /// No description provided for @remoteSshPasswordRequired.
  ///
  /// In zh, this message translates to:
  /// **'填写 SSH 密码，或改用私钥'**
  String get remoteSshPasswordRequired;

  /// No description provided for @remoteSshKeyRequired.
  ///
  /// In zh, this message translates to:
  /// **'粘贴私钥（以 -----BEGIN 开头的整段文本）'**
  String get remoteSshKeyRequired;

  /// No description provided for @remoteHostKeyResetTitle.
  ///
  /// In zh, this message translates to:
  /// **'重置主机指纹？'**
  String get remoteHostKeyResetTitle;

  /// No description provided for @remoteHostKeyResetBody.
  ///
  /// In zh, this message translates to:
  /// **'仅在主机重装或更换后使用；下次连接将重新核对指纹。'**
  String get remoteHostKeyResetBody;

  /// No description provided for @remoteReset.
  ///
  /// In zh, this message translates to:
  /// **'重置'**
  String get remoteReset;

  /// No description provided for @remoteDeleteHostTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除「{name}」？'**
  String remoteDeleteHostTitle(String name);

  /// No description provided for @remoteDeleteHostBody.
  ///
  /// In zh, this message translates to:
  /// **'将删除这台主机的配置及手机上保存的密码与私钥；主机上的 DSH 和对话不受影响。'**
  String get remoteDeleteHostBody;

  /// No description provided for @remoteErrReadKey.
  ///
  /// In zh, this message translates to:
  /// **'没能读取：{error}'**
  String remoteErrReadKey(String error);

  /// No description provided for @remoteErrPublicKeyFile.
  ///
  /// In zh, this message translates to:
  /// **'这不是私钥文件，请选不带 .pub 的那个（例如 id_ed25519）'**
  String get remoteErrPublicKeyFile;

  /// No description provided for @remotePrivateKeyImported.
  ///
  /// In zh, this message translates to:
  /// **'已导入私钥，原文件可以删掉了'**
  String get remotePrivateKeyImported;

  /// No description provided for @remoteEditHost.
  ///
  /// In zh, this message translates to:
  /// **'编辑主机'**
  String get remoteEditHost;

  /// No description provided for @remoteSshHostIntro.
  ///
  /// In zh, this message translates to:
  /// **'连接你电脑或服务器上的 DSH'**
  String get remoteSshHostIntro;

  /// No description provided for @remoteHostBasicInfo.
  ///
  /// In zh, this message translates to:
  /// **'基本信息'**
  String get remoteHostBasicInfo;

  /// No description provided for @remoteHostNameHint.
  ///
  /// In zh, this message translates to:
  /// **'比如：电脑、家里的 Mac'**
  String get remoteHostNameHint;

  /// No description provided for @remoteHost.
  ///
  /// In zh, this message translates to:
  /// **'主机'**
  String get remoteHost;

  /// No description provided for @remoteHostAddressHint.
  ///
  /// In zh, this message translates to:
  /// **'192.168.1.20 或 example.com'**
  String get remoteHostAddressHint;

  /// No description provided for @remoteUsername.
  ///
  /// In zh, this message translates to:
  /// **'用户名'**
  String get remoteUsername;

  /// No description provided for @remotePort.
  ///
  /// In zh, this message translates to:
  /// **'端口'**
  String get remotePort;

  /// No description provided for @remoteAuthentication.
  ///
  /// In zh, this message translates to:
  /// **'登录方式'**
  String get remoteAuthentication;

  /// No description provided for @remotePasswordStorageHelp.
  ///
  /// In zh, this message translates to:
  /// **'只保存在这台手机上，由 Android Keystore 加密'**
  String get remotePasswordStorageHelp;

  /// No description provided for @remoteKeyStorageHelp.
  ///
  /// In zh, this message translates to:
  /// **'只保存在这台手机上，由 Android Keystore 加密。支持 Ed25519、RSA、ECDSA'**
  String get remoteKeyStorageHelp;

  /// No description provided for @remotePrivateKey.
  ///
  /// In zh, this message translates to:
  /// **'私钥'**
  String get remotePrivateKey;

  /// No description provided for @remoteShow.
  ///
  /// In zh, this message translates to:
  /// **'显示'**
  String get remoteShow;

  /// No description provided for @remoteImportKeyFile.
  ///
  /// In zh, this message translates to:
  /// **'从文件导入'**
  String get remoteImportKeyFile;

  /// No description provided for @remotePrivateKeyPassword.
  ///
  /// In zh, this message translates to:
  /// **'私钥密码（可选）'**
  String get remotePrivateKeyPassword;

  /// No description provided for @remoteStartCommand.
  ///
  /// In zh, this message translates to:
  /// **'启动命令'**
  String get remoteStartCommand;

  /// No description provided for @remoteStartCommandHelp.
  ///
  /// In zh, this message translates to:
  /// **'用 nvm 安装的可以填完整路径'**
  String get remoteStartCommandHelp;

  /// No description provided for @remoteWorkingDirectory.
  ///
  /// In zh, this message translates to:
  /// **'工作目录（可选）'**
  String get remoteWorkingDirectory;

  /// No description provided for @remoteWorkingDirectoryHelp.
  ///
  /// In zh, this message translates to:
  /// **'新对话默认在这里，支持 ~/'**
  String get remoteWorkingDirectoryHelp;

  /// No description provided for @remoteHostFingerprint.
  ///
  /// In zh, this message translates to:
  /// **'主机指纹'**
  String get remoteHostFingerprint;

  /// No description provided for @remoteHostKeyNotConfirmed.
  ///
  /// In zh, this message translates to:
  /// **'还没有确认'**
  String get remoteHostKeyNotConfirmed;

  /// No description provided for @remoteHostKeyFirstCheck.
  ///
  /// In zh, this message translates to:
  /// **'首次连接时会请你核对指纹'**
  String get remoteHostKeyFirstCheck;

  /// No description provided for @remoteDeleteHost.
  ///
  /// In zh, this message translates to:
  /// **'删除这台主机'**
  String get remoteDeleteHost;

  /// No description provided for @remoteTesting.
  ///
  /// In zh, this message translates to:
  /// **'正在测试'**
  String get remoteTesting;

  /// No description provided for @remoteTestConnection.
  ///
  /// In zh, this message translates to:
  /// **'测试连接'**
  String get remoteTestConnection;

  /// No description provided for @remoteWorkspaceAdd.
  ///
  /// In zh, this message translates to:
  /// **'添加工作区'**
  String get remoteWorkspaceAdd;

  /// No description provided for @remoteWorkspaceNoChats.
  ///
  /// In zh, this message translates to:
  /// **'没有对话'**
  String get remoteWorkspaceNoChats;

  /// No description provided for @remoteWorkspaceRename.
  ///
  /// In zh, this message translates to:
  /// **'重命名工作区'**
  String get remoteWorkspaceRename;

  /// No description provided for @remoteWorkspaceName.
  ///
  /// In zh, this message translates to:
  /// **'工作区名称'**
  String get remoteWorkspaceName;

  /// No description provided for @remoteWorkspaceRemoveTitle.
  ///
  /// In zh, this message translates to:
  /// **'移除「{name}」？'**
  String remoteWorkspaceRemoveTitle(String name);

  /// No description provided for @remoteWorkspace.
  ///
  /// In zh, this message translates to:
  /// **'工作区'**
  String get remoteWorkspace;

  /// No description provided for @remoteWorkspaceUngrouped.
  ///
  /// In zh, this message translates to:
  /// **'未分组'**
  String get remoteWorkspaceUngrouped;

  /// No description provided for @remoteWorkspaceRemoveAction.
  ///
  /// In zh, this message translates to:
  /// **'移除工作区'**
  String get remoteWorkspaceRemoveAction;

  /// No description provided for @remoteWorkspaceAllChats.
  ///
  /// In zh, this message translates to:
  /// **'全部对话'**
  String get remoteWorkspaceAllChats;

  /// No description provided for @remoteWorkspaceManage.
  ///
  /// In zh, this message translates to:
  /// **'管理工作区'**
  String get remoteWorkspaceManage;

  /// No description provided for @remoteHostKeyMismatchDetail.
  ///
  /// In zh, this message translates to:
  /// **'确认主机重装或更换后，可在主机设置中重置指纹。\n已记住：{saved}\n这次收到：{received}（{type}）'**
  String remoteHostKeyMismatchDetail(String saved, String received, String type);

  /// No description provided for @remoteHostKeyVerifyCommand.
  ///
  /// In zh, this message translates to:
  /// **'在主机运行 {command} 可核对同一指纹。此后指纹若有变化，App 会拒绝连接。'**
  String remoteHostKeyVerifyCommand(String command);

  /// No description provided for @remoteSshInstallCommand.
  ///
  /// In zh, this message translates to:
  /// **'还没装 DSH？在主机上运行 {command}'**
  String remoteSshInstallCommand(String command);

  /// No description provided for @remoteErrorDetail.
  ///
  /// In zh, this message translates to:
  /// **'{message}（{detail}）'**
  String remoteErrorDetail(String message, String detail);

  /// No description provided for @remotePathLan.
  ///
  /// In zh, this message translates to:
  /// **'LAN 局域网'**
  String get remotePathLan;

  /// No description provided for @remotePathP2p.
  ///
  /// In zh, this message translates to:
  /// **'P2P 点对点'**
  String get remotePathP2p;

  /// No description provided for @remoteAboutTitle.
  ///
  /// In zh, this message translates to:
  /// **'关于 Claw-Go'**
  String get remoteAboutTitle;

  /// No description provided for @remoteAboutDescription.
  ///
  /// In zh, this message translates to:
  /// **'OpenClaw 远程客户端。连接你自己的 Gateway。'**
  String get remoteAboutDescription;

  /// No description provided for @remoteAboutProject.
  ///
  /// In zh, this message translates to:
  /// **'本项目'**
  String get remoteAboutProject;

  /// No description provided for @remoteAboutVersion.
  ///
  /// In zh, this message translates to:
  /// **'版本'**
  String get remoteAboutVersion;

  /// No description provided for @remoteAboutHomepage.
  ///
  /// In zh, this message translates to:
  /// **'项目主页'**
  String get remoteAboutHomepage;

  /// No description provided for @remoteAboutAuthor.
  ///
  /// In zh, this message translates to:
  /// **'作者：{name}'**
  String remoteAboutAuthor(String name);

  /// No description provided for @remoteAboutUpstream.
  ///
  /// In zh, this message translates to:
  /// **'上游项目'**
  String get remoteAboutUpstream;

  /// No description provided for @remoteAboutUpstreamAuthor.
  ///
  /// In zh, this message translates to:
  /// **'上游作者：{name}'**
  String remoteAboutUpstreamAuthor(String name);

  /// No description provided for @remoteAboutAttribution.
  ///
  /// In zh, this message translates to:
  /// **'Claw-Go 基于 ccch1mneyyy 的 DSH Go 修改而来。应用代码以 AGPL-3.0 授权；第三方代码、名称与素材仍遵循各自的许可及使用条款。本项目不是 DeepSeek 官方产品。'**
  String get remoteAboutAttribution;

  /// No description provided for @remoteAboutLinkFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法打开链接，请使用浏览器重试。'**
  String get remoteAboutLinkFailed;

  /// No description provided for @returnKeySendsTitle.
  ///
  /// In zh, this message translates to:
  /// **'换行键发送'**
  String get returnKeySendsTitle;

  /// No description provided for @returnKeySendsHint.
  ///
  /// In zh, this message translates to:
  /// **'关闭时，软键盘换行键插入换行；开启后直接发送。外接键盘 Shift+Enter 仍可换行。'**
  String get returnKeySendsHint;

  /// No description provided for @searchNeedsLocal.
  ///
  /// In zh, this message translates to:
  /// **'连接本机时可用'**
  String get searchNeedsLocal;

  /// No description provided for @searchNeedsPhoneControl.
  ///
  /// In zh, this message translates to:
  /// **'开启手机操控后可用'**
  String get searchNeedsPhoneControl;

  /// No description provided for @searchNeedsNativeUi.
  ///
  /// In zh, this message translates to:
  /// **'原生界面可用'**
  String get searchNeedsNativeUi;

  /// No description provided for @searchNeedsEngineField.
  ///
  /// In zh, this message translates to:
  /// **'当前主机提供时可用'**
  String get searchNeedsEngineField;

  /// No description provided for @searchNeedsAnimations.
  ///
  /// In zh, this message translates to:
  /// **'开启动画时可用'**
  String get searchNeedsAnimations;

  /// No description provided for @searchNeedsWorkshop.
  ///
  /// In zh, this message translates to:
  /// **'这个版本没有带创意工坊'**
  String get searchNeedsWorkshop;

  /// No description provided for @searchNeedsChat.
  ///
  /// In zh, this message translates to:
  /// **'打开对话时可用'**
  String get searchNeedsChat;

  /// No description provided for @searchNeedsSlimShown.
  ///
  /// In zh, this message translates to:
  /// **'已在精简模式里收起'**
  String get searchNeedsSlimShown;

  /// No description provided for @shellSearchChats.
  ///
  /// In zh, this message translates to:
  /// **'搜索对话'**
  String get shellSearchChats;

  /// No description provided for @shellCollapseChatList.
  ///
  /// In zh, this message translates to:
  /// **'收起对话列表'**
  String get shellCollapseChatList;

  /// No description provided for @shellExpandChatList.
  ///
  /// In zh, this message translates to:
  /// **'展开对话列表'**
  String get shellExpandChatList;

  /// No description provided for @shellChatList.
  ///
  /// In zh, this message translates to:
  /// **'对话列表'**
  String get shellChatList;

  /// No description provided for @shellCurrentlyRunning.
  ///
  /// In zh, this message translates to:
  /// **'正在运行'**
  String get shellCurrentlyRunning;

  /// No description provided for @shellUnread.
  ///
  /// In zh, this message translates to:
  /// **'未读'**
  String get shellUnread;

  /// No description provided for @shellPinned.
  ///
  /// In zh, this message translates to:
  /// **'已置顶'**
  String get shellPinned;

  /// No description provided for @shellCurrentHostLabel.
  ///
  /// In zh, this message translates to:
  /// **'当前主机：{name}，{view}。切换主机'**
  String shellCurrentHostLabel(String name, String view);

  /// No description provided for @shellSemanticsSeparator.
  ///
  /// In zh, this message translates to:
  /// **'，'**
  String get shellSemanticsSeparator;

  /// No description provided for @speechReadAloud.
  ///
  /// In zh, this message translates to:
  /// **'朗读'**
  String get speechReadAloud;

  /// No description provided for @speechCallTile.
  ///
  /// In zh, this message translates to:
  /// **'语音通话'**
  String get speechCallTile;

  /// No description provided for @stateAppDisclaimer.
  ///
  /// In zh, this message translates to:
  /// **'基于 DeepSeek Harness 构建 · 非 DeepSeek 官方应用'**
  String get stateAppDisclaimer;

  /// No description provided for @statePrivateKeyTooLarge.
  ///
  /// In zh, this message translates to:
  /// **'文件太大，不像是私钥'**
  String get statePrivateKeyTooLarge;

  /// No description provided for @stateChatSynchronizing.
  ///
  /// In zh, this message translates to:
  /// **'正在同步对话'**
  String get stateChatSynchronizing;

  /// No description provided for @stateCordisPending.
  ///
  /// In zh, this message translates to:
  /// **'待确认'**
  String get stateCordisPending;

  /// No description provided for @statePlanPending.
  ///
  /// In zh, this message translates to:
  /// **'计划待审'**
  String get statePlanPending;

  /// No description provided for @stateQuestionPending.
  ///
  /// In zh, this message translates to:
  /// **'待回答'**
  String get stateQuestionPending;

  /// No description provided for @stateTileDuotone.
  ///
  /// In zh, this message translates to:
  /// **'扁平双色'**
  String get stateTileDuotone;

  /// No description provided for @stateTileGeometric.
  ///
  /// In zh, this message translates to:
  /// **'极简几何'**
  String get stateTileGeometric;

  /// No description provided for @stateTileGlassy.
  ///
  /// In zh, this message translates to:
  /// **'玻璃渐变'**
  String get stateTileGlassy;

  /// No description provided for @stateUiNative.
  ///
  /// In zh, this message translates to:
  /// **'原生'**
  String get stateUiNative;

  /// No description provided for @stateAttachmentEmpty.
  ///
  /// In zh, this message translates to:
  /// **'「{name}」是空文件'**
  String stateAttachmentEmpty(String name);

  /// No description provided for @stateAttachmentImageLimit.
  ///
  /// In zh, this message translates to:
  /// **'图片「{name}」超过 20 MB'**
  String stateAttachmentImageLimit(String name);

  /// No description provided for @stateAttachmentFileLimit.
  ///
  /// In zh, this message translates to:
  /// **'文件「{name}」超过 200 MB'**
  String stateAttachmentFileLimit(String name);

  /// No description provided for @stateAttachmentTotalLimit.
  ///
  /// In zh, this message translates to:
  /// **'附件总大小超过 400 MB'**
  String get stateAttachmentTotalLimit;

  /// No description provided for @stateShareReadFailed.
  ///
  /// In zh, this message translates to:
  /// **'没能读取「{name}」'**
  String stateShareReadFailed(String name);

  /// No description provided for @stateUiWeb.
  ///
  /// In zh, this message translates to:
  /// **'网页'**
  String get stateUiWeb;

  /// No description provided for @appSlogan.
  ///
  /// In zh, this message translates to:
  /// **'随时随刻，想go就Go！'**
  String get appSlogan;

  /// No description provided for @systemActionsOpenedUi.
  ///
  /// In zh, this message translates to:
  /// **'已打开界面'**
  String get systemActionsOpenedUi;

  /// No description provided for @systemActionsResultUnknown.
  ///
  /// In zh, this message translates to:
  /// **'结果未知'**
  String get systemActionsResultUnknown;

  /// No description provided for @systemActionsNotSupported.
  ///
  /// In zh, this message translates to:
  /// **'不支持'**
  String get systemActionsNotSupported;

  /// No description provided for @systemActionsNotRun.
  ///
  /// In zh, this message translates to:
  /// **'没有执行'**
  String get systemActionsNotRun;

  /// No description provided for @systemActionsResultOpened.
  ///
  /// In zh, this message translates to:
  /// **'已打开界面，但无法确认后续是否办完。'**
  String get systemActionsResultOpened;

  /// No description provided for @systemActionsResultContinued.
  ///
  /// In zh, this message translates to:
  /// **'你点了「继续」——仅表示你已确认，不代表其他应用里的步骤已完成。'**
  String get systemActionsResultContinued;

  /// No description provided for @systemActionsResultNotified.
  ///
  /// In zh, this message translates to:
  /// **'通知已发出，不确定你有没有看到。'**
  String get systemActionsResultNotified;

  /// No description provided for @systemActionsResultReminder.
  ///
  /// In zh, this message translates to:
  /// **'已交给系统提醒，到点由系统触发，不会唤醒引擎。'**
  String get systemActionsResultReminder;

  /// No description provided for @systemActionsResultClipboard.
  ///
  /// In zh, this message translates to:
  /// **'文字已写入剪贴板。'**
  String get systemActionsResultClipboard;

  /// No description provided for @systemActionsResultUnknownDetail.
  ///
  /// In zh, this message translates to:
  /// **'调用可能已发出但结果未知。不会自动重试，请自行确认实际状态。'**
  String get systemActionsResultUnknownDetail;

  /// No description provided for @systemActionsResultUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'鸿蒙版不支持这个动作，没有执行。'**
  String get systemActionsResultUnsupported;

  /// No description provided for @systemActionsResultOffScreen.
  ///
  /// In zh, this message translates to:
  /// **'DSH Go 不在屏幕上，没有执行。'**
  String get systemActionsResultOffScreen;

  /// No description provided for @systemActionsResultUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'系统操作未开或暂连不上，未执行。请到「设置 → 系统操作」查看。'**
  String get systemActionsResultUnavailable;

  /// No description provided for @systemActionsResultStopped.
  ///
  /// In zh, this message translates to:
  /// **'已停止。'**
  String get systemActionsResultStopped;

  /// No description provided for @systemActionsResultTimeout.
  ///
  /// In zh, this message translates to:
  /// **'等待超时，没有结果。'**
  String get systemActionsResultTimeout;

  /// No description provided for @systemActionsResultNotRun.
  ///
  /// In zh, this message translates to:
  /// **'没有执行。'**
  String get systemActionsResultNotRun;

  /// No description provided for @viewArtifactImageFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法显示这张图片'**
  String get viewArtifactImageFailed;

  /// No description provided for @webSwitchToWeb.
  ///
  /// In zh, this message translates to:
  /// **'切换到网页界面'**
  String get webSwitchToWeb;

  /// No description provided for @ocMainChats.
  ///
  /// In zh, this message translates to:
  /// **'主会话'**
  String get ocMainChats;

  /// No description provided for @ocLanguage.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get ocLanguage;

  /// No description provided for @ocLicenses.
  ///
  /// In zh, this message translates to:
  /// **'开源许可'**
  String get ocLicenses;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'zh':
      return L10nZh();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
