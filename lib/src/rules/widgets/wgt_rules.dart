import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import '../../core/edit.dart';
import '../../core/rule.dart';

class Wgt003OutlineButton extends MigrationRule {
  @override
  String get id => 'WGT-003';
  @override
  String get description => 'Rename OutlineButton to OutlinedButton';
  @override
  EditKind get defaultKind => EditKind.auto;
  @override
  List<Edit> collectEdits(ResolvedUnitResult unit) {
    final visitor = _SimpleRenameVisitor(id, defaultKind, 'OutlineButton', 'OutlinedButton');
    unit.unit.accept(visitor);
    return visitor.edits;
  }
}

class Wgt001RaisedButton extends MigrationRule {
  @override
  String get id => 'WGT-001';
  @override
  String get description => 'Rename RaisedButton to ElevatedButton';
  @override
  EditKind get defaultKind => EditKind.interactive;
  @override
  List<Edit> collectEdits(ResolvedUnitResult unit) {
    final visitor = _SimpleRenameVisitor(id, defaultKind, 'RaisedButton', 'ElevatedButton');
    unit.unit.accept(visitor);
    return visitor.edits;
  }
}

class Wgt002FlatButton extends MigrationRule {
  @override
  String get id => 'WGT-002';
  @override
  String get description => 'Rename FlatButton to TextButton';
  @override
  EditKind get defaultKind => EditKind.interactive;
  @override
  List<Edit> collectEdits(ResolvedUnitResult unit) {
    final visitor = _SimpleRenameVisitor(id, defaultKind, 'FlatButton', 'TextButton');
    unit.unit.accept(visitor);
    return visitor.edits;
  }
}

class Wgt005WillPopScope extends MigrationRule {
  @override
  String get id => 'WGT-005';
  @override
  String get description => 'Rename WillPopScope to PopScope';
  @override
  EditKind get defaultKind => EditKind.interactive;
  @override
  List<Edit> collectEdits(ResolvedUnitResult unit) {
    final visitor = _SimpleRenameVisitor(id, defaultKind, 'WillPopScope', 'PopScope');
    unit.unit.accept(visitor);
    return visitor.edits;
  }
}

class _SimpleRenameVisitor extends RecursiveAstVisitor<void> {
  final String ruleId;
  final EditKind kind;
  final String oldName;
  final String newName;
  final List<Edit> edits = [];

  _SimpleRenameVisitor(this.ruleId, this.kind, this.oldName, this.newName);

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    super.visitSimpleIdentifier(node);
    if (node.name == oldName) {
      // Check if it's a type name (constructor or type annotation)
      // For simplicity, we assume if it matches the name it's likely the widget.
      // A more robust check would use TypeHelpers.isWidget, but widgets are often identified by their class name.
      edits.add(Edit(
        offset: node.offset,
        length: node.length,
        replacement: newName,
        ruleId: ruleId,
        kind: kind,
      ));
    }
  }
}
