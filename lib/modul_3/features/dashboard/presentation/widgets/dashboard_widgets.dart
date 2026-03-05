import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/dashboard_model.dart';
import '../providers/dashboard_provider.dart';

// Widget untuk menampilkan statistik card
// ConsumerWidget supaya hanya card ini yang rebuild saat dipilih,
// bukan seluruh halaman.
class StatCard extends ConsumerWidget {
  final DashboardStats stats;
  final int index;
  final bool showSubtitle;

  const StatCard({
    super.key,
    required this.stats,
    required this.index,
    this.showSubtitle = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    // Hanya watch state milik card ini — card lain tidak ikut rebuild
    final isSelected = ref.watch(
      selectedStatIndexProvider.select((v) => v == index),
    );
    // AnimatedContainer menangani warna & border.
    // Material(transparent) di dalamnya memberi InkWell surface sendiri
    // sehingga ripple & animasi warna tidak bertabrakan.
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.accentColor.withValues(alpha: 0.15)
            : cs.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        border: Border.all(
          color: isSelected ? AppTheme.accentColor : cs.outline,
          width: isSelected ? 1.5 : 1.0,
        ), // Border.all
      ), // BoxDecoration
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => ref.read(selectedStatIndexProvider.notifier).state = index,
          child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stats.title,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2,
                ), // TextStyle
              ), // Text
              const Spacer(),
              Text(
                stats.value,
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                  letterSpacing: -0.5,
                ), // TextStyle
              ), // Text
              if (showSubtitle) ...[  
                const SizedBox(height: 2),
                Text(
                  stats.subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: cs.onSurfaceVariant,
                  ), // TextStyle
                ), // Text
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    stats.isIncrease
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    size: 13,
                    color: stats.isIncrease
                        ? AppTheme.successColor
                        : AppTheme.errorColor,
                  ), // Icon
                  const SizedBox(width: 3),
                  Text(
                    '${stats.percentage.toStringAsFixed(1)}%',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: stats.isIncrease
                          ? AppTheme.successColor
                          : AppTheme.errorColor,
                      fontWeight: FontWeight.w600,
                    ), // TextStyle
                  ), // Text
                ],
              ), // Row
            ],
          ), // Column
        ), // Padding
        ), // InkWell
      ), // Material
    ); // AnimatedContainer
  }
}

/// Widget untuk header dashboard
// Tidak perlu ConsumerWidget karena tidak menggunakan provider
class DashboardHeader extends StatelessWidget {
  final String userName;

  const DashboardHeader({super.key, required this.userName});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.paddingLarge,
        AppConstants.paddingLarge,
        AppConstants.paddingLarge,
        AppConstants.paddingMedium,
      ), // EdgeInsets
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting(),
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w400,
                  ), // TextStyle
                ), // Text
                const SizedBox(height: 2),
                Text(
                  userName,
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                    letterSpacing: -0.3,
                  ), // TextStyle
                ), // Text
              ],
            ), // Column
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppTheme.accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
              ), // BoxDecoration
              child: const Icon(
                Icons.person_outline_rounded,
                color: AppTheme.accentColor,
                size: 22,
              ), // Icon
            ), // Container
          ],
        ), // Row
      ), // SafeArea
    ); // Padding
  }
}
