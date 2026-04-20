library flutter_migrate;

import 'dart:io';
import 'package:glob/glob.dart';
import 'package:glob/list_local_fs.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:path/path.dart' as p;
import 'src/analysis/context_builder.dart';
import 'src/core/rule_engine.dart';
import 'src/core/edit.dart';
import 'src/core/rule.dart';
import 'src/core/file_writer.dart';
import 'src/core/reporter.dart' as reporter;

export 'src/core/rule.dart';
export 'src/core/edit.dart';
export 'src/rules/all.dart';

enum RunMode { dryRun, apply }

class MigrationRunner {
  final String projectPath;
  final List<MigrationRule> rules;
  final RunMode mode;
  final bool backup;

  MigrationRunner({
    required this.projectPath,
    required this.rules,
    this.mode = RunMode.dryRun,
    this.backup = false,
  });

  Future<reporter.MigrationReport> run() async {
    final builder = AnalysisContextBuilder(projectPath);
    final collection = builder.createCollection();
    final engine = RuleEngine(rules);
    final writer = FileWriter();

    final absoluteProjectPath = p.canonicalize(projectPath);
    final fileResults = <reporter.FileResult>[];
    int totalFiles = 0;

    for (final context in collection.contexts) {
      final analyzedFiles = context.contextRoot.analyzedFiles().where((filePath) {
        return filePath.endsWith('.dart') &&
               p.isWithin(absoluteProjectPath, filePath) &&
               p.split(p.relative(filePath, from: absoluteProjectPath)).contains('lib');
      }).toList();

      totalFiles += analyzedFiles.length;

      for (final filePath in analyzedFiles) {
        if (filePath.endsWith('.g.dart') ||
            filePath.endsWith('.freezed.dart') ||
            filePath.endsWith('.mocks.dart')) continue;

        final result = await context.currentSession.getResolvedUnit(filePath);
        if (result is! ResolvedUnitResult) continue;

        final edits = engine.run(result);
        if (edits.isNotEmpty) {
          fileResults.add(reporter.FileResult(path: filePath, edits: edits));
          if (mode == RunMode.apply) {
            await writer.writeEdits(filePath, result.content, edits, backup: backup);
          }
        }
      }
    }

    return reporter.MigrationReport(fileResults: fileResults, totalFilesScanned: totalFiles);
  }
}
