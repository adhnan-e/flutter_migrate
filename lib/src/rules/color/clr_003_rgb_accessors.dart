import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import '../../core/edit.dart';
import '../../core/rule.dart';
import '../../analysis/type_helpers.dart';

class Clr003RgbAccessors extends MigrationRule {
  @override
  String get id => 'CLR-003';

  @override
  String get description => 'Change .red, .green, .blue to .r, .g, .b';

  @override
  EditKind get defaultKind => EditKind.auto;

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
    final name = propertyName.name;
    if (name == 'red' || name == 'green' || name == 'blue') {
      if (target != null) {
        final type = target.staticType;
        if (TypeHelpers.isFlutterColor(type)) {
          final replacement = name == 'red' ? 'r' : (name == 'green' ? 'g' : 'b');
          edits.add(Edit(
            offset: propertyName.offset,
            length: propertyName.length,
            replacement: replacement,
            ruleId: ruleId,
            kind: kind,
          ));
        }
      }
    }
  }
}
