# pixil_animated_digits

An odometer-style number widget. When the value changes, each changed digit rolls (up when it rises, down when it falls), a gained or lost digit grows or shrinks into place, and every slot eases to its new width. At rest it is a plain `Text`.

## Usage

```dart
import 'package:pixil_animated_digits/pixil_animated_digits.dart';

AnimatedDigitWidget(
  value: price,                 // num, negatives get a leading "-"
  textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
  enableSeparator: true,        // 12,345
  fractionDigits: 2,            // 12,345.00
  currency: ' USD',
)
```

| Parameter | Default | |
|---|---|---|
| `value` | required | Number to show |
| `textStyle` | `null` | Merged over `DefaultTextStyle`, like `Text.style` |
| `prefix` / `currency` / `suffix` | `null` | Static text around the number, used as given (add your own spaces) |
| `fractionDigits` | `0` | Decimals shown, truncated not rounded |
| `enableSeparator` / `separateSymbol` / `separateLength` | `false` / `,` / `3` | Thousands grouping |
| `decimalSeparator` | `.` | |
| `curve` / `duration` | `easeInOutCubic` / 800 ms | |

Digits line up by place value (counted from the decimal separator), so 999 → 1,000 rolls each place and grows the new ones in. The whole number is exposed to screen readers as one label.

## Credits

Derived from [animated_digit](https://github.com/mingsnx/animated_digit) by mingsnx (MIT).
