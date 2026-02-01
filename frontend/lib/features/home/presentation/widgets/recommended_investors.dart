import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/transparency_badge.dart';
import '../../../../l10n/app_localizations.dart';
import '../../models/investor_card_model.dart';
import '../../providers/home_provider.dart';
import 'featured_investor.dart'
    show getLocalizedInvestorType, getLocalizedDisclosureType;

/// Recommended investors section showing 3 investor cards.
///
/// Features a shuffle button to load another set of recommendations.
class RecommendedInvestors extends ConsumerWidget {
  const RecommendedInvestors({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommendedAsync = ref.watch(recommendedInvestorsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with title and shuffle button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)?.recommendedInvestors ??
                  'Recommended Investors',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
              ),
            ),
            _ShuffleButton(
              onTap: () =>
                  ref.read(recommendedInvestorsProvider.notifier).shuffle(),
              isLoading: recommendedAsync.isLoading,
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Investor cards
        recommendedAsync.when(
          data: (investors) => _InvestorCardList(investors: investors),
          loading: () => const _InvestorCardListSkeleton(),
          error: (_, __) => const _InvestorCardListSkeleton(),
        ),
      ],
    );
  }
}

class _ShuffleButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool isLoading;

  const _ShuffleButton({
    required this.onTap,
    required this.isLoading,
  });

  @override
  State<_ShuffleButton> createState() => _ShuffleButtonState();
}

class _ShuffleButtonState extends State<_ShuffleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_ShuffleButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading && !oldWidget.isLoading) {
      _controller.repeat();
    } else if (!widget.isLoading && oldWidget.isLoading) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.isLoading ? null : widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _isHovered
                ? AppColors.primary.withValues(alpha: 0.15)
                : AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RotationTransition(
                turns: _controller,
                child: const Icon(
                  Icons.refresh,
                  color: AppColors.primary,
                  size: 14,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                AppLocalizations.of(context)?.shuffle ?? 'Shuffle',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvestorCardList extends StatelessWidget {
  final List<InvestorCardModel> investors;

  const _InvestorCardList({required this.investors});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 768;

    if (isWide) {
      // Horizontal layout for wider screens
      return Row(
        children: investors.map((investor) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: investor != investors.last ? 12 : 0,
              ),
              child: _InvestorCard(investor: investor),
            ),
          );
        }).toList(),
      );
    }

    // Vertical layout for mobile
    return Column(
      children: investors.map((investor) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: investor != investors.last ? 12 : 0,
          ),
          child: _InvestorCard(investor: investor),
        );
      }).toList(),
    );
  }
}

class _InvestorCard extends StatefulWidget {
  final InvestorCardModel investor;

  const _InvestorCard({required this.investor});

  @override
  State<_InvestorCard> createState() => _InvestorCardState();
}

class _InvestorCardState extends State<_InvestorCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () => context.push('/investor/${widget.investor.id}'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _isHovered ? AppColors.surfaceLight : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isHovered
                  ? AppColors.primary.withValues(alpha: 0.3)
                  : AppColors.border,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  // Type badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundAlt,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      getLocalizedDisclosureType(
                          context, widget.investor.disclosureType),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Transparency badge
                  if (widget.investor.transparencyScore != null)
                    TransparencyBadge.fromScore(
                      widget.investor.transparencyScore!,
                      compact: true,
                      showLabel: false,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              // Name
              Text(
                widget.investor.name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              // Investor type
              Text(
                getLocalizedInvestorType(context, widget.investor.investorType),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              if (widget.investor.description != null) ...[
                const SizedBox(height: 8),
                Text(
                  widget.investor.description!,
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 11,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InvestorCardListSkeleton extends StatelessWidget {
  const _InvestorCardListSkeleton();

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 768;

    if (isWide) {
      return Row(
        children: List.generate(3, (index) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index < 2 ? 12 : 0),
              child: const _InvestorCardSkeleton(),
            ),
          );
        }),
      );
    }

    return Column(
      children: List.generate(3, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index < 2 ? 12 : 0),
          child: const _InvestorCardSkeleton(),
        );
      }),
    );
  }
}

class _InvestorCardSkeleton extends StatelessWidget {
  const _InvestorCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.backgroundAlt,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const Spacer(),
              Container(
                width: 24,
                height: 20,
                decoration: BoxDecoration(
                  color: AppColors.backgroundAlt,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.backgroundAlt,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 80,
            height: 12,
            decoration: BoxDecoration(
              color: AppColors.backgroundAlt,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}
