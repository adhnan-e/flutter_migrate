import 'dart:io';
import 'package:test/test.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_migrate/flutter_migrate.dart';

void main() {
  group('Golden Tests', () {
    test('CLR-001 Golden', () async {
      final tempDir = Directory.systemTemp.createTempSync('flutter_migrate_golden');
      try {
        final libDir = Directory(p.join(tempDir.path, 'lib'))..createSync();
        final fixturePath = p.join(libDir.path, 'test.dart');

        // Copy before file
        final beforeContent = File('test/golden/color/clr_001_before.dart').readAsStringSync();
        File(fixturePath).writeAsStringSync(beforeContent);

        // Setup pubspec and .dart_tool
        File(p.join(tempDir.path, 'pubspec.yaml')).writeAsStringSync('name: golden_test\nenvironment:\n  sdk: ">=3.0.0 <4.0.0"\ndependencies:\n  flutter:\n    sdk: flutter');

        // Use the existing fixture's package_config to speed up or just assume we have flutter env
        // For the sake of this environment, we'll try to run flutter pub get if possible
        final result = Process.runSync('flutter', ['pub', 'get'], workingDirectory: tempDir.path);

        final runner = MigrationRunner(
          projectPath: tempDir.path,
          rules: [Clr001WithOpacity()],
          mode: RunMode.apply,
        );

        await runner.run();

        final actualContent = File(fixturePath).readAsStringSync();
        final expectedContent = File('test/golden/color/clr_001_after.dart').readAsStringSync();

        expect(actualContent.trim(), equals(expectedContent.trim()));
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    });
  });
}
