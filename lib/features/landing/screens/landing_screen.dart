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
            final isDesktop = width >= 960;
            final isTablet = width >= 600 && width < 960;
            final horizontalPad = isDesktop
                ? (width * 0.038).clamp(40.0, 64.0)
                : (isTablet ? 28.0 : 20.0);

            return SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Masthead Frame
                  Container(height: 4, color: LandingPalette.navy),

                  // Full-bleed Masthead Navigation
                  _MastheadBar(
                    isDesktop: isDesktop,
                    horizontalPadding: horizontalPad,
                    onCapabilitiesTap: () => _scrollToSection(_capabilitiesKey),
                    onWhyItMattersTap: () => _scrollToSection(_whyItMattersKey),
                    onSignInTap: _goToLogin,
                  ),

                  // Full-bleed Hero Band on crisp document white
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: LandingPalette.sheet,
                      border: Border(
                        bottom: BorderSide(
                          color: LandingPalette.navy,
                          width: 1.5,
                        ),
                      ),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      horizontalPad,
                      isDesktop ? 52 : 28,
                      horizontalPad,
                      isDesktop ? 64 : 40,
                    ),
                    child: _HeroSection(
                      isDesktop: isDesktop,
                      isTablet: isTablet,
                      onGetStarted: _goToLogin,
                    ),
                  ),

                  // Core Capabilities Ledger Band on archival paper
                  Container(
                    key: _capabilitiesKey,
                    width: double.infinity,
                    color: LandingPalette.paper,
                    padding: EdgeInsets.fromLTRB(
                      horizontalPad,
                      isDesktop ? 64 : 44,
                      horizontalPad,
                      isDesktop ? 72 : 52,
                    ),
                    child: CapabilitiesLedger(isDesktop: isDesktop),
                  ),

                  // Why This Matters for Everyday Indians (Full-bleed Deep Navy Band)
                  Container(
                    key: _whyItMattersKey,
                    child: CivicAccessSection(
                      isDesktop: isDesktop,
                      horizontalPadding: horizontalPad,
                    ),
                  ),

                  // Closing Invitation Band on crisp white
                  Container(
                    width: double.infinity,
                    color: LandingPalette.sheet,
                    padding: EdgeInsets.fromLTRB(
                      horizontalPad,
                      isDesktop ? 56 : 40,
                      horizontalPad,
                      isDesktop ? 56 : 40,
                    ),
                    child: _ClosingActionBand(
                      isDesktop: isDesktop,
                      onGetStarted: _goToLogin,
                    ),
                  ),

                  // Full-bleed Civic Footer
                  _LandingFooter(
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
      width: double.infinity,
      decoration: const BoxDecoration(
        color: LandingPalette.sheet,
        border: Border(
          bottom: BorderSide(color: LandingPalette.rule, width: 1),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 14,
      ),
      child: Row(
              children: [
                // Brand Mark + Wordmark
                Expanded(
                  child: Row(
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              LandingContent.brandName,
                              style: LandingTypography.heading(20),
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (isDesktop)
                              Text(
                                'Citizen Legal Guidance for India',
                                style: LandingTypography.body(
                                  12,
                                  color: LandingPalette.inkMuted,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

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
    );
  }
}

/// Broadsheet-inspired hero: full-span Noto Serif headline above a ruled
/// asymmetric folio workbench pairing citizen actions with a live sample brief.
class _HeroSection extends StatelessWidget {
  final bool isDesktop;
  final bool isTablet;
  final VoidCallback onGetStarted;

  const _HeroSection({
    required this.isDesktop,
    required this.isTablet,
    required this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    final headlineSize = isDesktop ? 54.0 : (isTablet ? 42.0 : 34.0);

    final actionColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            LandingContent.heroSummary,
            style: LandingTypography.body(isDesktop ? 17.5 : 16),
          ),
        ),
        const SizedBox(height: 26),
        SizedBox(
          width: isDesktop ? null : double.infinity,
          child: ElevatedButton(
            key: const Key('landing_get_started_cta'),
            onPressed: onGetStarted,
            style: ElevatedButton.styleFrom(
              backgroundColor: LandingPalette.maroon,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(230, 52),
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
        const SizedBox(height: 28),
        const Divider(height: 1, thickness: 1, color: LandingPalette.rule),
        const SizedBox(height: 18),
        Text(
          'Grounded in Indian statutory workflows',
          style: LandingTypography.bodyStrong(
            13,
            color: LandingPalette.inkPrimary,
          ),
        ),
        const SizedBox(height: 10),
        ...LandingContent.heroStatutes.map(
          (statute) => Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Icon(
                    Icons.gavel_outlined,
                    size: 15,
                    color: LandingPalette.maroon,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    statute,
                    style: LandingTypography.body(
                      14,
                      color: LandingPalette.inkSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Standalone authoritative serif headline across the broadsheet top
        Text(
          LandingContent.tagline,
          style: LandingTypography.display(headlineSize),
        ),
        SizedBox(height: isDesktop ? 24 : 18),
        const Divider(height: 1, thickness: 1.5, color: LandingPalette.navy),
        SizedBox(height: isDesktop ? 32 : 24),

        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.only(right: 40),
                  child: actionColumn,
                ),
              ),
              const Expanded(
                flex: 7,
                child: CitizenBriefSpecimen(),
              ),
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              actionColumn,
              const SizedBox(height: 28),
              const CitizenBriefSpecimen(),
            ],
          ),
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
        color: LandingPalette.paper,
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
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: Text(
                          'Open JusLegal to analyze a dispute, look up legal terms, '
                          'review an agreement, or draft an RTI or consumer notice.',
                          style: LandingTypography.body(15),
                        ),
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
  final double horizontalPadding;
  final VoidCallback onPrivacyTap;
  final VoidCallback onSignInTap;

  const _LandingFooter({
    required this.horizontalPadding,
    required this.onPrivacyTap,
    required this.onSignInTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: LandingPalette.sheetTint,
        border: Border(
          top: BorderSide(color: LandingPalette.rule, width: 1),
        ),
      ),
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
                      'JusLegal: Know Your Rights. Take Action.',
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
    );
  }
}
