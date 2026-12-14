// Derived from animated_digit (https://github.com/mingsnx/animated_digit),
// Copyright (c) 2020 mingsnx, MIT License. See LICENSE.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Shows [value] as an odometer: when it changes, each changed digit rolls
/// (up when the value rises, down when it falls), a gained or lost digit grows
/// or shrinks into place, and every slot eases to its new glyph's width.
/// At rest it is a plain [Text].
class AnimatedDigitWidget extends StatefulWidget {
  const AnimatedDigitWidget({
    super.key,
    required this.value,
    this.textStyle,
    this.prefix,
    this.suffix,
    this.currency,
    this.fractionDigits = 0,
    this.enableSeparator = false,
    this.separateSymbol = ',',
    this.separateLength = 3,
    this.decimalSeparator = '.',
    this.curve = Curves.easeInOutCubic,
    this.duration = const Duration(milliseconds: 800),
  }) : assert(separateLength >= 1, 'separateLength must be >= 1'),
       assert(fractionDigits >= 0, 'fractionDigits must be >= 0');

  /// The number to display. Negative values get a leading `-`.
  final num value;

  /// Merged over the ambient [DefaultTextStyle], like [Text.style].
  final TextStyle? textStyle;

  /// Static text before the number.
  final String? prefix;

  /// Static text after the number. Include a leading space if you want a gap.
  final String? currency;

  /// Static text after [currency].
  final String? suffix;

  /// Decimals shown, truncated, not rounded.
  final int fractionDigits;
  final bool enableSeparator;
  final String separateSymbol;
  final int separateLength;
  final String decimalSeparator;
  final Curve curve;
  final Duration duration;

  @override
  State<AnimatedDigitWidget> createState() => _AnimatedDigitWidgetState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<num>('value', value));
  }
}

class _AnimatedDigitWidgetState extends State<AnimatedDigitWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: widget.duration);
  late CurvedAnimation _roll = CurvedAnimation(parent: _controller, curve: widget.curve);

  /// the number rolling out, and whether the new one is higher
  String _from = '';
  bool _rising = true;

  /// glyph widths and line height for the current roll, measured once per roll
  ({Map<String, double> widths, double height})? _glyphs;

  String _format(num value) =>
      (value < 0 ? '-' : '') +
      formatDigits(
        value,
        fractionDigits: widget.fractionDigits,
        enableSeparator: widget.enableSeparator,
        separateSymbol: widget.separateSymbol,
        separateLength: widget.separateLength,
        decimalSeparator: widget.decimalSeparator,
      );

  @override
  void didUpdateWidget(AnimatedDigitWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.duration;
    if (oldWidget.curve != widget.curve) {
      _roll.dispose();
      _roll = CurvedAnimation(parent: _controller, curve: widget.curve);
    }
    if (oldWidget.value == widget.value) return;
    // ponytail: a roll cut short restarts from the value it was heading to (a quick re-pick skips a few frames)
    _from = _format(oldWidget.value);
    _rising = widget.value > oldWidget.value;
    _glyphs = null;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _roll.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// place of each character, counted from the decimal point (1 units, 2 tens, … 0 the point, -1 tenths) so the same
  /// place lines up in both numbers, whatever their lengths
  Map<int, String> _places(String text) {
    final int point = text.contains(widget.decimalSeparator) ? text.indexOf(widget.decimalSeparator) : text.length;
    return <int, String>{for (int i = 0; i < text.length; i++) point - i: text[i]};
  }

  /// measured as [Text] draws them: the inherited style and text scale
  ({Map<String, double> widths, double height}) _measure(String chars) {
    final TextStyle style = DefaultTextStyle.of(context).style.merge(widget.textStyle);
    final TextScaler scaler = MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final Map<String, double> widths = <String, double>{};
    double height = 0;
    for (final String char in chars.split('').toSet()) {
      final TextPainter painter = TextPainter(
        text: TextSpan(text: char, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      widths[char] = painter.width;
      if (painter.height > height) height = painter.height;
      painter.dispose();
    }
    return (widths: widths, height: height);
  }

  Widget _odometer(String to, double t) {
    final Map<int, String> from = _places(_from), next = _places(to);
    final List<int> places = <int>{...from.keys, ...next.keys}.toList()..sort((int a, int b) => b.compareTo(a));
    final ({Map<String, double> widths, double height}) glyphs = _glyphs ??= _measure('$_from$to');
    final double travel = (_rising ? 1 : -1) * glyphs.height;
    Widget glyph(String char, double dy, double opacity) => Transform.translate(
      offset: Offset(0, dy),
      child: Opacity(
        opacity: opacity,
        child: Text(char, style: widget.textStyle, softWrap: false),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.ltr,
      children: [
        for (final int place in places)
          if (from[place] == next[place])
            Text(next[place]!, style: widget.textStyle)
          else
            ClipRect(
              child: SizedBox(
                width: (glyphs.widths[from[place]] ?? 0) * (1 - t) + (glyphs.widths[next[place]] ?? 0) * t,
                height: glyphs.height,
                // the slot is narrower than a glyph while it grows or shrinks: draw the glyph whole and let the clip cut it
                child: OverflowBox(
                  minWidth: 0,
                  maxWidth: double.infinity,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (from[place] != null) glyph(from[place]!, -travel * t, 1 - t),
                      if (next[place] != null) glyph(next[place]!, travel * (1 - t), t),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final String to = _format(widget.value);
    final String prefix = widget.prefix ?? '', currency = widget.currency ?? '', suffix = widget.suffix ?? '';
    return Semantics(
      label: '$prefix$to$currency$suffix',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          if (prefix.isNotEmpty) Text(prefix, style: widget.textStyle),
          AnimatedBuilder(
            animation: _roll,
            builder: (BuildContext context, _) =>
                _controller.isAnimating ? _odometer(to, _roll.value) : Text(to, style: widget.textStyle, textDirection: TextDirection.ltr),
          ),
          if (currency.isNotEmpty) Text(currency, style: widget.textStyle),
          if (suffix.isNotEmpty) Text(suffix, style: widget.textStyle),
        ],
      ),
    );
  }
}

/// Formats [value] the way [AnimatedDigitWidget] renders it, without the sign.
@visibleForTesting
String formatDigits(
  num value, {
  int fractionDigits = 0,
  bool enableSeparator = false,
  String separateSymbol = ',',
  int separateLength = 3,
  String decimalSeparator = '.',
}) {
  final List<String> parts = value.abs().toString().split('.');
  final List<String> intDigits = parts.first.split('');
  if (enableSeparator && separateSymbol.isNotEmpty) {
    final int last = intDigits.length - 1;
    for (int index = 0, i = last; i >= 0; index++, i--) {
      if (index % separateLength == 0 && i != last) intDigits[i] += separateSymbol;
    }
  }
  final String integer = intDigits.join();
  if (fractionDigits <= 0) return integer;
  final String fraction = (parts.length > 1 ? parts[1] : '').padRight(fractionDigits, '0').substring(0, fractionDigits);
  return '$integer$decimalSeparator$fraction';
}
