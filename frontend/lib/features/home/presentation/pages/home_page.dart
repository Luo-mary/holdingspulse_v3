import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../widgets/add_investor_cta.dart';
import '../widgets/featured_investor.dart';
import '../widgets/home_disclaimer.dart';
import '../widgets/investor_search_modal.dart';
import '../widgets/recommended_investors.dart';

/// Home page - the primary interaction surface.
///
/// Extreme minimalist design with:
/// - Large "+" button as primary CTA
/// - Featured investor card (top-left)
/// - Recommended investors section (3 cards)
/// - Disclaimer footer
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 1024;
    final isTablet = screenWidth >= 768;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (isDesktop) {
              return _DesktopLayout(
                onAddInvestor: () => InvestorSearchModal.show(context),
              );
            } else if (isTablet) {
              return _TabletLayout(
                onAddInvestor: () => InvestorSearchModal.show(context),
              );
            } else {
              return _MobileLayout(
                onAddInvestor: () => InvestorSearchModal.show(context),
              );
            }
          },
        ),
      ),
    );
  }
}

/// Desktop layout: Featured on left, CTA centered, recommended below
class _DesktopLayout extends StatelessWidget {
  final VoidCallback onAddInvestor;

  const _DesktopLayout({required this.onAddInvestor});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          // Top row: Featured investor on left
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FeaturedInvestor(),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 80),
          // Center: Large CTA
          Center(
            child: AddInvestorCTA(onTap: onAddInvestor),
          ),
          const SizedBox(height: 80),
          // Bottom: Recommended investors
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: const RecommendedInvestors(),
          ),
          const SizedBox(height: 40),
          // Disclaimer footer
          const HomeDisclaimer(),
        ],
      ),
    );
  }
}

/// Tablet layout: Similar to desktop but more compact
class _TabletLayout extends StatelessWidget {
  final VoidCallback onAddInvestor;

  const _TabletLayout({required this.onAddInvestor});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Featured investor
          const Align(
            alignment: Alignment.centerLeft,
            child: FeaturedInvestor(),
          ),
          const SizedBox(height: 60),
          // Center: Large CTA
          Center(
            child: AddInvestorCTA(onTap: onAddInvestor),
          ),
          const SizedBox(height: 60),
          // Recommended investors
          const RecommendedInvestors(),
          const SizedBox(height: 32),
          // Disclaimer footer
          const HomeDisclaimer(),
        ],
      ),
    );
  }
}

/// Mobile layout: Stacked vertically
class _MobileLayout extends StatelessWidget {
  final VoidCallback onAddInvestor;

  const _MobileLayout({required this.onAddInvestor});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Featured investor at top
          const FeaturedInvestor(),
          const SizedBox(height: 48),
          // Center: Large CTA
          Center(
            child: AddInvestorCTA(onTap: onAddInvestor),
          ),
          const SizedBox(height: 48),
          // Recommended investors
          const RecommendedInvestors(),
          const SizedBox(height: 24),
          // Disclaimer footer
          const HomeDisclaimer(),
        ],
      ),
    );
  }
}
