import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixil_animated_digits/pixil_animated_digits.dart';
import 'package:pixil_animated_digits/src/animated_digit_widget.dart' show formatDigits;

Widget _host(num value) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: AnimatedDigitWidget(value: value, enableSeparator: true, currency: ' USD', textStyle: const TextStyle(fontSize: 20)),
  ),
);

/// vertical offset of the incoming glyph [char] mid-roll
double _incomingDy(WidgetTester tester, String char) {
  final transform = tester.widget<Transform>(find.ancestor(of: find.text(char), matching: find.byType(Transform)).first);
  return transform.transform.getTranslation().y;
}

void main() {
  test('formatDigits', () {
    expect(formatDigits(1234567, enableSeparator: true), '1,234,567');
    expect(formatDigits(-1234.5, enableSeparator: true, fractionDigits: 2), '1,234.50');
    expect(formatDigits(3.14159, fractionDigits: 2), '3.14');
    expect(formatDigits(7, fractionDigits: 1, decimalSeparator: ','), '7,0');
    expect(formatDigits(100), '100');
  });

  testWidgets('at rest it is plain text, with a full semantics label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(-1234));
    expect(find.text('-1,234'), findsOneWidget);
    expect(find.text(' USD'), findsOneWidget);
    expect(find.bySemanticsLabel('-1,234 USD'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('rising rolls up, falling rolls down, then settles to text', (tester) async {
    await tester.pumpWidget(_host(12));
    await tester.pumpWidget(_host(19));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(ClipRect), findsOneWidget); // only the units digit rolls
    expect(_incomingDy(tester, '9'), greaterThan(0)); // comes in from below
    await tester.pumpAndSettle();
    expect(find.text('19'), findsOneWidget);

    await tester.pumpWidget(_host(15));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_incomingDy(tester, '5'), lessThan(0)); // comes in from above
    await tester.pumpAndSettle();
    expect(find.text('15'), findsOneWidget);
  });

  testWidgets('a gained digit grows into place, aligned from the units', (tester) async {
    await tester.pumpWidget(_host(999));
    await tester.pumpWidget(_host(1000));
    await tester.pump(const Duration(milliseconds: 100));
    // 999 -> 1,000: every place changes (thousands and the separator are new)
    expect(find.byType(ClipRect), findsNWidgets(5));
    await tester.pumpAndSettle();
    expect(find.text('1,000'), findsOneWidget);
  });
}
