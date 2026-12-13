import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/landing_content.dart';
import 'landing_theme.dart';

/// Modernized Indian legal docket & RTI folio specimen shown in the hero.
///
/// Hosts the page's single deliberate motion: the circular statutory ink seal
/// settles once on initial load (respecting reduced-motion preferences).
class CitizenBriefSpecimen extends StatefulWidget {
  const CitizenBriefSpecimen({super.key});

  @override
  State<CitizenBriefSpecimen> createState() => _CitizenBriefSpecimenState();
}

class _CitizenBriefSpecimenState extends State<CitizenBriefSpecimen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sealController;
  late final Animation<double> _sealOpacity;
  late final Animation<double> _sealScale;
  bool _hasAnimated = false;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _sealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _sealOpacity = CurvedAnimation(
      parent: _sealController,
      curve: Curves.easeOut,
    );
    _sealScale = Tween<double>(begin: 1.12, end: 1.0).animate(
      CurvedAnimation(
        parent: _sealController,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasAnimated) {
      _hasAnimated = true;
      final reduceMotion =
          MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      if (reduceMotion) {
        _sealController.value = 1.0;
      } else {
        _sealController.forward();
      }
    }
  }

  @override
  void dispose() {
    _sealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fields = _selectedTab == 0
        ? LandingContent.caseBriefFields
        : LandingContent.rtiDraftFields;
    final docketHeading = _selectedTab == 0
        ? 'Citizen Case Analysis Brief'
        : 'Right to Information Draft';
    final statutoryNote = _selectedTab == 0
        ? 'Prepared under Consumer Protection Act, 2019'
        : 'Prepared under RTI Act, 2005 (Form A format)';

    return Container(
      decoration: BoxDecoration(
        color: LandingPalette.sheet,
        border: Border.all(color: LandingPalette.navy, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Official Gazette-style double rule at top of folio
          Container(height: 4, color: LandingPalette.navy),
          const SizedBox(height: 2),
          Container(height: 1.5, color: LandingPalette.maroon),

          // Specimen document mode toggle
          Container(
            decoration: const BoxDecoration(
              color: LandingPalette.sheetTint,
              border: Border(
                bottom: BorderSide(color: LandingPalette.rule, width: 1),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  'Sample output preview',
                  style: LandingTypography.bodyStrong(
                    13,
                    color: LandingPalette.inkSecondary,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SpecimenTabButton(
                      label: 'Case Brief',
                      selected: _selectedTab == 0,
                      onTap: () => setState(() => _selectedTab = 0),
                    ),
                    const SizedBox(width: 6),
                    _SpecimenTabButton(
                      label: 'RTI Draft',
                      selected: _selectedTab == 1,
                      onTap: () => setState(() => _selectedTab = 1),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Folio body with official seal stamp in the top-right corner
          Padding(
            padding: const EdgeInsets.all(22),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  right: 0,
                  child: FadeTransition(
                    opacity: _sealOpacity,
                    child: ScaleTransition(
                      scale: _sealScale,
                      child: const _StatutorySealMark(),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 84),
                      child: Text(
                        docketHeading,
                        style: LandingTypography.heading(19),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(right: 84),
                      child: Text(
                        statutoryNote,
                        style: LandingTypography.bodyStrong(
                          13,
                          color: LandingPalette.maroon,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, thickness: 1, color: LandingPalette.navy),
                    const SizedBox(height: 14),
                    ...List.generate(fields.length, (index) {
                      final item = fields[index];
                      final isLast = index == fields.length - 1;
                      return Container(
                        padding: EdgeInsets.only(
                          top: index == 0 ? 0 : 12,
                          bottom: isLast ? 0 : 12,
                        ),
                        decoration: isLast
                            ? null
                            : const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: LandingPalette.rule,
                                    width: 1,
                                  ),
                                ),
                              ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.label,
                              style: LandingTypography.bodyStrong(
                                12,
                                color: LandingPalette.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.value,
                              style: LandingTypography.body(
                                14,
                                color: LandingPalette.inkPrimary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),

          // Bottom civic stamp bar
          Container(
            decoration: const BoxDecoration(
              color: LandingPalette.sheetTint,
              border: Border(
                top: BorderSide(color: LandingPalette.rule, width: 1),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_outlined,
                  size: 16,
                  color: LandingPalette.maroon,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Includes English & Hindi support plus exportable PDF drafts.',
                    style: LandingTypography.body(
                      12.5,
                      color: LandingPalette.inkSecondary,
                    ),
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

class _SpecimenTabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SpecimenTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? LandingPalette.navy : LandingPalette.sheet,
          border: Border.all(
            color: selected ? LandingPalette.navy : LandingPalette.rule,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: LandingTypography.bodyStrong(
            12.5,
            color: selected ? Colors.white : LandingPalette.inkPrimary,
          ),
        ),
      ),
    );
  }
}

/// Minimal geometric ink-stamp seal evoking Indian civic & judicial stamps.
class _StatutorySealMark extends StatelessWidget {
  const _StatutorySealMark();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      excludeSemantics: true,
      child: SizedBox(
        width: 72,
        height: 72,
        child: CustomPaint(
          painter: _SealPainter(),
          child: Center(
            child: Transform.rotate(
              angle: -0.14,
              child: Text(
                'India\nCivic Desk',
                textAlign: TextAlign.center,
                style: LandingTypography.bodyStrong(
                  9.5,
                  color: LandingPalette.maroon,
                ).copyWith(height: 1.15),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SealPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 2;
    final innerRadius = outerRadius - 6;

    final outerPaint = Paint()
      ..color = LandingPalette.maroon.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final innerPaint = Paint()
      ..color = LandingPalette.maroon.withValues(alpha: 0.52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, outerRadius, outerPaint);
    canvas.drawCircle(center, innerRadius, innerPaint);

    // 12 radial tick marks inspired by an official docket stamp
    final tickPaint = Paint()
      ..color = LandingPalette.maroon.withValues(alpha: 0.55)
      ..strokeWidth = 1.1;

    for (var i = 0; i < 12; i++) {
      final angle = (i * math.pi * 2) / 12;
      final start = Offset(
        center.dx + (innerRadius + 1) * math.cos(angle),
        center.dy + (innerRadius + 1) * math.sin(angle),
      );
      final end = Offset(
        center.dx + (outerRadius - 1) * math.cos(angle),
        center.dy + (outerRadius - 1) * math.sin(angle),
      );
      canvas.drawLine(start, end, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
