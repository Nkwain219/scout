class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;
}

class AppRadius {
  AppRadius._();

  static const double small = 8.0;
  static const double medium = 12.0;
  static const double large = 16.0;
  static const double xlarge = 20.0;
  static const double card = 12.0;
  static const double button = 10.0;
  static const double chip = 20.0;
  static const double circle = 100.0;
}

class AppShadows {
  AppShadows._();

  static const List<dynamic> small = [
    _BoxShadowData(
      color: 0x0A000000,
      blurRadius: 8,
      offsetX: 0,
      offsetY: 2,
      spreadRadius: 0,
    ),
  ];

  static const List<dynamic> medium = [
    _BoxShadowData(
      color: 0x14000000,
      blurRadius: 16,
      offsetX: 0,
      offsetY: 4,
      spreadRadius: 0,
    ),
  ];

  static const List<dynamic> large = [
    _BoxShadowData(
      color: 0x1F000000,
      blurRadius: 24,
      offsetX: 0,
      offsetY: 8,
      spreadRadius: 0,
    ),
  ];
}

class _BoxShadowData {
  final int color;
  final double blurRadius;
  final double offsetX;
  final double offsetY;
  final double spreadRadius;

  const _BoxShadowData({
    required this.color,
    required this.blurRadius,
    required this.offsetX,
    required this.offsetY,
    required this.spreadRadius,
  });
}
