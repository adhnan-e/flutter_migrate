import 'dart:io';
import 'package:dart_style/dart_style.dart';
import 'package:path/path.dart' as p;
import 'edit.dart';

class FileWriter {
  final DartFormatter _formatter = DartFormatter();

  Future<void> writeEdits(String filePath, String content, List<Edit> edits, {bool backup = false}) async {
    if (edits.isEmpty) return;

    if (backup) {
      final backupDir = Directory('.flutter_migrate_backup');
      if (!backupDir.existsSync()) backupDir.createSync();
      final relativePath = p.relative(filePath, from: Directory.current.path);
      final backupPath = p.join(backupDir.path, relativePath);
      final backupFile = File(backupPath);
      if (!backupFile.parent.existsSync()) backupFile.parent.createSync(recursive: true);
      await File(filePath).copy(backupPath);
    }

    String newContent = content;
    // Edits must be sorted in reverse order (ConflictResolver already does this)
    for (final edit in edits) {
      newContent = newContent.replaceRange(edit.offset, edit.offset + edit.length, edit.replacement);
    }

    try {
      newContent = _formatter.format(newContent);
    } catch (e) {
      // If formatting fails, we still write the unformatted content or handle error
      print('Warning: dart_style failed for $filePath: $e');
    }

    final tempFile = File('$filePath.tmp');
    await tempFile.writeAsString(newContent);
    await tempFile.rename(filePath);
  }
}
