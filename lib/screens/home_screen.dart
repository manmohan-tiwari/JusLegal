import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:juslegal/l10n/gen/app_localizations.dart';


import 'package:juslegal/core/core.dart';
import '../services/auth_handler.dart';
import '../providers/rate_us_provider.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/floating_ai_button.dart';
import '../widgets/hover_stay_reveal_box.dart';
import '../widgets/rate_us_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const SystemUiOverlayStyle _lightSurfaceOverlayStyle =
      SystemUiOverlayStyle(
    statusBarColor: AppColors.surface,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );
  int _tabIndex = 0;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(rateUsProvider.notifier).initAndIncrement();
      if (ref.read(rateUsProvider).shouldShowPrompt) {
        _showRateUsSheet();
      }
    });
  }

  void _showRateUsSheet() {
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const RateUsSheet(),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onTab(int index) {
    if (index == _tabIndex) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
    setState(() => _tabIndex = index);
    switch (index) {
      case 1:
        context.go('/home/cases');
        break;
      case 2:
        context.go('/home/authorities');
        break;
      case 3:
        context.go('/home/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 600;
        final viewPadding = MediaQuery.paddingOf(context);
        final scrollPhysics =
            defaultTargetPlatform == TargetPlatform.android && !kIsWeb
                ? const BouncingScrollPhysics()
                : const ClampingScrollPhysics();
        const homeCategories = _HomeContent.popularCategories;
        final navItems = [
          _BottomNavItem(l10n.home, Icons.home_outlined, Icons.home_rounded),
          _BottomNavItem(
              l10n.myCases, Icons.folder_open_outlined, Icons.folder_rounded),
          _BottomNavItem(
              l10n.authorities, Icons.gavel_outlined, Icons.gavel_rounded),
          _BottomNavItem(
              l10n.settings, Icons.settings_outlined, Icons.settings_rounded),
        ];

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: isDesktop
              ? _DesktopHeader(
                  selectedIndex: _tabIndex,
                  items: navItems,
                  onSelected: _onTab,
                )
              : AppBar(
                  toolbarHeight: 64,
                  titleSpacing: 16,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  backgroundColor: AppColors.warmOffWhite,
                  foregroundColor: AppColors.deepNavy,
                  surfaceTintColor: Colors.transparent,
                  centerTitle: false,
                  systemOverlayStyle: _lightSurfaceOverlayStyle,
                  bottom: const PreferredSize(
                    preferredSize: Size.fromHeight(1),
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.divider,
                    ),
                  ),
                  title: const Align(
                    alignment: Alignment.centerLeft,
                    child: _HeaderLogo(iconHeight: 40),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.settings_outlined, color: AppColors.deepNavy),
                      onPressed: () => context.go('/home/settings'),
                      tooltip: l10n.settings,
                      constraints:
                          const BoxConstraints(minWidth: 48, minHeight: 48),
                    ),
                  ],
                ),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: scrollPhysics,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 1200 : double.infinity,
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      isDesktop ? 32 : 16,
                      isDesktop ? 28 : 16,
                      isDesktop ? 32 : 16,
                      isDesktop ? 36 : 132 + viewPadding.bottom,
                    ),
                    child: _HomeContent(
                      categories: homeCategories,
                      isDesktop: isDesktop,
                    ),
                  ),
                ),
              ),
            ),
          ),
          bottomNavigationBar: isDesktop
              ? null
              : _FloatingBottomNav(
                  selectedIndex: _tabIndex,
                  items: navItems,
                  onSelected: _onTab,
                ),
          floatingActionButton: Padding(
            padding: EdgeInsets.only(
              right: isDesktop ? 8 : 4,
              bottom: isDesktop ? 12 : 84 + viewPadding.bottom,
            ),
            child: _buildFloatingAIButton(),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        );
      },
    );
  }

  Widget _buildFloatingAIButton() {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final l10n = AppLocalizations.of(context);
    final name = user?.displayName?.split(' ').first ?? l10n.there;
    return FloatingAIButton(userName: name);
  }
}

// ---------------------------------------------
// AI Feature Tool model
// ---------------------------------------------

class _AiFeatureTool {
  final String title;
  final String description;
  final IconData icon;
  final String route;
  final String category; // 'chat' | 'documents'

  const _AiFeatureTool({
    required this.title,
    required this.description,
    required this.icon,
    required this.route,
    required this.category,
  });
}

// ---------------------------------------------
// Full feature list
// ---------------------------------------------

// ---------------------------------------------
// Home Content
// ---------------------------------------------

class _HomeContent extends StatelessWidget {
  final List<_PopularLegalCategory> categories;
  final bool isDesktop;

  static const popularCategories = <_PopularLegalCategory>[
    _PopularLegalCategory(
      title: 'Property & Rent',
      description: 'Rent agreements, eviction & security deposit theft',
      icon: Icons.home_work_outlined,
      categoryId: 'Housing & Real Estate',
    ),
    _PopularLegalCategory(
      title: 'Employment & Salary',
      description: 'Withheld salary, termination & workplace rights',
      icon: Icons.work_outline_rounded,
      categoryId: 'Employment',
    ),
    _PopularLegalCategory(
      title: 'Money Recovery & Cheque',
      description: 'Cheque bounce (Sec 138) & debt recovery notices',
      icon: Icons.account_balance_wallet_outlined,
      categoryId: 'Banking & UPI Fraud',
    ),
    _PopularLegalCategory(
      title: 'Cyber Crime & Bank Fraud',
      description: 'Account freeze, 1930 portal & online financial fraud',
      icon: Icons.shield_outlined,
      categoryId: 'Banking & UPI Fraud',
    ),
  ];

  const _HomeContent({
    required this.categories,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final aiChatTools = [
      _AiFeatureTool(
        title: l10n.toolAiLawyerChatTitle,
        description: l10n.toolAiLawyerChatDesc,
        icon: Icons.chat_bubble_outline_rounded,
        route: '/home/ai-lawyer-chat',
        category: 'chat',
      ),
      _AiFeatureTool(
        title: l10n.toolCaseAnalysisTitle,
        description: l10n.toolCaseAnalysisDesc,
        icon: Icons.track_changes_rounded,
        route: '/home/analyzer',
        category: 'chat',
      ),
    ];
    final documentTools = [
      _AiFeatureTool(
        title: l10n.toolLegalWritingTitle,
        description: l10n.toolLegalWritingDesc,
        icon: Icons.edit_note_rounded,
        route: '/home/legal-writing',
        category: 'documents',
      ),
      _AiFeatureTool(
        title: l10n.toolDocumentReviewTitle,
        description: l10n.toolDocumentReviewDesc,
        icon: Icons.fact_check_outlined,
        route: '/home/document-review',
        category: 'documents',
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppAnimations.fadeSlideIn(
          _HeroSection(isDesktop: isDesktop),
          duration: const Duration(milliseconds: 300),
        ),
        const SizedBox(height: 24),

        // -- Core Legal Hubs --------------------------------
        const _SectionLabel('Core Legal Hubs'),
        const SizedBox(height: 6),
        const Text(
          'Draft court documents, audit agreements, or resolve legal disputes with AI.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 16),
        _ThreeActionHubs(isDesktop: isDesktop),
        const SizedBox(height: 32),

        // -- High-Impact Legal Categories ------------------
        _SectionLabel(l10n.exploreLegalCategories),
        const SizedBox(height: 16),
        if (categories.isEmpty)
          const EmptyStateWidget(
            icon: Icons.category_outlined,
            title: 'No categories available',
            subtitle: 'Please check back later for legal topics.',
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns =
                  isDesktop ? 4 : (constraints.maxWidth < 360 ? 1 : 2);
              final spacing = isDesktop ? 14.0 : 12.0;
              final itemWidth =
                  (constraints.maxWidth - (spacing * (columns - 1))) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: List.generate(categories.length, (index) {
                  return SizedBox(
                    width: itemWidth,
                    child: AppAnimations.staggeredListItem(
                      _CategoryCard(
                        category: categories[index],
                        onTap: () => context.go(
                          '/home/analyzer?category=${Uri.encodeComponent(categories[index].categoryId)}',
                        ),
                      ),
                      index,
                    ),
                  );
                }),
              );
            },
          ),
        const SizedBox(height: 16),
        Center(
          child: TextButton(
            onPressed: () => context.go('/home/analyzer'),
            child: Text(l10n.showAllCategories),
          ),
        ),

        // -- AI Chat & Analysis Tools ----------------------
        SizedBox(height: isDesktop ? 32 : 28),
        _SectionLabel(l10n.aiChatLegalQueriesAndAnalysis),
        const SizedBox(height: 6),
        Text(
          l10n.instantAIPoweredLegalGuidanceAtYourFingertips,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 16),
        AppAnimations.fadeSlideIn(
          _AiToolsGrid(tools: aiChatTools, isDesktop: isDesktop),
          delay: const Duration(milliseconds: 50),
        ),

        // -- Documents & Contracts Tools -------------------
        SizedBox(height: isDesktop ? 32 : 28),
        _SectionLabel(l10n.documentsAndContracts),
        const SizedBox(height: 6),
        Text(
          l10n.generateReviewAndNegotiateLegalDocumentsWithAI,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 16),
        AppAnimations.fadeSlideIn(
          _AiToolsGrid(tools: documentTools, isDesktop: isDesktop),
          delay: const Duration(milliseconds: 90),
        ),

      ],
    );
  }
}

// ---------------------------------------------
// AI Tools Grid
// ---------------------------------------------

class _AiToolsGrid extends StatelessWidget {
  final List<_AiFeatureTool> tools;
  final bool isDesktop;

  const _AiToolsGrid({required this.tools, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = isDesktop ? 4 : (constraints.maxWidth < 360 ? 1 : 2);
        const spacing = 12.0;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: List.generate(tools.length, (index) {
            return SizedBox(
              width: itemWidth,
              child: AppAnimations.staggeredListItem(
                _AiToolCard(
                  tool: tools[index],
                  onTap: () => context.push(tools[index].route),
                ),
                index,
              ),
            );
          }),
        );
      },
    );
  }
}

// ---------------------------------------------
// AI Tool Card
// ---------------------------------------------

class _AiToolCard extends StatelessWidget {
  final _AiFeatureTool tool;
  final VoidCallback onTap;

  const _AiToolCard({required this.tool, required this.onTap});

  Color get _accentColor =>
      tool.category == 'documents' ? AppColors.maroon : AppColors.slateBlue;

  Color get _iconBg => tool.category == 'documents'
      ? AppColors.maroonTint
      : AppColors.paleBlue;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return HoverStayRevealBox(
      onTap: onTap,
      borderRadius: radius,
      builder: (context, isRevealed) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: radius,
            border: Border.all(
              color: isRevealed
                  ? _accentColor.withValues(alpha: 0.5)
                  : AppColors.border,
              width: isRevealed ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isRevealed
                    ? _accentColor.withValues(alpha: 0.14)
                    : const Color(0x0A162B49),
                blurRadius: isRevealed ? 14 : 10,
                offset: Offset(0, isRevealed ? 5 : 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon circle
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  tool.icon,
                  color: _accentColor,
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),

              // Title
              Text(
                tool.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
              ),

              // Description (revealed on hover or mobile stay)
              HoverRevealContent(
                isRevealed: isRevealed,
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  tool.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                ),
              ),

              // Action link
              const SizedBox(height: 12),
              Text(
                'Open',
                style: TextStyle(
                  color: _accentColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------
// Existing widgets below - unchanged
// ---------------------------------------------

class _HeroSection extends StatelessWidget {
  final bool isDesktop;

  const _HeroSection({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = isDesktop ? 44.0 : 22.0;
    final verticalPadding = isDesktop ? 40.0 : 28.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: AppColors.deepNavy,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: AppColors.deepNavyDark, width: 1),
      ),
      child: _HeroContent(isDesktop: isDesktop),
    );
  }
}

class _HeroContent extends StatelessWidget {
  final bool isDesktop;

  const _HeroContent({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final compactMobile = !isDesktop && screenWidth <= 360;
    final headlineStyle = TextStyle(
      fontFamily: 'NotoSerif',
      fontFamilyFallback: const ['Georgia', 'Times New Roman', 'serif'],
      color: Colors.white,
      fontSize: isDesktop ? 36 : (compactMobile ? 25 : 29),
      fontWeight: FontWeight.w700,
      height: 1.18,
      letterSpacing: -0.2,
    );
    final bodyStyle = TextStyle(
      fontFamily: 'IBMPlexSans',
      fontFamilyFallback: const ['NotoSansDevanagari', 'sans-serif'],
      color: AppColors.paleBlue,
      fontSize: compactMobile ? 13.5 : 15,
      fontWeight: FontWeight.w400,
      height: 1.55,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Text(
            'Navigate Indian Law with Confidence',
            style: headlineStyle,
          ),
        ),
        SizedBox(height: compactMobile ? 10 : 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Text(
            'Clear, AI-powered legal guidance and practical next steps for the moments that matter.',
            style: bodyStyle,
          ),
        ),
        SizedBox(height: compactMobile ? 18 : 22),
        SizedBox(
          width: isDesktop ? null : double.infinity,
          child: ElevatedButton(
            onPressed: () => context.go('/home/analyzer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.maroon,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(210, 50),
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusS),
              ),
              textStyle: const TextStyle(
                fontFamily: 'IBMPlexSans',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            child: const Text('Start Case Analysis'),
          ),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final _PopularLegalCategory category;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTheme.radiusL);
    return AppAnimations.pressScale(
      onTap: onTap,
      borderRadius: radius,
      splashColor: AppColors.navyBlue.withValues(alpha: 0.1),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: radius,
          border: Border.all(color: AppColors.outline),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.paleBlue,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                category.icon,
                color: AppColors.deepNavy,
                size: 26,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                category.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.deepNavy,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              category.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.navyBlue,
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularLegalCategory {
  final String title;
  final String description;
  final IconData icon;
  final String categoryId;

  const _PopularLegalCategory({
    required this.title,
    required this.description,
    required this.icon,
    required this.categoryId,
  });

  String get name => title;
}

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel(this.title);

  String _formatHeading(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return trimmed;
    final hasLowercase = RegExp(r'[a-z]').hasMatch(trimmed);
    if (hasLowercase) return trimmed;
    const smallWords = {'and', 'of', 'the', 'for', 'in', 'to', 'with'};
    final words = trimmed.split(RegExp(r'\s+'));
    return List.generate(words.length, (index) {
      final word = words[index];
      if (word == 'AI' || word == 'RTI') return word;
      final lower = word.toLowerCase();
      if (index > 0 && smallWords.contains(lower)) return lower;
      return lower[0].toUpperCase() + lower.substring(1);
    }).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _formatHeading(title),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontFamily: 'NotoSerif',
        fontFamilyFallback: ['Georgia', 'Times New Roman', 'serif'],
        color: AppColors.deepNavy,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
    );
  }
}

class _DesktopHeader extends StatelessWidget implements PreferredSizeWidget {
  final int selectedIndex;
  final List<_BottomNavItem> items;
  final ValueChanged<int> onSelected;

  const _DesktopHeader({
    required this.selectedIndex,
    required this.items,
    required this.onSelected,
  });

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      systemOverlayStyle: _HomeScreenState._lightSurfaceOverlayStyle,
      toolbarHeight: preferredSize.height,
      titleSpacing: 24,
      backgroundColor: AppColors.warmOffWhite,
      scrolledUnderElevation: 0,
      elevation: 0,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: AppColors.divider),
      ),
      title: const Align(
        alignment: Alignment.centerLeft,
        child: _HeaderLogo(iconHeight: 44),
      ),
      actions: [
        ...List.generate(items.length, (index) {
          final selected = selectedIndex == index;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: TextButton.icon(
              onPressed: () => onSelected(index),
              icon: Icon(
                selected ? items[index].selectedIcon : items[index].icon,
                size: 18,
                color: selected ? Colors.white : AppColors.navyBlue,
              ),
              label: Text(
                items[index].label,
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.navyBlue,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
              style: TextButton.styleFrom(
                backgroundColor:
                    selected ? AppColors.maroon : Colors.transparent,
                minimumSize: const Size(48, 44),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusS),
                ),
              ),
            ),
          );
        }),
        const SizedBox(width: 20),
      ],
    );
  }
}

class _HeaderLogo extends StatelessWidget {
  final double iconHeight;

  const _HeaderLogo({required this.iconHeight});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      height: iconHeight,
      fit: BoxFit.contain,
    );
  }
}

class _FloatingBottomNav extends StatelessWidget {
  final int selectedIndex;
  final List<_BottomNavItem> items;
  final ValueChanged<int> onSelected;

  const _FloatingBottomNav({
    required this.selectedIndex,
    required this.items,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.deepNavy,
              borderRadius: BorderRadius.circular(AppTheme.radiusXL),
              border: Border.all(color: const Color(0x26FAF8F2)),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowStrong,
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: List.generate(items.length, (index) {
                final item = items[index];
                final selected = index == selectedIndex;

                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                    onTap: () => onSelected(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.maroon
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppTheme.radiusM),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            selected ? item.selectedIcon : item.icon,
                            color: selected
                                ? Colors.white
                                : AppColors.paleBlue,
                            size: 22,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : AppColors.paleBlue,
                              fontSize: 11,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  const _BottomNavItem(this.label, this.icon, this.selectedIcon);
}

// ---------------------------------------------
// 3 Core Legal Hubs (Asymmetric Navy Primary + Ruled Folio Ledger)
// ---------------------------------------------

class _ThreeActionHubs extends StatelessWidget {
  final bool isDesktop;

  const _ThreeActionHubs({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final disputeHub = _HubData(
      title: 'Resolve Legal Disputes',
      subtitle:
          'Withheld salary, security deposit theft, money recovery, or cyber fraud — get exact Indian laws and step-by-step action plans.',
      icon: Icons.gavel_rounded,
      buttonText: 'Solve Dispute',
      onTap: () => context.go('/home/analyzer'),
    );

    final draftingHub = _HubData(
      title: 'Draft Legal Documents',
      subtitle:
          'Rent Agreements, 15-Day Legal Demand Notices, Cheque Bounce, Affidavits & RTIs with instant PDF download.',
      icon: Icons.edit_document,
      buttonText: 'Create Document',
      onTap: () => context.push('/home/legal-writing'),
    );

    final auditHub = _HubData(
      title: 'Audit & Review Contracts',
      subtitle:
          'Scan leases, offer letters & NDAs before signing. Detect one-sided clauses, lock-in penalties & get a Safety Score.',
      icon: Icons.fact_check_outlined,
      buttonText: 'Audit Document',
      onTap: () => context.push('/home/document-review'),
    );

    if (isDesktop) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 5,
              child: _FeaturedDisputeHub(data: disputeHub),
            ),
            const SizedBox(width: 20),
            Expanded(
              flex: 7,
              child: _RuledDocumentHubs(
                first: draftingHub,
                second: auditHub,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FeaturedDisputeHub(data: disputeHub),
        const SizedBox(height: 16),
        _RuledDocumentHubs(
          first: draftingHub,
          second: auditHub,
        ),
      ],
    );
  }
}

class _HubData {
  final String title;
  final String subtitle;
  final IconData icon;
  final String buttonText;
  final VoidCallback onTap;

  const _HubData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.buttonText,
    required this.onTap,
  });
}

class _FeaturedDisputeHub extends StatelessWidget {
  final _HubData data;

  const _FeaturedDisputeHub({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.deepNavy,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: AppColors.deepNavyDark, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                data.icon,
                color: Colors.white,
                size: 26,
              ),
              const SizedBox(height: 16),
              Text(
                data.title,
                style: const TextStyle(
                  fontFamily: 'NotoSerif',
                  fontFamilyFallback: ['Georgia', 'Times New Roman', 'serif'],
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                data.subtitle,
                style: const TextStyle(
                  color: AppColors.paleBlue,
                  fontSize: 14,
                  height: 1.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: data.onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.maroon,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(160, 44),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusS),
              ),
            ),
            child: Text(
              data.buttonText,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RuledDocumentHubs extends StatelessWidget {
  final _HubData first;
  final _HubData second;

  const _RuledDocumentHubs({required this.first, required this.second});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: AppColors.deepNavy, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RuledHubRow(data: first, showBottomBorder: true),
          _RuledHubRow(data: second, showBottomBorder: false),
        ],
      ),
    );
  }
}

class _RuledHubRow extends StatelessWidget {
  final _HubData data;
  final bool showBottomBorder;

  const _RuledHubRow({required this.data, required this.showBottomBorder});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: data.onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: showBottomBorder
            ? const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.outline, width: 1),
                ),
              )
            : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                data.icon,
                color: AppColors.maroon,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: const TextStyle(
                      fontFamily: 'NotoSerif',
                      fontFamilyFallback: ['Georgia', 'Times New Roman', 'serif'],
                      color: AppColors.deepNavy,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    data.subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13.5,
                      height: 1.45,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: data.onTap,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.deepNavy,
                      side: const BorderSide(color: AppColors.deepNavy, width: 1.2),
                      minimumSize: const Size(48, 38),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusS),
                      ),
                    ),
                    child: Text(
                      data.buttonText,
                      style: const TextStyle(
                        color: AppColors.deepNavy,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

