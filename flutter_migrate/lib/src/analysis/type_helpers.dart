import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/dart/element/element.dart';

class TypeHelpers {
  static bool isFlutterColor(DartType? type) {
    if (type == null) return false;
    return _isType(type, 'Color', 'dart:ui') || _isType(type, 'Color', 'package:flutter/src/painting/colors.dart');
  }

  static bool isThemeData(DartType? type) {
    if (type == null) return false;
    return _isType(type, 'ThemeData', 'package:flutter/src/material/theme_data.dart');
  }

  static bool isColorScheme(DartType? type) {
    if (type == null) return false;
    return _isType(type, 'ColorScheme', 'package:flutter/src/material/color_scheme.dart');
  }

  static bool isTextTheme(DartType? type) {
    if (type == null) return false;
    return _isType(type, 'TextTheme', 'package:flutter/src/material/text_theme.dart');
  }

  static bool isWidget(DartType? type) {
    if (type == null) return false;
    final element = type.element;
    if (element is ClassElement) {
      // Check if it extends Widget
      return _extendsType(element, 'Widget', 'package:flutter/src/widgets/framework.dart');
    }
    return false;
  }

  static bool _isType(DartType type, String name, String uri) {
    final element = type.element;
    if (element == null) return false;
    if (element.name != name) return false;

    // Check the library URI
    final libraryUri = element.library?.source.uri.toString();
    return libraryUri == uri;
  }

  static bool _extendsType(ClassElement element, String name, String uri) {
    if (element.name == name && element.library.source.uri.toString() == uri) {
      return true;
    }
    for (final supertype in element.allSupertypes) {
      if (supertype.element.name == name && supertype.element.library.source.uri.toString() == uri) {
        return true;
      }
    }
    return false;
  }
}
