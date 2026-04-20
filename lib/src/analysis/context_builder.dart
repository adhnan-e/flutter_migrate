import 'dart:io';
import 'package:analyzer/dart/analysis/analysis_context.dart';
import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:path/path.dart' as p;

class AnalysisContextBuilder {
  final String projectPath;

  AnalysisContextBuilder(this.projectPath);

  AnalysisContextCollection createCollection() {
    final absolutePath = p.canonicalize(projectPath);

    // Check for package_config.json
    final packageConfig = File(p.join(absolutePath, '.dart_tool', 'package_config.json'));
    if (!packageConfig.existsSync()) {
      throw Exception('Error: .dart_tool/package_config.json not found. Run `flutter pub get` first, then retry.');
    }

    return AnalysisContextCollection(
      includedPaths: [absolutePath],
    );
  }
}
