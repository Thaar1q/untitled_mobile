import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profile',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            CircleAvatar(
              radius: 48,
              backgroundColor: AppTheme.accentColor.withValues(alpha: 0.08),
              child: const Icon(
                Icons.person_outline_rounded,
                size: 48,
                color: AppTheme.accentColor,
              ),
            ), // CircleAvatar
            const SizedBox(height: 16),
            Text(
              'Admin D4 Teknik Informatika',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ), // Text
            const SizedBox(height: 4),
            Text(
              'admin@kampus.ac.id',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ), // Text
            const SizedBox(height: 32),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const [
                _ProfileBadge(label: 'Akademik', icon: Icons.school_outlined),
                _ProfileBadge(label: 'Operator', icon: Icons.verified_user_outlined),
                _ProfileBadge(label: 'Aktif', icon: Icons.check_circle_outline),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Informasi',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ), // Text
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: Theme.of(context).colorScheme.outline),
              ), // BoxDecoration
              child: Column(
                children: [
                  _buildInfoRow(
                      context, Icons.badge_outlined, 'NIP', '000000000000000001'),
                  Divider(
                      height: 1,
                      color: Theme.of(context).colorScheme.outline),
                  _buildInfoRow(
                      context, Icons.school_outlined, 'Prodi',
                      'D4 Teknik Informatika'),
                  Divider(
                      height: 1,
                      color: Theme.of(context).colorScheme.outline),
                  _buildInfoRow(
                      context, Icons.phone_outlined, 'Telepon',
                      '+62 812-3456-7890'),
                ],
              ), // Column
            ), // Container
            const SizedBox(height: 24),
            Text(
              'Akses Cepat',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _quickActionTile(
                    context,
                    icon: Icons.refresh_rounded,
                    title: 'Sinkronisasi',
                    subtitle: 'Pembaruan data',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _quickActionTile(
                    context,
                    icon: Icons.settings_outlined,
                    title: 'Pengaturan',
                    subtitle: 'Preferensi akun',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Aktivitas Terakhir',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            _timelineItem(
              context,
              icon: Icons.sync_rounded,
              title: 'Sinkronisasi data selesai',
              subtitle: 'Data dosen dan mahasiswa telah diperbarui',
              time: 'Baru saja',
            ),
            const SizedBox(height: 8),
            _timelineItem(
              context,
              icon: Icons.palette_outlined,
              title: 'Tema aplikasi diperbarui',
              subtitle: 'Mode tampilan disesuaikan oleh pengguna',
              time: '5 menit lalu',
            ),
            const SizedBox(height: 8),
            _timelineItem(
              context,
              icon: Icons.assignment_turned_in_outlined,
              title: 'Dashboard diverifikasi',
              subtitle: 'Pengecekan tampilan dan navigasi selesai',
              time: 'Hari ini',
            ),
          ],
        ), // Column
      ), // SingleChildScrollView
    ); // Scaffold
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.accentColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ), // BoxDecoration
            child: Icon(icon, size: 18, color: AppTheme.accentColor),
          ), // Container
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ],
          ), // Column
        ],
      ), // Row
    ); // Padding
  }

  Widget _quickActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppTheme.accentColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppTheme.accentColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _timelineItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppTheme.accentColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: AppTheme.accentColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            time,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileBadge extends StatelessWidget {
  final String label;
  final IconData icon;

  const _ProfileBadge({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.accentColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.accentColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.accentColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.accentColor,
            ),
          ),
        ],
      ),
    );
  }
}
