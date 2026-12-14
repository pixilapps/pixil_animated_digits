// Derived from animated_digit (https://github.com/mingsnx/animated_digit),
// Copyright (c) 2020 mingsnx, MIT License. See LICENSE.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Renders [value] as a row of digits; each digit scrolls (odometer-style)
/// to its new value when [value] changes.
class AnimatedDigitWidget extends StatefulWidget {
  AnimatedDigitWidget({
    super.key,
    required this.value,
    required this.digitHeight,
    TextStyle? textStyle,
    this.prefix,
    this.suffix,
    this.currency,
    this.fractionDigits = 0,
    this.enableSeparator = false,
    this.separateSymbol = ',',
    this.separateLength = 3,
    this.decimalSeparator = '.',
    this.curve = Curves.easeInOut,
    this.duration = const Duration(milliseconds: 300),
  }) : assert(separateLength >= 1, 'separateLength must be >= 1'),
       assert(fractionDigits >= 0, 'fractionDigits must be >= 0'),
       textStyle = (textStyle ?? const TextStyle(fontSize: 22)).copyWith(color: textStyle?.color ?? const Color(0xFF000000));

  /// The number to display. Negative values show an animated leading `-`.
  final num value;

  /// Height of one digit cell; also the scroll distance per digit step.
  /// Should be at least the rendered line height of [textStyle].
  final double digitHeight;

  final TextStyle textStyle;
  final String? prefix;
  final String? suffix;

  /// Text shown after the number, before [suffix].
  final String? currency;
  final int fractionDigits;
  final bool enableSeparator;
  final String? separateSymbol;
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

class _AnimatedDigitWidgetState extends State<AnimatedDigitWidget> with WidgetsBindingObserver {
  final List<_AnimatedSingleWidget> _widgets = [];
  TextScaler? _textScaler;
  bool _dirty = false;

  num get _value => widget.value;
  bool get _isNegative => _value.isNegative;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _markNeedRebuild() {
    _widgets.clear();
    _dirty = true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scaler = MediaQuery.maybeTextScalerOf(context);
    if (_textScaler != scaler) _markNeedRebuild();
    _textScaler = scaler;
  }

  @override
  void didUpdateWidget(AnimatedDigitWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Style/format changes invalidate the digit cells; value changes animate them.
    if (oldWidget.textStyle != widget.textStyle ||
        oldWidget.digitHeight != widget.digitHeight ||
        oldWidget.fractionDigits != widget.fractionDigits ||
        oldWidget.enableSeparator != widget.enableSeparator ||
        oldWidget.separateSymbol != widget.separateSymbol ||
        oldWidget.separateLength != widget.separateLength ||
        oldWidget.decimalSeparator != widget.decimalSeparator ||
        oldWidget.curve != widget.curve ||
        oldWidget.duration != widget.duration) {
      _markNeedRebuild();
    }
  }

  @override
  void reassemble() {
    super.reassemble();
    _markNeedRebuild();
  }

  @override
  void didChangeAccessibilityFeatures() {
    super.didChangeAccessibilityFeatures();
    setState(_markNeedRebuild);
  }

  String _formatted() => formatDigits(
    _value,
    fractionDigits: widget.fractionDigits,
    enableSeparator: widget.enableSeparator,
    separateSymbol: widget.separateSymbol ?? '',
    separateLength: widget.separateLength,
    decimalSeparator: widget.decimalSeparator,
  );

  @override
  Widget build(BuildContext context) {
    if (_dirty || _widgets.isEmpty) {
      _rebuild(_formatted());
    } else {
      _update();
    }
    _dirty = false;

    return SizedBox(
      height: widget.digitHeight,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.prefix?.trim().isNotEmpty ?? false) _text(widget.prefix!.trim()),
            _buildNegativeSymbol(),
            ..._widgets,
            if (widget.currency?.trim().isNotEmpty ?? false) _text(widget.currency!.trim()),
            if (widget.suffix?.trim().isNotEmpty ?? false) _text(widget.suffix!.trim()),
          ],
        ),
      ),
    );
  }

  Widget _text(String val, [Key? key]) => Text(val, key: key, style: widget.textStyle, textAlign: TextAlign.start);

  void _rebuild(String value) {
    _widgets
      ..clear()
      ..addAll([for (var i = 0; i < value.length; i++) _buildSingleWidget(value[i])]);
  }

  void _update() {
    final String newValue = _formatted();
    final int lenNew = newValue.length;
    final int lenOld = _widgets.length;
    if (lenNew != lenOld) {
      // ponytail: a length change (e.g. 99 -> 100) rebuilds the cells without animating, as upstream did.
      _rebuild(newValue);
      return;
    }
    for (var i = 0; i < lenNew; i++) {
      final key = _widgets[i].key! as GlobalKey<_AnimatedSingleWidgetState>;
      key.currentState?.setValue(newValue[i]);
    }
  }

  Widget _buildNegativeSymbol() {
    const symbolKey = ValueKey('_AdwChildSymbol');
    return AnimatedCrossFade(
      key: const ValueKey('_AdwAnimaNegativeSymbol'),
      firstChild: _text('', symbolKey),
      secondChild: _text('-', symbolKey),
      firstCurve: widget.curve,
      secondCurve: widget.curve,
      sizeCurve: widget.curve,
      duration: widget.duration,
      reverseDuration: widget.duration,
      crossFadeState: _isNegative ? CrossFadeState.showSecond : CrossFadeState.showFirst,
    );
  }

  _AnimatedSingleWidget _buildSingleWidget(String value) {
    return _AnimatedSingleWidget(
      key: GlobalKey<_AnimatedSingleWidgetState>(),
      value: value,
      textStyle: widget.textStyle,
      curve: widget.curve,
      duration: widget.duration,
      digitHeight: widget.digitHeight,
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

class _AnimatedSingleWidget extends StatefulWidget {
  const _AnimatedSingleWidget({
    super.key,
    required this.value,
    required this.curve,
    required this.duration,
    required this.textStyle,
    required this.digitHeight,
  });

  final String value;
  final Curve curve;
  final Duration duration;
  final TextStyle textStyle;
  final double digitHeight;

  @override
  State<_AnimatedSingleWidget> createState() => _AnimatedSingleWidgetState();
}

class _AnimatedSingleWidgetState extends State<_AnimatedSingleWidget> {
  late double _scrollOffset = (int.tryParse(widget.value) ?? 0) * widget.digitHeight;
  late final ScrollController _scrollController = ScrollController(initialScrollOffset: _scrollOffset);
  late String _value = widget.value;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void setValue(String newValue) {
    final int? from = int.tryParse(_value);
    final int? to = int.tryParse(newValue);
    if (_value == newValue) return;
    setState(() => _value = newValue);
    if (from == null || to == null) return;
    // Always roll forward: 9 -> 1 scrolls through 0 instead of backwards.
    _scrollOffset += (from > to ? 10 - from + to : to - from) * widget.digitHeight;
    // After the frame: starting a scroll mid-build would notify ancestor scroll listeners during build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(_scrollOffset, duration: widget.duration, curve: widget.curve);
      }
    });
  }

  bool get _isNumber => int.tryParse(_value) != null;

  TextStyle get _style => _isNumber ? widget.textStyle.copyWith(fontFeatures: const [FontFeature.tabularFigures()]) : widget.textStyle;

  // ponytail: upstream per-glyph width offsets (tuned to one font) dropped; measured tabular width instead.
  double get _cellWidth {
    final painter = TextPainter(
      text: TextSpan(text: _value, style: DefaultTextStyle.of(context).style.merge(_style)),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      height: widget.digitHeight,
      width: _cellWidth,
      duration: widget.duration,
      child: _isNumber
          ? ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.zero,
                itemExtent: widget.digitHeight,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (_, i) => Text('${i % 10}', style: _style),
              ),
            )
          : Text(_value, style: _style),
    );
  }
}
