# Bundled typography

- **Baloo 2**: headings, story titles, navigation labels, and buttons. Static
  weights 400, 500, 600, 700, and 800 come from
  [Ek Type's 1.640 release](https://github.com/EkType/Baloo2/releases/tag/1.640).
- **Andika**: story text, descriptions, and other reading content. Regular,
  bold, italic, and bold italic files come from the
  [Google Fonts distribution](https://github.com/google/fonts/tree/main/ofl/andika).
  [SIL's project page](https://software.sil.org/andika/) explains its literacy design.

Retrieved on 2026-10-12. The original font files are unmodified. Both families
use the SIL Open Font License 1.1; their `OFL.txt` files are included in the
Flutter asset bundle and registered with Flutter's license registry at startup.

The app loads these fonts from its local bundle and does not fetch them at
runtime. Family aliases and the shared type scale are defined in
`lib/core/theme/app_theme.dart` and declared in `pubspec.yaml`.
