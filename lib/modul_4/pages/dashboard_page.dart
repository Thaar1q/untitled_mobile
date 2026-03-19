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
                          const SizedBox(height: AppConstants.paddingLarge),
                          Text(
                            'AKSES CEPAT',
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
                          const SizedBox(height: AppConstants.paddingLarge),
                          Text(
                            'RINGKASAN HARI INI',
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
                          _SummaryCard(
                            title: 'Target Pembaruan Data',
                            description:
                                'Sinkronisasi data mahasiswa, dosen, dan status aktif sudah berjalan normal.',
                            icon: Icons.sync_rounded,
                            color: AppTheme.accentColor,
                          ),
                          const SizedBox(height: AppConstants.paddingSmall),
                          _SummaryCard(
                            title: 'Monitoring Akademik',
                            description:
                                'Periksa mahasiswa aktif untuk memastikan distribusi kelas dan semester tetap seimbang.',
                            icon: Icons.insights_outlined,
                            color: AppTheme.successColor,
                          ),
                          const SizedBox(height: AppConstants.paddingSmall),
                          _SummaryCard(
                            title: 'Aksi Selanjutnya',
                            description:
                                'Lakukan pull-to-refresh atau gunakan tombol muat ulang di masing-masing menu untuk data terbaru.',
                            icon: Icons.task_alt_outlined,
                            color: AppTheme.warningColor,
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

class _SummaryCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        border: Border.all(color: cs.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: cs.onSurfaceVariant,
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
