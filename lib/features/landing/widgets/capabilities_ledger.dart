import 'package:flutter/material.dart';

import '../models/landing_content.dart';
import 'landing_theme.dart';

/// Displays all seven core JusLegal features in an asymmetric statutory ledger
/// layout rather than uniform shadow-boxed SaaS cards.
class CapabilitiesLedger extends StatelessWidget {
  final bool isDesktop;

  const CapabilitiesLedger({super.key, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    const primary = LandingContent.primaryCapabilities;
    const ledger = LandingContent.ledgerCapabilities;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header anchored by a judicial double rule
        Container(
          width: 48,
          height: 3,
          color: LandingPalette.maroon,
        ),
        const SizedBox(height: 14),
        Text(
          'Seven tools built around real Indian legal workflows',
          style: LandingTypography.heading(isDesktop ? 30 : 24),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Text(
            'Every capability inside JusLegal maps to a concrete step citizens actually '
            'need — from understanding an unfamiliar legal term to exporting a ready-to-file '
            'notice or RTI application.',
            style: LandingTypography.body(15.5),
          ),
        ),
        const SizedBox(height: 28),

        // Primary two-column desk: Case Analysis + AI Chatbot
        if (isDesktop)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _PrimaryDeskPanel(capability: primary[0])),
                const SizedBox(width: 20),
                Expanded(child: _PrimaryDeskPanel(capability: primary[1])),
              ],
            ),
          )
        else
          Column(
            children: [
              _PrimaryDeskPanel(capability: primary[0]),
              const SizedBox(height: 16),
              _PrimaryDeskPanel(capability: primary[1]),
            ],
          ),

        const SizedBox(height: 32),

        // Ruled Statutory Capabilities Ledger for the remaining 5 tools
        Container(
          decoration: const BoxDecoration(
            color: LandingPalette.sheet,
            border: Border(
              top: BorderSide(color: LandingPalette.navy, width: 2),
              bottom: BorderSide(color: LandingPalette.navy, width: 1.5),
            ),
          ),
          child: Column(
            children: List.generate(ledger.length, (index) {
              final item = ledger[index];
              final isLast = index == ledger.length - 1;
              return _StatutoryLedgerRow(
                capability: item,
                isDesktop: isDesktop,
                showBottomBorder: !isLast,
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _PrimaryDeskPanel extends StatelessWidget {
  final LandingCapability capability;

  const _PrimaryDeskPanel({required this.capability});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: LandingPalette.sheet,
        border: Border(
          left: BorderSide(color: LandingPalette.maroon, width: 4),
          top: BorderSide(color: LandingPalette.rule, width: 1),
          right: BorderSide(color: LandingPalette.rule, width: 1),
          bottom: BorderSide(color: LandingPalette.rule, width: 1),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(capability.icon, size: 22, color: LandingPalette.navy),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  capability.title,
                  style: LandingTypography.heading(20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            capability.scope,
            style: LandingTypography.bodyStrong(
              13,
              color: LandingPalette.maroon,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            capability.summary,
            style: LandingTypography.body(14.5),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: LandingPalette.sheetTint,
              border: Border(
                left: BorderSide(color: LandingPalette.navy, width: 2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  capability.detailLabel,
                  style: LandingTypography.bodyStrong(
                    12,
                    color: LandingPalette.inkMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  capability.detailValue,
                  style: LandingTypography.body(
                    13.5,
                    color: LandingPalette.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatutoryLedgerRow extends StatelessWidget {
  final LandingCapability capability;
  final bool isDesktop;
  final bool showBottomBorder;

  const _StatutoryLedgerRow({
    required this.capability,
    required this.isDesktop,
    required this.showBottomBorder,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = showBottomBorder
        ? const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: LandingPalette.rule, width: 1),
            ),
          )
        : null;

    if (!isDesktop) {
      return Container(
        decoration: decoration,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(capability.icon, size: 20, color: LandingPalette.maroon),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    capability.title,
                    style: LandingTypography.subheading(17),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              capability.scope,
              style: LandingTypography.bodyStrong(
                13,
                color: LandingPalette.inkMuted,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              capability.summary,
              style: LandingTypography.body(14.5),
            ),
            const SizedBox(height: 10),
            _DetailStrip(
              label: capability.detailLabel,
              value: capability.detailValue,
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: decoration,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left column: capability identity & jurisdiction scope
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.only(right: 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      capability.icon,
                      size: 20,
                      color: LandingPalette.maroon,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          capability.title,
                          style: LandingTypography.subheading(17),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          capability.scope,
                          style: LandingTypography.bodyStrong(
                            13,
                            color: LandingPalette.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Right column: practical description + concrete example
          Expanded(
            flex: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  capability.summary,
                  style: LandingTypography.body(14.5),
                ),
                const SizedBox(height: 10),
                _DetailStrip(
                  label: capability.detailLabel,
                  value: capability.detailValue,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailStrip extends StatelessWidget {
  final String label;
  final String value;

  const _DetailStrip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: LandingTypography.bodyStrong(
              13.5,
              color: LandingPalette.maroon,
            ),
          ),
          TextSpan(
            text: value,
            style: LandingTypography.body(
              13.5,
              color: LandingPalette.inkPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
