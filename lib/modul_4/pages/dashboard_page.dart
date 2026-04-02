import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants/constants.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/common_widgets.dart';
import '../dosen/pages/dosen_page.dart';
import '../dosen/providers/dosen_provider.dart';
import '../mahasiswa/pages/mahasiswa_page.dart';
import '../mahasiswa/providers/mahasiswa_provider.dart';
import '../mahasiswa_aktif/pages/mahasiswa_aktif_page.dart';
import '../mahasiswa_aktif/providers/mahasiswa_aktif_provider.dart';
import '../profile/pages/profile_page.dart';
import '../providers/riverpod_dashboard_provider.dart';
import '../widgets/dashboard_widgets.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardNotifierProvider);
    final savedDosenCount = ref.watch(savedDosenCountProvider).valueOrNull ?? 0;
    final savedMahasiswaCount =
        ref.watch(savedMahasiswaCountProvider).valueOrNull ?? 0;
    final savedMahasiswaAktifCount =
        ref.watch(savedMahasiswaAktifUsersProvider).valueOrNull?.length ?? 0;

    return Scaffold(
      body: dashboardState.when(
        loading: () => const LoadingWidget(),
        error: (error, _) => CustomErrorWidget(
          message: 'Gagal memuat data: $error',
          onRetry: () => ref.read(dashboardNotifierProvider.notifier).refresh(),
        ),
        data: (dashboardData) {
          final stats = dashboardData.stats;
          return RefreshIndicator(
            color: AppTheme.accentColor,
            onRefresh: () =>
                ref.read(dashboardNotifierProvider.notifier).refresh(),
            child: CustomScrollView(
              slivers: [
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
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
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
                              savedCount: savedMahasiswaCount,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MahasiswaPage(),
                                ),
                              ),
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
                                    savedCount: savedMahasiswaAktifCount,
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const MahasiswaAktifPage(),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: AppConstants.paddingSmall,
                                ),
                                Expanded(
                                  child: StatCard(
                                    stats: stats[2],
                                    index: 2,
                                    savedCount: savedDosenCount,
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const DosenPage(),
                                      ),
                                    ),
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
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MahasiswaPage(),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppConstants.paddingLarge),
                          Text(
                            'AKSES CEPAT',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: AppConstants.paddingMedium),
                          Row(
                            children: [
                              Expanded(
                                child: _QuickActionTile(
                                  icon: Icons.school_outlined,
                                  title: 'Mahasiswa',
                                  subtitle: 'Kelola data',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const MahasiswaPage(),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppConstants.paddingSmall),
                              Expanded(
                                child: _QuickActionTile(
                                  icon: Icons.badge_outlined,
                                  title: 'Dosen',
                                  subtitle: 'Lihat profil',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const DosenPage(),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppConstants.paddingSmall),
                              Expanded(
                                child: _QuickActionTile(
                                  icon: Icons.how_to_reg_outlined,
                                  title: 'Aktif',
                                  subtitle: 'Status kuliah',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const MahasiswaAktifPage(),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
            border: Border.all(color: cs.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppTheme.accentColor, size: 20),
              const SizedBox(height: 10),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
