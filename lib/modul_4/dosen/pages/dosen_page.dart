import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../data/dosen_model.dart';
import '../data/dosen_repository.dart';
import '../providers/dosen_provider.dart';

class DosenPage extends ConsumerStatefulWidget {
  const DosenPage({super.key, this.initialFilter = DosenFilterOption.all});

  final DosenFilterOption initialFilter;

  @override
  ConsumerState<DosenPage> createState() => _DosenPageState();
}

class _DosenPageState extends ConsumerState<DosenPage> {
  final Set<int> _selectedIds = <int>{};
  bool _isSelectionMode = false;
  List<Map<String, String>> _lastRemovedBatch = <Map<String, String>>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dosenFilterProvider.notifier).state = widget.initialFilter;
    });
  }

  String _formatLastSync(DateTime? lastSync) {
    if (lastSync == null) return 'Belum sinkron';
    final local = lastSync.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return 'Sinkron $hour:$minute';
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

  Future<void> _showDetailsSheet(DosenModel dosen, bool isSaved) async {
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
                dosen.displayName,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text('@${dosen.handle}', style: GoogleFonts.inter(fontSize: 13)),
              const SizedBox(height: 12),
              Text(
                'Email: ${dosen.campusEmail}',
                style: GoogleFonts.inter(fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                'Alamat: ${dosen.address.fullAddress}',
                style: GoogleFonts.inter(fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.info_outline_rounded),
                      label: const Text('Lihat detail lengkap'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        final result = await ref
                            .read(dosenNotifierProvider.notifier)
                            .toggleSavedDosen(dosen);
                        if (!mounted) return;
                        ref.invalidate(savedUsersProvider);
                        ref.invalidate(savedUserProvider);
                        Navigator.of(context).pop();

                        final text = switch (result) {
                          DosenSaveToggleResult.saved =>
                            'Tersimpan: @${dosen.handle}',
                          DosenSaveToggleResult.removed =>
                            'Dihapus dari tersimpan: @${dosen.handle}',
                          DosenSaveToggleResult.failed =>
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
  Widget build(BuildContext context) {
    final dosenState = ref.watch(dosenNotifierProvider);
    final savedUserState = ref.watch(savedUserProvider);
    final savedUsersState = ref.watch(savedUsersProvider);
    final selectedFilter = ref.watch(dosenFilterProvider);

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
            _isSelectionMode ? '${_selectedIds.length} dipilih' : 'Dosen',
            style: GoogleFonts.inter(fontWeight: FontWeight.w600),
          ),
          actions: _isSelectionMode
              ? [
                  IconButton(
                    onPressed: () {
                      final currentList =
                          dosenState.valueOrNull?.dosenList ?? <DosenModel>[];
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
                          dosenState.valueOrNull?.dosenList ?? <DosenModel>[];
                      final selected = current
                          .where((item) => _selectedIds.contains(item.id))
                          .toList();
                      await ref
                          .read(dosenNotifierProvider.notifier)
                          .saveManyDosen(selected);
                      ref.invalidate(savedUsersProvider);
                      ref.invalidate(savedUserProvider);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${selected.length} dosen disimpan'),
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
                          .read(dosenNotifierProvider.notifier)
                          .removeSavedByIds(_selectedIds.toList());
                      _lastRemovedBatch = removed;
                      ref.invalidate(savedUsersProvider);
                      ref.invalidate(savedUserProvider);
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
                                  .read(dosenNotifierProvider.notifier)
                                  .restoreRemoved(_lastRemovedBatch);
                              ref.invalidate(savedUsersProvider);
                              ref.invalidate(savedUserProvider);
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
                          .read(dosenNotifierProvider.notifier)
                          .refreshDosen();
                      if (!context.mounted) return;

                      final message = refreshed
                          ? 'Data dosen berhasil diperbarui'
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
        body: dosenState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Terjadi kesalahan saat memuat data dosen.',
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
                        ref.read(dosenNotifierProvider.notifier).loadDosen();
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
                .map((item) => int.tryParse(item['userId'] ?? ''))
                .whereType<int>()
                .toSet();

            final sourceList = viewState.dosenList;
            final dosenList = selectedFilter == DosenFilterOption.saved
                ? sourceList
                      .where((item) => savedIds.contains(item.id))
                      .toList()
                : sourceList;

            return RefreshIndicator(
              onRefresh: () =>
                  ref.read(dosenNotifierProvider.notifier).refreshDosen(),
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
                              '${dosenList.length} Dosen terdaftar',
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
                        savedUserState.when(
                          loading: () => const SizedBox.shrink(),
                          error: (_, _) => const SizedBox.shrink(),
                          data: (savedUser) {
                            final username = savedUser['username'];
                            if (username == null || username.isEmpty) {
                              return const SizedBox.shrink();
                            }

                            return Text(
                              'Terakhir dipilih: @$username - Tersimpan: ${savedIds.length}',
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
                              selected: selectedFilter == DosenFilterOption.all,
                              onSelected: (_) {
                                ref.read(dosenFilterProvider.notifier).state =
                                    DosenFilterOption.all;
                              },
                            ),
                            ChoiceChip(
                              label: Text('Tersimpan (${savedIds.length})'),
                              selected:
                                  selectedFilter == DosenFilterOption.saved,
                              onSelected: (_) {
                                ref.read(dosenFilterProvider.notifier).state =
                                    DosenFilterOption.saved;
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: dosenList.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              const SizedBox(height: 80),
                              Center(
                                child: Text(
                                  selectedFilter == DosenFilterOption.saved
                                      ? 'Belum ada dosen yang disimpan secara lokal.'
                                      : 'Tidak ada data dosen untuk ditampilkan.',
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
                                          .read(dosenFilterProvider.notifier)
                                          .state = DosenFilterOption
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
                            itemCount: dosenList.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final dosen = dosenList[index];
                              final isSaved = savedIds.contains(dosen.id);
                              final isSelected = _selectedIds.contains(
                                dosen.id,
                              );

                              return _DosenCard(
                                dosen: dosen,
                                isSaved: isSaved,
                                isSelected: isSelected,
                                onTap: () {
                                  if (_isSelectionMode) {
                                    _toggleSelection(dosen.id);
                                  } else {
                                    _showDetailsSheet(dosen, isSaved);
                                  }
                                },
                                onLongPress: () {
                                  if (_isSelectionMode) {
                                    _toggleSelection(dosen.id);
                                  } else {
                                    _enterSelectionMode(dosen.id);
                                  }
                                },
                                onToggleSaved: () async {
                                  final result = await ref
                                      .read(dosenNotifierProvider.notifier)
                                      .toggleSavedDosen(dosen);
                                  ref.invalidate(savedUsersProvider);
                                  ref.invalidate(savedUserProvider);
                                  if (!context.mounted) return;

                                  final text = switch (result) {
                                    DosenSaveToggleResult.saved =>
                                      'Tersimpan: @${dosen.handle}',
                                    DosenSaveToggleResult.removed =>
                                      'Dihapus dari tersimpan: @${dosen.handle}',
                                    DosenSaveToggleResult.failed =>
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

class _DosenCard extends StatelessWidget {
  const _DosenCard({
    required this.dosen,
    required this.isSaved,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
    required this.onToggleSaved,
  });

  final DosenModel dosen;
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
                  Icons.person_outline_rounded,
                  size: 20,
                  color: AppTheme.accentColor,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dosen.displayName,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '@${dosen.handle}',
                            style: GoogleFonts.inter(fontSize: 13),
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
                    const SizedBox(height: 6),
                    Row(
                      children: [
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
                            'ID ${dosen.id}',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.accentColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            dosen.campusEmail,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dosen.address.fullAddress,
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
