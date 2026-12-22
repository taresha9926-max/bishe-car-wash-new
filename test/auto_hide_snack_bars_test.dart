import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/core/widgets/auto_hide_snack_bars.dart';

/// Messages at the bottom close by themselves, also with a button and with the
/// browser's accessibility mode on (Flutter would keep those until dragged away).
void main() {
  Widget app({required bool accessible, required SnackBar Function() bar}) => MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(accessibleNavigation: accessible),
          child: AutoHideSnackBars(child: child!),
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(bar()),
              child: const Text('show'),
            ),
          ),
        ),
      );

  for (final accessible in [false, true]) {
    testWidgets('a message with a button closes by itself (accessibility $accessible)', (tester) async {
      await tester.pumpWidget(app(
        accessible: accessible,
        bar: () => SnackBar(
          content: const Text('Saved'),
          duration: const Duration(seconds: 3),
          action: SnackBarAction(label: 'Copy', onPressed: () {}),
        ),
      ));
      await tester.tap(find.text('show'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Saved'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsNothing);
    });
  }

  testWidgets('a long message is shown at most 6 seconds; queued ones follow', (tester) async {
    var n = 0;
    await tester.pumpWidget(app(
      accessible: true,
      bar: () => SnackBar(content: Text('Message ${++n}'), duration: const Duration(seconds: 30)),
    ));
    await tester.tap(find.text('show'));
    await tester.tap(find.text('show'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Message 1'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text('Message 1'), findsNothing);
    expect(find.text('Message 2'), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text('Message 2'), findsNothing);
  });
}
