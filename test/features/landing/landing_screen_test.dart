import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:juslegal/core/router/app_router.dart';
import 'package:juslegal/features/landing/screens/landing_screen.dart';
import 'package:juslegal/l10n/gen/app_localizations.dart';
import 'package:juslegal/screens/auth_flow_screens.dart';
import 'package:juslegal/services/auth_handler.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildRoutedApp() {
    final notifier = RouterRefreshNotifier();
    final router = buildRouter(
      firebaseAvailable: true,
      getAuthState: () => const AuthState(),
      refreshListenable: notifier,
    );
    return ProviderScope(
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  testWidgets('Root route renders LandingScreen with all required sections',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildRoutedApp());
    await tester.pumpAndSettle();

    expect(find.byType(LandingScreen), findsOneWidget);
    expect(find.text('JusLegal'), findsWidgets);
    expect(find.text('Know Your Rights. Take Action.'), findsOneWidget);

    // All seven real features appear in the capabilities section
    for (final feature in const [
      'Legal Advice',
      'Legal Terms Dictionary',
      'Case Analysis',
      'Document Review',
      'Legal Writing Assistance',
      'Government Form Creation',
      'AI Chatbot',
    ]) {
      expect(find.text(feature), findsOneWidget);
    }

    // Specimen preview switches between Case Brief and RTI Draft
    expect(find.text('Citizen Case Analysis Brief'), findsOneWidget);
    await tester.tap(find.text('RTI Draft'));
    await tester.pump();
    expect(find.text('Right to Information Draft'), findsOneWidget);
  });

  testWidgets('LandingScreen renders cleanly on mobile viewport without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildRoutedApp());
    await tester.pumpAndSettle();

    expect(find.byType(LandingScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Get Started CTA navigates from "/" to "/login"', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildRoutedApp());
    await tester.pumpAndSettle();

    final cta = find.byKey(const Key('landing_get_started_cta'));
    expect(cta, findsOneWidget);

    await tester.tap(cta);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
