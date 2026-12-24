// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get activitySecretHide => 'Hide key';

  @override
  String get activitySecretShow => 'Show key';

  @override
  String get activityToolRead => 'Read';

  @override
  String get activityToolWrite => 'Write';

  @override
  String get activityToolCall => 'Call tool';

  @override
  String get activitySummaryTodo => 'Updated to-dos';

  @override
  String activitySummaryCommands(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ran $count commands',
      one: 'Ran 1 command',
    );
    return '$_temp0';
  }

  @override
  String activitySummaryEditedFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Edited $count files',
      one: 'Edited 1 file',
    );
    return '$_temp0';
  }

  @override
  String activitySummaryReadFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Read $count files', one: 'Read 1 file');
    return '$_temp0';
  }

  @override
  String activitySummarySearches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Searched $count times',
      one: 'Searched 1 time',
    );
    return '$_temp0';
  }

  @override
  String activitySummaryWeb(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used the web $count times',
      one: 'Used the web 1 time',
    );
    return '$_temp0';
  }

  @override
  String activitySummarySubagents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Called subagents $count times',
      one: 'Called a subagent 1 time',
    );
    return '$_temp0';
  }

  @override
  String activitySummaryOther(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Other tools: $count calls',
      one: 'Other tools: 1 call',
    );
    return '$_temp0';
  }

  @override
  String activitySummaryTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Used $count tools', one: 'Used 1 tool');
    return '$_temp0';
  }

  @override
  String activityDiffBlockMarker(int index, int total) {
    return '@@ Change $index/$total @@';
  }

  @override
  String get activityToolListSeparator => ', ';

  @override
  String get botsDiscardTitle => 'Discard changes?';

  @override
  String get botsKeepEditing => 'Keep editing';

  @override
  String get botsDiscard => 'Discard';

  @override
  String get botsGlyphRun => 'Run';

  @override
  String get botsGlyphJobOutput => 'List background jobs';

  @override
  String get botsGlyphJobs => 'Background jobs';

  @override
  String get botsGlyphStopJob => 'Stop background job';

  @override
  String get botsGlyphRead => 'Read';

  @override
  String get botsGlyphImage => 'View image';

  @override
  String get botsGlyphDeliver => 'Present files';

  @override
  String get botsGlyphWrite => 'Write';

  @override
  String get botsGlyphSearch => 'Search';

  @override
  String get botsGlyphFindFiles => 'Find files';

  @override
  String get botsGlyphOpenWeb => 'Open webpage';

  @override
  String get botsGlyphMessageAgent => 'Message subagent';

  @override
  String get botsGlyphInterruptAgent => 'Interrupt subagent';

  @override
  String get botsGlyphListModels => 'List subagent models';

  @override
  String get botsGlyphWorkflow => 'Workflow';

  @override
  String get botsGlyphLoop => 'Loop task';

  @override
  String get botsGlyphSkill => 'Use skill';

  @override
  String get botsGlyphTodo => 'Update to-dos';

  @override
  String get botsGlyphSetGoal => 'Set goal';

  @override
  String get botsGlyphViewGoal => 'View goal';

  @override
  String get botsGlyphUpdateGoal => 'Update goal';

  @override
  String get botsGlyphAsk => 'Ask question';

  @override
  String get botsGlyphSubagent => 'Subagent';

  @override
  String get botsGlyphWebSearch => 'Web search';

  @override
  String get catalogCurrentChat => 'Current chat';

  @override
  String get catalogChatDetails => 'Chat details';

  @override
  String get catalogArtifacts => 'Output files';

  @override
  String get catalogFiles => 'Files';

  @override
  String get catalogFilesSummary => 'Browse and preview';

  @override
  String get catalogExport => 'Export chat log';

  @override
  String get catalogPlanGoal => 'Plan and goal';

  @override
  String get catalogSkills => 'Skills';

  @override
  String get catalogAutomationSection => 'Automation';

  @override
  String get catalogSchedules => 'Automations';

  @override
  String get catalogModels => 'Models';

  @override
  String get catalogPlugins => 'Plugins';

  @override
  String get catalogSearch => 'Search chats';

  @override
  String get catalogNotifications => 'Notifications';

  @override
  String get catalogNotificationsSummary => 'Completion and approval alerts';

  @override
  String get catalogWorkspaces => 'Workspaces';

  @override
  String get catalogRemoteSummary => 'Connect to a computer or server';

  @override
  String get catalogAllFeatures => 'All features';

  @override
  String get catalogOpenChatFirst => 'Open a chat first';

  @override
  String get catalogNoOpenChat => 'No chat open';

  @override
  String get catalogOpenChat => 'Currently open chat';

  @override
  String get catalogOpenOrCreateChat => 'Open or start a chat first';

  @override
  String get catalogAllSettings => 'All settings';

  @override
  String get chatChats => 'Chats';

  @override
  String get chatViewChatDetails => 'View chat details';

  @override
  String get chatSending => 'Sending';

  @override
  String chatAttachmentLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Up to $count attachments per message',
      one: 'Up to 1 attachment per message',
    );
    return '$_temp0';
  }

  @override
  String get chatOpenAttachmentFailed => 'Couldn’t open attachment';

  @override
  String get chatGoToSettings => 'Open settings';

  @override
  String get chatConnectToSend => 'Connect to the engine to send';

  @override
  String get chatGeneratingSteerHint => 'Generating · Type to steer';

  @override
  String get chatComposerHint => 'Message DSH…';

  @override
  String get chatStopGenerating => 'Stop generating';

  @override
  String get chatFile => 'File';

  @override
  String get chatFolder => 'Folder';

  @override
  String get chatChat => 'Chat';

  @override
  String get chatQuote => 'Quote';

  @override
  String get chatMermaidChart => 'Mermaid chart';

  @override
  String get chatPreview => 'Preview';

  @override
  String get chatUnwrapLines => 'Unwrap lines';

  @override
  String get chatWrapLines => 'Wrap lines';

  @override
  String get chatAlertNote => 'Note';

  @override
  String get chatAlertTip => 'Tip';

  @override
  String get chatAlertImportant => 'Important';

  @override
  String get chatAlertWarning => 'Warning';

  @override
  String get chatAlertCaution => 'Caution';

  @override
  String get chatImage => 'Image';

  @override
  String get chatMermaidNeedsNetwork => 'Needs internet';

  @override
  String get chatMermaidSyntaxError => 'Invalid chart syntax';

  @override
  String get chatChartPreview => 'Chart preview';

  @override
  String get chatCopyCode => 'Copy code';

  @override
  String get chatReplying => 'Replying';

  @override
  String get chatTakePhoto => 'Take photo';

  @override
  String get chatImageStorageDenied => 'Couldn’t save. Storage access is off.';

  @override
  String get chatImageCannotSave => 'Can’t save this image';

  @override
  String get chatImageDownloadFailed => 'Couldn’t download image. Try again.';

  @override
  String get chatImageSaveFailed => 'Couldn’t save. Try again.';

  @override
  String get chatImageSavedToPhotos => 'Saved to Photos';

  @override
  String get chatSelectText => 'Select text';

  @override
  String get chatRegenerate => 'Regenerate';

  @override
  String get chatBranchFromHere => 'Branch here';

  @override
  String get chatEditAndResend => 'Edit and resend';

  @override
  String get chatRegenerateHint => 'Keep the original reply and switch versions in this chat.';

  @override
  String get chatBranchHint => 'Continue in a new chat. The original stays as is.';

  @override
  String get chatEditResendHint => 'Edit in the composer, then send to add a version. Add attachments again.';

  @override
  String get chatSaveToPhotos => 'Save to Photos';

  @override
  String get chatCopyAll => 'Copy all';

  @override
  String chatQuoteSemantics(String text) {
    return 'Quote: $text';
  }

  @override
  String get chatThinkingActive => 'Thinking';

  @override
  String get chatThinking => 'Thinking';

  @override
  String chatToolFailures(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label, $count failed',
      one: '$label, 1 failed',
    );
    return '$_temp0';
  }

  @override
  String get chatToolNeedsApproval => 'Approval needed to run';

  @override
  String get chatCommand => 'Command';

  @override
  String chatToolLineRange(int first, int last) {
    return ' · Lines $first⁠–⁠$last';
  }

  @override
  String get chatParameters => 'Parameters';

  @override
  String get chatOutput => 'Output';

  @override
  String get chatResult => 'Result';

  @override
  String get chatError => 'Error';

  @override
  String get chatChanges => 'Changes';

  @override
  String get chatContent => 'Content';

  @override
  String get chatNoOutput => 'No output';

  @override
  String get chatSearchIncomplete => 'Some folders couldn’t be read, so results may be incomplete';

  @override
  String get chatToolDeclined => 'This tool call was declined';

  @override
  String get chatToolRunning => 'Running…';

  @override
  String get chatNoDetails => 'No details yet';

  @override
  String chatOutputHiddenLines(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown lines hidden',
      one: '1 line hidden',
    );
    return '$_temp0';
  }

  @override
  String chatOutputHiddenChars(String count) {
    return '$count characters hidden';
  }

  @override
  String chatOutputSummary(int count, String lines, String chars) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$lines lines', one: '1 line');
    return '$_temp0 · $chars characters';
  }

  @override
  String get chatOutputViewAll => 'View all';

  @override
  String get chatOutputCopyAll => 'Copy all';

  @override
  String get chatOutputCopied => 'Copied the full text';

  @override
  String get chatOutputToEnd => 'Jump to end';

  @override
  String get chatOutputToStart => 'Back to top';

  @override
  String chatMentionSemantics(String kind, String label) {
    return '$kind: $label';
  }

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonClose => 'Close';

  @override
  String get commonCopied => 'Copied';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSettings => 'Settings';

  @override
  String get commonBack => 'Back';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonDone => 'Done';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonShare => 'Share';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonCollapse => 'Show less';

  @override
  String get commonDetails => 'Details';

  @override
  String get commonMore => 'More';

  @override
  String get commonSend => 'Send';

  @override
  String get commonPaste => 'Paste';

  @override
  String get commonHide => 'Hide';

  @override
  String get commonSaved => 'Saved';

  @override
  String get commonSaveFailed => 'Couldn’t save';

  @override
  String get commonFailedTryAgain => 'Something went wrong. Try again.';

  @override
  String get commonConnectionFailed => 'Couldn’t connect';

  @override
  String get commonNewChat => 'New chat';

  @override
  String get commonSignIn => 'Sign in';

  @override
  String get commonRemoteHost => 'Remote host';

  @override
  String get commonWeb => 'Web';

  @override
  String get commonFollowSystem => 'System';

  @override
  String get commonCompleted => 'Completed';

  @override
  String get commonStopped => 'Stopped';

  @override
  String get commonCancelled => 'Cancelled';

  @override
  String get commonDeclined => 'Declined';

  @override
  String get commonStopping => 'Stopping';

  @override
  String get commonWaitingApproval => 'Needs approval';

  @override
  String get commonNotConnected => 'Not connected';

  @override
  String get commonName => 'Name';

  @override
  String get commonStatus => 'Status';

  @override
  String commonItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count items', one: '1 item');
    return '$_temp0';
  }

  @override
  String get featuresDeleteFailed => 'Couldn’t delete';

  @override
  String get fileImageName => 'image';

  @override
  String get harmonyReminderSet => 'Reminder set';

  @override
  String get harmonyReminderRefused =>
      'System declined the reminder—nothing set (may be at its limit or unavailable here).';

  @override
  String get hubSettingsAppearance => 'Appearance';

  @override
  String get hubSettingsEngineExtensions => 'Engine and extensions';

  @override
  String get hubSettingsAllFeatures => 'All features';

  @override
  String get iosPhotosDenied => 'Couldn’t save. Photos access is off.';

  @override
  String get mediaKindImage => 'Image';

  @override
  String get mediaKindVideo => 'Video';

  @override
  String mediaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count images', one: '1 image');
    return '$_temp0';
  }

  @override
  String mediaSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get ocRemoteHostsIntro => 'Connect to an OpenClaw Gateway or SSH host';

  @override
  String get ocConnect => 'Connect OpenClaw';

  @override
  String get ocAddress => 'Gateway address (ws:// or wss://)';

  @override
  String get ocToken => 'Gateway token';

  @override
  String get ocPairHelp =>
      'Approve this device in OpenClaw on first connection, then reconnect. Credentials stay in local secure storage.';

  @override
  String get ocNew => 'New chat';

  @override
  String get ocSettings => 'Connection & settings';

  @override
  String get ocHint => 'Message your agent…';

  @override
  String get ocWelcome => 'OpenClaw in your pocket';

  @override
  String get ocWelcomeHint => 'Connect your Gateway and continue your conversations.';

  @override
  String get ocReconnect => 'Reconnect';

  @override
  String get ocTools => 'Tool activity';

  @override
  String get ocModels => 'Choose model';

  @override
  String get ocAttach => 'Attach image';

  @override
  String get ocRemove => 'Remove';

  @override
  String get ocQueue => 'Queue';

  @override
  String get ocSteer => 'Steer';

  @override
  String get ocInterrupt => 'Interrupt & send';

  @override
  String get ocRefresh => 'Refresh';

  @override
  String get ocCopy => 'Copy';

  @override
  String get ocDisconnected => 'Disconnected';

  @override
  String get ocConnected => 'Connected';

  @override
  String get ocHideKeyboard => 'Hide keyboard';

  @override
  String get ocCachedHistory => 'Showing local history. Updates automatically when connected.';

  @override
  String get ocAddGateway => 'Add OpenClaw host';

  @override
  String get ocRemoveGatewayHelp =>
      'Remove the connection URL and token from this phone and disconnect. The server and conversations are not deleted.';

  @override
  String get ocRemoveGatewayFailed => 'Could not delete the connection. Please try again.';

  @override
  String get ocTransport => 'Connection method';

  @override
  String get ocDirect => 'Direct connection';

  @override
  String get ocAddSsh => 'Add SSH connection';

  @override
  String get ocExportCurrent => 'Export current chat';

  @override
  String get ocSshGatewayHelp =>
      'Enter the ws:// Gateway address reachable from the SSH server, e.g. ws://127.0.0.1:18789. SSH encrypts the tunnel.';

  @override
  String get ocSshMissing => 'SSH configuration was removed. Edit the OpenClaw connection.';

  @override
  String get ocSshTestFailed => 'SSH connection failed. Check the address, credentials and host fingerprint.';

  @override
  String get ocAppearanceMode => 'Display mode';

  @override
  String get ocDayMode => 'Day';

  @override
  String get ocNightMode => 'Night';

  @override
  String get ocLobsterMascot => 'OpenClaw lobster';

  @override
  String get ocMascotHint => 'Show above the native chat input; tap to hop';

  @override
  String get ocAddGatewaySsh => 'Add OpenClaw host via SSH';

  @override
  String get ocHostLoadFailed => 'Could not load saved OpenClaw hosts. Please reopen the app.';

  @override
  String ocRemoveGatewayFailedCode(String code) {
    return 'Could not delete the connection. Please try again. Error code: $code';
  }

  @override
  String get ocSelectMultipleImages => 'Select multiple images';

  @override
  String ocAttachSelectedImages(int count) {
    return 'Attach selected images ($count)';
  }

  @override
  String get ocNotifications => 'iOS notifications';

  @override
  String get ocNotificationDone => 'Task completed. Tap to open the conversation.';

  @override
  String get ocNotificationFailed => 'Task failed or stopped. Tap to review.';

  @override
  String get ocNotificationAttention => 'New alert: your approval or answer is needed.';

  @override
  String get ocNotificationLimit =>
      'Notifications require events to reach this device. Delivery is not guaranteed while iOS suspends or closes the app; APNs remote push is not configured.';

  @override
  String get ocNotificationPrivacy =>
      'Completion, failure and attention alerts. No conversation content, host addresses or credentials on the lock screen.';

  @override
  String get ocNotificationPermission => 'Open system notification settings';

  @override
  String get ocNotificationPermissionHint =>
      'Allow Claw-Go notifications in iOS Settings. Banners and sounds remain subject to Focus and system settings.';

  @override
  String get ocNotificationTest => 'Send test notification';

  @override
  String get ocNotificationTestBody => 'Test: Claw-Go can post local notifications.';

  @override
  String get ocPhotosVideos => 'Photos / videos';

  @override
  String ocAttachSelectedFiles(int count) {
    return 'Attach selected files ($count)';
  }

  @override
  String ocAttachmentTooLarge(String name, String limit) {
    return '$name exceeds the attachment or message limit ($limit).';
  }

  @override
  String get ocWorkspaceHint =>
      'OpenClaw workspaces use server session groups. A group filters conversations; its optional directory only applies to new chats. Existing chat directories are unchanged.';

  @override
  String get ocWorkspaceReadOnly =>
      'Group management requires a connected Gateway with group APIs and write permission. Existing groups can still be filtered.';

  @override
  String get ocMoveToGroup => 'Move conversation to group';

  @override
  String get ocWorkspaceDirectory => 'New chat directory';

  @override
  String get ocWorkspaceDirectoryHint =>
      'Enter an absolute directory on the Gateway, not on this phone. Leave empty for the agent default. Saving selects the current checkout (not a new worktree). The Gateway validates permissions; existing conversations are not moved.';

  @override
  String get ocGroupRemoveBody =>
      'Only removes the group. Conversations are retained and become ungrouped; directories and files are not deleted.';

  @override
  String get ocFeatureHubSubtitle => 'OpenClaw tools and conversation features, in one place';

  @override
  String get ocFeatureScopeChanged => 'Connection or conversation changed. Close this page and reopen it.';

  @override
  String get ocFeatureUnavailable =>
      'This Gateway may not support the feature or your account may lack permission. No changes were made.';

  @override
  String get ocFeatureEmpty => 'No data in this scope yet';

  @override
  String get ocFeaturePreviewUnavailable => 'This format or size cannot be previewed here. Use the Gateway web UI.';

  @override
  String get ocFeatureDetailsSummary => 'Model, status, directory and usage';

  @override
  String get ocFeatureArtifactsSummary => 'List assistant-delivered outputs';

  @override
  String get ocFeatureArtifactsNote =>
      'Only assistant-delivered artifacts are listed. Tap an item for metadata, bounded byte downloads, supported previews and system sharing. URL-only downloads use the Gateway web UI.';

  @override
  String get ocFeatureFilesNote =>
      'Read-only files referenced by this conversation. Tap to preview; this is not a device-wide file manager.';

  @override
  String get ocFeatureExportSummary => 'Share recent display history as JSON';

  @override
  String get ocFeatureExportNote =>
      'Exports up to 150 recent display messages returned by the Gateway. This is not a full transcript or ZIP backup. It can contain private conversation content and attachments. Tap below only when you want to open the system share sheet.';

  @override
  String get ocFeatureExportAction => 'Export JSON and open share sheet';

  @override
  String get ocFeatureProgressSummary => 'Read the current progress card and plan';

  @override
  String get ocFeatureSkillsSummary => 'Available skills and missing requirements';

  @override
  String get ocFeatureCronSummary => 'View scheduled and recurring jobs';

  @override
  String get ocFeatureReadOnly =>
      'Read-only inventory. This page does not install, modify, run or remove items; use the Gateway web UI for management. Automation lists the first 100 jobs.';

  @override
  String get ocFeaturePluginsSummary => 'Plugin inventory and status';

  @override
  String get ocFeatureAgentsSummary => 'Configured agents on this Gateway';

  @override
  String get ocFeatureTools => 'Tools';

  @override
  String get ocFeatureSearchSummary => 'Find conversations by title';

  @override
  String get ocFeatureWorkspaceSummary => 'Filter groups and set new-chat directories';

  @override
  String get ocFeatureGatewayWeb => 'Gateway official interface; may require login';

  @override
  String get ocFeatureModelsSummary => 'Switch the current conversation model';

  @override
  String get ocFeatureArtifactDownloadNote =>
      'Loads up to 20 MB from this Gateway only. URL-only and unsupported downloads are not fetched. Images and text can be previewed; sharing/saving requires the separate Share action.';

  @override
  String get ocFeatureLoadArtifact => 'Load attachment';

  @override
  String get ocFeatureShareArtifact => 'Share / save to Files';

  @override
  String get ocApiQuota => 'API quota';

  @override
  String get ocRunningChats => 'In progress';

  @override
  String get ocUntitledChat => 'Untitled chat';

  @override
  String get ocEffort => 'Reasoning effort';

  @override
  String get ocEffortDefault => 'Use default';

  @override
  String get ocEffortOff => 'Off';

  @override
  String get ocEffortOn => 'On';

  @override
  String get ocEffortMinimal => 'Minimal';

  @override
  String get ocEffortLow => 'Low';

  @override
  String get ocEffortMedium => 'Medium';

  @override
  String get ocEffortHigh => 'High';

  @override
  String get ocEffortXhigh => 'Extra high';

  @override
  String get ocEffortAdaptive => 'Adaptive';

  @override
  String get ocEffortMax => 'Max';

  @override
  String get ocEffortUltra => 'Ultra';

  @override
  String get ocEffortPersistent => 'Persistent';

  @override
  String get ocThemePacks => 'Themes and colors';

  @override
  String get ocMistGlass => 'Mist Glass (default)';

  @override
  String get ocBaseColors => 'Base colors';

  @override
  String get ocBaseColorHint => 'Choosing a base color restores the glass style';

  @override
  String get ocChannels => 'Access channels';

  @override
  String get ocChannelsExplain =>
      'The same Gateway can be reached through several addresses. In auto mode every connect and reconnect measures them together and uses the fastest one, falling back to the next if it fails. Device identity, token and cache stay bound to the main address, so switching routes never requires re-pairing.';

  @override
  String get ocChannelsMode => 'Selection mode';

  @override
  String get ocChannelsAuto => 'Choose the fastest channel automatically';

  @override
  String get ocChannelsModeAuto => 'Fastest by latency';

  @override
  String get ocChannelsModeFixed => 'Fixed channel';

  @override
  String get ocChannelsFixed => 'Always use';

  @override
  String get ocChannelsMain => 'Main address';

  @override
  String get ocChannelsBackup => 'Backup channel';

  @override
  String get ocChannelsInUse => 'In use';

  @override
  String get ocChannelsUntested => 'Not measured';

  @override
  String get ocChannelsUnreachable => 'Unreachable';

  @override
  String ocChannelsHttp(int code) {
    return 'HTTP $code';
  }

  @override
  String get ocChannelsMeasure => 'Measure again';

  @override
  String get ocChannelsReconnect => 'Reconnect';

  @override
  String get ocChannelsAdd => 'Add';

  @override
  String get ocChannelsAddHint => 'Add a backup address, e.g. wss://edge.example.com';

  @override
  String get ocChannelsInvalid => 'Enter a valid wss:// address (ws:// is allowed for localhost).';

  @override
  String get ocChannelsExists => 'This channel is already configured.';

  @override
  String get ocChannelsFull => 'Up to 8 channels.';

  @override
  String get ocChannelsRemove => 'Remove channel';

  @override
  String get ocChannelsWarning =>
      'Only add addresses you trust that reach the same Gateway: connecting sends this device\'s credentials to the chosen channel.';

  @override
  String get ocChannelsSshNotice => 'With an SSH tunnel only the main address is used; backup channels stay off.';

  @override
  String ocChannelsCount(int count) {
    return '$count channels';
  }

  @override
  String get ocChannelsNoBackup => 'Main address only · add a backup channel';

  @override
  String get ocCacheSection => 'Storage';

  @override
  String get ocCacheTitle => 'Media cache';

  @override
  String ocCacheSummary(int count, String size) {
    return '$count files · $size';
  }

  @override
  String get ocCacheCalculating => 'Measuring cache…';

  @override
  String get ocCacheEmpty => 'No cached files yet';

  @override
  String get ocCacheEmptyHint => 'Images, videos and audio downloaded in chats are stored here automatically.';

  @override
  String get ocCacheAll => 'All';

  @override
  String get ocCacheImages => 'Images';

  @override
  String get ocCacheVideos => 'Videos';

  @override
  String get ocCacheAudios => 'Audio';

  @override
  String get ocCacheOther => 'Other';

  @override
  String get ocCacheClear => 'Clear cache';

  @override
  String get ocCacheClearConfirm => 'Clear';

  @override
  String get ocCacheClearTitle => 'Clear media cache?';

  @override
  String get ocCacheClearBody =>
      'This removes all cached images, videos, audio and other files; images in chats will download again next time they are shown.';

  @override
  String get ocCacheRemoved => 'Cache cleared';

  @override
  String get ocCacheDeleted => 'Removed';

  @override
  String get ocCacheOpenFailed => 'Cannot open this file';

  @override
  String get ocEffortHint => 'Applies to future messages in this chat only';

  @override
  String get ocEffortFailed => 'Cannot save reasoning effort. Check model support and write access.';

  @override
  String get ocEffortUnavailable => 'No levels provided for this model';

  @override
  String get ocSessionDisplay => 'Session display';

  @override
  String get ocHideAutomationSessions => 'Hide automation sessions';

  @override
  String get ocHideChildSessions => 'Hide child sessions';

  @override
  String get ocHideUnnamedSessions => 'Hide unnamed sessions';

  @override
  String get ocFeatureConfiguredAgents => 'Configured agents';

  @override
  String get ocOracleAccount => 'Account overview';

  @override
  String get ocOracleHost => 'Current instance';

  @override
  String get ocOracleMemory => 'Memory';

  @override
  String get ocOracleRx => 'Monthly inbound';

  @override
  String get ocOracleTx => 'Monthly outbound';

  @override
  String get ocOracleCost => 'Monthly cost';

  @override
  String get ocOracleInstances => 'Instances';

  @override
  String get ocOracleStorage => 'Boot volumes';

  @override
  String get ocUsageTitle => 'Model usage';

  @override
  String get ocUsageSummary => 'API balances, subscription quotas and per-model usage';

  @override
  String get ocUsageScope =>
      'All agents and models visible to you on this Gateway only. Tokens / estimated cost are not provider billing. API wallets and subscription quotas are shown separately.';

  @override
  String get ocUsageWallets => 'API wallets and subscriptions';

  @override
  String get ocUsageModels => 'Gateway usage by model';

  @override
  String get ocUsagePluginMissing =>
      'API Usage is unavailable or not permitted on this Gateway. Gateway usage statistics below remain independent.';

  @override
  String get ocUsageUnknown => 'Not provided';

  @override
  String get ocUsageBalance => 'Balance';

  @override
  String get ocUsageToday => 'Today';

  @override
  String get ocUsageTotal => 'Lifetime';

  @override
  String get ocUsageRequests => 'Requests';

  @override
  String get ocUsageInput => 'Input';

  @override
  String get ocUsageOutput => 'Output';

  @override
  String get ocUsageCache => 'Cache read';

  @override
  String get ocUsageCost => 'Estimated cost (USD)';

  @override
  String get ocUsageRefresh => 'Refresh';

  @override
  String get ocUsageUpdated => 'Data timestamp';

  @override
  String get ocUsage7d => 'Last 7 days';

  @override
  String get ocUsage30d => 'Last 30 days';

  @override
  String get ocUsage90d => 'Last 90 days';

  @override
  String get ocUsagePartial => 'Usage is incomplete, stale or still computing. Refresh later for a complete result.';

  @override
  String get ocUsageMissingCost => 'Some costs could not be estimated; this does not mean free.';

  @override
  String get ocUsageReset => 'Resets (device local time)';

  @override
  String get ocUsageUsed => 'Used';

  @override
  String get ocUsageNoDetail => 'This provider offers balance only, not usage details.';

  @override
  String get ocUsageSubscription => 'Subscription quota (not API wallet)';

  @override
  String get ocUsageBlocked => 'Account unavailable or quota limited';

  @override
  String get ocUsageEmpty => 'No model usage records for this period.';

  @override
  String get ocUsagePeriod => 'Reporting dates (UTC)';

  @override
  String get ocUsageFailed => 'Read failed. Retry or check Gateway permissions / plugin.';

  @override
  String get ocReceivedFileNote =>
      'Download first, then preview, save to Claw-Go in Files on iOS, or use the system share sheet. Up to 100 MB; never automatically installed or extracted. Filenames follow the Gateway; if an IPA was renamed ZIP, change it back to .ipa.';

  @override
  String get ocReceivedFileFailed =>
      'Download, saving or sharing failed. Retry, check session permissions, or check the 100 MB limit.';

  @override
  String get ocReceivedFileSave => 'Save to Files / Share';

  @override
  String get ocReceivedFileNativeSave => 'Save to Claw-Go in Files';

  @override
  String get ocReceivedFilePreview => 'Preview / Open';

  @override
  String get ocResync => 'Sync again';

  @override
  String get ocSyncFailed => 'Conversation sync failed';

  @override
  String get ocModelsEmpty => 'No models available';

  @override
  String get ocDetailsTurns => 'Recorded turns';

  @override
  String get ocDetailsSteps => 'Steps';

  @override
  String get ocDetailsChangedFiles => 'Changed files';

  @override
  String get ocDetailsUnavailable => 'Unavailable';

  @override
  String get ocDetailsTrajectory => 'Trajectory';

  @override
  String get ocDetailsChanges => 'Changes';

  @override
  String get ocDetailsFiles => 'Files';

  @override
  String get ocDetailsProgress => 'Progress';

  @override
  String get ocDetailsContext => 'Context';

  @override
  String get ocDetailsAssistant => 'Assistant';

  @override
  String get ocDetailsAttachment => 'Attachment';

  @override
  String get ocDetailsBytes => 'Bytes';

  @override
  String get ocDetailsCacheRead => 'Cache read tokens';

  @override
  String get ocDetailsCacheWrite => 'Cache write tokens';

  @override
  String get ocDetailsCachedHistory => 'Cached history may be incomplete.';

  @override
  String get ocDetailsChangesNote =>
      'Only diffs explicitly recorded in tool results are shown, not the current workspace state.';

  @override
  String get ocDetailsChangesUnavailable => 'No recorded file diffs available.';

  @override
  String get ocDetailsContextLimit => 'Context limit';

  @override
  String get ocDetailsContextNote => 'Session metadata provided by the Gateway.';

  @override
  String get ocDetailsContextUnavailable => 'Full context content and its breakdown are unavailable.';

  @override
  String get ocDetailsDuration => 'Recorded duration';

  @override
  String get ocDetailsEarlierHistory => 'Earlier history fragment';

  @override
  String get ocDetailsFilesNote => 'Files explicitly referenced in loaded history, not a workspace browser.';

  @override
  String get ocDetailsFilesUnavailable => 'No file records available.';

  @override
  String get ocDetailsGroup => 'Group';

  @override
  String get ocDetailsHistoryEmpty => 'No history available.';

  @override
  String get ocDetailsHistoryNote =>
      'Based on loaded history, which may only include recent records. Unrecorded calls and durations are not inferred.';

  @override
  String get ocDetailsInputTokens => 'Input tokens';

  @override
  String get ocDetailsMessage => 'Message';

  @override
  String get ocDetailsMimeType => 'MIME type';

  @override
  String get ocDetailsModel => 'Model';

  @override
  String get ocDetailsOutputTokens => 'Output tokens';

  @override
  String get ocDetailsPath => 'Path';

  @override
  String get ocDetailsPermission => 'Permission';

  @override
  String get ocDetailsProgressNote => 'Progress card recorded by the Gateway.';

  @override
  String get ocDetailsProgressUnavailable => 'No progress card available.';

  @override
  String get ocDetailsProvider => 'Provider';

  @override
  String get ocDetailsRecordedDiff => 'Recorded diff';

  @override
  String get ocDetailsResultMissing => 'Result not recorded';

  @override
  String get ocDetailsResultRecorded => 'Result recorded';

  @override
  String get ocDetailsSensitiveFile => 'Sensitive file content hidden';

  @override
  String get ocDetailsSession => 'Session';

  @override
  String get ocDetailsSessionId => 'Session ID';

  @override
  String get ocDetailsSessionKey => 'Session key';

  @override
  String get ocDetailsStatus => 'Status';

  @override
  String get ocDetailsToolError => 'Tool error';

  @override
  String get ocDetailsToolPrivacy => 'Only tool names and metadata are shown, not raw arguments or output.';

  @override
  String get ocDetailsToolReference => 'Tool reference';

  @override
  String get ocDetailsTotalTokens => 'Total tokens';

  @override
  String get ocDetailsUpdated => 'Updated';

  @override
  String get ocDetailsUser => 'User';

  @override
  String get ocDetailsWorkspace => 'Workspace';

  @override
  String ocDetailsTurn(int number) {
    return 'Turn $number';
  }

  @override
  String ocDetailsStepCount(int steps, int tools) {
    return '$steps steps · $tools tool calls';
  }

  @override
  String get phoneDecisionContinued => 'You continued';

  @override
  String get phoneDecisionDone => 'Executed';

  @override
  String get phoneDecisionTimeout => 'Timed out';

  @override
  String get phoneAccentMist => 'Mist';

  @override
  String get phoneAccentDaiqing => 'Teal';

  @override
  String get phoneAccentDusk => 'Dusk';

  @override
  String get phoneAccentTurquoise => 'Aqua';

  @override
  String get phoneAccentAmber => 'Amber';

  @override
  String get phoneAccentGraphite => 'Slate';

  @override
  String get phoneAccentCustom => 'Custom';

  @override
  String get remoteDshMode => 'Instance management';

  @override
  String get remoteManaged => 'Managed';

  @override
  String get remoteAttachOnly => 'Attach only';

  @override
  String get remoteManagedHelp =>
      'Starts or reuses app-managed DSH. Never auto-replaces a live instance that can’t be reused.';

  @override
  String get remoteAttachOnlyHelp =>
      'Forwards to a fixed port on remote 127.0.0.1 only—never starts, stops, or restarts DSH.';

  @override
  String get remoteDshPort => 'Remote DSH port';

  @override
  String get remoteDshToken => 'DSH launch token';

  @override
  String get remoteDshTokenHelp =>
      'Paste the token from the existing instance’s launch URL. Stored securely on this phone only.';

  @override
  String get remoteAttachWorkingDirectoryHelp =>
      'Existing instances aren’t probed for a home folder. Enter a remote absolute path, or leave blank for DSH’s default.';

  @override
  String get remoteSshCompression => 'SSH compression';

  @override
  String get remoteSshCompressionHelp =>
      'On by default. Enables compression after auth, falling back to uncompressed if unsupported.';

  @override
  String get remoteRestartManaged => 'Restart managed DSH';

  @override
  String get remoteRestartManagedWarning =>
      'Stops and restarts the remote DSH tracked by the app, which may interrupt other clients and active chats.\n\nMake sure no one else is using it first. Regular connection tests never do this.';

  @override
  String get remoteErrSharedInstance =>
      'Managed DSH is running on the host, but its start command differs or its launch log is missing.\n\nIt wasn’t auto-restarted to protect shared use. Check settings, switch to “Attach only”, or choose “Restart managed DSH” in Edit host.';

  @override
  String get remoteErrAttachSettings => 'Enter a valid remote DSH port and launch token';

  @override
  String get remoteDshAttached => 'Connected to existing DSH';

  @override
  String get remoteStepConnect => 'Connect to server';

  @override
  String get remoteStepVerifyHostKey => 'Verify host fingerprint';

  @override
  String get remoteStepStartDsh => 'Start DSH';

  @override
  String get remoteStepTunnel => 'Create tunnel';

  @override
  String get remoteConnecting => 'Connecting';

  @override
  String get remoteConnected => 'Connected';

  @override
  String get remoteReconnecting => 'Reconnecting';

  @override
  String remoteReconnectAttempt(int count) {
    return 'Reconnecting · Attempt $count';
  }

  @override
  String remoteBootstrapReusePort(int port) {
    return 'Using running DSH (port $port)';
  }

  @override
  String get remoteBootstrapStarting => 'Starting remote DSH…';

  @override
  String remoteErrCommandNotFound(String command) {
    return '“$command” not found on the host';
  }

  @override
  String get remoteErrDshMissing =>
      'dsh isn’t installed on this host. Install it first, or enter its full path as the start command.';

  @override
  String get remoteStartCommandExample => 'Example start command: ~/.nvm/versions/node/v22.0.0/bin/dsh web';

  @override
  String get remoteErrDshStartTimeout => 'Remote DSH took too long to start';

  @override
  String get remoteErrDshExited => 'Remote DSH exited right after starting';

  @override
  String get remoteErrDshStart => 'Couldn’t start remote DSH';

  @override
  String remoteExitCode(int code) {
    return 'Exit code $code';
  }

  @override
  String get remoteErrNoShell => 'Host has no sh. Only Linux and macOS are supported.';

  @override
  String get remoteErrFingerprintChanged => 'Host fingerprint changed. Disconnected.';

  @override
  String get remoteErrFingerprintUnconfirmed => 'Host fingerprint hasn’t been confirmed';

  @override
  String get remoteHostTrustCancelled => 'Host trust cancelled';

  @override
  String get remoteCheckingDsh => 'Checking remote DSH…';

  @override
  String get remoteErrDshPort => 'Can’t reach the remote DSH port';

  @override
  String get remoteDshReused => 'Using DSH already running on the host';

  @override
  String get remoteDshStarted => 'Started DSH on the host';

  @override
  String get remoteErrDshTokenRejected =>
      'Remote DSH rejected the token and wasn’t auto-restarted. Check the token, or manually restart the managed instance in Edit host.';

  @override
  String get remoteErrDshSignIn => 'Couldn’t sign in to remote DSH';

  @override
  String get remoteErrDshTunnel => 'Couldn’t connect to DSH through the tunnel';

  @override
  String get remoteErrDshSignInExpired => 'Remote DSH sign-in expired';

  @override
  String get remoteErrDshStopped => 'Remote DSH stopped running';

  @override
  String get remoteErrSshDisconnected => 'SSH disconnected';

  @override
  String get remoteErrSshUnresponsive => 'SSH isn’t responding';

  @override
  String remoteRetryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retried $count times',
      one: 'Retried once',
    );
    return '$_temp0';
  }

  @override
  String get remoteErrSshNetworkChanged => 'SSH disconnected after a network change';

  @override
  String get remoteErrPasswordMissing => 'Enter a password';

  @override
  String remoteErrAddressUnresponsive(String host, int port) {
    return '$host:$port isn’t responding';
  }

  @override
  String get remoteErrPrivateKeyMissing => 'Enter a private key';

  @override
  String get remoteErrKeyNeedsPassword => 'This private key needs a passphrase';

  @override
  String get remoteErrKeyPassword => 'Incorrect private key passphrase';

  @override
  String get remoteErrKeyUnreadable => 'Couldn’t read the private key';

  @override
  String remotePrivateKeyFormats(String error) {
    return 'Supports Ed25519, RSA and ECDSA private keys in OpenSSH and PEM formats.\n$error';
  }

  @override
  String remoteErrAddressRejected(String address) {
    return '$address refused the connection';
  }

  @override
  String remoteErrSshHostNotFound(String host) {
    return 'Host $host not found';
  }

  @override
  String remoteErrSshAddressUnresponsive(String address) {
    return '$address isn’t responding';
  }

  @override
  String get remoteErrUsernamePassword => 'Incorrect username or password';

  @override
  String get remoteErrPrivateKeyRejected => 'Server doesn’t accept this private key';

  @override
  String remoteAuthorizedKeysHelp(String username, String error) {
    return 'Check that the public key is in $username’s ~/.ssh/authorized_keys.\n$error';
  }

  @override
  String get remoteErrFingerprintUntrusted => 'Host fingerprint isn’t trusted';

  @override
  String get remoteErrSshHandshakeTimeout => 'SSH handshake timed out';

  @override
  String get remoteErrSshInterrupted => 'SSH connection interrupted';

  @override
  String get remoteErrSshConnection => 'Couldn’t connect over SSH';

  @override
  String get remoteErrCommandTimeout => 'Remote command timed out';

  @override
  String get remoteHostKeyTrustTitle => 'Trust this host?';

  @override
  String remoteHostKeyFirstConnection(String name, String address) {
    return 'First time connecting to “$name” ($address). Verify the fingerprint to confirm it’s your host.';
  }

  @override
  String get remoteHostKeyTrustConnect => 'Trust and connect';

  @override
  String get remoteSwitchHost => 'Switch host';

  @override
  String get remoteConnectComputer => 'Connect a computer or server';

  @override
  String get remoteManageHosts => 'Manage remote hosts';

  @override
  String get remotePassword => 'Password';

  @override
  String get remoteAddSshHost => 'Add SSH host';

  @override
  String get remotePathDirect => 'Direct';

  @override
  String get remotePathTurn => 'TURN';

  @override
  String get remotePathRelay => 'Relay';

  @override
  String get remoteSshAddressRequired => 'Enter a host address (IP or domain)';

  @override
  String get remoteSshUsernameRequired => 'Enter a username';

  @override
  String get remoteSshPasswordRequired => 'Enter an SSH password, or use a private key';

  @override
  String get remoteSshKeyRequired => 'Paste the full private key (starting with -----BEGIN)';

  @override
  String get remoteHostKeyResetTitle => 'Reset host fingerprint?';

  @override
  String get remoteHostKeyResetBody =>
      'Only reset if the host was reinstalled or replaced. You’ll verify its fingerprint again on next connect.';

  @override
  String get remoteReset => 'Reset';

  @override
  String remoteDeleteHostTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get remoteDeleteHostBody =>
      'Deletes this host’s settings, saved password, and private key from this phone. DSH and chats on the host stay intact.';

  @override
  String remoteErrReadKey(String error) {
    return 'Couldn’t read: $error';
  }

  @override
  String get remoteErrPublicKeyFile => 'This isn’t a private key. Choose the file without .pub (such as id_ed25519).';

  @override
  String get remotePrivateKeyImported => 'Private key imported. You can delete the original file.';

  @override
  String get remoteEditHost => 'Edit host';

  @override
  String get remoteSshHostIntro => 'Connect to DSH on your computer or server';

  @override
  String get remoteHostBasicInfo => 'Basic information';

  @override
  String get remoteHostNameHint => 'For example: computer, home Mac';

  @override
  String get remoteHost => 'Host';

  @override
  String get remoteHostAddressHint => '192.168.1.20 or example.com';

  @override
  String get remoteUsername => 'Username';

  @override
  String get remotePort => 'Port';

  @override
  String get remoteAuthentication => 'Sign-in method';

  @override
  String get remotePasswordStorageHelp => 'Saved only on this phone, encrypted by Android Keystore';

  @override
  String get remoteKeyStorageHelp =>
      'Saved only on this phone, encrypted by Android Keystore. Supports Ed25519, RSA and ECDSA.';

  @override
  String get remotePrivateKey => 'Private key';

  @override
  String get remoteShow => 'Show';

  @override
  String get remoteImportKeyFile => 'Import from file';

  @override
  String get remotePrivateKeyPassword => 'Private key passphrase (optional)';

  @override
  String get remoteStartCommand => 'Start command';

  @override
  String get remoteStartCommandHelp => 'If installed with nvm, you can enter the full path';

  @override
  String get remoteWorkingDirectory => 'Working directory (optional)';

  @override
  String get remoteWorkingDirectoryHelp => 'Default folder for new chats. Supports ~/.';

  @override
  String get remoteHostFingerprint => 'Host fingerprint';

  @override
  String get remoteHostKeyNotConfirmed => 'Not confirmed yet';

  @override
  String get remoteHostKeyFirstCheck => 'You’ll be asked to check the fingerprint on first connection';

  @override
  String get remoteDeleteHost => 'Delete this host';

  @override
  String get remoteTesting => 'Testing';

  @override
  String get remoteTestConnection => 'Test';

  @override
  String get remoteWorkspaceAdd => 'Add workspace';

  @override
  String get remoteWorkspaceNoChats => 'No chats';

  @override
  String get remoteWorkspaceRename => 'Rename workspace';

  @override
  String get remoteWorkspaceName => 'Workspace name';

  @override
  String remoteWorkspaceRemoveTitle(String name) {
    return 'Remove “$name”?';
  }

  @override
  String get remoteWorkspace => 'Workspace';

  @override
  String get remoteWorkspaceUngrouped => 'Ungrouped';

  @override
  String get remoteWorkspaceRemoveAction => 'Remove workspace';

  @override
  String get remoteWorkspaceAllChats => 'All chats';

  @override
  String get remoteWorkspaceManage => 'Manage workspaces';

  @override
  String remoteHostKeyMismatchDetail(String saved, String received, String type) {
    return 'If the host was reinstalled or replaced, reset its fingerprint in host settings.\nSaved: $saved\nReceived: $received ($type)';
  }

  @override
  String remoteHostKeyVerifyCommand(String command) {
    return 'Run $command on the host to verify this fingerprint. DSH will block connections if it ever changes.';
  }

  @override
  String remoteSshInstallCommand(String command) {
    return 'DSH not installed? Run $command on the host.';
  }

  @override
  String remoteErrorDetail(String message, String detail) {
    return '$message ($detail)';
  }

  @override
  String get remotePathLan => 'LAN';

  @override
  String get remotePathP2p => 'P2P';

  @override
  String get remoteAboutTitle => 'About Claw-Go';

  @override
  String get remoteAboutDescription => 'An OpenClaw remote client. Connect to your own Gateway.';

  @override
  String get remoteAboutProject => 'Project';

  @override
  String get remoteAboutVersion => 'Version';

  @override
  String get remoteAboutHomepage => 'Project homepage';

  @override
  String remoteAboutAuthor(String name) {
    return 'Author: $name';
  }

  @override
  String get remoteAboutUpstream => 'Upstream project';

  @override
  String remoteAboutUpstreamAuthor(String name) {
    return 'Upstream author: $name';
  }

  @override
  String get remoteAboutAttribution =>
      'Claw-Go is a modified version of DSH Go by ccch1mneyyy. The app code is licensed under AGPL-3.0; third-party code, names and assets remain subject to their respective licenses and terms. This is not an official DeepSeek product.';

  @override
  String get remoteAboutLinkFailed => 'Could not open the link. Please try again with a browser.';

  @override
  String get returnKeySendsTitle => 'Return key sends';

  @override
  String get returnKeySendsHint =>
      'When off, the software keyboard\'s Return key inserts a newline; when on, it sends. Shift+Enter on a hardware keyboard still inserts a newline.';

  @override
  String get searchNeedsLocal => 'Available on this phone\'s engine';

  @override
  String get searchNeedsPhoneControl => 'Available once phone control is on';

  @override
  String get searchNeedsNativeUi => 'Available in the native interface';

  @override
  String get searchNeedsEngineField => 'Available when the host has it';

  @override
  String get searchNeedsAnimations => 'Available with animations on';

  @override
  String get searchNeedsWorkshop => 'This build doesn\'t include the Workshop';

  @override
  String get searchNeedsChat => 'Available with a chat open';

  @override
  String get searchNeedsSlimShown => 'Put away in Simple mode';

  @override
  String get shellSearchChats => 'Search chats';

  @override
  String get shellCollapseChatList => 'Collapse chat list';

  @override
  String get shellExpandChatList => 'Expand chat list';

  @override
  String get shellChatList => 'Chats';

  @override
  String get shellCurrentlyRunning => 'Running';

  @override
  String get shellUnread => 'Unread';

  @override
  String get shellPinned => 'Pinned';

  @override
  String shellCurrentHostLabel(String name, String view) {
    return 'Current host: $name, $view. Switch host';
  }

  @override
  String get shellSemanticsSeparator => ', ';

  @override
  String get speechReadAloud => 'Read aloud';

  @override
  String get speechCallTile => 'Voice call';

  @override
  String get stateAppDisclaimer => 'Built on DeepSeek Harness · Unofficial DeepSeek app';

  @override
  String get statePrivateKeyTooLarge => 'File is too large to be a private key';

  @override
  String get stateChatSynchronizing => 'Syncing chat';

  @override
  String get stateCordisPending => 'Pending';

  @override
  String get statePlanPending => 'Plan review';

  @override
  String get stateQuestionPending => 'Needs an answer';

  @override
  String get stateTileDuotone => 'Duotone';

  @override
  String get stateTileGeometric => 'Geometric';

  @override
  String get stateTileGlassy => 'Glass';

  @override
  String get stateUiNative => 'Native';

  @override
  String stateAttachmentEmpty(String name) {
    return '“$name” is empty';
  }

  @override
  String stateAttachmentImageLimit(String name) {
    return 'Image “$name” exceeds 20 MB';
  }

  @override
  String stateAttachmentFileLimit(String name) {
    return 'File “$name” exceeds 200 MB';
  }

  @override
  String get stateAttachmentTotalLimit => 'Attachments exceed 400 MB in total';

  @override
  String stateShareReadFailed(String name) {
    return 'Couldn’t read “$name”';
  }

  @override
  String get stateUiWeb => 'Web';

  @override
  String get appSlogan => 'Anytime, anywhere. Just Go!';

  @override
  String get systemActionsOpenedUi => 'Page opened';

  @override
  String get systemActionsResultUnknown => 'Outcome unknown';

  @override
  String get systemActionsNotSupported => 'Not supported';

  @override
  String get systemActionsNotRun => 'Didn\'t run';

  @override
  String get systemActionsResultOpened => 'Page opened; couldn’t verify whether the action was completed there.';

  @override
  String get systemActionsResultContinued =>
      'You tapped “Continue”—this only records your confirmation, not completion in another app.';

  @override
  String get systemActionsResultNotified => 'The notification was sent. Whether you saw it isn\'t known.';

  @override
  String get systemActionsResultReminder =>
      'Handed to system reminders—the system will trigger it without starting the engine.';

  @override
  String get systemActionsResultClipboard => 'The text is on the clipboard.';

  @override
  String get systemActionsResultUnknownDetail =>
      'The system call may have run with an unknown result. It won’t auto-retry—please check the actual state.';

  @override
  String get systemActionsResultUnsupported => 'HarmonyOS doesn\'t support this action. Nothing ran.';

  @override
  String get systemActionsResultOffScreen => 'DSH Go wasn\'t on screen. Nothing ran.';

  @override
  String get systemActionsResultUnavailable =>
      'System actions are off or unreachable, so nothing ran. Check Settings → System actions.';

  @override
  String get systemActionsResultStopped => 'Stopped.';

  @override
  String get systemActionsResultTimeout => 'Timed out with no outcome.';

  @override
  String get systemActionsResultNotRun => 'Nothing ran.';

  @override
  String get viewArtifactImageFailed => 'Can’t display this image';

  @override
  String get webSwitchToWeb => 'Switch to Web';

  @override
  String get ocMainChats => 'Main chats';

  @override
  String get ocLanguage => 'Language';

  @override
  String get ocLicenses => 'Open-source licences';
}
