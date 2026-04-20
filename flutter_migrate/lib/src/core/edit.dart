enum EditKind { auto, interactive, flag }

class Edit {
  final int offset;          // character offset in the source file
  final int length;          // number of characters to remove
  final String replacement;  // characters to insert in their place
  final String ruleId;       // e.g. 'CLR-001'
  final EditKind kind;       // auto | interactive | flag
  final String? message;     // Optional message for the edit

  const Edit({
    required this.offset,
    required this.length,
    required this.replacement,
    required this.ruleId,
    this.kind = EditKind.auto,
    this.message,
  });

  @override
  String toString() => 'Edit(ruleId: $ruleId, offset: $offset, length: $length, replacement: $replacement, kind: $kind)';
}
