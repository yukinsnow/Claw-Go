// Tool-group summaries and per-turn file changes.

import '../../l10n/l10n.dart';
import 'tool_view.dart';
import 'tool_item.dart';

/// 工具在摘要里归到哪一类。
enum ToolKind { command, edit, read, search, web, agent, todo, other }

ToolKind toolKindOf(ToolChatItem tool) {
  switch (tool.name) {
    case 'bash' || 'pwsh':
      return ToolKind.command;
    case 'write' || 'edit':
      return ToolKind.edit;
    case 'str_replace_editor':
      return _cachedView(tool).arg('command') == 'view' ? ToolKind.read : ToolKind.edit;
    case 'read' || 'read_image':
      return ToolKind.read;
    case 'grep' || 'glob':
      return ToolKind.search;
    case 'web_fetch' || 'web_search':
      return ToolKind.web;
    case 'subagent' || 'subagent_fork' || 'send_message' || 'interrupt_agent' || 'workflow' || 'ralph':
      return ToolKind.agent;
    case 'todo_write':
      return ToolKind.todo;
    default:
      return ToolKind.other;
  }
}

/// 一组连续工具调用的计数(文件按路径去重)。
class ToolSummary {
  const ToolSummary({
    this.commands = 0,
    this.editedFiles = 0,
    this.readFiles = 0,
    this.searches = 0,
    this.web = 0,
    this.agents = 0,
    this.todos = 0,
    this.other = 0,
    this.failed = 0,
    this.total = 0,
  });

  final int commands;
  final int editedFiles;
  final int readFiles;
  final int searches;
  final int web;
  final int agents;
  final int todos;
  final int other;

  /// 真失败的调用(不含 Android 上"没有沙箱"的第一次拒绝)。
  final int failed;
  final int total;

  /// "执行 3 条命令 · 改了 2 个文件 · 读了 4 个文件"(失败数不在这里)。
  List<String> get segments => [
    if (commands > 0) appL10n.activitySummaryCommands(commands),
    if (editedFiles > 0) appL10n.activitySummaryEditedFiles(editedFiles),
    if (readFiles > 0) appL10n.activitySummaryReadFiles(readFiles),
    if (searches > 0) appL10n.activitySummarySearches(searches),
    if (web > 0) appL10n.activitySummaryWeb(web),
    if (agents > 0) appL10n.activitySummarySubagents(agents),
    if (todos > 0) appL10n.activitySummaryTodo,
    if (other > 0) appL10n.activitySummaryOther(other),
  ];

  String get label {
    final parts = segments;
    return parts.isEmpty ? appL10n.activitySummaryTotal(total) : parts.join(' · ');
  }
}

/// 把一组工具调用数成 [ToolSummary]。
///
/// - 文件类按路径去重(同一文件读三次算"读了 1 个文件");路径还没流完的按调用算;
///   失败 / 被拒 / 被取消的文件调用不算"改了""读了";
/// - 被沙箱拦下、随后带授权重试的那次 bash 不计(它和重试是同一条命令);
/// - 流式中 / 运行中的调用照常计入:摘要描述的是"这一组在做什么"。
ToolSummary summarizeTools(Iterable<ToolChatItem> tools) {
  var commands = 0, searches = 0, web = 0, agents = 0, todos = 0, other = 0;
  var failed = 0, total = 0;
  final edited = <String>{};
  final read = <String>{};
  for (final tool in tools) {
    total++;
    final view = _cachedView(tool);
    if (view.sandboxBlocked) continue;
    if (tool.status == ToolStatus.failed) failed++;
    final fileKey = _normalisePath(view.path) ?? '#${tool.callId}';
    // "改了 / 读了" claim it happened: a failed, refused or abandoned file
    // call shows up in the failure count (or nowhere), not as a file.
    final happened = switch (tool.status) {
      ToolStatus.failed || ToolStatus.denied || ToolStatus.cancelled => false,
      _ => true,
    };
    switch (toolKindOf(tool)) {
      case ToolKind.command:
        commands++;
      case ToolKind.edit:
        if (happened) edited.add(fileKey);
      case ToolKind.read:
        if (happened) read.add(fileKey);
      case ToolKind.search:
        searches++;
      case ToolKind.web:
        web++;
      case ToolKind.agent:
        agents++;
      case ToolKind.todo:
        todos++;
      case ToolKind.other:
        other++;
    }
  }
  return ToolSummary(
    commands: commands,
    editedFiles: edited.length,
    readFiles: read.length,
    searches: searches,
    web: web,
    agents: agents,
    todos: todos,
    other: other,
    failed: failed,
    total: total,
  );
}

String? _normalisePath(String? path) {
  if (path == null) return null;
  var p = path.trim();
  if (p.isEmpty) return null;
  while (p.startsWith('./')) {
    p = p.substring(2);
  }
  return displayPath(p);
}

final _views = <String, ToolView>{};

const _maxCachedViews = 600;

final _itemViews = Expando<ToolView>('toolView');

ToolView _cachedView(ToolChatItem tool) {
  final attached = _itemViews[tool];
  if (attached != null && attached.matches(tool)) return attached;
  final previous = _views.remove(tool.callId);
  final view = ToolView.of(tool, previous);
  _views[tool.callId] = view;
  if (_views.length > _maxCachedViews) _views.remove(_views.keys.first);
  return _itemViews[tool] = view;
}
