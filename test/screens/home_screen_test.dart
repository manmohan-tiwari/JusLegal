import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:juslegal/core/core.dart';
import 'package:juslegal/l10n/gen/app_localizations.dart';
import 'package:juslegal/screens/home_screen.dart';
import 'package:juslegal/services/auth_handler.dart';
import 'package:juslegal/widgets/floating_ai_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAuthNotifier extends AuthNotifier {
  @override
  AuthState build() => const AuthState();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildHomeApp() {
    return ProviderScope(
      overrides: [
        authProvider.overrideWith(_TestAuthNotifier.new),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );
  }

  testWidgets('HomeScreen matches unified Navy/Maroon/NotoSerif brand on desktop',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildHomeApp());
    await tester.pumpAndSettle();

    // Hero uses NotoSerif headline and has no stock desk illustration painter
    final heroHeadline = find.text('Navigate Indian Law with Confidence');
    expect(heroHeadline, findsOneWidget);
    expect(tester.widget<Text>(heroHeadline).style?.fontFamily, 'NotoSerif');
    expect(find.text('Start Case Analysis'), findsOneWidget);

    // Sentence-case serif section headings without all-caps pills
    expect(find.text('Core Legal Hubs'), findsOneWidget);
    expect(find.text('CORE LEGAL HUBS'), findsNothing);
    expect(find.text('30+ COURT TEMPLATES'), findsNothing);
    expect(find.text('AI CONTRACT AUDITOR'), findsNothing);
    expect(find.text('INSTANT LEGAL RESOLUTION'), findsNothing);

    // Hub actions present without arrow characters
    expect(find.text('Solve Dispute'), findsOneWidget);
    expect(find.text('Create Document'), findsOneWidget);
    expect(find.text('Audit Document'), findsOneWidget);

    // Floating assistant uses minimal chat icon instead of rotating robot widget
    final fab = find.byType(FloatingAIButton);
    expect(fab, findsOneWidget);
    expect(
      find.descendant(of: fab, matching: find.byIcon(Icons.forum_outlined)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: fab, matching: find.byType(RotationTransition)),
      findsNothing,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('HomeScreen renders cleanly on mobile viewport without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildHomeApp());
    await tester.pumpAndSettle();

    expect(find.text('Core Legal Hubs'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
