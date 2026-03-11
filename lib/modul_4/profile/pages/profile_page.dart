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
              'Admin D4TI',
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
}
