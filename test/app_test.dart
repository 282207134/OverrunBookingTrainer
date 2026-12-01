import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:overrun_booking_trainer/app.dart';
import 'package:overrun_booking_trainer/core/session.dart';

void main() {
  testWidgets('All 43 boards lay out at the Pixso mobile width', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final board in Board.values) {
      await tester.pumpWidget(
        OverrunApp(
          key: ValueKey(board),
          initialBoard: board,
          splashDelay: null,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: board.name);
    }
  });

  testWidgets('Login validates inputs and opens the home tab', (tester) async {
    await tester.pumpWidget(const OverrunApp(initialBoard: Board.signIn));
    final submit = find.text('LOG IN');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid phone number'), findsOneWidget);
    expect(find.text('Use at least 6 characters'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '09012345678');
    await tester.enterText(fields.at(1), 'demo123');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Explore'), findsOneWidget);
  });

  testWidgets('Explore applies the category and selected time preference', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const OverrunApp(initialBoard: Board.explore));
    await tester.pumpAndSettle();
    await tester.tap(find.text('YOGA'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morning'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Evening').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('EXPLORE'));
    await tester.pumpAndSettle();
    expect(find.text('Private yoga class. Limitted training'), findsOneWidget);
    expect(find.text('Private yoga class'), findsNothing);
    expect(find.text('Fitness class'), findsNothing);
  });
}
