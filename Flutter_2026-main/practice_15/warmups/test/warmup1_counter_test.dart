import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:warmups/warmup1_counter/counter_model.dart';
import 'package:warmups/warmup1_counter/main.dart';

void main() {
  testWidgets('both screens show and change the same count', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CounterModel(),
        child: const CounterApp(),
      ),
    );
    await tester.tap(find.byKey(const Key('first-inc')));
    await tester.tap(find.byKey(const Key('first-inc')));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('Open second screen'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('second-dec')));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });
}
