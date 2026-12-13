import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:juslegal/core/router/app_router.dart';
import 'package:juslegal/features/landing/screens/landing_screen.dart';
import 'package:juslegal/features/landing/widgets/capabilities_ledger.dart';
import 'package:juslegal/l10n/gen/app_localizations.dart';
import 'package:juslegal/screens/auth_flow_screens.dart';
import 'package:juslegal/services/auth_handler.dart';

void main() {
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

  testWidgets(
      'Root route renders LandingScreen on wide desktop with NotoSerif headline and all 7 tools',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildRoutedApp());
    await tester.pumpAndSettle();

    expect(find.byType(LandingScreen), findsOneWidget);
    // Only masthead brand text; no redundant JusLegal eyebrow above headline
    expect(find.text('JusLegal'), findsOneWidget);
    expect(find.text('India\nCivic Desk'), findsNothing);

    final headlineFinder = find.text('Know Your Rights. Take Action.');
    expect(headlineFinder, findsOneWidget);
    final headlineText = tester.widget<Text>(headlineFinder);
    expect(headlineText.style?.fontFamily, 'NotoSerif');

    expect(find.text('Start Your Case Review'), findsOneWidget);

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
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildRoutedApp());
    await tester.pumpAndSettle();

    expect(find.byType(LandingScreen), findsOneWidget);
    expect(find.text('Start Your Case Review'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Wide 1920px desktop uses full viewport width with minimal side margins',
      (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildRoutedApp());
    await tester.pumpAndSettle();

    final ledgerRect = tester.getRect(find.byType(CapabilitiesLedger));
    expect(ledgerRect.left, equals(64.0));
    expect(ledgerRect.width, equals(1792.0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Start Your Case Review CTA navigates from "/" to "/login"',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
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
