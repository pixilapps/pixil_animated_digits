# pixil_animated_digits

An odometer-style number widget: when the value changes, each digit rolls forward to its new value.

## Usage

```dart
import 'package:pixil_animated_digits/pixil_animated_digits.dart';

AnimatedDigitWidget(
  value: price,                 // num, negatives get an animated "-"
  digitHeight: 28,              // cell height, at least the text's line height
  textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
  enableSeparator: true,        // 12,345
  fractionDigits: 2,            // 12,345.00
  currency: 'USD',
  duration: const Duration(milliseconds: 800),
)
```

| Parameter | Default | |
|---|---|---|
| `value` | required | Number to show |
| `digitHeight` | required | Height of one digit cell and the scroll step |
| `textStyle` | `fontSize: 22`, black | |
| `prefix` / `currency` / `suffix` | `null` | Static text around the number |
| `fractionDigits` | `0` | Decimals shown, truncated not rounded |
| `enableSeparator` / `separateSymbol` / `separateLength` | `false` / `,` / `3` | Thousands grouping |
| `decimalSeparator` | `.` | |
| `curve` / `duration` | `easeInOut` / 300 ms | |

Digits roll when the formatted length stays the same. When the length changes (99 → 100), the row rebuilds without animating.

## Credits

Derived from [animated_digit](https://github.com/mingsnx/animated_digit) by mingsnx (MIT).
