import 'package:flutter/material.dart';

import '../models/landing_content.dart';
import 'landing_theme.dart';

/// Modernized Indian legal docket & RTI folio preview shown in the hero.
///
/// Uses neutral document iconography (no official/government seal) and renders
/// structured legal fields in a responsive 2-column form table on wide screens.
class CitizenBriefSpecimen extends StatefulWidget {
  const CitizenBriefSpecimen({super.key});

  @override
  State<CitizenBriefSpecimen> createState() => _CitizenBriefSpecimenState();
}

class _CitizenBriefSpecimenState extends State<CitizenBriefSpecimen> {
  int _selectedTab = 0;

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
          // Specimen document mode toggle
          Container(
            decoration: const BoxDecoration(
              color: LandingPalette.sheetTint,
              border: Border(
                bottom: BorderSide(color: LandingPalette.rule, width: 1),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.description_outlined,
                      size: 18,
                      color: LandingPalette.inkSecondary,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Sample Output Preview',
                        style: LandingTypography.bodyStrong(
                          13.5,
                          color: LandingPalette.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _SpecimenTabButton(
                      label: 'Case Brief',
                      selected: _selectedTab == 0,
                      onTap: () => setState(() => _selectedTab = 0),
                    ),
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

          // Folio header & structured form grid
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  docketHeading,
                  style: LandingTypography.heading(20),
                ),
                const SizedBox(height: 4),
                Text(
                  statutoryNote,
                  style: LandingTypography.bodyStrong(
                    13.5,
                    color: LandingPalette.maroon,
                  ),
                ),
                const SizedBox(height: 18),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: LandingPalette.navy,
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final useTwoColumns = constraints.maxWidth >= 520;
                    if (!useTwoColumns) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: List.generate(fields.length, (index) {
                          final item = fields[index];
                          final isLast = index == fields.length - 1;
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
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
                            child: _DocketFieldCell(item: item),
                          );
                        }),
                      );
                    }

                    // 2x2 tabular legal form grid
                    return Column(
                      children: [
                        _DocketGridRow(
                          left: fields[0],
                          right: fields[1],
                          showBottomBorder: true,
                        ),
                        _DocketGridRow(
                          left: fields[2],
                          right: fields[3],
                          showBottomBorder: false,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          // Bottom bilingual & PDF note
          Container(
            decoration: const BoxDecoration(
              color: LandingPalette.sheetTint,
              border: Border(
                top: BorderSide(color: LandingPalette.rule, width: 1),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 16,
                  color: LandingPalette.maroon,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Includes English & Hindi support plus exportable PDF drafts.',
                    style: LandingTypography.body(
                      13,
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

class _DocketGridRow extends StatelessWidget {
  final DocketSpecimenField left;
  final DocketSpecimenField right;
  final bool showBottomBorder;

  const _DocketGridRow({
    required this.left,
    required this.right,
    required this.showBottomBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: showBottomBorder
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: LandingPalette.rule, width: 1),
              ),
            )
          : null,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.fromLTRB(0, 16, 18, 16),
                decoration: const BoxDecoration(
                  border: Border(
                    right: BorderSide(color: LandingPalette.rule, width: 1),
                  ),
                ),
                child: _DocketFieldCell(item: left),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 0, 16),
                child: _DocketFieldCell(item: right),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocketFieldCell extends StatelessWidget {
  final DocketSpecimenField item;

  const _DocketFieldCell({required this.item});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.label,
          style: LandingTypography.bodyStrong(
            12,
            color: LandingPalette.inkMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          item.value,
          style: LandingTypography.body(
            14,
            color: LandingPalette.inkPrimary,
          ),
        ),
      ],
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
