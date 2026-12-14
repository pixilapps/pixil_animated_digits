import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixil_animated_digits/pixil_animated_digits.dart';
import 'package:pixil_animated_digits/src/animated_digit_widget.dart' show formatDigits;

Widget _host(num value) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: AnimatedDigitWidget(value: value, digitHeight: 30, enableSeparator: true, currency: 'USD'),
  ),
);

double _offsetOfCell(WidgetTester tester, int index) => tester.widgetList<ListView>(find.byType(ListView)).elementAt(index).controller!.offset;

void main() {
  test('formatDigits', () {
    expect(formatDigits(1234567, enableSeparator: true), '1,234,567');
    expect(formatDigits(-1234.5, enableSeparator: true, fractionDigits: 2), '1,234.50');
    expect(formatDigits(3.14159, fractionDigits: 2), '3.14');
    expect(formatDigits(7, fractionDigits: 1, decimalSeparator: ','), '7,0');
    expect(formatDigits(100), '100');
  });

  testWidgets('digits start at value and roll forward on change', (tester) async {
    await tester.pumpWidget(_host(109));
    expect(_offsetOfCell(tester, 0), 30); // 1
    expect(_offsetOfCell(tester, 1), 0); // 0
    expect(_offsetOfCell(tester, 2), 270); // 9
    expect(find.text('USD'), findsOneWidget);

    await tester.pumpWidget(_host(291));
    await tester.pumpAndSettle();
    expect(_offsetOfCell(tester, 0), 60); // 1 -> 2
    expect(_offsetOfCell(tester, 1), 270); // 0 -> 9, animates on first change
    expect(_offsetOfCell(tester, 2), 330); // 9 -> 1 rolls forward 2 steps through 0
  });

  testWidgets('rolling does not notify ancestors during build', (tester) async {
    await tester.pumpWidget(const _Listener(value: 12));
    await tester.pumpWidget(const _Listener(value: 34));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('length change rebuilds the row', (tester) async {
    await tester.pumpWidget(_host(999));
    await tester.pumpWidget(_host(1000));
    await tester.pumpAndSettle();
    expect(find.text(','), findsOneWidget);
    expect(find.byType(ListView), findsNWidgets(4));
    expect(_offsetOfCell(tester, 0), 30);
  });
}

class _Listener extends StatefulWidget {
  const _Listener({required this.value});
  final num value;
  @override
  State<_Listener> createState() => _ListenerState();
}

class _ListenerState extends State<_Listener> {
  @override
  Widget build(BuildContext context) => NotificationListener<ScrollNotification>(
    onNotification: (_) {
      setState(() {});
      return false;
    },
    child: _host(widget.value),
  );
}
