import 'dart:ui';

void main() {
  final color = Color(0xFFFF0000);
  final faded = color.withValues(alpha: 0.5);
  final r = color.r;
  final val = color.toARGB32();
}

class MyColor {
  void withOpacity(double x) {}
}

void testFalsePositive() {
  final my = MyColor();
  my.withOpacity(0.5); // Should NOT be changed
}
