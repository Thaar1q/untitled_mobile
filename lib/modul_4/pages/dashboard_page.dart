import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/constants.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/common_widgets.dart';
import '../providers/riverpod_dashboard_provider.dart';
import '../widgets/dashboard_widgets.dart';
import '../dosen/pages/dosen_page.dart';
import '../mahasiswa/pages/mahasiswa_page.dart';
import '../mahasiswa_aktif/pages/mahasiswa_aktif_page.dart';
import '../profile/pages/profile_page.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardNotifierProvider);

    return Scaffold(
      body: dashboardState.when(
        loading: () => const LoadingWidget(),
        error: (error, _) => CustomErrorWidget(
          message: 'Gagal memuat data: $error',
          onRetry: () =>
              ref.read(dashboardNotifierProvider.notifier).refresh(),
        ),
        data: (dashboardData) {
          final stats = dashboardData.stats;
          return RefreshIndicator(
            color: AppTheme.accentColor,
            onRefresh: () =>
                ref.read(dashboardNotifierProvider.notifier).refresh(),
            child: CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: DashboardHeader(
                    userName: dashboardData.userName,
                    onProfileTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfilePage()),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Divider(
                    height: 1,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                // Bento stats grid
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
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: AppConstants.paddingMedium),
                        if (stats.length == 4) ...[  
                          SizedBox(
                            height: 150,
                            child: StatCard(
                              stats: stats[0],
                              index: 0,
                              showSubtitle: true,
                              onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const MahasiswaPage())),
                            ),
                          ),
                          const SizedBox(height: AppConstants.paddingSmall),
                          SizedBox(
                            height: 130,
                            child: Row(
                              children: [
                                Expanded(
                                  child: StatCard(
                                    stats: stats[1],
                                    index: 1,
                                    onTap: () => Navigator.push(context,
                                      MaterialPageRoute(builder: (_) => const MahasiswaAktifPage())),
                                  ),
                                ),
                                const SizedBox(
                                    width: AppConstants.paddingSmall),
                                Expanded(
                                  child: StatCard(
                                    stats: stats[2],
                                    index: 2,
                                    onTap: () => Navigator.push(context,
                                      MaterialPageRoute(builder: (_) => const DosenPage())),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppConstants.paddingSmall),
                          SizedBox(
                            height: 130,
                            child: StatCard(
                              stats: stats[3],
                              index: 3,
                              onTap: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => const MahasiswaPage())),
                            ),
                          ),
                        ],
                      ],
                    ), // Column
                  ), // SliverToBoxAdapter
                ), // SliverPadding
              ],
            ), // CustomScrollView
          ); // RefreshIndicator
        },
      ),
    ); // Scaffold
  }

}
