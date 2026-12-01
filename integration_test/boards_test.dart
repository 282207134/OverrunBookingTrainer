import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:overrun_booking_trainer/app.dart';
import 'package:overrun_booking_trainer/core/session.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Capture the 43 Pixso boards on Android', (tester) async {
    await binding.convertFlutterSurfaceToImage();
    for (final board in Board.values) {
      await tester.pumpWidget(
        OverrunApp(
          key: ValueKey(board),
          initialBoard: board,
          splashDelay: null,
        ),
      );
      await tester.pumpAndSettle();
      if (board == Board.splash) {
        final context = tester.element(find.byType(Scaffold));
        await precacheImage(
          const AssetImage('assets/images/logo.webp'),
          context,
        );
        await tester.pumpAndSettle();
      }
      await tester.pump(const Duration(milliseconds: 170));
      expect(tester.takeException(), isNull, reason: board.name);
      final name = (board.index + 1).toString().padLeft(2, '0');
      await binding.takeScreenshot(name);
      if ([
        Board.homeFull,
        Board.studio,
        Board.classDetails,
        Board.article,
      ].contains(board)) {
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position;
        if (board == Board.homeFull || board == Board.studio) {
          position.jumpTo(position.maxScrollExtent * .47);
          await tester.pumpAndSettle();
          await binding.takeScreenshot('$name-scroll');
        }
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '${board.name} scrolled',
        );
        await binding.takeScreenshot('$name-end');
      }
    }
  });

  testWidgets('Book a service via the regular UI and find it in the agenda', (
    tester,
  ) async {
    await tester.pumpWidget(const OverrunApp(initialBoard: Board.home));
    await tester.pumpAndSettle();

    Future<void> tap(Finder control) async {
      await tester.tap(control);
      await tester.pumpAndSettle();
    }

    await tap(find.text('BEAUTY'));
    await tap(find.text('Ocean Beauty'));
    await tap(find.text('→'));
    await tap(find.text('Salon'));
    await tap(find.text('Alena Arcand'));
    await tap(find.bySemanticsLabel('Afternoon, December 9'));
    await tap(find.text('1:00 PM'));
    await tap(find.text('BOOK NOW'));
    expect(find.text('BOOKING\nSUCCESSFULLY!'), findsOneWidget);
    await tap(find.byTooltip('Close'));
    await tap(find.byTooltip('List view'));
    expect(find.text('Salon'), findsOneWidget);
    expect(find.text('Ocean Beauty'), findsOneWidget);
    await tap(find.text('Salon'));
    expect(find.text('GYM CLASSES\nSALON'), findsOneWidget);
    expect(find.text('December 9 • 1:00 PM'), findsOneWidget);
  });
}
