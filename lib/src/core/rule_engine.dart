import 'package:analyzer/dart/analysis/results.dart';
import 'rule.dart';
import 'edit.dart';
import 'conflict_resolver.dart';

class RuleEngine {
  final List<MigrationRule> rules;

  RuleEngine(this.rules);

  List<Edit> run(ResolvedUnitResult unit) {
    final allEdits = <Edit>[];
    for (final rule in rules) {
      try {
        final edits = rule.collectEdits(unit);
        allEdits.addAll(edits);
      } catch (e) {
        // Log or handle error
        print('Error running rule ${rule.id} on ${unit.path}: $e');
      }
    }

    return ConflictResolver.resolve(allEdits);
  }
}
