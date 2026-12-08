import 'package:flutter/services.dart';
import 'package:digital_filipino_storybook/core/theme/app_theme.dart';

/// Load the bundled typefaces so layout tests use their actual glyph metrics.
Future<void> loadAppFonts() async {
  for (final entry in {
    AppTheme.headingFont: [
      'assets/fonts/baloo2/Baloo2-Regular.ttf',
      'assets/fonts/baloo2/Baloo2-Medium.ttf',
      'assets/fonts/baloo2/Baloo2-SemiBold.ttf',
      'assets/fonts/baloo2/Baloo2-Bold.ttf',
      'assets/fonts/baloo2/Baloo2-ExtraBold.ttf',
    ],
    AppTheme.readingFont: [
      'assets/fonts/andika/Andika-Regular.ttf',
      'assets/fonts/andika/Andika-Bold.ttf',
      'assets/fonts/andika/Andika-Italic.ttf',
      'assets/fonts/andika/Andika-BoldItalic.ttf',
    ],
  }.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
}
