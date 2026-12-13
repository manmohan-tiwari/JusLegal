import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/landing_content.dart';
import '../widgets/capabilities_ledger.dart';
import '../widgets/citizen_brief_specimen.dart';
import '../widgets/civic_access_section.dart';
import '../widgets/landing_theme.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _capabilitiesKey = GlobalKey();
  final GlobalKey _whyItMattersKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      alignment: 0.05,
    );
  }

  void _goToLogin() {
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LandingPalette.paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isDesktop = width >= 920;
            final isTablet = width >= 600 && width < 920;
            final horizontalPad = isDesktop ? 40.0 : (isTablet ? 28.0 : 20.0);

            return SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Gazette Rule
                  Container(height: 5, color: LandingPalette.navy),
                  Container(height: 2, color: LandingPalette.maroon),

                  // Masthead Navigation
                  _MastheadBar(
                    isDesktop: isDesktop,
                    horizontalPadding: horizontalPad,
                    onCapabilitiesTap: () => _scrollToSection(_capabilitiesKey),
                    onWhyItMattersTap: () => _scrollToSection(_whyItMattersKey),
                    onSignInTap: _goToLogin,
                  ),

                  // Hero Section
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPad,
                          isDesktop ? 56 : 32,
                          horizontalPad,
                          isDesktop ? 64 : 44,
                        ),
                        child: _HeroSection(
                          isDesktop: isDesktop,
                          onGetStarted: _goToLogin,
                        ),
                      ),
                    ),
                  ),

                  // Ruled Divider between Hero and Capabilities Ledger
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                        child: const Divider(
                          height: 1,
                          thickness: 1.5,
                          color: LandingPalette.navy,
                        ),
                      ),
                    ),
                  ),

                  // Core Capabilities Ledger (All 7 Real Features)
                  Container(
                    key: _capabilitiesKey,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPad,
                            isDesktop ? 60 : 44,
                            horizontalPad,
                            isDesktop ? 72 : 52,
                          ),
                          child: CapabilitiesLedger(isDesktop: isDesktop),
                        ),
                      ),
                    ),
                  ),

                  // Why This Matters for Everyday Indians (Deep Navy Band)
                  Container(
                    key: _whyItMattersKey,
                    child: CivicAccessSection(isDesktop: isDesktop),
                  ),

                  // Closing Invitation & Primary Action
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPad,
                          isDesktop ? 56 : 40,
                          horizontalPad,
                          isDesktop ? 48 : 36,
                        ),
                        child: _ClosingActionBand(
                          isDesktop: isDesktop,
                          onGetStarted: _goToLogin,
                        ),
                      ),
                    ),
                  ),

                  // Civic Footer
                  _LandingFooter(
                    isDesktop: isDesktop,
                    horizontalPadding: horizontalPad,
                    onPrivacyTap: () => context.push('/privacy-policy'),
                    onSignInTap: _goToLogin,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MastheadBar extends StatelessWidget {
  final bool isDesktop;
  final double horizontalPadding;
  final VoidCallback onCapabilitiesTap;
  final VoidCallback onWhyItMattersTap;
  final VoidCallback onSignInTap;

  const _MastheadBar({
    required this.isDesktop,
    required this.horizontalPadding,
    required this.onCapabilitiesTap,
    required this.onWhyItMattersTap,
    required this.onSignInTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: LandingPalette.sheet,
        border: Border(
          bottom: BorderSide(color: LandingPalette.rule, width: 1),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 14,
            ),
            child: Row(
              children: [
                // Brand Mark + Wordmark
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      height: 36,
                      width: 36,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.balance_outlined,
                        size: 28,
                        color: LandingPalette.navy,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          LandingContent.brandName,
                          style: LandingTypography.heading(20),
                        ),
                        if (isDesktop)
                          Text(
                            'Citizen Legal Guidance for India',
                            style: LandingTypography.body(
                              12,
                              color: LandingPalette.inkMuted,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),

                const Spacer(),

                if (isDesktop) ...[
                  TextButton(
                    onPressed: onCapabilitiesTap,
                    style: TextButton.styleFrom(
                      foregroundColor: LandingPalette.inkPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    child: Text(
                      'Capabilities',
                      style: LandingTypography.bodyStrong(14),
                    ),
                  ),
                  const SizedBox(width: 4),
                  TextButton(
                    onPressed: onWhyItMattersTap,
                    style: TextButton.styleFrom(
                      foregroundColor: LandingPalette.inkPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    child: Text(
                      'Why It Matters',
                      style: LandingTypography.bodyStrong(14),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],

                OutlinedButton(
                  onPressed: onSignInTap,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: LandingPalette.navy,
                    side: const BorderSide(color: LandingPalette.navy, width: 1.5),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(4)),
                    ),
                    minimumSize: const Size(48, 42),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                  ),
                  child: Text(
                    'Sign In',
                    style: LandingTypography.bodyStrong(14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final bool isDesktop;
  final VoidCallback onGetStarted;

  const _HeroSection({
    required this.isDesktop,
    required this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    final copyBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          LandingContent.brandName,
          style: LandingTypography.bodyStrong(
            16,
            color: LandingPalette.maroon,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          LandingContent.tagline,
          style: LandingTypography.display(isDesktop ? 46 : 33),
        ),
        const SizedBox(height: 18),
        Container(
          width: 72,
          height: 2,
          color: LandingPalette.navy,
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            LandingContent.heroSummary,
            style: LandingTypography.body(isDesktop ? 17.5 : 16),
          ),
        ),
        const SizedBox(height: 28),
        ElevatedButton(
          key: const Key('landing_get_started_cta'),
          onPressed: onGetStarted,
          style: ElevatedButton.styleFrom(
            backgroundColor: LandingPalette.maroon,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(210, 52),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
          ),
          child: Text(
            LandingContent.ctaLabel,
            style: LandingTypography.button(15.5),
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            LandingContent.ctaHelper,
            style: LandingTypography.body(
              13,
              color: LandingPalette.inkMuted,
            ),
          ),
        ),
      ],
    );

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 11,
            child: Padding(
              padding: const EdgeInsets.only(top: 10, right: 40),
              child: copyBlock,
            ),
          ),
          const Expanded(
            flex: 9,
            child: CitizenBriefSpecimen(),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        copyBlock,
        const SizedBox(height: 32),
        const CitizenBriefSpecimen(),
      ],
    );
  }
}

class _ClosingActionBand extends StatelessWidget {
  final bool isDesktop;
  final VoidCallback onGetStarted;

  const _ClosingActionBand({
    required this.isDesktop,
    required this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: LandingPalette.sheet,
        border: Border.all(color: LandingPalette.navy, width: 1.5),
      ),
      padding: EdgeInsets.all(isDesktop ? 36 : 24),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Understand your legal position before taking the next step',
                        style: LandingTypography.heading(24),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Open JusLegal to analyze a dispute, look up legal terms, '
                        'review an agreement, or draft an RTI or consumer notice.',
                        style: LandingTypography.body(15),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 32),
                _SecondarySignInLink(onPressed: onGetStarted),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Understand your legal position before taking the next step',
                  style: LandingTypography.heading(21),
                ),
                const SizedBox(height: 8),
                Text(
                  'Open JusLegal to analyze a dispute, look up legal terms, '
                  'review an agreement, or draft an RTI or consumer notice.',
                  style: LandingTypography.body(14.5),
                ),
                const SizedBox(height: 20),
                _SecondarySignInLink(onPressed: onGetStarted),
              ],
            ),
    );
  }
}

class _SecondarySignInLink extends StatelessWidget {
  final VoidCallback onPressed;

  const _SecondarySignInLink({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: LandingPalette.navy,
        side: const BorderSide(color: LandingPalette.navy, width: 1.5),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        minimumSize: const Size(180, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
      child: Text(
        'Open Login Screen',
        style: LandingTypography.bodyStrong(15),
      ),
    );
  }
}

class _LandingFooter extends StatelessWidget {
  final bool isDesktop;
  final double horizontalPadding;
  final VoidCallback onPrivacyTap;
  final VoidCallback onSignInTap;

  const _LandingFooter({
    required this.isDesktop,
    required this.horizontalPadding,
    required this.onPrivacyTap,
    required this.onSignInTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: LandingPalette.sheetTint,
        border: Border(
          top: BorderSide(color: LandingPalette.rule, width: 1),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 24,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'JusLegal — Know Your Rights. Take Action.',
                      style: LandingTypography.bodyStrong(14),
                    ),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        TextButton(
                          onPressed: onSignInTap,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: const Size(44, 36),
                          ),
                          child: Text(
                            'Login',
                            style: LandingTypography.bodyStrong(
                              13.5,
                              color: LandingPalette.maroon,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: onPrivacyTap,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: const Size(44, 36),
                          ),
                          child: Text(
                            'Privacy Policy',
                            style: LandingTypography.bodyStrong(
                              13.5,
                              color: LandingPalette.inkSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Informational legal guidance and document drafting assistance for Indian citizens. '
                  'JusLegal does not create an advocate-client relationship and does not replace qualified '
                  'legal representation in court.',
                  style: LandingTypography.body(
                    12.5,
                    color: LandingPalette.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
