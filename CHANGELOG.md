## 0.1.0

- Initial release, derived from [animated_digit](https://pub.dev/packages/animated_digit) 3.x.
- Digit cells sized from the font's tabular figures instead of hard-coded per-glyph offsets.
- No `dart:io` dependency, so it runs on web too.
- A digit that starts at 0 now animates on its first change instead of jumping.
