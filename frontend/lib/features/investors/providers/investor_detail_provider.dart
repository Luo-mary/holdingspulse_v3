import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/evidence_panel.dart';

// ============================================================================
// DATA MODELS
// ============================================================================

class StockTradeData {
  final String action; // 'BUY' or 'SELL'
  final String shares;
  final String value;
  final String date;
  final String fund;

  const StockTradeData({
    required this.action,
    required this.shares,
    required this.value,
    required this.date,
    required this.fund,
  });
}

class StockChangeItem {
  final String ticker;
  final String name;
  final String changeType; // 'NEW', 'ADDED', 'REDUCED', 'SOLD_OUT'
  final String sharesDelta;
  final String weightDelta;
  final String date;
  final List<StockTradeData> trades;
  // Evidence is nullable — real evidence is fetched lazily per-stock
  // via companyRationaleProvider when the user flips a card
  final EvidencePanelData? evidence;

  const StockChangeItem({
    required this.ticker,
    required this.name,
    required this.changeType,
    required this.sharesDelta,
    required this.weightDelta,
    required this.date,
    required this.trades,
    this.evidence,
  });

  Color get changeColor {
    switch (changeType) {
      case 'NEW':
      case 'ADDED':
        return AppColors.success;
      case 'REDUCED':
        return AppColors.warning;
      case 'SOLD_OUT':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }
}

// ============================================================================
// FORMATTING HELPERS
// ============================================================================

String _formatShares(dynamic value) {
  if (value == null) return '0';
  final num n = value is num ? value : num.tryParse(value.toString()) ?? 0;
  final formatter = NumberFormat('#,###');
  final prefix = n > 0 ? '+' : '';
  return '$prefix${formatter.format(n.toInt())}';
}

String _formatSharesAbs(dynamic value) {
  if (value == null) return '0';
  final num n = (value is num ? value : num.tryParse(value.toString()) ?? 0).abs();
  return NumberFormat('#,###').format(n.toInt());
}

String _formatWeight(dynamic value) {
  if (value == null) return '0%';
  final num n = value is num ? value : num.tryParse(value.toString()) ?? 0;
  final prefix = n > 0 ? '+' : '';
  return '$prefix${n.toStringAsFixed(1)}%';
}

String _formatValue(dynamic value) {
  if (value == null) return '\$0';
  final num n = (value is num ? value : num.tryParse(value.toString()) ?? 0).abs();
  if (n >= 1e9) return '\$${(n / 1e9).toStringAsFixed(1)}B';
  if (n >= 1e6) return '\$${(n / 1e6).toStringAsFixed(1)}M';
  if (n >= 1e3) return '\$${(n / 1e3).toStringAsFixed(0)}K';
  return '\$${n.toStringAsFixed(0)}';
}

String _formatDate(String? dateStr) {
  if (dateStr == null) return '';
  try {
    final date = DateTime.parse(dateStr);
    return DateFormat('MMM d').format(date);
  } catch (_) {
    return dateStr;
  }
}

String _formatFullDate(String? dateStr) {
  if (dateStr == null) return '';
  try {
    final date = DateTime.parse(dateStr);
    return DateFormat('MMM d, yyyy').format(date);
  } catch (_) {
    return dateStr;
  }
}

String _investorTypeDisplay(String type) {
  switch (type.toLowerCase()) {
    case 'etf_manager':
      return 'ETF Manager';
    case 'hedge_fund':
      return 'Hedge Fund';
    case 'public_institution':
      return 'Public Institution';
    case 'individual_investor':
      return 'Individual';
    case 'family_office':
      return 'Family Office';
    case 'mutual_fund':
      return 'Mutual Fund';
    case 'sovereign_wealth':
      return 'Sovereign Wealth';
    default:
      return type;
  }
}

String _frequencyDisplay(String freq) {
  switch (freq.toLowerCase()) {
    case 'daily':
      return 'Daily';
    case 'weekly':
      return 'Weekly';
    case 'monthly':
      return 'Monthly';
    case 'quarterly':
      return 'Quarterly';
    case 'semi_annual':
      return 'Semi-Annual';
    case 'annual':
      return 'Annual';
    case 'event_driven':
      return 'Event-Driven';
    default:
      return freq;
  }
}

String _timeAgo(String? dateStr) {
  if (dateStr == null) return 'Unknown';
  try {
    final date = DateTime.parse(dateStr);
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(date);
  } catch (_) {
    return dateStr;
  }
}

// ============================================================================
// PROVIDERS
// ============================================================================

/// Provider for investor detail data.
/// Falls back to mock data if the API call fails.
final investorDetailProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, investorId) async {
  final apiClient = ref.watch(apiClientProvider);

  try {
    final response = await apiClient.getInvestor(investorId);
    if (response.statusCode == 200) {
      final data = response.data as Map<String, dynamic>;

      // Extract disclosure type from sources or primary_disclosure_type
      String disclosureType = 'Unknown';
      if (data['primary_disclosure_type'] != null) {
        disclosureType = data['primary_disclosure_type'].toString();
      } else if (data['disclosure_sources'] is List &&
          (data['disclosure_sources'] as List).isNotEmpty) {
        disclosureType =
            (data['disclosure_sources'] as List).first['source_type'] ?? 'Unknown';
      }

      // Build limitations list
      List<String> limitations = [];
      if (data['data_limitations_summary'] != null) {
        limitations = (data['data_limitations_summary'] as String)
            .split(';')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }

      return {
        'id': data['id']?.toString() ?? investorId,
        'name': data['name'] ?? 'Unknown Investor',
        'investorType': _investorTypeDisplay(
            data['investor_type']?.toString() ?? 'Unknown'),
        'disclosureType': disclosureType,
        'updateFrequency': _frequencyDisplay(
            data['expected_update_frequency']?.toString() ?? 'Unknown'),
        'typicalDelay':
            '${data['typical_reporting_delay_days'] ?? 0} days',
        'transparencyScore': data['transparency_score'] ?? 50,
        'aum': data['aum_billions'] ?? 'N/A',
        'description': data['description'] ?? '',
        'totalHoldings': data['total_holdings'] ?? 0,
        'changes30d': data['changes_count_30d'] ?? 0,
        'lastUpdate': _timeAgo(
            data['last_data_fetch']?.toString() ??
                data['last_change_detected']?.toString()),
        'limitations': limitations,
      };
    }
  } catch (e) {
    // Fall through to mock data
  }

  return _getMockInvestor(investorId);
});

/// Provider for investor holdings changes, mapped to StockChangeItems.
/// Evidence is NOT included here — it is fetched lazily per-stock
/// via companyRationaleProvider when the user flips a card.
/// Falls back to mock data if the API call fails.
final investorChangesProvider =
    FutureProvider.family<List<StockChangeItem>, String>((ref, investorId) async {
  final apiClient = ref.watch(apiClientProvider);

  try {
    // Fetch changes and trades in parallel
    final results = await Future.wait([
      apiClient.getInvestorChanges(investorId),
      apiClient.getInvestorTrades(investorId),
    ]);

    final changesResponse = results[0];
    final tradesResponse = results[1];

    if (changesResponse.statusCode == 200) {
      final changesData = changesResponse.data as Map<String, dynamic>;
      final changesList = (changesData['changes'] as List?) ?? [];

      // Parse trades into a map by ticker
      Map<String, List<StockTradeData>> tradesByTicker = {};
      if (tradesResponse.statusCode == 200) {
        final tradesData = tradesResponse.data as Map<String, dynamic>;
        final actionsList = (tradesData['actions'] as List?) ?? [];
        for (final action in actionsList) {
          final ticker = action['ticker']?.toString() ?? '';
          final trade = StockTradeData(
            action: (action['action_type']?.toString() ?? 'BUY').toUpperCase(),
            shares: NumberFormat('#,###')
                .format((num.tryParse(action['shares']?.toString() ?? '0') ?? 0).toInt()),
            value: _formatValue(action['estimated_value']),
            date: _formatFullDate(action['trade_date']?.toString()),
            fund: action['fund_name']?.toString() ?? '',
          );
          tradesByTicker.putIfAbsent(ticker, () => []);
          tradesByTicker[ticker]!.add(trade);
        }
      }

      // Map changes to StockChangeItems (no evidence — loaded lazily)
      return changesList.map<StockChangeItem>((change) {
        final ticker = change['ticker']?.toString() ?? '';
        final changeType =
            (change['change_type']?.toString() ?? 'added').toUpperCase();
        final trades = tradesByTicker[ticker] ?? [];

        return StockChangeItem(
          ticker: ticker,
          name: change['company_name']?.toString() ?? ticker,
          changeType: changeType,
          sharesDelta: _formatShares(change['shares_delta']),
          weightDelta: _formatWeight(change['weight_delta']),
          date: _formatDate(change['to_date']?.toString()),
          trades: trades,
          // evidence: null — fetched on demand when card is flipped
        );
      }).toList();
    }
  } catch (e) {
    // Fall through to mock data only on network/parse errors
  }

  return _getMockStockChanges();
});

/// Provider for portfolio overview (sector breakdown + recent changes summary).
final portfolioOverviewProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, investorId) async {
  final apiClient = ref.watch(apiClientProvider);
  try {
    final response = await apiClient.getPortfolioOverview(investorId);
    if (response.statusCode == 200) {
      return response.data as Map<String, dynamic>;
    }
  } catch (_) {}
  return null;
});

/// Provider for AI-generated investor summary.
/// Returns the full AISummaryResponse shape from the backend including:
/// headline, what_changed, top_buys, top_sells, observations,
/// interpretation_notes, evidence_panel, limitations, disclaimer.
/// Returns null if the API call fails (section will show fallback content).
final investorAISummaryProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, investorId) async {
  final apiClient = ref.watch(apiClientProvider);

  try {
    final response = await apiClient.getInvestorAISummary(investorId);
    if (response.statusCode == 200) {
      return response.data as Map<String, dynamic>;
    }
  } catch (e) {
    // Return null — section will use fallback content
  }

  return null;
});

/// Provider for per-stock AI company rationale.
/// Calls POST /api/ai/company-rationale with investor_id and ticker.
/// Returns AICompanyRationaleResponse shape including:
/// company_overview, investor_activity_summary, possible_rationales[],
/// evidence_panel, what_is_unknown, disclaimer.
/// Returns null if the API call fails.
typedef CompanyRationaleParams = ({String investorId, String ticker});

final companyRationaleProvider =
    FutureProvider.family<Map<String, dynamic>?, CompanyRationaleParams>(
        (ref, params) async {
  final apiClient = ref.watch(apiClientProvider);

  try {
    final response = await apiClient.generateCompanyRationale(
      params.investorId,
      params.ticker,
    );
    if (response.statusCode == 200) {
      return response.data as Map<String, dynamic>;
    }
  } catch (e) {
    // Return null — card back will show fallback
  }

  return null;
});

// ============================================================================
// CURRENT HOLDINGS
// ============================================================================

class HoldingItem {
  final String ticker;
  final String companyName;
  final String shares;
  final String marketValue;
  final String weightPercent;

  const HoldingItem({
    required this.ticker,
    required this.companyName,
    required this.shares,
    required this.marketValue,
    required this.weightPercent,
  });
}

/// Provider for the latest holdings snapshot.
/// Returns the list of current positions sorted by weight.
final investorHoldingsProvider =
    FutureProvider.family<List<HoldingItem>, String>((ref, investorId) async {
  final apiClient = ref.watch(apiClientProvider);

  try {
    final response = await apiClient.getInvestorHoldings(investorId);
    if (response.statusCode == 200) {
      final data = response.data as Map<String, dynamic>;
      final records = (data['records'] as List?) ?? [];
      // 13F tickers are share classes like "COM", "CL A" — not real tickers.
      const shareClassLabels = {
        'COM', 'CL A', 'CL B', 'CL C', 'CLASS A', 'CLASS B', 'CLASS C',
        'SHS', 'ORD SHS', 'SHS CLASS A', 'CAP STK CL A', 'CAP STK CL B',
        'CAP STK CL C', 'COM NEW', 'SER A', 'SER B', 'SER C', 'NEW',
      };

      final items = records.map<HoldingItem>((r) {
        final rawTicker = (r['ticker']?.toString() ?? '').trim();
        final name = r['company_name']?.toString() ?? '';
        // Use company name as display ticker when ticker is a share class
        final displayTicker =
            shareClassLabels.contains(rawTicker.toUpperCase()) ? name : rawTicker;
        final subtitle =
            shareClassLabels.contains(rawTicker.toUpperCase()) ? '' : name;

        return HoldingItem(
          ticker: displayTicker,
          companyName: subtitle,
          shares: _formatSharesAbs(r['shares']),
          marketValue: _formatValue(r['market_value']),
          weightPercent:
              '${num.tryParse(r['weight_percent']?.toString() ?? '0')?.toStringAsFixed(2) ?? '0'}%',
        );
      }).toList();
      // Already sorted by market_value desc from backend
      return items;
    }
  } catch (_) {}

  return [];
});

// ============================================================================
// MOCK DATA FALLBACKS
// ============================================================================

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

List<StockChangeItem> _getMockStockChanges() {
  return const [
    StockChangeItem(
      ticker: 'COIN',
      name: 'Coinbase Global',
      changeType: 'NEW',
      sharesDelta: '+8,500',
      weightDelta: '+0.3%',
      date: 'Dec 15',
      trades: [
        StockTradeData(
          action: 'BUY',
          shares: '8,500',
          value: '\$1.9M',
          date: 'Dec 15, 2024',
          fund: 'ARKK',
        ),
      ],
    ),
    StockChangeItem(
      ticker: 'TSLA',
      name: 'Tesla Inc.',
      changeType: 'ADDED',
      sharesDelta: '+15,000',
      weightDelta: '+0.5%',
      date: 'Dec 15',
      trades: [
        StockTradeData(
          action: 'BUY',
          shares: '15,000',
          value: '\$2.7M',
          date: 'Dec 15, 2024',
          fund: 'ARKK',
        ),
      ],
    ),
    StockChangeItem(
      ticker: 'PLTR',
      name: 'Palantir',
      changeType: 'ADDED',
      sharesDelta: '+5,000',
      weightDelta: '+0.2%',
      date: 'Dec 14',
      trades: [
        StockTradeData(
          action: 'BUY',
          shares: '5,000',
          value: '\$420K',
          date: 'Dec 14, 2024',
          fund: 'ARKK',
        ),
      ],
    ),
    StockChangeItem(
      ticker: 'ROKU',
      name: 'Roku Inc.',
      changeType: 'REDUCED',
      sharesDelta: '-12,000',
      weightDelta: '-0.4%',
      date: 'Dec 14',
      trades: [
        StockTradeData(
          action: 'SELL',
          shares: '12,000',
          value: '\$780K',
          date: 'Dec 14, 2024',
          fund: 'ARKW',
        ),
      ],
    ),
    StockChangeItem(
      ticker: 'SQ',
      name: 'Block Inc.',
      changeType: 'SOLD_OUT',
      sharesDelta: '-25,000',
      weightDelta: '-0.8%',
      date: 'Dec 13',
      trades: [
        StockTradeData(
          action: 'SELL',
          shares: '25,000',
          value: '\$1.5M',
          date: 'Dec 13, 2024',
          fund: 'ARKK',
        ),
      ],
    ),
  ];
}
