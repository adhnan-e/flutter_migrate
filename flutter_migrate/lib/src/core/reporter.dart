import 'dart:convert';
import 'dart:io';
import 'package:ansi_styles/ansi_styles.dart';
import 'edit.dart';

class MigrationReport {
  final List<FileResult> fileResults;
  final int totalFilesScanned;

  MigrationReport({required this.fileResults, required this.totalFilesScanned});

  Map<String, dynamic> toJson() => {
    'totalFilesScanned': totalFilesScanned,
    'filesWithChanges': fileResults.length,
    'results': fileResults.map((r) => r.toJson()).toList(),
  };
}

class FileResult {
  final String path;
  final List<Edit> edits;

  FileResult({required this.path, required this.edits});

  Map<String, dynamic> toJson() => {
    'path': path,
    'edits': edits.map((e) => {
      'ruleId': e.ruleId,
      'offset': e.offset,
      'length': e.length,
      'replacement': e.replacement,
      'kind': e.kind.name,
    }).toList(),
  };
}

class MigrationReporter {
  void report(MigrationReport report, {bool dryRun = true}) {
    print('${AnsiStyles.bold('flutter_migrate v0.1.0')}  •  Analyzing ${report.totalFilesScanned} files...\n');

    int autoEdits = 0;
    int flagged = 0;
    Set<String> rulesApplied = {};

    for (final result in report.fileResults) {
      print(AnsiStyles.blue(result.path));
      for (final edit in result.edits) {
        final prefix = edit.kind == EditKind.auto ? '~' : (edit.kind == EditKind.interactive ? '?' : '!');
        print('  $prefix [${edit.ruleId}]  at ${edit.offset}: ${edit.replacement}');

        if (edit.kind == EditKind.auto) autoEdits++;
        if (edit.kind == EditKind.flag) flagged++;
        rulesApplied.add(edit.ruleId);
      }
      print('');
    }

    print('─────────────────────────────────────────');
    print('  Files scanned:       ${report.totalFilesScanned}');
    print('  Files with changes:   ${report.fileResults.length}');
    print('  Auto edits:          $autoEdits');
    print('  Flagged (TODOs):       $flagged');
    print('  Rules applied:        ${rulesApplied.length}\n');

    if (dryRun) {
      print(AnsiStyles.yellow('Dry run — no files written. Run with --apply to commit.'));
    } else {
      print(AnsiStyles.green('Migration complete. Files updated.'));
    }
  }

  void writeJsonReport(MigrationReport report, String outputPath) {
    final file = File(outputPath);
    file.writeAsStringSync(jsonEncode(report.toJson()));
  }
}
