# Frontend Integration Guide - Portfolio Analysis Features

## Overview
The backend now provides complete portfolio analysis data. This guide shows how to integrate it into the Flutter frontend.

## API Endpoints Available

### 1. Get Holdings with Sector Allocation & Changes
```
GET /api/investors/{investor_id}/holdings
```

**Response Structure:**
```json
{
  "id": "UUID",
  "investor_id": "UUID",
  "snapshot_date": "2026-02-02",
  "total_positions": 5,
  "total_value": "900000000000.00",
  "records": [
    {
      "id": "UUID",
      "ticker": "BAC",
      "company_name": "Bank of America",
      "market_value": "45200000000.00",
      "weight_percent": "5.0200"
    }
  ],
  "sector_allocation": [
    {
      "sector": "Financials",
      "weight_percent": 8.33,
      "num_positions": 2
    }
  ],
  "top_changes": [
    {
      "id": "UUID",
      "ticker": "BAC",
      "company_name": "Bank of America",
      "change_type": "added",  // or "new", "reduced", "sold_out"
      "from_date": "2026-01-03",
      "to_date": "2026-02-02",
      "shares_delta": "23191881",
      "weight_delta": 0.02,
      "value_delta": "1200000000.00"
    }
  ]
}
```

### 2. Get AI Analysis for Holdings
```
GET /api/investors/{investor_id}/holdings/ai-analysis?limit=5
```

**Response Structure:**
```json
{
  "investor_id": "UUID",
  "reports": [
    {
      "ticker": "BAC",
      "analysis": {
        "company": "Bank of America",
        "sector": "Financials",
        "current_weight": 5.02,
        "holding_date": "2026-02-02",
        "rationale": {
          "fundamental": "Bank of America demonstrates strong competitive moat...",
          "technical": "Stock exhibits healthy price momentum...",
          "sentiment": "Institutional positioning remains constructive...",
          "news": "Recent catalysts in Financials support thesis..."
        },
        "risk_factors": [
          "Financials sector cyclicality",
          "Regulatory environment changes",
          "Valuation compression risk"
        ],
        "confidence_score": 0.85
      },
      "generated_at": "2026-02-02T23:31:03.990467"
    }
  ]
}
```

## Flutter Implementation Examples

### 1. Sector Allocation Display (Pie Chart)
```dart
class SectorAllocationWidget extends ConsumerWidget {
  final String investorId;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holdingsAsync = ref.watch(holdingsProvider(investorId));
    
    return holdingsAsync.when(
      data: (holdings) {
        if (holdings.sectorAllocation == null || holdings.sectorAllocation!.isEmpty) {
          return Center(child: Text("No sector data"));
        }
        
        // Create pie chart data from sector_allocation array
        final sectors = holdings.sectorAllocation!;
        final chartData = sectors.map((sector) => 
          PieChartSectionData(
            value: sector.weightPercent,
            title: "${sector.sector}\n${sector.weightPercent.toStringAsFixed(1)}%",
            color: _getSectorColor(sector.sector),
          )
        ).toList();
        
        return PieChart(
          PieChartData(
            sections: chartData,
            centerSpaceRadius: 40,
          ),
        );
      },
      loading: () => CircularProgressIndicator(),
      error: (err, stack) => Text("Error: $err"),
    );
  }
  
  Color _getSectorColor(String sector) {
    final colors = {
      "Financials": Colors.blue,
      "Technology": Colors.green,
      "Healthcare": Colors.red,
      "Consumer Discretionary": Colors.orange,
      "Energy": Colors.yellow,
    };
    return colors[sector] ?? Colors.grey;
  }
}
```

### 2. Recent Activity / Position Changes
```dart
class RecentActivityWidget extends ConsumerWidget {
  final String investorId;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holdingsAsync = ref.watch(holdingsProvider(investorId));
    
    return holdingsAsync.when(
      data: (holdings) {
        if (holdings.topChanges == null || holdings.topChanges!.isEmpty) {
          return Center(child: Text("No recent changes"));
        }
        
        // Show top 5 changes
        return ListView.builder(
          itemCount: holdings.topChanges!.length.clamp(0, 5),
          itemBuilder: (context, index) {
            final change = holdings.topChanges![index];
            final icon = _getChangeIcon(change.changeType);
            final color = _getChangeColor(change.changeType);
            
            return ListTile(
              leading: Icon(icon, color: color),
              title: Text("${change.ticker} - ${change.companyName}"),
              subtitle: Text("${change.changeType} | "
                  "Shares: ${change.sharesDelta?.toStringAsFixed(0) ?? 'N/A'} | "
                  "Value: \$${(change.valueDelta ?? 0).toStringAsFixed(0)}"),
              trailing: Text(
                "${change.weightDelta?.toStringAsFixed(2) ?? '0'}%",
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            );
          },
        );
      },
      loading: () => CircularProgressIndicator(),
      error: (err, stack) => Text("Error: $err"),
    );
  }
  
  IconData _getChangeIcon(String changeType) {
    switch (changeType) {
      case "new": return Icons.add_circle;
      case "added": return Icons.trending_up;
      case "reduced": return Icons.trending_down;
      case "sold_out": return Icons.remove_circle;
      default: return Icons.info;
    }
  }
  
  Color _getChangeColor(String changeType) {
    switch (changeType) {
      case "new": return Colors.green;
      case "added": return Colors.blue;
      case "reduced": return Colors.orange;
      case "sold_out": return Colors.red;
      default: return Colors.grey;
    }
  }
}
```

### 3. Investment Thesis Display
```dart
class InvestmentThesisWidget extends ConsumerWidget {
  final String investorId;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisAsync = ref.watch(aiAnalysisProvider(investorId));
    
    return analysisAsync.when(
      data: (analysisData) {
        if (analysisData.reports == null || analysisData.reports!.isEmpty) {
          return Center(child: Text("No AI analysis available"));
        }
        
        return ListView.builder(
          itemCount: analysisData.reports!.length,
          itemBuilder: (context, index) {
            final report = analysisData.reports![index];
            final analysis = report.analysis;
            
            return Card(
              margin: EdgeInsets.all(8),
              child: ExpansionTile(
                title: Text(
                  "${report.ticker} - ${analysis.company}",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text("${analysis.sector} | ${analysis.currentWeight}% | Confidence: ${analysis.confidenceScore}"),
                children: [
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildThesisSection("Fundamental Analysis", 
                          analysis.rationale.fundamental),
                        SizedBox(height: 12),
                        _buildThesisSection("Technical Analysis", 
                          analysis.rationale.technical),
                        SizedBox(height: 12),
                        _buildThesisSection("Sentiment Analysis", 
                          analysis.rationale.sentiment),
                        SizedBox(height: 12),
                        _buildThesisSection("News & Catalysts", 
                          analysis.rationale.news),
                        SizedBox(height: 12),
                        _buildRiskFactors(analysis.riskFactors),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => CircularProgressIndicator(),
      error: (err, stack) => Text("Error: $err"),
    );
  }
  
  Widget _buildThesisSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        SizedBox(height: 4),
        Text(content, style: TextStyle(fontSize: 11, color: Colors.grey[700])),
      ],
    );
  }
  
  Widget _buildRiskFactors(List<String> risks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Risk Factors", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        SizedBox(height: 4),
        Wrap(
          spacing: 4,
          children: risks.map((risk) => 
            Chip(label: Text(risk), backgroundColor: Colors.red[50])
          ).toList(),
        ),
      ],
    );
  }
}
```

### 4. Riverpod Providers Setup
```dart
// api_client.dart - Add these methods to your API client

Future<HoldingsSnapshot> getHoldings(String investorId) async {
  final response = await dio.get('/api/investors/$investorId/holdings');
  return HoldingsSnapshot.fromJson(response.data);
}

Future<AIAnalysisResponse> getAIAnalysis(String investorId, {int limit = 5}) async {
  final response = await dio.get(
    '/api/investors/$investorId/holdings/ai-analysis',
    queryParameters: {'limit': limit},
  );
  return AIAnalysisResponse.fromJson(response.data);
}

// providers.dart - Add these Riverpod providers

final holdingsProvider = FutureProvider.family<HoldingsSnapshot, String>((ref, investorId) async {
  final apiClient = ref.watch(apiClientProvider);
  return apiClient.getHoldings(investorId);
});

final aiAnalysisProvider = FutureProvider.family<AIAnalysisResponse, String>((ref, investorId) async {
  final apiClient = ref.watch(apiClientProvider);
  return apiClient.getAIAnalysis(investorId);
});
```

### 5. Data Models
```dart
// holdings_models.dart

@freezed
class HoldingsSnapshot with _$HoldingsSnapshot {
  const factory HoldingsSnapshot({
    required String id,
    required String investorId,
    required String snapshotDate,
    required String? filingDate,
    required String? periodEndDate,
    required int totalPositions,
    required String totalValue,
    required List<HoldingRecord>? records,
    required List<SectorAllocation>? sectorAllocation,
    required List<HoldingsChange>? topChanges,
  }) = _HoldingsSnapshot;
  
  factory HoldingsSnapshot.fromJson(Map<String, dynamic> json) 
    => _$HoldingsSnapshotFromJson(json);
}

@freezed
class SectorAllocation with _$SectorAllocation {
  const factory SectorAllocation({
    required String sector,
    required double weightPercent,
    required int numPositions,
  }) = _SectorAllocation;
  
  factory SectorAllocation.fromJson(Map<String, dynamic> json) 
    => _$SectorAllocationFromJson(json);
}

@freezed
class HoldingsChange with _$HoldingsChange {
  const factory HoldingsChange({
    required String id,
    required String ticker,
    required String companyName,
    required String changeType,  // "new", "added", "reduced", "sold_out"
    required String fromDate,
    required String toDate,
    required String? sharesBefore,
    required String? sharesAfter,
    required String? sharesDelta,
    required double? weightBefore,
    required double? weightAfter,
    required double? weightDelta,
    required String? valueBefore,
    required String? valueAfter,
    required String? valueDelta,
  }) = _HoldingsChange;
  
  factory HoldingsChange.fromJson(Map<String, dynamic> json) 
    => _$HoldingsChangeFromJson(json);
}

@freezed
class AIAnalysisResponse with _$AIAnalysisResponse {
  const factory AIAnalysisResponse({
    required String investorId,
    required List<AIReport>? reports,
  }) = _AIAnalysisResponse;
  
  factory AIAnalysisResponse.fromJson(Map<String, dynamic> json) 
    => _$AIAnalysisResponseFromJson(json);
}

@freezed
class AIReport with _$AIReport {
  const factory AIReport({
    required String ticker,
    required AIAnalysis analysis,
    required String generatedAt,
  }) = _AIReport;
  
  factory AIReport.fromJson(Map<String, dynamic> json) 
    => _$AIReportFromJson(json);
}

@freezed
class AIAnalysis with _$AIAnalysis {
  const factory AIAnalysis({
    required String company,
    required String sector,
    required double currentWeight,
    required String holdingDate,
    required AIRationale rationale,
    required List<String> riskFactors,
    required double confidenceScore,
  }) = _AIAnalysis;
  
  factory AIAnalysis.fromJson(Map<String, dynamic> json) 
    => _$AIAnalysisFromJson(json);
}

@freezed
class AIRationale with _$AIRationale {
  const factory AIRationale({
    required String fundamental,
    required String technical,
    required String sentiment,
    required String news,
  }) = _AIRationale;
  
  factory AIRationale.fromJson(Map<String, dynamic> json) 
    => _$AIRationaleFromJson(json);
}
```

## UI Layout Suggestions

### Portfolio Page Structure
```
┌─────────────────────────────────────────┐
│     Investor Name & AUM                   │
├─────────────────────────────────────────┤
│  Portfolio Overview                      │
│  ┌─────────────────────────────────────┐ │
│  │ Total Holdings: 5                    │ │
│  │ Total Value: $900B                   │ │
│  │ Snapshot Date: 2026-02-02            │ │
│  └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│  Sector Allocation (Pie Chart)           │
│  ┌──────────────┐                       │
│  │              │  Financials: 8.33%    │
│  │     [PIE]    │  Technology: 3.33%    │
│  │              │  Consumer: 2.89%      │
│  └──────────────┘  Energy: 2.00%        │
├─────────────────────────────────────────┤
│  Holdings List                           │
│  ┌─────────────────────────────────────┐ │
│  │ BAC  Bank of America                 │ │
│  │ Financials • 5.02% • $45.2B          │ │
│  │────────────────────────────────────── │
│  │ TSLA Tesla                           │ │
│  │ Technology • 3.33% • $30.0B          │ │
│  └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│  Recent Activity                         │
│  ┌─────────────────────────────────────┐ │
│  │ ↑ BAC (added) +$1.2B (+0.02%)        │ │
│  │ ↑ AXP (added) +$850M (+0.01%)        │ │
│  │ ★ TSLA (new) +$30B (+3.33%)          │ │
│  └─────────────────────────────────────┘ │
├─────────────────────────────────────────┤
│  Investment Thesis                       │
│  ┌─────────────────────────────────────┐ │
│  │ [Expandable: BAC]                    │ │
│  │ Fundamental: Strong competitive..    │ │
│  │ Technical: Healthy price momentum..  │ │
│  │ Sentiment: Constructive positioning  │ │
│  │ News: Recent catalysts support..     │ │
│  │ Risks: Sector cyclicality, Reg...    │ │
│  │ Confidence: 85%                      │ │
│  └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

## Testing Checklist
- [ ] Sector allocation displays correctly and sums to 100%
- [ ] Position changes show correct deltas (shares, value, weight %)
- [ ] Change type icons match the change_type field
- [ ] AI analysis loads and displays all 4 rationale perspectives
- [ ] Risk factors display as chips/tags
- [ ] Confidence scores are visible
- [ ] Loading states work correctly
- [ ] Error states handled gracefully
- [ ] Data updates when investor changes
- [ ] Responsiveness on all device sizes

---

**Status**: Backend ready for integration. All data endpoints tested and validated.
