// 引用追问. DSH has no quote in a prompt (the official composer sends text,
// attachments and `@` references only), so a quote travels as a Markdown
// blockquote in front of the message — what the model reads as "about this
// passage". The bubble shows it as a quote again ([splitQuote]).

final _quoteLine = RegExp(r'^ {0,3}> ?');

/// A message split into the blockquote it opens with and the rest; [quote]
/// is null when it does not open with one.
({String? quote, String body}) splitQuote(String text) {
  if (!_quoteLine.hasMatch(text)) return (quote: null, body: text);
  final lines = text.replaceAll('\r\n', '\n').split('\n');
  var i = 0;
  final quoted = <String>[];
  while (i < lines.length && _quoteLine.hasMatch(lines[i])) {
    quoted.add(lines[i].replaceFirst(_quoteLine, ''));
    i++;
  }
  final quote = quoted.join('\n').trim();
  if (quote.isEmpty) return (quote: null, body: text);
  // The block ends at a blank line or the first unquoted one.
  while (i < lines.length && lines[i].trim().isEmpty) {
    i++;
  }
  return (quote: quote, body: lines.skip(i).join('\n').trimRight());
}

/// [quote] on one line for the chip and the bubble: Markdown marks (emphasis,
/// code ticks, heading and list marks, nested `>`) dropped, whitespace
/// folded.
String quoteLine(String quote) => quote
    .replaceAll(RegExp(r'^\s{0,3}(#{1,6}|>+|[-*+]|\d+[.)])\s+', multiLine: true), '')
    .replaceAll(RegExp(r'\*\*|__|`+|~~'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
