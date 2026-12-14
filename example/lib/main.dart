import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:pixil_animated_digits/pixil_animated_digits.dart';

void main() => runApp(const MaterialApp(home: Demo()));

class Demo extends StatefulWidget {
  const Demo({super.key});

  @override
  State<Demo> createState() => _DemoState();
}

class _DemoState extends State<Demo> {
  final _random = Random();
  num _value = 12345.67;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AnimatedDigitWidget(
          value: _value,
          digitHeight: 40,
          textStyle: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
          enableSeparator: true,
          fractionDigits: 2,
          prefix: r'$',
          duration: const Duration(milliseconds: 800),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _value = 10000 + _random.nextInt(89999) + _random.nextDouble()),
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
