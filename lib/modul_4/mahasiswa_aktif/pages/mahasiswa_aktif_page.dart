import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../data/mahasiswa_aktif_data.dart';
import '../data/mahasiswa_aktif_model.dart';

class MahasiswaAktifPage extends StatefulWidget {
  const MahasiswaAktifPage({super.key});

  @override
  State<MahasiswaAktifPage> createState() => _MahasiswaAktifPageState();
}

class _MahasiswaAktifPageState extends State<MahasiswaAktifPage> {
  late Future<List<MahasiswaAktifModel>> _aktifFuture;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _aktifFuture = MahasiswaAktifData.getMahasiswaAktif(useDio: true);
  }

  Future<void> _reload() async {
    setState(() {
      _aktifFuture = MahasiswaAktifData.getMahasiswaAktif(useDio: true);
    });
    await _aktifFuture;
  }

  List<MahasiswaAktifModel> _filterAktif(List<MahasiswaAktifModel> source) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return source;

    return source.where((m) {
      return m.displayName.toLowerCase().contains(q) ||
          m.nim.toLowerCase().contains(q) ||
          m.programStudy.toLowerCase().contains(q) ||
          m.activityTitle.toLowerCase().contains(q);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Mahasiswa Aktif',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: FutureBuilder<List<MahasiswaAktifModel>>(
        future: _aktifFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Terjadi kesalahan saat memuat data mahasiswa aktif.',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      style: GoogleFonts.inter(fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _reload,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final list = snapshot.data ?? <MahasiswaAktifModel>[];
          final filteredList = _filterAktif(list);
          return RefreshIndicator(
            onRefresh: _reload,
            triggerMode: RefreshIndicatorTriggerMode.anywhere,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${filteredList.length} dari ${list.length} Mahasiswa aktif',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              letterSpacing: 0.5,
                            ),
                          ), // Text
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color:
                                  AppTheme.successColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ), // BoxDecoration
                            child: Text(
                              'Dio',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.successColor,
                              ),
                            ), // Text
                          ), // Container
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {
                            _query = value;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Cari nama, NIM, prodi, atau aktivitas',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _query = '';
                                    });
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                ),
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ), // Padding
                Expanded(
                  child: filteredList.isEmpty
                      ? Center(
                          child: Text(
                            'Tidak ada data yang cocok dengan pencarian.',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 8),
                          itemCount: filteredList.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) =>
                              _AktifCard(mahasiswa: filteredList[index]),
                        ), // ListView.separated
                ), // Expanded
              ],
            ), // Column
          );
        },
      ),
    ); // Scaffold
  }
}

class _AktifCard extends StatelessWidget {
  final MahasiswaAktifModel mahasiswa;
  const _AktifCard({required this.mahasiswa});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ), // BoxDecoration
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.successColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ), // BoxDecoration
            child: Icon(
              Icons.how_to_reg_outlined,
              size: 20,
              color: AppTheme.successColor,
            ),
          ), // Container
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mahasiswa.displayName,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${mahasiswa.nim} • ${mahasiswa.programStudy}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  mahasiswa.activitySummary,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ), // Column
          ), // Expanded
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(8),
            ), // BoxDecoration
            child: Text(
              mahasiswa.activityTitle,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppTheme.successColor,
                fontWeight: FontWeight.w500,
              ),
            ), // Text
          ), // Container
        ],
      ), // Row
    ); // Container
  }
}
