abstract final class BitcrFonts {
  static const String _package = 'packages/bitcr_ui';

  static const String family = '$_package/Geist';
  static const String mono = '$_package/GeistMono';

  /// Families to try when [mono] lacks a glyph; `monospace` is the platform's
  /// (and on the web, the browser's) generic fixed-width face.
  static const List<String> monoFallback = ['monospace'];
  static const String handwriting = '$_package/DeliciousHandrawn';
  static const String thin = '$_package/fonts/Geist-Thin.ttf';
  static const String extraLight = '$_package/fonts/Geist-ExtraLight.ttf';
  static const String light = '$_package/fonts/Geist-Light.ttf';
  static const String regular = '$_package/fonts/Geist-Regular.ttf';
  static const String medium = '$_package/fonts/Geist-Medium.ttf';
  static const String semiBold = '$_package/fonts/Geist-SemiBold.ttf';
  static const String bold = '$_package/fonts/Geist-Bold.ttf';
  static const String extraBold = '$_package/fonts/Geist-ExtraBold.ttf';
  static const String black = '$_package/fonts/Geist-Black.ttf';
  static const String handwritingRegular =
      '$_package/fonts/DeliciousHandrawn-Regular.ttf';
}
