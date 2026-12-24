/// Where one tool call stands.
enum ToolStatus {
  /// Arguments are still streaming from the model.
  streaming,

  /// Dispatched, no result yet.
  running,

  /// Waiting for somebody to approve it.
  awaitingApproval,
  succeeded,
  failed,

  /// The approval was rejected or cancelled.
  denied,

  /// The turn ended before a result arrived.
  cancelled,
}

/// One tool call as the chat draws it, whatever shape the Gateway sent it in.
final class ToolChatItem {
  const ToolChatItem({
    required this.callId,
    required this.name,
    required this.arguments,
    required this.status,
    this.resultText = '',
    this.failure,
    this.meta,
  });

  final String callId;
  final String name;

  /// Raw JSON arguments (possibly partial while [status] is streaming).
  final String arguments;
  final ToolStatus status;
  final String resultText;

  /// Why it failed, in one line; null unless [status] is failed.
  final String? failure;

  /// Structured result data (edit hunks, read windows), when there is any.
  final Object? meta;

  String get key => 't$callId';
}
