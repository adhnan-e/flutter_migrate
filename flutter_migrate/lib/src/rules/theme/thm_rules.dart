import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import '../../core/edit.dart';
import '../../core/rule.dart';
import '../../analysis/type_helpers.dart';

class Thm001AccentColor extends MigrationRule {
  @override
  String get id => 'THM-001';
  @override
  String get description => 'Change ThemeData.accentColor to ColorScheme.secondary';
  @override
  EditKind get defaultKind => EditKind.interactive;
  @override
  List<Edit> collectEdits(ResolvedUnitResult unit) {
    final visitor = _ThemeVisitor(id, defaultKind, 'accentColor', 'colorScheme.secondary', isThemeData: true);
    unit.unit.accept(visitor);
    return visitor.edits;
  }
}

class Thm002Background extends MigrationRule {
  @override
  String get id => 'THM-002';
  @override
  String get description => 'Change ColorScheme.background to ColorScheme.surface';
  @override
  EditKind get defaultKind => EditKind.auto;
  @override
  List<Edit> collectEdits(ResolvedUnitResult unit) {
    final visitor = _ThemeVisitor(id, defaultKind, 'background', 'surface', isColorScheme: true);
    unit.unit.accept(visitor);
    return visitor.edits;
  }
}

class Thm003OnBackground extends MigrationRule {
  @override
  String get id => 'THM-003';
  @override
  String get description => 'Change ColorScheme.onBackground to ColorScheme.onSurface';
  @override
  EditKind get defaultKind => EditKind.auto;
  @override
  List<Edit> collectEdits(ResolvedUnitResult unit) {
    final visitor = _ThemeVisitor(id, defaultKind, 'onBackground', 'onSurface', isColorScheme: true);
    unit.unit.accept(visitor);
    return visitor.edits;
  }
}

class Thm004BackgroundColor extends MigrationRule {
  @override
  String get id => 'THM-004';
  @override
  String get description => 'Change ThemeData.backgroundColor to colorScheme.surface';
  @override
  EditKind get defaultKind => EditKind.interactive;
  @override
  List<Edit> collectEdits(ResolvedUnitResult unit) {
    final visitor = _ThemeVisitor(id, defaultKind, 'backgroundColor', 'colorScheme.surface', isThemeData: true);
    unit.unit.accept(visitor);
    return visitor.edits;
  }
}

class _ThemeVisitor extends RecursiveAstVisitor<void> {
  final String ruleId;
  final EditKind kind;
  final String oldName;
  final String newName;
  final bool isThemeData;
  final bool isColorScheme;
  final List<Edit> edits = [];

  _ThemeVisitor(this.ruleId, this.kind, this.oldName, this.newName, {this.isThemeData = false, this.isColorScheme = false});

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
      bool match = false;
      if (isThemeData && TypeHelpers.isThemeData(type)) match = true;
      if (isColorScheme && TypeHelpers.isColorScheme(type)) match = true;

      if (match) {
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
