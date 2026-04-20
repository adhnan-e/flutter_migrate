import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import '../../core/edit.dart';
import '../../core/rule.dart';
import '../../analysis/type_helpers.dart';

class Clr001WithOpacity extends MigrationRule {
  @override
  String get id => 'CLR-001';

  @override
  String get description => 'Change .withOpacity(x) to .withValues(alpha: x)';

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
  void visitMethodInvocation(MethodInvocation node) {
    super.visitMethodInvocation(node);

    if (node.methodName.name == 'withOpacity' && node.argumentList.arguments.length == 1) {
      final target = node.realTarget;
      if (target != null) {
        final type = target.staticType;
        if (TypeHelpers.isFlutterColor(type)) {
          final arg = node.argumentList.arguments.first;
          edits.add(Edit(
            offset: node.methodName.offset,
            length: node.end - node.methodName.offset,
            replacement: 'withValues(alpha: ${arg.toSource()})',
            ruleId: ruleId,
            kind: kind,
          ));
        }
      }
    }
  }
}
