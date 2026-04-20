import 'dart:io';
import 'package:args/args.dart';
import 'package:flutter_migrate/flutter_migrate.dart';
import 'package:flutter_migrate/src/core/reporter.dart';

void main(List<String> arguments) async {
  final parser = ArgParser();

  final runCommand = parser.addCommand('run');
  runCommand.addFlag('apply', help: 'Apply all auto-fixable rules', negatable: false);
  runCommand.addOption('rules', help: 'Apply specific rules only (comma separated)');
  runCommand.addOption('skip', help: 'Skip specific rules');
  runCommand.addOption('path', help: 'Target a specific directory', defaultsTo: '.');
  runCommand.addFlag('backup', help: 'Backup originals before writing', negatable: false);
  runCommand.addOption('output', help: 'Output JSON report');

  parser.addCommand('rules');
  parser.addCommand('explain');

  try {
    final results = parser.parse(arguments);

    if (results.command?.name == 'run') {
      await _handleRun(results.command!);
    } else if (results.command?.name == 'rules') {
      _handleRules();
    } else if (results.command?.name == 'explain') {
      _handleExplain(results.command!);
    } else {
      print('Usage: flutter_migrate <command> [arguments]');
      print(parser.usage);
      print('\nCommands:');
      print('  run      Run migration rules');
      print('  rules    List all rules');
      print('  explain  Explain a single rule');
    }
  } catch (e) {
    print('Error: $e');
    exit(1);
  }
}

Future<void> _handleRun(ArgResults options) async {
  final apply = options['apply'] as bool;
  final path = options['path'] as String;
  final backup = options['backup'] as bool;
  final outputJson = options['output'] as String?;

  var rules = DefaultRules.all();

  if (options['rules'] != null) {
    final ruleIds = (options['rules'] as String).split(',');
    rules = rules.where((r) => ruleIds.contains(r.id)).toList();
  }

  if (options['skip'] != null) {
    final skipIds = (options['skip'] as String).split(',');
    rules = rules.where((r) => !skipIds.contains(r.id)).toList();
  }

  final runner = MigrationRunner(
    projectPath: path,
    rules: rules,
    mode: apply ? RunMode.apply : RunMode.dryRun,
    backup: backup,
  );

  final report = await runner.run();
  final reporter = MigrationReporter();
  reporter.report(report, dryRun: !apply);

  if (outputJson != null) {
    reporter.writeJsonReport(report, outputJson);
  }

  if (!apply && report.fileResults.isNotEmpty) {
    exit(1);
  }
}

void _handleRules() {
  final rules = DefaultRules.all();
  print('Available Rules:');
  for (final rule in rules) {
    print('  ${rule.id.padRight(10)} ${rule.description}');
  }
}

void _handleExplain(ArgResults options) {
  if (options.rest.isEmpty) {
    print('Usage: flutter_migrate explain <rule-id>');
    return;
  }
  final ruleId = options.rest.first;
  final rule = DefaultRules.all().firstWhere((r) => r.id == ruleId, orElse: () => throw Exception('Rule not found: $ruleId'));
  print('Rule: ${rule.id}');
  print('Description: ${rule.description}');
  print('Default Mode: ${rule.defaultKind.name}');
}
