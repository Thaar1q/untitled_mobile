import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../data/mahasiswa_model.dart';
import '../data/mahasiswa_repository.dart';
import '../providers/mahasiswa_provider.dart';

class MahasiswaPage extends ConsumerStatefulWidget {
  const MahasiswaPage({
    super.key,
    this.initialFilter = MahasiswaFilterOption.all,
  });

  final MahasiswaFilterOption initialFilter;

  @override
  ConsumerState<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends ConsumerState<MahasiswaPage> {
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _selectedIds = <int>{};
  List<Map<String, String>> _lastRemovedBatch = <Map<String, String>>[];
  bool _isSelectionMode = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mahasiswaFilterProvider.notifier).state = widget.initialFilter;
    });
  }

  String _formatLastSync(DateTime? lastSync) {
    if (lastSync == null) return 'Belum sinkron';
    final local = lastSync.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return 'Sinkron $hour:$minute';
  }

  List<MahasiswaModel> _filterMahasiswa(List<MahasiswaModel> source) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return source;

    return source.where((m) {
      return m.displayName.toLowerCase().contains(q) ||
          m.nim.toLowerCase().contains(q) ||
          m.programStudy.toLowerCase().contains(q) ||
          m.campusEmail.toLowerCase().contains(q);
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

  Future<void> _showDetailsSheet(MahasiswaModel mahasiswa, bool isSaved) async {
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
                'Prodi: ${mahasiswa.programStudy}',
                style: GoogleFonts.inter(fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                'Email: ${mahasiswa.campusEmail}',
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
                            .read(mahasiswaNotifierProvider.notifier)
                            .toggleSavedMahasiswa(mahasiswa);
                        if (!mounted) return;
                        ref.invalidate(savedMahasiswaUsersProvider);
                        ref.invalidate(selectedMahasiswaProvider);
                        Navigator.of(context).pop();

                        final text = switch (result) {
                          MahasiswaSaveToggleResult.saved =>
                            'Tersimpan: ${mahasiswa.displayName}',
                          MahasiswaSaveToggleResult.removed =>
                            'Dihapus dari tersimpan: ${mahasiswa.displayName}',
                          MahasiswaSaveToggleResult.failed =>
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
    final mahasiswaState = ref.watch(mahasiswaNotifierProvider);
    final savedUsersState = ref.watch(savedMahasiswaUsersProvider);
    final selectedMahasiswaState = ref.watch(selectedMahasiswaProvider);
    final selectedFilter = ref.watch(mahasiswaFilterProvider);

    return WillPopScope(
      onWillPop: _handleBack,
      child: Scaffold(
        appBar: AppBar(
          leading: _isSelectionMode
              ? IconButton(
                  onPressed: _exitSelectionMode,
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'Keluar mode pilih',
                )
              : null,
          title: Text(
            _isSelectionMode ? '${_selectedIds.length} dipilih' : 'Mahasiswa',
            style: GoogleFonts.inter(fontWeight: FontWeight.w600),
          ),
          actions: _isSelectionMode
              ? [
                  IconButton(
                    onPressed: () {
                      final currentList =
                          mahasiswaState.valueOrNull?.mahasiswaList ??
                          <MahasiswaModel>[];
                      setState(() {
                        _selectedIds
                          ..clear()
                          ..addAll(currentList.map((e) => e.id));
                      });
                    },
                    tooltip: 'Pilih semua',
                    icon: const Icon(Icons.select_all_rounded),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _selectedIds.clear();
                      });
                    },
                    tooltip: 'Batalkan semua',
                    icon: const Icon(Icons.deselect_rounded),
                  ),
                  IconButton(
                    onPressed: () async {
                      final current =
                          mahasiswaState.valueOrNull?.mahasiswaList ??
                          <MahasiswaModel>[];
                      final selected = current
                          .where((item) => _selectedIds.contains(item.id))
                          .toList();
                      await ref
                          .read(mahasiswaNotifierProvider.notifier)
                          .saveManyMahasiswa(selected);
                      ref.invalidate(savedMahasiswaUsersProvider);
                      ref.invalidate(selectedMahasiswaProvider);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${selected.length} mahasiswa disimpan',
                          ),
                          duration: const Duration(milliseconds: 1300),
                        ),
                      );
                    },
                    tooltip: 'Simpan terpilih',
                    icon: const Icon(Icons.bookmark_added_rounded),
                  ),
                  IconButton(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Hapus dari tersimpan?'),
                          content: Text(
                            'Hapus ${_selectedIds.length} data dari daftar tersimpan lokal?',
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
                          .read(mahasiswaNotifierProvider.notifier)
                          .removeSavedByIds(_selectedIds.toList());
                      _lastRemovedBatch = removed;
                      ref.invalidate(savedMahasiswaUsersProvider);
                      ref.invalidate(selectedMahasiswaProvider);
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
                                  .read(mahasiswaNotifierProvider.notifier)
                                  .restoreRemoved(_lastRemovedBatch);
                              ref.invalidate(savedMahasiswaUsersProvider);
                              ref.invalidate(selectedMahasiswaProvider);
                            },
                          ),
                        ),
                      );
                    },
                    tooltip: 'Hapus dari tersimpan',
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ]
              : [
                  IconButton(
                    onPressed: () async {
                      final refreshed = await ref
                          .read(mahasiswaNotifierProvider.notifier)
                          .refreshMahasiswa();
                      if (!context.mounted) return;

                      final message = refreshed
                          ? 'Data mahasiswa berhasil diperbarui'
                          : 'Offline: menampilkan data tersimpan';

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          duration: const Duration(milliseconds: 1400),
                        ),
                      );
                    },
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Muat ulang',
                  ),
                ],
        ),
        body: mahasiswaState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Terjadi kesalahan saat memuat data mahasiswa.',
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
                        ref
                            .read(mahasiswaNotifierProvider.notifier)
                            .loadMahasiswa();
                      },
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          },
          data: (viewState) {
            final savedUsers =
                savedUsersState.valueOrNull ?? <Map<String, String>>[];
            final savedIds = savedUsers
                .map((item) => int.tryParse(item['id'] ?? ''))
                .whereType<int>()
                .toSet();

            final sourceList = selectedFilter == MahasiswaFilterOption.saved
                ? viewState.mahasiswaList
                      .where((item) => savedIds.contains(item.id))
                      .toList()
                : viewState.mahasiswaList;

            final filteredList = _filterMahasiswa(sourceList);

            return RefreshIndicator(
              onRefresh: () async {
                await ref
                    .read(mahasiswaNotifierProvider.notifier)
                    .refreshMahasiswa();
              },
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
                              '${filteredList.length} dari ${sourceList.length} Mahasiswa',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (viewState.isFromCache)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Cache Lokal',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.orange.shade800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _formatLastSync(viewState.lastSync),
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        selectedMahasiswaState.when(
                          loading: () => const SizedBox.shrink(),
                          error: (_, _) => const SizedBox.shrink(),
                          data: (selected) {
                            final name = selected['name'];
                            if (name == null || name.isEmpty) {
                              return const SizedBox.shrink();
                            }

                            return Text(
                              'Terakhir dipilih: $name - Tersimpan: ${savedIds.length}',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            ChoiceChip(
                              label: const Text('Semua'),
                              selected:
                                  selectedFilter == MahasiswaFilterOption.all,
                              onSelected: (_) {
                                ref
                                        .read(mahasiswaFilterProvider.notifier)
                                        .state =
                                    MahasiswaFilterOption.all;
                              },
                            ),
                            ChoiceChip(
                              label: Text('Tersimpan (${savedIds.length})'),
                              selected:
                                  selectedFilter == MahasiswaFilterOption.saved,
                              onSelected: (_) {
                                ref
                                        .read(mahasiswaFilterProvider.notifier)
                                        .state =
                                    MahasiswaFilterOption.saved;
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
                            hintText: 'Cari nama, NIM, prodi, atau email',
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
                    child: filteredList.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              const SizedBox(height: 80),
                              Center(
                                child: Text(
                                  selectedFilter == MahasiswaFilterOption.saved
                                      ? 'Belum ada mahasiswa yang disimpan secara lokal.'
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
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Center(
                                  child: TextButton(
                                    onPressed: () {
                                      ref
                                          .read(
                                            mahasiswaFilterProvider.notifier,
                                          )
                                          .state = MahasiswaFilterOption
                                          .all;
                                    },
                                    child: const Text('Buka filter Semua'),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 8,
                            ),
                            itemCount: filteredList.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final mahasiswa = filteredList[index];
                              final isSaved = savedIds.contains(mahasiswa.id);
                              final isSelected = _selectedIds.contains(
                                mahasiswa.id,
                              );

                              return _MahasiswaCard(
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
                                      .read(mahasiswaNotifierProvider.notifier)
                                      .toggleSavedMahasiswa(mahasiswa);
                                  ref.invalidate(savedMahasiswaUsersProvider);
                                  ref.invalidate(selectedMahasiswaProvider);
                                  if (!context.mounted) return;

                                  final text = switch (result) {
                                    MahasiswaSaveToggleResult.saved =>
                                      'Tersimpan: ${mahasiswa.displayName}',
                                    MahasiswaSaveToggleResult.removed =>
                                      'Dihapus dari tersimpan: ${mahasiswa.displayName}',
                                    MahasiswaSaveToggleResult.failed =>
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

class _MahasiswaCard extends StatelessWidget {
  const _MahasiswaCard({
    required this.mahasiswa,
    required this.isSaved,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
    required this.onToggleSaved,
  });

  final MahasiswaModel mahasiswa;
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
                ? AppTheme.accentColor.withValues(alpha: 0.10)
                : cs.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppTheme.accentColor : cs.outline,
              width: isSelected ? 1.4 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.school_outlined,
                  size: 20,
                  color: AppTheme.accentColor,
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
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accentColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Semester ${mahasiswa.semester}',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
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
                        const Spacer(),
                        Text(
                          mahasiswa.nim,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mahasiswa.programStudy,
                      style: GoogleFonts.inter(fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${mahasiswa.campusEmail} - ${mahasiswa.statusNote}',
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
            ],
          ),
        ),
      ),
    );
  }
}
