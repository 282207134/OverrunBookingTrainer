import 'package:flutter/material.dart';

import 'core/session.dart';
import 'core/ui.dart';
import 'features/account.dart';
import 'features/booking.dart';
import 'features/discovery.dart';
import 'features/onboarding.dart';
import 'features/social.dart';

class OverrunApp extends StatefulWidget {
  const OverrunApp({
    super.key,
    this.initialBoard = Board.splash,
    this.splashDelay = const Duration(milliseconds: 1250),
  });

  final Board initialBoard;
  final Duration? splashDelay;

  @override
  State<OverrunApp> createState() => _OverrunAppState();
}

class _OverrunAppState extends State<OverrunApp> {
  final session = Session();

  @override
  void dispose() {
    session.dispose();
    super.dispose();
  }

  Route<void> _route(Board board, {Object? arguments}) =>
      MaterialPageRoute<void>(
        settings: RouteSettings(name: board.route, arguments: arguments),
        builder: (_) => switch (board) {
          final item when item.index <= Board.goal.index => OnboardingPage(
            board,
            splashDelay: widget.splashDelay,
          ),
          Board.homeFull ||
          Board.home ||
          Board.studios ||
          Board.map ||
          Board.studio ||
          Board.explore ||
          Board.filters ||
          Board.classes ||
          Board.classDetails ||
          Board.classPreview ||
          Board.search => DiscoveryPage(board),
          Board.services ||
          Board.staff ||
          Board.date ||
          Board.times ||
          Board.booked ||
          Board.schedule ||
          Board.agenda ||
          Board.reservation => BookingPage(board),
          final item when item.index <= Board.articlePreview.index =>
            SocialPage(board),
          _ => AccountPage(board),
        },
      );

  @override
  Widget build(BuildContext context) => SessionScope(
    session: session,
    child: MaterialApp(
      title: 'Overrun',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'DM Sans',
        fontFamilyFallback: const ['Roboto'],
        colorScheme: ColorScheme.fromSeed(
          seedColor: coral,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.white,
        textSelectionTheme: const TextSelectionThemeData(cursorColor: ink),
        dividerColor: ink,
      ),
      onGenerateInitialRoutes: (_) => [_route(widget.initialBoard)],
      onGenerateRoute: (settings) => _route(
        Board.fromRoute(settings.name) ?? Board.home,
        arguments: settings.arguments,
      ),
    ),
  );
}
