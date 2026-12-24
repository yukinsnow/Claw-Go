// The `@` reference grammar on the app side: which spans of a draft or a sent
// message are references, and what they show. The wire format itself (what
// the official clients write) lives in dsh_client's `references_api.dart`.

/// What a reference points at.
enum MentionKind { file, folder, session }

/// One reference span `[start, end)` of a text, and how it reads.
class MentionToken {
  const MentionToken({required this.start, required this.end, required this.kind, required this.label});

  /// The token for [raw] placed at [start]; null when [raw] is not a
  /// reference.
  static MentionToken? fromRaw(String raw, int start) {
    final session = sessionMentionPattern.matchAsPrefix(raw);
    if (session != null && session.end == raw.length) {
      return MentionToken(
        start: start,
        end: start + raw.length,
        kind: MentionKind.session,
        label: unescapeMentionLabel(session[1]!),
      );
    }
    if (raw.length < 2 || !raw.startsWith('@')) return null;
    final quoted = raw.startsWith('@"');
    var path = raw.substring(quoted ? 2 : 1);
    if (quoted && path.endsWith('"')) path = path.substring(0, path.length - 1);
    if (path.isEmpty) return null;
    final folder = path.endsWith('/');
    final segments = path.split(RegExp(r'[\\/]')).where((s) => s.isNotEmpty);
    final name = segments.isEmpty ? path : segments.last;
    return MentionToken(
      start: start,
      end: start + raw.length,
      kind: folder ? MentionKind.folder : MentionKind.file,
      label: folder ? '$name/' : name,
    );
  }

  final int start;
  final int end;
  final MentionKind kind;

  /// What the chip shows: the file name, `folder/`, or the conversation title.
  final String label;

  int get length => end - start;

  MentionToken shifted(int delta) =>
      delta == 0 ? this : MentionToken(start: start + delta, end: end + delta, kind: kind, label: label);

  @override
  bool operator ==(Object other) =>
      other is MentionToken && other.start == start && other.end == end && other.kind == kind && other.label == label;

  @override
  int get hashCode => Object.hash(start, end, kind, label);

  @override
  String toString() => 'MentionToken($kind "$label" $start..$end)';
}

/// Session labels this app has seen in canonical mentions or in the picker.
///
/// The Host stores a sent conversation reference as plain `@label`, so a
/// sent bubble recognises one by its label (the official client reads the
/// same facts from its session list). Plain memory: it only adds.
abstract final class MentionLabels {
  static final Set<String> _labels = {};

  static Iterable<String> get all => _labels;

  static void add(String label) {
    final trimmed = label.trim();
    if (trimmed.isNotEmpty) _labels.add(trimmed);
  }

  static void addAll(Iterable<String> labels) => labels.forEach(add);
}

final RegExp _pathToken = RegExp(r'(?<!\S)(@"[^"\n]+"|@"[^"\n]*/(?=\s|$)|@[^\s"]+)');

final RegExp _trailingPunctuation = RegExp(r'[.,;:!?，。；：！？、）)]+$');

/// References in a sent message, for the bubble.
///
/// - canonical conversation mentions (`@[标题](dsh-session:…)`);
/// - `@label` for a conversation label in [labels] (longest wins);
/// - quoted paths, and bare `@path` tokens that look like a path (a slash, a
///   dot inside the name, or `~`) — a lone `@word` stays text;
/// - trailing punctuation is not part of a bare path.
List<MentionToken> parseMessageMentions(String text, {Iterable<String> labels = const []}) {
  if (!text.contains('@')) return const [];
  final tokens = <MentionToken>[];
  for (final m in sessionMentionPattern.allMatches(text)) {
    tokens.add(MentionToken(start: m.start, end: m.end, kind: MentionKind.session, label: unescapeMentionLabel(m[1]!)));
  }
  bool free(int start, int end) => !tokens.any((t) => t.start < end && start < t.end);

  final known = labels.where((l) => l.isNotEmpty).toList()..sort((a, b) => b.length.compareTo(a.length));
  if (known.isNotEmpty) {
    for (var at = text.indexOf('@'); at >= 0; at = text.indexOf('@', at + 1)) {
      if (at > 0 && !_isSpace(text.codeUnitAt(at - 1))) continue;
      for (final label in known) {
        if (!text.startsWith(label, at + 1)) continue;
        final end = at + 1 + label.length;
        // A label ends at a word boundary, not halfway through a word.
        if (end < text.length && !_isBoundary(text.codeUnitAt(end))) continue;
        if (free(at, end)) {
          tokens.add(MentionToken(start: at, end: end, kind: MentionKind.session, label: label));
        }
        break;
      }
    }
  }

  for (final m in _pathToken.allMatches(text)) {
    var raw = m[0]!;
    if (!raw.startsWith('@"')) {
      raw = raw.replaceFirst(_trailingPunctuation, '');
      if (!_looksLikePath(raw.substring(1))) continue;
    }
    if (raw.length < 2 || !free(m.start, m.start + raw.length)) continue;
    final token = MentionToken.fromRaw(raw, m.start);
    if (token != null) tokens.add(token);
  }
  tokens.sort((a, b) => a.start.compareTo(b.start));
  return tokens;
}

bool _looksLikePath(String path) {
  if (path.isEmpty) return false;
  if (path.contains('/') || path.startsWith('~')) return true;
  // `README.md`, `main.dart`: a dot inside, followed by a letter or digit.
  return RegExp(r'^[^.]+\.[A-Za-z0-9]').hasMatch(path) || RegExp(r'^\.[A-Za-z0-9]').hasMatch(path);
}

bool _isSpace(int unit) => unit == 0x20 || unit == 0x0A || unit == 0x09 || unit == 0x0D || unit == 0x3000;

bool _isBoundary(int unit) =>
    // l10n:keep Mention grammar recognizes Chinese and ASCII boundaries.
    _isSpace(unit) || '，。；：！？、,.;:!?)）'.codeUnits.contains(unit);

/// Matches one session mention; group 1 is the escaped label, group 2 the URI.
final RegExp sessionMentionPattern = RegExp(r'@\[((?:\\.|[^\\\]\n])*)\]\((dsh-session:[A-Za-z0-9_-]+)\)');

/// The label of an escaped mention label (`Fix login\] bug` → `Fix login] bug`).
String unescapeMentionLabel(String label) => label.replaceAllMapped(RegExp(r'\\(.)'), (m) => m[1]!);
