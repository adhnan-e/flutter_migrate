import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import '../../core/edit.dart';
import '../../core/rule.dart';
import '../../analysis/type_helpers.dart';

class TxtRenameRule extends MigrationRule {
  @override
  final String id;
  @override
  final String description;
  final String oldName;
  final String newName;

  TxtRenameRule(this.id, this.oldName, this.newName)
      : description = 'Rename TextTheme.$oldName to .$newName';

  @override
  EditKind get defaultKind => EditKind.auto;

  @override
  List<Edit> collectEdits(ResolvedUnitResult unit) {
    final visitor = _Visitor(id, defaultKind, oldName, newName);
    unit.unit.accept(visitor);
    return visitor.edits;
  }
}

class _Visitor extends RecursiveAstVisitor<void> {
  final String ruleId;
  final EditKind kind;
  final String oldName;
  final String newName;
  final List<Edit> edits = [];

  _Visitor(this.ruleId, this.kind, this.oldName, this.newName);

  @override
  void visitPropertyAccess(PropertyAccess node) {
    super.visitPropertyAccess(node);
    _check(node.propertyName, node.realTarget);
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    super.visitPrefixedIdentifier(node);
    _check(node.identifier, node.prefix);
  }

  void _check(SimpleIdentifier propertyName, Expression? target) {
    if (propertyName.name == oldName && target != null) {
      final type = target.staticType;
      if (TypeHelpers.isTextTheme(type)) {
        edits.add(Edit(
          offset: propertyName.offset,
          length: propertyName.length,
          replacement: newName,
          ruleId: ruleId,
          kind: kind,
        ));
      }
    }
  }
}

List<MigrationRule> getTextThemeRules() => [
  TxtRenameRule('TXT-001', 'headline6', 'titleLarge'),
  TxtRenameRule('TXT-002', 'headline5', 'headlineSmall'),
  TxtRenameRule('TXT-003', 'bodyText1', 'bodyLarge'),
  TxtRenameRule('TXT-004', 'bodyText2', 'bodyMedium'),
  TxtRenameRule('TXT-005', 'subtitle1', 'titleMedium'),
  TxtRenameRule('TXT-006', 'caption', 'bodySmall'),
  TxtRenameRule('TXT-007', 'overline', 'labelSmall'),
];
