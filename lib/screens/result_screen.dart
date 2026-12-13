import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:juslegal/core/core.dart';
import 'package:juslegal/l10n/gen/app_localizations.dart';
import '../models/legal_result_model.dart';
import '../models/saved_case_model.dart';

import '../providers/ai_provider.dart';
import '../providers/cases_provider.dart';
import '../providers/problem_provider.dart';
import '../widgets/authority_card.dart';
import '../widgets/case_header_image_widget.dart';
import '../widgets/shimmer_loader.dart';
import '../widgets/step_card.dart';
import '../widgets/legal_disclaimer_banner.dart';

class ResultScreen extends ConsumerStatefulWidget {
  final LegalResultModel? initialResult;

  const ResultScreen({super.key, this.initialResult});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  ({Color color, String label}) _confidenceMeta(AppLocalizations l10n, int confidence) {
    if (confidence > 70) return (color: AppColors.mustardGold, label: l10n.strongCase);
    if (confidence >= 40) return (color: AppColors.slateBlue, label: l10n.moderateCase);
    return (color: AppColors.error, label: l10n.weakCase);
  }

  Widget _maybeTruncatedLawChip(String text) {
    final isTruncated = text.length > 30;
    final displayText = isTruncated ? '${text.substring(0, 27)}...' : text;
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.maroonTint,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.maroon.withValues(alpha: 0.25)),
      ),
      child: Text(
        displayText,
        style: const TextStyle(
          color: AppColors.deepNavy,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    if (!isTruncated) return chip;
    return Tooltip(message: text, child: chip);
  }

  void _share(LegalResultModel result) {
    final text = StringBuffer()
      ..writeln('JusLegal Analysis for ${result.category}')
      ..writeln()
      ..writeln('Legal Analysis: ${result.lawSummary}')
      ..writeln('Relevant Law: ${result.applicableLaw}')
      ..writeln()
      ..writeln('Next Steps:')
      ..writeln(result.steps
          .asMap()
          .entries
          .map((entry) => '${entry.key + 1}. ${entry.value}')
          .join('\n'));

    Share.share(text.toString());
  }

  Future<void> _saveCase(
      BuildContext context, WidgetRef ref, LegalResultModel result) async {
    final l10n = AppLocalizations.of(context);
    final problem = ref.read(problemProvider);

    final caseModel = SavedCaseModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      category: result.category,
      problemSnippet: problem.description.length > 100
          ? '${problem.description.substring(0, 97)}...'
          : problem.description,
      date: DateTime.now(),
      status: 'Active',
      resultJson: result.toJson(),
    );

    try {
      await ref.read(casesProvider.notifier).add(caseModel);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.success,
            duration: const Duration(seconds: 2),
            content: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  l10n.caseSavedToMyCases,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.unableToSaveCase),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  void _generateComplaint(BuildContext context) {
    context.push('/home/complaint');
  }

  AppLocalizations _l10n(BuildContext context) => AppLocalizations.of(context);

  Future<void> _launchAuthorityWebsite(String website) async {
    final cleaned = website.trim();
    if (cleaned.isEmpty ||
        cleaned.contains('@') ||
        RegExp(r'^\d').hasMatch(cleaned)) {
      return;
    }
    final uri =
        Uri.parse(cleaned.startsWith('http') ? cleaned : 'https://$cleaned');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = _l10n(context);
    final analysisAsync = ref.watch(analysisProvider);
    final fallbackResult =
        widget.initialResult ?? ref.watch(lastResultProvider);

    return analysisAsync.when(
      data: (state) {
        final result = fallbackResult ?? state.result?.value;
        if (result == null) {
          return _buildNoAnalysisScreen(context, l10n);
        }
        return _buildResultScreen(context, ref, result);
      },
      loading: () {
        if (fallbackResult != null) {
          return _buildResultScreen(context, ref, fallbackResult,
              isRefreshing: true);
        }
        return Scaffold(
          appBar: AppBar(title: Text(l10n.yourLegalAnalysis)),
          body: const ShimmerLoader(),
        );
      },
      error: (error, _) {
        if (fallbackResult != null) {
          return _buildResultScreen(context, ref, fallbackResult,
              errorMessage: error.toString());
        }
        return _buildErrorScreen(context, ref, l10n, error.toString());
      },
    );
  }

  Widget _buildNoAnalysisScreen(
      BuildContext context, AppLocalizations l10n) {
    return Scaffold(
      appBar: AppBar(title: Text(l10n.yourLegalAnalysis)),
      body: Center(
        child: Text(
          l10n.noAnalysisAvailable,
          style: const TextStyle(
            color: Color(0xFF1F2937),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorScreen(
      BuildContext context, WidgetRef ref, AppLocalizations l10n, String errorMessage) {
    return Scaffold(
      appBar: AppBar(title: Text(l10n.yourLegalAnalysis)),
      body: Center(
        child: Card(
          color: AppTheme.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppTheme.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppTheme.error,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.somethingWentWrong,
                  style: const TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  errorMessage,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    ref.invalidate(analysisProvider);
                  },
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultScreen(
    BuildContext context,
    WidgetRef ref,
    LegalResultModel result, {
    bool isRefreshing = false,
    String? errorMessage,
  }) {
    final l10n = _l10n(context);
    final canGenerateComplaint = result.steps.isNotEmpty;
    final generateComplaintButton = ElevatedButton(
      onPressed: canGenerateComplaint
          ? () {
              HapticFeedback.lightImpact();
              _generateComplaint(context);
            }
          : null,
      child: Text(l10n.generateComplaint),
    );
    final generateComplaintButtonWithState = canGenerateComplaint
        ? generateComplaintButton
        : Tooltip(
          message: l10n.analysisIncomplete,
            child: AbsorbPointer(child: generateComplaintButton),
          );

    return Scaffold(
      backgroundColor: AppColors.warmOffWhite,
      appBar: AppBar(
        backgroundColor: AppColors.warmOffWhite,
        foregroundColor: AppColors.deepNavy,
        iconTheme: const IconThemeData(color: AppColors.deepNavy),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: AppColors.divider,
            height: 1,
          ),
        ),
        title: Text(
          l10n.yourLegalAnalysis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.deepNavy,
                fontWeight: FontWeight.w800,
              ),
        ),
        actions: [
          IconButton(
            onPressed: () => _share(result),
            icon: const Icon(Icons.share_outlined, color: AppColors.deepNavy),
          ),
        ],
      ),
      body: Column(
        children: [
          if (isRefreshing || errorMessage != null)
            Container(
              width: double.infinity,
              color: errorMessage != null ? const Color(0xFFFDE8E8) : AppColors.paleBlue,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              child: Row(
                children: [
                  Icon(
                    errorMessage != null ? Icons.error_outline : Icons.refresh,
                    color: errorMessage != null
                        ? const Color(0xFF9B1C1C)
                        : AppColors.deepNavy,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      errorMessage ?? l10n.updatingAnalysisStatus,
                      style: TextStyle(
                        color: errorMessage != null
                            ? const Color(0xFF9B1C1C)
                            : AppColors.deepNavy,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (errorMessage != null)
                    TextButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        ref.invalidate(analysisProvider);
                      },
                      child: Text(
                        l10n.retry,
                        style: const TextStyle(
                          color: Color(0xFF9B1C1C),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CaseHeaderImageWidget(
                    caseTitle: result.category,
                    category: result.applicableLaw,
                  ),
                  const SizedBox(height: 20),
                  _buildConfidenceScore(Theme.of(context), _l10n(context), result.confidence),
                  const SizedBox(height: 24),
                  _ReportCard(
                    title: l10n.yourRights,
                    icon: Icons.gavel_rounded,
                    child: _buildRightsContent(Theme.of(context), result),
                  ),
                  const SizedBox(height: 16),
                  _ReportCard(
                    title: l10n.recommendedSteps,
                    icon: Icons.checklist_rtl_rounded,
                    child: _buildStepsContent(result),
                  ),
                  const SizedBox(height: 16),
                  _ReportCard(
                    title: l10n.relevantLaws,
                    icon: Icons.menu_book_rounded,
                    child: _buildLawsContent(result),
                  ),
                  const SizedBox(height: 16),
                  _ReportCard(
                    title: l10n.authoritiesToContact,
                    icon: Icons.account_balance_rounded,
                    child: _buildAuthoritiesContent(result),
                  ),
                  const SizedBox(height: 16),
                  const LegalDisclaimerBanner(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            decoration: const BoxDecoration(
              color: AppColors.warmOffWhite,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      _saveCase(context, ref, result);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.deepNavy,
                      side: const BorderSide(color: AppColors.deepNavy, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      l10n.saveCase,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: generateComplaintButtonWithState,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfidenceScore(
      ThemeData theme, AppLocalizations l10n, int confidence) {
    final meta = _confidenceMeta(l10n, confidence);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.confidenceScore,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
            Flexible(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$confidence%',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: meta.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      meta.label,
                      textAlign: TextAlign.right,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: meta.color),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: confidence / 100,
            backgroundColor: AppColors.paleBlue,
            color: meta.color,
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildRightsContent(ThemeData theme, LegalResultModel result) {
    final rights = result.rightsAvailable;
    if (rights != null && rights.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rights
            .map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('- ', style: TextStyle(fontSize: 16)),
                      Expanded(
                        child: Text(
                          r,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: AppTheme.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ))
            .toList(),
      );
    }

    return Text(
      result.userRights,
      style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.textPrimary),
    );
  }

  Widget _buildStepsContent(LegalResultModel result) {
    final steps = result.steps;
    return Column(
      children: steps.asMap().entries.map((entry) {
        final isLast = entry.key == steps.length - 1;
        return DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppTheme.border)),
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
            child: StepCard(
              index: entry.key,
              text: entry.value,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLawsContent(LegalResultModel result) {
    final laws = result.relevantLaws;
    final chips = laws != null && laws.isNotEmpty
        ? laws.map((law) {
            final text = (law['law'] ?? law['section'] ?? '').toString();
            return _maybeTruncatedLawChip(text);
          }).toList()
        : [
            _maybeTruncatedLawChip(
              result.applicableLaw.isNotEmpty
                  ? result.applicableLaw
                  : AppLocalizations.of(context).unknown,
            ),
          ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: chips,
    );
  }

  Widget _buildAuthoritiesContent(LegalResultModel result) {
    if ((result.authoritiesDetailed ?? []).isEmpty &&
        result.authorities.isEmpty) {
      return Text(AppLocalizations.of(context).noAuthoritiesListedForThisCase);
    }
    return Column(
      children:
          (result.authoritiesDetailed ?? result.authorities).map((authority) {
        final map = Map<String, String>.from(authority as Map);
        final website = map['official_website'] ??
            map['officialWebsite'] ??
            map['website'] ??
            map['contact'] ??
            '';
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AuthorityCard(
            name: map['name'] ?? 'Authority',
            purpose: map['description'] ??
                map['purpose'] ??
                map['why_relevant'] ??
                map['action'],
            action: website.isNotEmpty
                ? AppLocalizations.of(context).visitWebsite
                : AppLocalizations.of(context).learnMoreAction,
            onAction: website.isNotEmpty
                ? () => _launchAuthorityWebsite(website)
                : () {},
          ),
        );
      }).toList(),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _ReportCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08162B49),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            color: AppColors.paleBlue,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: AppColors.deepNavy, size: 18),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.deepNavy,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }
}
