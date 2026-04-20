import 'edit.dart';

class ConflictResolver {
  /// Sorts edits in reverse offset order and removes overlapping edits.
  /// If two edits overlap, the one with the higher precedence (or just the first one) is kept.
  static List<Edit> resolve(List<Edit> edits) {
    if (edits.isEmpty) return [];

    // Sort by offset descending. If offsets are equal, sort by length descending.
    final sortedEdits = List<Edit>.from(edits)
      ..sort((a, b) {
        if (a.offset != b.offset) {
          return b.offset.compareTo(a.offset);
        }
        return b.length.compareTo(a.length);
      });

    final resolved = <Edit>[];
    int lastOffset = -1;

    for (final edit in sortedEdits) {
      if (lastOffset == -1 || edit.offset + edit.length <= lastOffset) {
        resolved.add(edit);
        lastOffset = edit.offset;
      } else {
        // Overlap detected. For now, we just skip the overlapping edit.
        // In a more complex version, we might want to report this.
      }
    }

    return resolved;
  }
}
