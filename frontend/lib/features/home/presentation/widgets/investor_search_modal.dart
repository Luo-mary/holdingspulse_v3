import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/transparency_badge.dart';
import '../../../../core/widgets/upgrade_prompt.dart';
import '../../models/investor_card_model.dart';
import '../../providers/home_provider.dart';
import '../../providers/investor_tracking_provider.dart';

/// Modal bottom sheet for searching and adding investors.
///
/// Features:
/// - Search by investor name
/// - Shows results with investor type and transparency
/// - Checks subscription limits before adding
/// - Shows calm UpgradePrompt if limit exceeded
class InvestorSearchModal extends ConsumerStatefulWidget {
  const InvestorSearchModal({super.key});

  /// Show the modal
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => const InvestorSearchModal(),
      ),
    );
  }

  @override
  ConsumerState<InvestorSearchModal> createState() =>
      _InvestorSearchModalState();
}

class _InvestorSearchModalState extends ConsumerState<InvestorSearchModal> {
  final _searchController = TextEditingController();
  final _debouncer = Debouncer(milliseconds: 300);
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    _debouncer.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debouncer.run(() {
      setState(() {
        _searchQuery = value.trim();
      });
    });
  }

  Future<void> _onInvestorSelected(InvestorCardModel investor) async {
    final result = await ref
        .read(investorTrackingProvider.notifier)
        .addInvestor(investor.id);

    if (!mounted) return;

    if (result.success) {
      Navigator.of(context).pop();
      context.push('/investor/${investor.id}');
    } else if (result.limitReached) {
      // Show calm upgrade prompt
      await UpgradePrompt.show(
        context,
        title: 'Tracking Limit Reached',
        message: result.message,
      );
    } else {
      // Show error snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Failed to add investor'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchResults = _searchQuery.isNotEmpty
        ? ref.watch(investorSearchProvider(_searchQuery))
        : const AsyncValue<List<InvestorCardModel>>.data([]);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Add Investor',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          // Search field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              autofocus: true,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                hintText: 'Search by investor name...',
                hintStyle: const TextStyle(
                  color: AppColors.textTertiary,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.textTertiary,
                  size: 20,
                ),
                filled: true,
                fillColor: AppColors.backgroundAlt,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Results
          Expanded(
            child: searchResults.when(
              data: (investors) {
                if (_searchQuery.isEmpty) {
                  return _buildEmptyState();
                }
                if (investors.isEmpty) {
                  return _buildNoResults();
                }
                return _buildResults(investors);
              },
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2,
                ),
              ),
              error: (_, __) => _buildError(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person_search_outlined,
            color: AppColors.textTertiary,
            size: 48,
          ),
          SizedBox(height: 16),
          Text(
            'Search for investors',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try "ARK", "Berkshire", or "Bridgewater"',
            style: TextStyle(
              color: AppColors.textTertiary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.search_off,
            color: AppColors.textTertiary,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            'No investors found for "$_searchQuery"',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            color: AppColors.textTertiary,
            size: 48,
          ),
          SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(List<InvestorCardModel> investors) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: investors.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final investor = investors[index];
        return _InvestorSearchResult(
          investor: investor,
          onTap: () => _onInvestorSelected(investor),
        );
      },
    );
  }
}

class _InvestorSearchResult extends StatefulWidget {
  final InvestorCardModel investor;
  final VoidCallback onTap;

  const _InvestorSearchResult({
    required this.investor,
    required this.onTap,
  });

  @override
  State<_InvestorSearchResult> createState() => _InvestorSearchResultState();
}

class _InvestorSearchResultState extends State<_InvestorSearchResult> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color:
                _isHovered ? AppColors.surfaceLight : AppColors.backgroundAlt,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _isHovered
                  ? AppColors.primary.withValues(alpha: 0.3)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    widget.investor.name.isNotEmpty
                        ? widget.investor.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.investor.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          widget.investor.investorTypeDisplay,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: AppColors.textTertiary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.investor.disclosureTypeDisplay,
                          style: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Transparency badge
              if (widget.investor.transparencyScore != null) ...[
                const SizedBox(width: 8),
                TransparencyBadge.fromScore(
                  widget.investor.transparencyScore!,
                  compact: true,
                ),
              ],
              const SizedBox(width: 8),
              // Add icon
              Icon(
                Icons.add_circle_outline,
                color: _isHovered ? AppColors.primary : AppColors.textTertiary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Simple debouncer for search input
class Debouncer {
  final int milliseconds;
  Timer? _timer;

  Debouncer({required this.milliseconds});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  void dispose() {
    _timer?.cancel();
  }
}
