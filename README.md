# flutter_migrate

Automated Flutter/Dart Deprecation Migration CLI.

## Installation

```bash
dart pub global activate --source path .
```

## Usage

```bash
# Dry-run
flutter_migrate run --path .

# Apply changes
flutter_migrate run --path . --apply

# Apply specific rules
flutter_migrate run --apply --rules=CLR-001,TXT-001
```

## Rules

- **CLR-001**: .withOpacity(x) -> .withValues(alpha: x)
- **CLR-003**: .red/.green/.blue -> .r/.g/.b
- **CLR-004**: .value -> .toARGB32()
- **THM-001**: ThemeData.accentColor -> ColorScheme.secondary
- **THM-002**: ColorScheme.background -> ColorScheme.surface
- **THM-003**: ColorScheme.onBackground -> ColorScheme.onSurface
- **THM-004**: ThemeData.backgroundColor -> colorScheme.surface
- **TXT-001..007**: TextTheme renames (e.g. headline6 -> titleLarge)
- **WGT-001**: RaisedButton -> ElevatedButton
- **WGT-002**: FlatButton -> TextButton
- **WGT-003**: OutlineButton -> OutlinedButton
- **WGT-005**: WillPopScope -> PopScope
