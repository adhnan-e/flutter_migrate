import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import '../../core/edit.dart';
import '../../core/rule.dart';
import '../../analysis/type_helpers.dart';

class Clr004Value extends MigrationRule {
  @override
  String get id => 'CLR-004';

  @override
  String get description => 'Change .value to .toARGB32()';

  @override
  EditKind get defaultKind => EditKind.interactive;

  @override
  List<Edit> collectEdits(ResolvedUnitResult unit) {
    final visitor = _Visitor(id, defaultKind);
    unit.unit.accept(visitor);
    return visitor.edits;
  }
}

class _Visitor extends RecursiveAstVisitor<void> {
  final String ruleId;
  final EditKind kind;
  final List<Edit> edits = [];

  _Visitor(this.ruleId, this.kind);

  @override
  void visitPropertyAccess(PropertyAccess node) {
    super.visitPropertyAccess(node);
    _check(node, node.propertyName, node.realTarget);
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    super.visitPrefixedIdentifier(node);
    _check(node, node.identifier, node.prefix);
  }

  void _check(Expression node, SimpleIdentifier propertyName, Expression? target) {
    if (propertyName.name == 'value') {
      if (target != null) {
        final type = target.staticType;
        if (TypeHelpers.isFlutterColor(type)) {
          edits.add(Edit(
            offset: propertyName.offset,
            length: propertyName.length,
            replacement: 'toARGB32()',
            ruleId: ruleId,
            kind: kind,
          ));
        }
      }
    }
  }
}
