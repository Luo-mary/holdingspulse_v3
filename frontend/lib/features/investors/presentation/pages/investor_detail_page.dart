import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/evidence_panel.dart';
import '../../../../core/widgets/disclaimer_block.dart';
import '../../../../core/widgets/transparency_badge.dart';
import '../../../../core/services/stock_websocket_service.dart';

/// Investor AI Summary Page - Single scrollable page with sections (no tabs)
///
/// Sections:
/// 0. Header (always visible) - Name, type, disclosure, transparency, disclaimer
/// 1. Executive AI Summary (expanded) - Headline, highlights, hypothetical language
/// 2. Holdings Changes (expanded) - NEW/ADDED/REDUCED/SOLD groups
/// 3. Trades Timeline (collapsed on mobile) - Date-ordered trades
/// 4. Holdings Snapshot (collapsed) - Top holdings table
/// 5. Report (collapsed) - Generate/export
/// 6. Evidence & Reasoning (collapsed) - Evidence panel, disclaimers
class InvestorDetailPage extends ConsumerStatefulWidget {
  final String investorId;

  const InvestorDetailPage({super.key, required this.investorId});

  @override
  ConsumerState<InvestorDetailPage> createState() => _InvestorDetailPageState();
}

class _InvestorDetailPageState extends ConsumerState<InvestorDetailPage> {
  // Expand/collapse state for sections
  final Map<int, bool> _expandedSections = {
    1: true, // Executive Summary - expanded
    2: true, // Holdings Changes - expanded
    3: false, // Trades - collapsed on mobile
    4: false, // Holdings - collapsed
    5: false, // Report - collapsed
    6: false, // Evidence - collapsed
  };

  void _toggleSection(int index) {
    setState(() {
      _expandedSections[index] = !(_expandedSections[index] ?? false);
    });
  }

  @override
  void initState() {
    super.initState();
    // Auto-expand trades on desktop
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final isDesktop = MediaQuery.of(context).size.width >= 1024;
        if (isDesktop && !_expandedSections[3]!) {
          setState(() {
            _expandedSections[3] = true;
            _expandedSections[4] = true;
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1024;
    final investor = _getMockInvestor(widget.investorId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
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

            // Section 2: Holdings Changes
            _HoldingsChangesSection(
              investorId: widget.investorId,
              isExpanded: _expandedSections[2]!,
              onToggle: () => _toggleSection(2),
            ),

            // Section 3: Trades Timeline
            _TradesTimelineSection(
              investorId: widget.investorId,
              isExpanded: _expandedSections[3]!,
              onToggle: () => _toggleSection(3),
            ),

            // Section 4: Holdings Snapshot
            _HoldingsSnapshotSection(
              investorId: widget.investorId,
              isExpanded: _expandedSections[4]!,
              onToggle: () => _toggleSection(4),
            ),

            // Section 5: Report
            _ReportSection(
              investorId: widget.investorId,
              investor: investor,
              isExpanded: _expandedSections[5]!,
              onToggle: () => _toggleSection(5),
            ),

            // Section 6: Evidence & AI Reasoning
            _EvidenceReasoningSection(
              investorId: widget.investorId,
              isExpanded: _expandedSections[6]!,
              onToggle: () => _toggleSection(6),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _getMockInvestor(String id) {
    return {
      'id': id,
      'name': 'ARK Innovation ETF (ARKK)',
      'investorType': 'ETF Manager',
      'disclosureType': 'ETF Holdings',
      'updateFrequency': 'Daily',
      'typicalDelay': '1 day',
      'transparencyScore': 88,
      'aum': '~\$8B',
      'description':
          'ARK Innovation ETF seeks long-term growth by investing in companies relevant to disruptive innovation.',
      'totalHoldings': 35,
      'changes30d': 47,
      'lastUpdate': '2h ago',
      'limitations': [
        'Execution prices not disclosed',
        'Market price ranges are for reference only',
      ],
    };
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

class _ExecutiveSummarySection extends StatelessWidget {
  final String investorId;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _ExecutiveSummarySection({
    required this.investorId,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return _ExpandableSection(
      title: 'AI Summary',
      icon: Icons.auto_awesome,
      isExpanded: isExpanded,
      onToggle: onToggle,
      subtitle: 'Based on disclosed holdings changes',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Headline
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.lightbulb_outline, color: AppColors.primary, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'ARK may be increasing exposure to AI and electric vehicle sectors.',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Key highlights (hypothetical language)
          const Text(
            'Key Observations',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _BulletPoint(text: 'Added to TSLA position, which may suggest continued conviction in EV sector'),
          _BulletPoint(text: 'New position in COIN could indicate interest in crypto infrastructure'),
          _BulletPoint(text: 'Reduced ROKU exposure, possibly reallocating capital'),
          _BulletPoint(text: 'Exited SQ entirely, which may reflect changing views on fintech'),

          const SizedBox(height: 16),

          // Confidence indicator
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.warningBackground,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.warning, size: 14),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'AI interpretations are hypothetical. We cannot know the investor\'s actual reasoning.',
                    style: TextStyle(
                      color: AppColors.warning,
                      fontSize: 11,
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

class _BulletPoint extends StatelessWidget {
  final String text;

  const _BulletPoint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// SECTION 2: HOLDINGS CHANGES
// ============================================================================

class _HoldingsChangesSection extends StatelessWidget {
  final String investorId;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _HoldingsChangesSection({
    required this.investorId,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return _ExpandableSection(
      title: 'Holdings Changes',
      icon: Icons.swap_vert,
      isExpanded: isExpanded,
      onToggle: onToggle,
      subtitle: 'Last 30 days',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          '47 changes',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // NEW positions
          _ChangeGroup(
            title: 'NEW',
            color: AppColors.success,
            changes: [
              _ChangeData('COIN', 'Coinbase Global', '+8,500', '+0.3%', 'Dec 15'),
            ],
          ),
          const SizedBox(height: 16),

          // ADDED positions
          _ChangeGroup(
            title: 'ADDED',
            color: AppColors.success,
            changes: [
              _ChangeData('TSLA', 'Tesla Inc.', '+15,000', '+0.5%', 'Dec 15'),
              _ChangeData('PLTR', 'Palantir', '+5,000', '+0.2%', 'Dec 14'),
            ],
          ),
          const SizedBox(height: 16),

          // REDUCED positions
          _ChangeGroup(
            title: 'REDUCED',
            color: AppColors.warning,
            changes: [
              _ChangeData('ROKU', 'Roku Inc.', '-12,000', '-0.4%', 'Dec 14'),
            ],
          ),
          const SizedBox(height: 16),

          // SOLD OUT positions
          _ChangeGroup(
            title: 'SOLD OUT',
            color: AppColors.error,
            changes: [
              _ChangeData('SQ', 'Block Inc.', '-25,000', '-0.8%', 'Dec 13'),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChangeData {
  final String ticker;
  final String name;
  final String sharesDelta;
  final String weightDelta;
  final String date;

  _ChangeData(this.ticker, this.name, this.sharesDelta, this.weightDelta, this.date);
}

class _ChangeGroup extends StatelessWidget {
  final String title;
  final Color color;
  final List<_ChangeData> changes;

  const _ChangeGroup({
    required this.title,
    required this.color,
    required this.changes,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${changes.length} position${changes.length == 1 ? '' : 's'}',
              style: const TextStyle(
                color: AppColors.textTertiary,
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...changes.map((c) => _ChangeRow(change: c, color: color)),
      ],
    );
  }
}

class _ChangeRow extends ConsumerWidget {
  final _ChangeData change;
  final Color color;

  const _ChangeRow({required this.change, required this.color});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => context.push('/companies/${change.ticker}'),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 32,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      change.ticker,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      change.name,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    change.sharesDelta,
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    change.date,
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// SECTION 3: TRADES TIMELINE
// ============================================================================

class _TradesTimelineSection extends StatelessWidget {
  final String investorId;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _TradesTimelineSection({
    required this.investorId,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return _ExpandableSection(
      title: 'Trades Timeline',
      icon: Icons.timeline,
      isExpanded: isExpanded,
      onToggle: onToggle,
      subtitle: 'Individual trade actions',
      child: Column(
        children: [
          _TradeRow(
            ticker: 'TSLA',
            name: 'Tesla Inc.',
            action: 'BUY',
            shares: '15,000',
            value: '\$2.7M',
            date: 'Dec 15, 2024',
            fund: 'ARKK',
          ),
          _TradeRow(
            ticker: 'COIN',
            name: 'Coinbase',
            action: 'BUY',
            shares: '8,500',
            value: '\$1.9M',
            date: 'Dec 15, 2024',
            fund: 'ARKK',
          ),
          _TradeRow(
            ticker: 'ROKU',
            name: 'Roku Inc.',
            action: 'SELL',
            shares: '12,000',
            value: '\$780K',
            date: 'Dec 14, 2024',
            fund: 'ARKW',
          ),
        ],
      ),
    );
  }
}

class _TradeRow extends ConsumerWidget {
  final String ticker;
  final String name;
  final String action;
  final String shares;
  final String value;
  final String date;
  final String fund;

  const _TradeRow({
    required this.ticker,
    required this.name,
    required this.action,
    required this.shares,
    required this.value,
    required this.date,
    required this.fund,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBuy = action == 'BUY';
    final realtimeAsync = ref.watch(realtimePriceProvider(ticker));

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isBuy ? AppColors.successBackground : AppColors.errorBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isBuy ? Icons.arrow_upward : Icons.arrow_downward,
                color: isBuy ? AppColors.success : AppColors.error,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '$action $ticker',
                        style: TextStyle(
                          color: isBuy ? AppColors.success : AppColors.error,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundAlt,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(
                          fund,
                          style: const TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    name,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                  // Live price
                  realtimeAsync.when(
                    data: (price) => price != null
                        ? Text(
                            '\$${price.price.toStringAsFixed(2)} LIVE',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          )
                        : const SizedBox.shrink(),
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$shares shares',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Est. $value',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
                Text(
                  date,
                  style: const TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// SECTION 4: HOLDINGS SNAPSHOT
// ============================================================================

class _HoldingsSnapshotSection extends StatelessWidget {
  final String investorId;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _HoldingsSnapshotSection({
    required this.investorId,
    required this.isExpanded,
    required this.onToggle,
  });

  static const _topHoldings = [
    {'ticker': 'TSLA', 'name': 'Tesla Inc.', 'weight': '12.5%', 'value': '\$840M'},
    {'ticker': 'COIN', 'name': 'Coinbase Global', 'weight': '8.2%', 'value': '\$546M'},
    {'ticker': 'ROKU', 'name': 'Roku Inc.', 'weight': '6.8%', 'value': '\$378M'},
    {'ticker': 'PLTR', 'name': 'Palantir', 'weight': '5.1%', 'value': '\$272M'},
    {'ticker': 'PATH', 'name': 'UiPath Inc.', 'weight': '4.2%', 'value': '\$223M'},
    {'ticker': 'DKNG', 'name': 'DraftKings', 'weight': '3.8%', 'value': '\$205M'},
    {'ticker': 'ZM', 'name': 'Zoom Video', 'weight': '3.5%', 'value': '\$187M'},
    {'ticker': 'SHOP', 'name': 'Shopify Inc.', 'weight': '3.2%', 'value': '\$172M'},
    {'ticker': 'CRSP', 'name': 'CRISPR', 'weight': '2.9%', 'value': '\$156M'},
    {'ticker': 'TWLO', 'name': 'Twilio Inc.', 'weight': '2.6%', 'value': '\$140M'},
  ];

  @override
  Widget build(BuildContext context) {
    return _ExpandableSection(
      title: 'Holdings Snapshot',
      icon: Icons.pie_chart_outline,
      isExpanded: isExpanded,
      onToggle: onToggle,
      subtitle: 'Top 10 positions',
      child: Column(
        children: [
          // Table header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.backgroundAlt,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Row(
              children: [
                SizedBox(width: 24, child: Text('#', style: TextStyle(color: AppColors.textTertiary, fontSize: 11))),
                Expanded(child: Text('Ticker', style: TextStyle(color: AppColors.textTertiary, fontSize: 11))),
                SizedBox(width: 60, child: Text('Weight', style: TextStyle(color: AppColors.textTertiary, fontSize: 11), textAlign: TextAlign.right)),
                SizedBox(width: 70, child: Text('Value', style: TextStyle(color: AppColors.textTertiary, fontSize: 11), textAlign: TextAlign.right)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Holdings rows
          ...List.generate(_topHoldings.length, (index) {
            final h = _topHoldings[index];
            return _HoldingRow(
              rank: index + 1,
              ticker: h['ticker']!,
              name: h['name']!,
              weight: h['weight']!,
              value: h['value']!,
            );
          }),
          const SizedBox(height: 12),
          // View all button
          Center(
            child: TextButton(
              onPressed: () {},
              child: const Text(
                'View all 35 holdings',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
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
// SECTION 5: REPORT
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
                    const Icon(Icons.article_outlined, color: AppColors.primary, size: 20),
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
// SECTION 6: EVIDENCE & AI REASONING
// ============================================================================

class _EvidenceReasoningSection extends StatelessWidget {
  final String investorId;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _EvidenceReasoningSection({
    required this.investorId,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return _ExpandableSection(
      title: 'Evidence & AI Reasoning',
      icon: Icons.fact_check_outlined,
      isExpanded: isExpanded,
      onToggle: onToggle,
      subtitle: 'What we know and don\'t know',
      headerColor: AppColors.warning,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Evidence Panel
          EvidencePanel(
            data: _getMockEvidenceData(),
            initiallyExpanded: true,
          ),
          const SizedBox(height: 16),

          // Full disclaimers
          const DisclaimerBlock(initiallyExpanded: false),
        ],
      ),
    );
  }

  EvidencePanelData _getMockEvidenceData() {
    return EvidencePanelData(
      signalsUsed: [
        const EvidenceSignal(
          signalId: 'DISC_001',
          category: SignalCategory.disclosureMetadata,
          description: 'Disclosure type: ETF Holdings (daily)',
          source: 'ARK Invest public filings',
        ),
        const EvidenceSignal(
          signalId: 'CHG_001',
          category: SignalCategory.holdingsData,
          description: 'Added TSLA (+15,000 shares)',
          source: 'ETF Holdings, Dec 15, 2024',
        ),
        const EvidenceSignal(
          signalId: 'CHG_002',
          category: SignalCategory.holdingsData,
          description: 'New position: COIN (+8,500 shares)',
          source: 'ETF Holdings, Dec 15, 2024',
        ),
      ],
      unknowns: [
        const UnknownFactor(
          unknownId: 'exec_price',
          description: 'Exact execution prices',
          isStandard: true,
        ),
        const UnknownFactor(
          unknownId: 'reasoning',
          description: 'Investor\'s actual reasoning',
          isStandard: true,
        ),
        const UnknownFactor(
          unknownId: 'future',
          description: 'Future intentions',
          isStandard: true,
        ),
      ],
      evidenceCompleteness: 'sufficient',
      evidenceCompletenessNote: 'Daily disclosure provides timely position data',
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
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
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
