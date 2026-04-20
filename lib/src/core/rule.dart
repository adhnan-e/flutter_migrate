import 'package:analyzer/dart/analysis/results.dart';
import 'edit.dart';

abstract class MigrationRule {
  String get id;
  String get description;
  EditKind get defaultKind;

  /// Visit a resolved compilation unit, return all edits found.
  List<Edit> collectEdits(ResolvedUnitResult unit);
}
