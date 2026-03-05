import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/dashboard_widgets.dart';

class RiverpodDashboardPage extends ConsumerWidget {
  const RiverpodDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Hanya watch data dashboard — pemilihan card diurus StatCard masing-masing
    final dashboardState = ref.watch(dashboardNotifierProvider);

    return Scaffold(
      body: dashboardState.when(
        // State: Loading
        loading: () => const LoadingWidget(),

        // State: Error
        error: (error, stack) => CustomErrorWidget(
          message: 'Gagal memuat data: ${error.toString()}',
          onRetry: () {
            ref.read(dashboardNotifierProvider.notifier).refresh();
          },
        ), // CustomErrorWidget

        // State: Data loaded
        data: (dashboardData) {
          final stats = dashboardData.stats;
          return RefreshIndicator(
            color: AppTheme.accentColor,
            onRefresh: () async {
              await ref.read(dashboardNotifierProvider.notifier).refresh();
            },
            child: CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: DashboardHeader(userName: dashboardData.userName),
                ), // SliverToBoxAdapter

                // Divider
                SliverToBoxAdapter(
                  child: Divider(
                    height: 1,
                    color: Theme.of(context).colorScheme.outline,
                  ), // Divider
                ), // SliverToBoxAdapter

                // Bento grid
                SliverPadding(
                  padding: const EdgeInsets.all(AppConstants.paddingLarge),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'STATISTIK',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            letterSpacing: 1.0,
                          ), // TextStyle
                        ), // Text
                        const SizedBox(height: AppConstants.paddingMedium),
                        if (stats.length == 4) ...[  
                          // Row 1 — wide featured card
                          SizedBox(
                            height: 150,
                            child: StatCard(
                              stats: stats[0],
                              index: 0,
                              showSubtitle: true,
                            ), // StatCard
                          ), // SizedBox
                          const SizedBox(height: AppConstants.paddingSmall),
                          // Row 2 — two halves
                          SizedBox(
                            height: 130,
                            child: Row(
                              children: [
                                Expanded(
                                  child: StatCard(
                                    stats: stats[1],
                                    index: 1,
                                  ), // StatCard
                                ), // Expanded
                                const SizedBox(width: AppConstants.paddingSmall),
                                Expanded(
                                  child: StatCard(
                                    stats: stats[2],
                                    index: 2,
                                  ), // StatCard
                                ), // Expanded
                              ],
                            ), // Row
                          ), // SizedBox
                          const SizedBox(height: AppConstants.paddingSmall),
                          // Row 3 — wide card
                          SizedBox(
                            height: 130,
                            child: StatCard(
                              stats: stats[3],
                              index: 3,
                            ), // StatCard
                          ), // SizedBox
                        ] else
                          // Fallback: simple list
                          ...List.generate(
                            stats.length,
                            (i) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppConstants.paddingSmall,
                              ),
                              child: SizedBox(
                                height: 120,
                                child: StatCard(
                                  stats: stats[i],
                                  index: i,
                                ), // StatCard
                              ), // SizedBox
                            ), // Padding
                          ), // List.generate
                      ],
                    ), // Column
                  ), // SliverToBoxAdapter
                ), // SliverPadding

                // Bottom spacing
                const SliverPadding(
                  padding: EdgeInsets.only(bottom: AppConstants.paddingLarge),
                ), // SliverPadding
              ],
            ), // CustomScrollView
          ); // RefreshIndicator
        },
      ),
    ); // Scaffold
  }
}
