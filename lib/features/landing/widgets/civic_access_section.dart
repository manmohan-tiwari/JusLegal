import 'package:flutter/material.dart';

import '../models/landing_content.dart';
import 'landing_theme.dart';

/// Deep Judicial Navy band explaining why accessible AI legal assistance
/// matters for everyday Indian citizens.
class CivicAccessSection extends StatelessWidget {
  final bool isDesktop;

  const CivicAccessSection({super.key, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    const points = LandingContent.civicAccessPoints;

    return Container(
      width: double.infinity,
      color: LandingPalette.navy,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 40 : 20,
        vertical: isDesktop ? 72 : 52,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 3,
                color: LandingPalette.maroon,
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Text(
                  'Legal help in India should not begin only when you can afford a courtroom retainer',
                  style: LandingTypography.heading(
                    isDesktop ? 30 : 23,
                    color: LandingPalette.onDarkPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Text(
                  'Millions of consumer, housing, banking, and workplace disputes go '
                  'unchallenged every year because citizens are unsure which law applies, '
                  'which authority to approach, or how to write a formal notice. AI makes '
                  'that first step fast, private, and practical.',
                  style: LandingTypography.body(
                    15.5,
                    color: LandingPalette.onDarkSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 36),
              Container(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: LandingPalette.onDarkRule, width: 1),
                  ),
                ),
                padding: const EdgeInsets.only(top: 28),
                child: isDesktop
                    ? IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: List.generate(points.length, (index) {
                            final isLast = index == points.length - 1;
                            return Expanded(
                              child: Container(
                                padding: EdgeInsets.only(
                                  left: index == 0 ? 0 : 24,
                                  right: isLast ? 0 : 24,
                                ),
                                decoration: isLast
                                    ? null
                                    : const BoxDecoration(
                                        border: Border(
                                          right: BorderSide(
                                            color: LandingPalette.onDarkRule,
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                child: _CivicPointBlock(point: points[index]),
                              ),
                            );
                          }),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(points.length, (index) {
                          final isLast = index == points.length - 1;
                          return Padding(
                            padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
                            child: _CivicPointBlock(point: points[index]),
                          );
                        }),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CivicPointBlock extends StatelessWidget {
  final CivicAccessPoint point;

  const _CivicPointBlock({required this.point});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          point.title,
          style: LandingTypography.subheading(
            17,
            color: LandingPalette.onDarkPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          point.description,
          style: LandingTypography.body(
            14.5,
            color: LandingPalette.onDarkSecondary,
          ),
        ),
      ],
    );
  }
}
