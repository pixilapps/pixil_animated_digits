## 0.1.1

- Add repository link.

## 0.1.0

- Initial release, derived from [animated_digit](https://pub.dev/packages/animated_digit) 3.x.
- Odometer engine: digits roll up or down with the value, gained/lost digits grow or shrink into place, slots ease to each glyph's real width.
- Inherits `DefaultTextStyle` and text scaling; at rest renders a plain `Text`.
- One semantics label for the whole number.
- No `dart:io` dependency, so it runs on web too.
