import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/evidence_panel.dart';
import '../../../../core/widgets/disclaimer_block.dart';
import '../../../../core/widgets/transparency_badge.dart';
import '../../providers/investor_detail_provider.dart';

// ============================================================================
// MAIN PAGE
// ============================================================================

/// Investor AI Summary Page - Single scrollable page with sections (no tabs)
///
/// Sections:
/// 0. Header (always visible) - Name, type, disclosure, transparency, disclaimer
/// 1. Executive AI Summary (expanded) - Headline, highlights, hypothetical language
/// 2. Holdings Changes (expanded) - Per-stock cards with embedded trades & evidence
/// 3. Holdings Snapshot (collapsed) - Top holdings table
/// 4. Report (collapsed) - Generate/export
class InvestorDetailPage extends ConsumerStatefulWidget {
  final String investorId;

  const InvestorDetailPage({super.key, required this.investorId});

  @override
  ConsumerState<InvestorDetailPage> createState() => _InvestorDetailPageState();
}

class _InvestorDetailPageState extends ConsumerState<InvestorDetailPage> {
  // Expand/collapse state for top-level sections
  final Map<int, bool> _expandedSections = {
    1: true, // Executive Summary / Portfolio Overview - expanded
    2: true, // Holdings Changes - expanded
    4: false, // Report - collapsed
  };

  // Per-stock state
  final Set<String> _flippedStockCards = {};

  void _toggleSection(int index) {
    setState(() {
      _expandedSections[index] = !(_expandedSections[index] ?? false);
    });
  }

  void _toggleStockFlip(String ticker) {
    setState(() {
      if (_flippedStockCards.contains(ticker)) {
        _flippedStockCards.remove(ticker);
      } else {
        _flippedStockCards.add(ticker);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // No-op: Holdings Snapshot is now embedded inside Portfolio Overview
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    final investorAsync = ref.watch(investorDetailProvider(widget.investorId));
    final changesAsync = ref.watch(investorChangesProvider(widget.investorId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: investorAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Failed to load investor')),
        data: (investor) {
          final stockChanges = changesAsync.valueOrNull ?? [];
          final isChangesLoading = changesAsync.isLoading;

          return SingleChildScrollView(
            padding: EdgeInsets.all(isDesktop ? 32 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section 0: Header (always visible)
                _HeaderSection(
                  investor: investor,
                  onBack: () => context.go('/home'),
                ),
                const SizedBox(height: 24),

                // Section 1: Executive AI Summary
                _ExecutiveSummarySection(
                  investorId: widget.investorId,
                  isExpanded: _expandedSections[1]!,
                  onToggle: () => _toggleSection(1),
                ),

                // Section 2: Holdings Changes (with per-stock trades & evidence)
                _HoldingsChangesSection(
                  investorId: widget.investorId,
                  isExpanded: _expandedSections[2]!,
                  onToggle: () => _toggleSection(2),
                  stockChanges: stockChanges,
                  isLoading: isChangesLoading,
                  flippedStockCards: _flippedStockCards,
                  onToggleStockFlip: _toggleStockFlip,
                ),

                // Section 4: Report
                _ReportSection(
                  investorId: widget.investorId,
                  investor: investor,
                  isExpanded: _expandedSections[4]!,
                  onToggle: () => _toggleSection(4),
                ),

                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// SECTION 0: HEADER (Always Visible)
// ============================================================================

class _HeaderSection extends StatelessWidget {
  final Map<String, dynamic> investor;
  final VoidCallback onBack;

  const _HeaderSection({
    required this.investor,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Back button
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: onBack,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface,
              ),
            ),
            const Spacer(),
          ],
        ),
        const SizedBox(height: 20),

        // Investor header
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  investor['name'][0],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    investor['name'],
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InfoChip(
                        icon: Icons.business,
                        label: investor['investorType'],
                      ),
                      _InfoChip(
                        icon: Icons.schedule,
                        label: investor['updateFrequency'],
                      ),
                      TransparencyBadge.fromScore(
                        investor['transparencyScore'] ?? 50,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Description
        Text(
          investor['description'],
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),

        // Disclaimer banner (always visible)
        const DisclaimerBanner(
          text: 'For educational purposes only. Not investment advice.',
        ),
        const SizedBox(height: 16),

        // Stats row
        Row(
          children: [
            _StatBox(
              label: 'Total Holdings',
              value: '${investor['totalHoldings']}',
            ),
            const SizedBox(width: 12),
            _StatBox(
              label: 'Changes (30d)',
              value: '${investor['changes30d']}',
            ),
            const SizedBox(width: 12),
            _StatBox(
              label: 'Last Update',
              value: investor['lastUpdate'],
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// SECTION 1: EXECUTIVE AI SUMMARY
// ============================================================================

class _ExecutiveSummarySection extends ConsumerStatefulWidget {
  final String investorId;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _ExecutiveSummarySection({
    required this.investorId,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  ConsumerState<_ExecutiveSummarySection> createState() =>
      _ExecutiveSummarySectionState();
}

class _ExecutiveSummarySectionState
    extends ConsumerState<_ExecutiveSummarySection> {
  bool _holdingsExpanded = false;
  bool _showAllHoldings = false;

  @override
  Widget build(BuildContext context) {
    final overviewAsync = ref.watch(portfolioOverviewProvider(widget.investorId));

    return _ExpandableSection(
      title: 'Portfolio Overview',
      icon: Icons.pie_chart_outline,
      isExpanded: widget.isExpanded,
      onToggle: widget.onToggle,
      subtitle: 'Sector breakdown & recent activity',
      child: overviewAsync.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        error: (_, __) => _buildFallbackContent(),
        data: (overview) {
          if (overview == null) return _buildFallbackContent();
          return _buildOverviewContent(overview);
        },
      ),
    );
  }

  Widget _buildOverviewContent(Map<String, dynamic> data) {
    final sectors =
        (data['sector_breakdown'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final recentChanges =
        data['recent_changes'] as Map<String, dynamic>? ?? {};
    final snapshotDate = data['snapshot_date'] as String?;
    final totalPositions = data['total_positions'] as int? ?? 0;

    final summaryText = recentChanges['summary_text'] as String? ?? '';
    final buys =
        (recentChanges['buys'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final sells =
        (recentChanges['sells'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Snapshot metadata
        if (snapshotDate != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Latest snapshot: $snapshotDate  ·  $totalPositions positions',
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 11,
              ),
            ),
          ),

        // Sector breakdown bar chart
        if (sectors.isNotEmpty) ...[
          const Text(
            'Sector Allocation',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          ...sectors.take(8).map((s) => _SectorBar(
                label: s['sector'] as String? ?? 'Other',
                pct: (s['weight_pct'] as num?)?.toDouble() ?? 0,
                count: s['count'] as int? ?? 0,
              )),
          if (sectors.length > 8)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '+${sectors.length - 8} more sectors',
                style: const TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                ),
              ),
            ),
          const SizedBox(height: 16),
        ],

        // Recent changes summary
        const Text(
          'Recent Activity',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        if (summaryText.isNotEmpty)
          Text(
            summaryText,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        if (buys.isNotEmpty || sells.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...buys.take(5).map((b) => _ChangeBadge(
                    ticker: b['ticker'] as String? ?? '',
                    type: b['change_type'] as String? ?? 'added',
                    isBuy: true,
                  )),
              ...sells.take(5).map((s) => _ChangeBadge(
                    ticker: s['ticker'] as String? ?? '',
                    type: s['change_type'] as String? ?? 'reduced',
                    isBuy: false,
                  )),
            ],
          ),
        ],
        if (buys.isEmpty && sells.isEmpty && sectors.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.backgroundAlt,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline,
                    color: AppColors.textTertiary, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'No holdings data available yet. Data will appear after the next ingestion cycle.',
                    style: TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Holdings Snapshot (collapsible sub-section)
        const SizedBox(height: 16),
        _buildHoldingsSnapshot(),

        // Disclaimer
        const SizedBox(height: 12),
        Text(
          'Based on publicly disclosed holdings. This is not investment advice.',
          style: TextStyle(
            color: AppColors.textTertiary.withValues(alpha: 0.7),
            fontSize: 10,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildHoldingsSnapshot() {
    final holdingsAsync =
        ref.watch(investorHoldingsProvider(widget.investorId));
    final holdings = holdingsAsync.valueOrNull ?? [];
    final isLoading = holdingsAsync.isLoading;
    final displayCount = _showAllHoldings ? holdings.length : 10;
    final displayHoldings = holdings.take(displayCount).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tappable header
        InkWell(
          onTap: () => setState(() => _holdingsExpanded = !_holdingsExpanded),
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(
                  _holdingsExpanded
                      ? Icons.expand_less
                      : Icons.expand_more,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 4),
                const Text(
                  'Holdings Snapshot',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                if (holdings.isNotEmpty)
                  Text(
                    '${holdings.length} positions',
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
        ),
        // Collapsible content
        if (_holdingsExpanded) ...[
          const SizedBox(height: 8),
          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (holdings.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No holdings data available',
                  style: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 13,
                  ),
                ),
              ),
            )
          else ...[
            // Table header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.backgroundAlt,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                children: [
                  SizedBox(
                    width: 24,
                    child: Text('#',
                      style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text('Ticker',
                      style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 60,
                    child: Text('Weight',
                      style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                  SizedBox(
                    width: 70,
                    child: Text('Value',
                      style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Holdings rows
            ...List.generate(displayHoldings.length, (index) {
              final h = displayHoldings[index];
              return _HoldingRow(
                rank: index + 1,
                ticker: h.ticker,
                name: h.companyName,
                weight: h.weightPercent,
                value: h.marketValue,
              );
            }),
            if (holdings.length > 10) ...[
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () =>
                      setState(() => _showAllHoldings = !_showAllHoldings),
                  child: Text(
                    _showAllHoldings
                        ? 'Show top 10'
                        : 'View all ${holdings.length} holdings',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ],
      ],
    );
  }

  Widget _buildFallbackContent() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundAlt,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        children: [
          Icon(Icons.cloud_off, color: AppColors.textTertiary, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Portfolio overview unavailable. Connect to backend to see sector breakdown and recent activity.',
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal bar for a single sector in the breakdown chart.
class _SectorBar extends StatelessWidget {
  final String label;
  final double pct;
  final int count;

  const _SectorBar({
    required this.label,
    required this.pct,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final barWidth =
                    (pct / 100).clamp(0.0, 1.0) * constraints.maxWidth;
                return Stack(
                  children: [
                    Container(
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppColors.backgroundAlt,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Container(
                      height: 16,
                      width: barWidth.clamp(2.0, constraints.maxWidth),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 50,
            child: Text(
              '${pct.toStringAsFixed(1)}%',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small badge showing a buy/sell change ticker.
class _ChangeBadge extends StatelessWidget {
  final String ticker;
  final String type;
  final bool isBuy;

  const _ChangeBadge({
    required this.ticker,
    required this.type,
    required this.isBuy,
  });

  @override
  Widget build(BuildContext context) {
    final color = isBuy ? AppColors.success : AppColors.error;
    final prefix = isBuy ? '+' : '-';
    final label = type == 'new'
        ? 'NEW'
        : type == 'sold_out'
            ? 'EXIT'
            : '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '$prefix$ticker${label.isNotEmpty ? ' $label' : ''}',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ============================================================================
// SECTION 2: HOLDINGS CHANGES (Redesigned with per-stock cards)
// ============================================================================

class _HoldingsChangesSection extends StatefulWidget {
  final String investorId;
  final bool isExpanded;
  final VoidCallback onToggle;
  final List<StockChangeItem> stockChanges;
  final bool isLoading;
  final Set<String> flippedStockCards;
  final void Function(String ticker) onToggleStockFlip;

  const _HoldingsChangesSection({
    required this.investorId,
    required this.isExpanded,
    required this.onToggle,
    required this.stockChanges,
    this.isLoading = false,
    required this.flippedStockCards,
    required this.onToggleStockFlip,
  });

  @override
  State<_HoldingsChangesSection> createState() =>
      _HoldingsChangesSectionState();
}

class _HoldingsChangesSectionState extends State<_HoldingsChangesSection> {
  bool _showRest = false;

  /// Parse absolute numeric value from formatted shares string like "+3,883,145"
  static int _parseAbsShares(String formatted) {
    final cleaned = formatted.replaceAll(RegExp(r'[,+\s]'), '');
    return (int.tryParse(cleaned) ?? 0).abs();
  }

  @override
  Widget build(BuildContext context) {
    // Split into buys and sells, sorted by absolute share delta (biggest first)
    final buys = widget.stockChanges
        .where((c) => c.changeType == 'NEW' || c.changeType == 'ADDED')
        .toList()
      ..sort((a, b) =>
          _parseAbsShares(b.sharesDelta).compareTo(_parseAbsShares(a.sharesDelta)));

    final sells = widget.stockChanges
        .where((c) => c.changeType == 'REDUCED' || c.changeType == 'SOLD_OUT')
        .toList()
      ..sort((a, b) =>
          _parseAbsShares(b.sharesDelta).compareTo(_parseAbsShares(a.sharesDelta)));

    final topBuys = buys.take(5).toList();
    final topSells = sells.take(5).toList();

    // Remaining items (buys after top 5 + sells after top 5), sorted by abs delta
    final restBuys = buys.skip(5).toList();
    final restSells = sells.skip(5).toList();
    final rest = [...restBuys, ...restSells]
      ..sort((a, b) =>
          _parseAbsShares(b.sharesDelta).compareTo(_parseAbsShares(a.sharesDelta)));

    return _ExpandableSection(
      title: 'Holdings Changes',
      icon: Icons.swap_vert,
      isExpanded: widget.isExpanded,
      onToggle: widget.onToggle,
      subtitle: 'Last 30 days',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          '${widget.stockChanges.length} changes',
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      child: widget.isLoading
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : widget.stockChanges.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'No changes in the last 30 days',
                      style: TextStyle(
                        color: AppColors.textTertiary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Buys
                    if (topBuys.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Top Buys',
                          style: TextStyle(
                            color: AppColors.success,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ...topBuys.map((item) => _StockChangeCard(
                            investorId: widget.investorId,
                            item: item,
                            isFlipped:
                                widget.flippedStockCards.contains(item.ticker),
                            onToggleFlip: () =>
                                widget.onToggleStockFlip(item.ticker),
                          )),
                      const SizedBox(height: 12),
                    ],

                    // Top Sells
                    if (topSells.isNotEmpty) ...[
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Top Sells',
                          style: TextStyle(
                            color: AppColors.error,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ...topSells.map((item) => _StockChangeCard(
                            investorId: widget.investorId,
                            item: item,
                            isFlipped:
                                widget.flippedStockCards.contains(item.ticker),
                            onToggleFlip: () =>
                                widget.onToggleStockFlip(item.ticker),
                          )),
                    ],

                    // Remaining changes (folded)
                    if (rest.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () =>
                            setState(() => _showRest = !_showRest),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _showRest
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                color: AppColors.textSecondary,
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _showRest
                                    ? 'Hide ${rest.length} more changes'
                                    : 'Show ${rest.length} more changes',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_showRest)
                        ...rest.map((item) => _StockChangeCard(
                              investorId: widget.investorId,
                              item: item,
                              isFlipped: widget.flippedStockCards
                                  .contains(item.ticker),
                              onToggleFlip: () =>
                                  widget.onToggleStockFlip(item.ticker),
                            )),
                    ],
                  ],
                ),
    );
  }
}

// ============================================================================
// PER-STOCK CARD (with flip between front/back)
// ============================================================================

class _StockChangeCard extends ConsumerWidget {
  final String investorId;
  final StockChangeItem item;
  final bool isFlipped;
  final VoidCallback onToggleFlip;

  const _StockChangeCard({
    required this.investorId,
    required this.item,
    required this.isFlipped,
    required this.onToggleFlip,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (child, animation) {
            final rotate = Tween(begin: pi / 2, end: 0.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeInOut),
            );
            return AnimatedBuilder(
              animation: rotate,
              builder: (_, child) {
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(rotate.value),
                  child: child,
                );
              },
              child: child,
            );
          },
          child: isFlipped
              ? _StockChangeCardBack(
                  key: ValueKey('${item.ticker}_back'),
                  investorId: investorId,
                  item: item,
                  onFlipBack: onToggleFlip,
                )
              : _StockChangeCardFront(
                  key: ValueKey('${item.ticker}_front'),
                  item: item,
                  onToggleFlip: onToggleFlip,
                ),
        ),
      ),
    );
  }
}

// ============================================================================
// CARD FRONT: Stock change summary + embedded trade timeline
// ============================================================================

class _StockChangeCardFront extends ConsumerWidget {
  final StockChangeItem item;
  final VoidCallback onToggleFlip;

  const _StockChangeCardFront({
    super.key,
    required this.item,
    required this.onToggleFlip,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBuy = item.changeType == 'NEW' || item.changeType == 'ADDED';
    // Use first trade for estimated value and fund info
    final trade = item.trades.isNotEmpty ? item.trades.first : null;

    return GestureDetector(
      onTap: onToggleFlip,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // BUY/SELL icon
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isBuy
                    ? AppColors.successBackground
                    : AppColors.errorBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isBuy ? Icons.arrow_upward : Icons.arrow_downward,
                color: isBuy ? AppColors.success : AppColors.error,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            // Ticker, name, change type badge, fund badge
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        item.ticker,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _ChangeTypeBadge(
                        type: item.changeType,
                        color: item.changeColor,
                      ),
                      if (trade != null) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundAlt,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            trade.fund,
                            style: const TextStyle(
                              color: AppColors.textTertiary,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.name,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            // Shares delta, est. value, date
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.sharesDelta,
                  style: TextStyle(
                    color: item.changeColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (trade != null)
                  Text(
                    'Est. ${trade.value}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                Text(
                  trade?.date ?? item.date,
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textTertiary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// CARD BACK: Per-stock Evidence & AI Reasoning
// ============================================================================

class _StockChangeCardBack extends ConsumerWidget {
  final String investorId;
  final StockChangeItem item;
  final VoidCallback onFlipBack;

  const _StockChangeCardBack({
    super.key,
    required this.investorId,
    required this.item,
    required this.onFlipBack,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rationaleAsync = ref.watch(companyRationaleProvider(
      (investorId: investorId, ticker: item.ticker),
    ));

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Back header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.fact_check_outlined,
                    size: 14,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Evidence: ${item.ticker}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        item.name,
                        style: const TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onFlipBack,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.backgroundAlt,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          // Per-stock reasoning content — loaded from backend
          Padding(
            padding: const EdgeInsets.all(12),
            child: rationaleAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              error: (_, __) => _buildFallbackContent(),
              data: (rationale) {
                if (rationale == null) return _buildFallbackContent();
                return _buildRationaleContent(rationale);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the full AI rationale content from backend response.
  Widget _buildRationaleContent(Map<String, dynamic> data) {
    final companyOverview = data['company_overview'] as String? ?? '';
    final activitySummary =
        data['investor_activity_summary'] as String? ?? '';
    final rationales =
        (data['possible_rationales'] as List?) ?? [];
    final evidencePanelData =
        data['evidence_panel'] as Map<String, dynamic>?;
    final whatIsUnknown = data['what_is_unknown'] as String? ?? '';
    final disclaimer = data['disclaimer'] as String? ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Company overview
        if (companyOverview.isNotEmpty) ...[
          Text(
            companyOverview,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
        ],

        // Activity summary
        if (activitySummary.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              activitySummary,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Possible rationales with confidence
        if (rationales.isNotEmpty) ...[
          const Text(
            'Possible Rationales',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...rationales.map((r) {
            final hypothesis = r['hypothesis'] as String? ?? '';
            final confidence = r['confidence'] as String? ?? 'low';
            final signals =
                (r['supporting_signals'] as List?)?.cast<String>() ?? [];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.backgroundAlt,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppColors.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: confidence == 'medium'
                                ? AppColors.warning.withValues(alpha: 0.1)
                                : AppColors.textTertiary
                                    .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            confidence.toUpperCase(),
                            style: TextStyle(
                              color: confidence == 'medium'
                                  ? AppColors.warning
                                  : AppColors.textTertiary,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Hypothesis',
                            style: TextStyle(
                              color: AppColors.textTertiary,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      hypothesis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    if (signals.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      ...signals.map((s) => Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  margin: const EdgeInsets.only(top: 5),
                                  width: 4,
                                  height: 4,
                                  decoration: const BoxDecoration(
                                    color: AppColors.textTertiary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    s,
                                    style: const TextStyle(
                                      color: AppColors.textTertiary,
                                      fontSize: 11,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 4),
        ],

        // Evidence panel from backend
        if (evidencePanelData != null)
          EvidencePanel(
            data: EvidencePanelData.fromJson(evidencePanelData),
            initiallyExpanded: true,
          ),

        // What is unknown
        if (whatIsUnknown.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.warningBackground,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.help_outline,
                    color: AppColors.warning, size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    whatIsUnknown,
                    style: const TextStyle(
                      color: AppColors.warning,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        // Disclaimer
        if (disclaimer.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            disclaimer,
            style: const TextStyle(
              color: AppColors.textTertiary,
              fontSize: 10,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  /// Fallback when backend AI is unavailable.
  Widget _buildFallbackContent() {
    // If we have static evidence from the StockChangeItem, show that
    if (item.evidence != null) {
      return EvidencePanel(
        data: item.evidence!,
        initiallyExpanded: true,
      );
    }

    // Otherwise show unavailable message
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Icon(Icons.cloud_off,
              color: AppColors.textTertiary, size: 28),
          const SizedBox(height: 8),
          const Text(
            'AI reasoning unavailable',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Connect to backend with AI keys configured to see LLM-generated evidence and hypotheses for this stock.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textTertiary,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// CHANGE TYPE BADGE
// ============================================================================

class _ChangeTypeBadge extends StatelessWidget {
  final String type;
  final Color color;

  const _ChangeTypeBadge({required this.type, required this.color});

  @override
  Widget build(BuildContext context) {
    final label = type == 'SOLD_OUT' ? 'SOLD' : type;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _HoldingRow extends StatelessWidget {
  final int rank;
  final String ticker;
  final String name;
  final String weight;
  final String value;

  const _HoldingRow({
    required this.rank,
    required this.ticker,
    required this.name,
    required this.weight,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Text(
                '$rank',
                style: const TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 12,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticker,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    name,
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 10,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 60,
              child: Text(
                weight,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.right,
              ),
            ),
            SizedBox(
              width: 70,
              child: Text(
                value,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// SECTION 4: REPORT
// ============================================================================

class _ReportSection extends StatelessWidget {
  final String investorId;
  final Map<String, dynamic> investor;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _ReportSection({
    required this.investorId,
    required this.investor,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return _ExpandableSection(
      title: 'Report',
      icon: Icons.description_outlined,
      isExpanded: isExpanded,
      onToggle: onToggle,
      subtitle: 'Generate portfolio report',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Report preview card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.backgroundAlt,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.article_outlined,
                        color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      investor['name'],
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Portfolio Analysis Report',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Includes: Holdings overview, recent changes, sector breakdown, AI observations',
                  style: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Export buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.picture_as_pdf, size: 16),
                  label: const Text('PDF'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.print, size: 16),
                  label: const Text('Print'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Disclaimer
          const Text(
            'Reports include disclaimers. AI analysis is hypothetical and not investment advice.',
            style: TextStyle(
              color: AppColors.textTertiary,
              fontSize: 10,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// SHARED: EXPANDABLE SECTION WRAPPER
// ============================================================================

class _ExpandableSection extends StatefulWidget {
  final String title;
  final IconData icon;
  final bool isExpanded;
  final VoidCallback onToggle;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final Color? headerColor;

  const _ExpandableSection({
    required this.title,
    required this.icon,
    required this.isExpanded,
    required this.onToggle,
    this.subtitle,
    this.trailing,
    required this.child,
    this.headerColor,
  });

  @override
  State<_ExpandableSection> createState() => _ExpandableSectionState();
}

class _ExpandableSectionState extends State<_ExpandableSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _heightFactor;
  late Animation<double> _rotation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _heightFactor = _controller.drive(CurveTween(curve: Curves.easeInOut));
    _rotation = _controller.drive(Tween(begin: 0.0, end: 0.5));
    if (widget.isExpanded) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(_ExpandableSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != oldWidget.isExpanded) {
      if (widget.isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.headerColor ?? AppColors.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          InkWell(
            onTap: widget.onToggle,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(widget.icon, color: color, size: 16),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (widget.subtitle != null)
                          Text(
                            widget.subtitle!,
                            style: const TextStyle(
                              color: AppColors.textTertiary,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (widget.trailing != null) ...[
                    widget.trailing!,
                    const SizedBox(width: 8),
                  ],
                  RotationTransition(
                    turns: _rotation,
                    child: const Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Content
          ClipRect(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Align(
                  heightFactor: _heightFactor.value,
                  alignment: Alignment.topCenter,
                  child: child,
                );
              },
              child: Column(
                children: [
                  const Divider(height: 1, color: AppColors.border),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: widget.child,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
