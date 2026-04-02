import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../data/mahasiswa_aktif_model.dart';
import '../data/mahasiswa_aktif_repository.dart';
import '../providers/mahasiswa_aktif_provider.dart';

class MahasiswaAktifPage extends ConsumerStatefulWidget {
  const MahasiswaAktifPage({
    super.key,
    this.initialFilter = MahasiswaAktifFilterOption.all,
  });

  final MahasiswaAktifFilterOption initialFilter;

  @override
  ConsumerState<MahasiswaAktifPage> createState() => _MahasiswaAktifPageState();
}

class _MahasiswaAktifPageState extends ConsumerState<MahasiswaAktifPage> {
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _selectedIds = <int>{};
  List<Map<String, String>> _lastRemovedBatch = <Map<String, String>>[];
  bool _isSelectionMode = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mahasiswaAktifFilterProvider.notifier).state =
          widget.initialFilter;
    });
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

  Future<bool> _handleBack() async {
    if (_isSelectionMode) {
      _exitSelectionMode();
      return false;
    }
    return true;
  }

  void _enterSelectionMode(int id) {
    setState(() {
      _isSelectionMode = true;
      _selectedIds.add(id);
    });
  }

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }

      if (_selectedIds.isEmpty) {
        _isSelectionMode = false;
      }
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedIds.clear();
    });
  }

  Future<void> _showDetailsSheet(
    MahasiswaAktifModel mahasiswa,
    bool isSaved,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                mahasiswa.displayName,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'NIM: ${mahasiswa.nim}',
                style: GoogleFonts.inter(fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                'Aktivitas: ${mahasiswa.activityTitle}',
                style: GoogleFonts.inter(fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                mahasiswa.activitySummary,
                style: GoogleFonts.inter(fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.info_outline_rounded),
                      label: const Text('Lihat detail lengkap'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        final result = await ref
                            .read(mahasiswaAktifNotifierProvider.notifier)
                            .toggleSaved(mahasiswa);
                        if (!mounted) return;
                        ref.invalidate(savedMahasiswaAktifUsersProvider);
                        Navigator.of(context).pop();

                        final text = switch (result) {
                          MahasiswaAktifSaveToggleResult.saved =>
                            'Tersimpan: ${mahasiswa.displayName}',
                          MahasiswaAktifSaveToggleResult.removed =>
                            'Dihapus dari tersimpan: ${mahasiswa.displayName}',
                          MahasiswaAktifSaveToggleResult.failed =>
                            'Gagal mengubah status simpan',
                        };

                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text(text),
                            duration: const Duration(milliseconds: 1300),
                          ),
                        );
                      },
                      icon: Icon(
                        isSaved
                            ? Icons.bookmark_remove_outlined
                            : Icons.bookmark_add_outlined,
                      ),
                      label: Text(isSaved ? 'Hapus tersimpan' : 'Simpan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aktifState = ref.watch(mahasiswaAktifNotifierProvider);
    final savedUsersState = ref.watch(savedMahasiswaAktifUsersProvider);
    final selectedFilter = ref.watch(mahasiswaAktifFilterProvider);

    return WillPopScope(
      onWillPop: _handleBack,
      child: Scaffold(
        appBar: AppBar(
          leading: _isSelectionMode
              ? IconButton(
                  onPressed: _exitSelectionMode,
                  icon: const Icon(Icons.close_rounded),
                )
              : null,
          title: Text(
            _isSelectionMode
                ? '${_selectedIds.length} dipilih'
                : 'Mahasiswa Aktif',
            style: GoogleFonts.inter(fontWeight: FontWeight.w600),
          ),
          actions: _isSelectionMode
              ? [
                  IconButton(
                    onPressed: () {
                      final current =
                          aktifState.valueOrNull?.list ??
                          <MahasiswaAktifModel>[];
                      setState(() {
                        _selectedIds
                          ..clear()
                          ..addAll(current.map((e) => e.id));
                      });
                    },
                    icon: const Icon(Icons.select_all_rounded),
                    tooltip: 'Pilih semua',
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _selectedIds.clear();
                      });
                    },
                    icon: const Icon(Icons.deselect_rounded),
                    tooltip: 'Batalkan semua',
                  ),
                  IconButton(
                    onPressed: () async {
                      final current =
                          aktifState.valueOrNull?.list ??
                          <MahasiswaAktifModel>[];
                      final selected = current
                          .where((item) => _selectedIds.contains(item.id))
                          .toList();
                      await ref
                          .read(mahasiswaAktifNotifierProvider.notifier)
                          .saveMany(selected);
                      ref.invalidate(savedMahasiswaAktifUsersProvider);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${selected.length} mahasiswa aktif disimpan',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.bookmark_added_rounded),
                    tooltip: 'Simpan terpilih',
                  ),
                  IconButton(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Hapus dari tersimpan?'),
                          content: Text(
                            'Hapus ${_selectedIds.length} data tersimpan?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Batal'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Hapus'),
                            ),
                          ],
                        ),
                      );
                      if (confirm != true) return;

                      final removed = await ref
                          .read(mahasiswaAktifNotifierProvider.notifier)
                          .removeSavedByIds(_selectedIds.toList());
                      _lastRemovedBatch = removed;
                      ref.invalidate(savedMahasiswaAktifUsersProvider);
                      _exitSelectionMode();

                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${removed.length} data dihapus dari tersimpan',
                          ),
                          duration: const Duration(seconds: 4),
                          action: SnackBarAction(
                            label: 'Undo',
                            onPressed: () async {
                              await ref
                                  .read(mahasiswaAktifNotifierProvider.notifier)
                                  .restoreRemoved(_lastRemovedBatch);
                              ref.invalidate(savedMahasiswaAktifUsersProvider);
                            },
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.delete_outline_rounded),
                    tooltip: 'Hapus dari tersimpan',
                  ),
                ]
              : [
                  IconButton(
                    onPressed: () async {
                      final refreshed = await ref
                          .read(mahasiswaAktifNotifierProvider.notifier)
                          .refresh();
                      if (!context.mounted) return;
                      final message = refreshed
                          ? 'Data mahasiswa aktif berhasil diperbarui'
                          : 'Menampilkan data terakhir karena offline';
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          duration: const Duration(milliseconds: 1300),
                        ),
                      );
                    },
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Muat ulang',
                  ),
                ],
        ),
        body: aktifState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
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
                    '$error',
                    style: GoogleFonts.inter(fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(mahasiswaAktifNotifierProvider.notifier).load();
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          ),
          data: (viewState) {
            final savedUsers =
                savedUsersState.valueOrNull ?? <Map<String, String>>[];
            final savedIds = savedUsers
                .map((item) => int.tryParse(item['id'] ?? ''))
                .whereType<int>()
                .toSet();

            final source = selectedFilter == MahasiswaAktifFilterOption.saved
                ? viewState.list
                      .where((item) => savedIds.contains(item.id))
                      .toList()
                : viewState.list;
            final filtered = _filterAktif(source);

            return RefreshIndicator(
              onRefresh: () =>
                  ref.read(mahasiswaAktifNotifierProvider.notifier).refresh(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${filtered.length} dari ${source.length} Mahasiswa aktif',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            ChoiceChip(
                              label: const Text('Semua'),
                              selected:
                                  selectedFilter ==
                                  MahasiswaAktifFilterOption.all,
                              onSelected: (_) {
                                ref
                                    .read(mahasiswaAktifFilterProvider.notifier)
                                    .state = MahasiswaAktifFilterOption
                                    .all;
                              },
                            ),
                            ChoiceChip(
                              label: Text('Tersimpan (${savedIds.length})'),
                              selected:
                                  selectedFilter ==
                                  MahasiswaAktifFilterOption.saved,
                              onSelected: (_) {
                                ref
                                    .read(mahasiswaAktifFilterProvider.notifier)
                                    .state = MahasiswaAktifFilterOption
                                    .saved;
                              },
                            ),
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
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 80),
                              Center(
                                child: Text(
                                  selectedFilter ==
                                          MahasiswaAktifFilterOption.saved
                                      ? 'Belum ada mahasiswa aktif yang disimpan.'
                                      : 'Tidak ada data yang cocok dengan pencarian.',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 8,
                            ),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final mahasiswa = filtered[index];
                              final isSaved = savedIds.contains(mahasiswa.id);
                              final isSelected = _selectedIds.contains(
                                mahasiswa.id,
                              );

                              return _AktifCard(
                                mahasiswa: mahasiswa,
                                isSaved: isSaved,
                                isSelected: isSelected,
                                onTap: () {
                                  if (_isSelectionMode) {
                                    _toggleSelection(mahasiswa.id);
                                  } else {
                                    _showDetailsSheet(mahasiswa, isSaved);
                                  }
                                },
                                onLongPress: () {
                                  if (_isSelectionMode) {
                                    _toggleSelection(mahasiswa.id);
                                  } else {
                                    _enterSelectionMode(mahasiswa.id);
                                  }
                                },
                                onToggleSaved: () async {
                                  final result = await ref
                                      .read(
                                        mahasiswaAktifNotifierProvider.notifier,
                                      )
                                      .toggleSaved(mahasiswa);
                                  ref.invalidate(
                                    savedMahasiswaAktifUsersProvider,
                                  );
                                  if (!context.mounted) return;

                                  final text = switch (result) {
                                    MahasiswaAktifSaveToggleResult.saved =>
                                      'Tersimpan: ${mahasiswa.displayName}',
                                    MahasiswaAktifSaveToggleResult.removed =>
                                      'Dihapus dari tersimpan: ${mahasiswa.displayName}',
                                    MahasiswaAktifSaveToggleResult.failed =>
                                      'Gagal mengubah status simpan',
                                  };

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(text),
                                      duration: const Duration(
                                        milliseconds: 1200,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AktifCard extends StatelessWidget {
  const _AktifCard({
    required this.mahasiswa,
    required this.isSaved,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
    required this.onToggleSaved,
  });

  final MahasiswaAktifModel mahasiswa;
  final bool isSaved;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.successColor.withValues(alpha: 0.10)
                : cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppTheme.successColor : cs.outline,
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.how_to_reg_outlined,
                  size: 20,
                  color: AppTheme.successColor,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            mahasiswa.displayName,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: onToggleSaved,
                          icon: Icon(
                            isSaved
                                ? Icons.bookmark_added_rounded
                                : Icons.bookmark_add_outlined,
                            size: 16,
                          ),
                          label: Text(isSaved ? 'Tersimpan' : 'Simpan'),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${mahasiswa.nim} - ${mahasiswa.programStudy}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      mahasiswa.activitySummary,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  mahasiswa.activityTitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppTheme.successColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
