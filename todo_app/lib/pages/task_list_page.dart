import 'package:flutter/material.dart';

import '../models/task.dart';
import '../models/task_category.dart';
import '../repositories/category_repository.dart';
import '../repositories/task_repository.dart';
import '../services/csv_exporter.dart';
import 'dashboard_page.dart';
import 'task_form_page.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  final _taskRepo = TaskRepository();
  final _catRepo = CategoryRepository();

  List<TaskCategory> _categories = [];
  Map<int, int> _pending = {};
  List<Task> _tasks = [];
  bool _loading = true;
  int _loadId = 0;

  // filter & sort
  int? _fCategory;
  Priority? _fPriority;
  bool? _fCompleted;
  String _keyword = '';
  TaskSort _sort = TaskSort.dueDate;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = ++_loadId;
    final hasil = await Future.wait([
      _catRepo.getAll(),
      _catRepo.countPending(),
      _taskRepo.getTasks(
        categoryId: _fCategory,
        priority: _fPriority,
        completed: _fCompleted,
        keyword: _keyword,
        sort: _sort,
      ),
    ]);
    if (!mounted || id != _loadId) return;
    setState(() {
      _categories = hasil[0] as List<TaskCategory>;
      _pending = hasil[1] as Map<int, int>;
      _tasks = hasil[2] as List<Task>;
      _loading = false;
    });
  }

  Future<bool?> _konfirmasi(String judul, String isi) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Future<void> _bukaForm([Task? task]) async {
    final berubah = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormPage(task: task, categories: _categories),
      ),
    );
    if (berubah == true) _load();
  }

  Future<void> _hapusKategori(TaskCategory c) async {
    final jumlah = await _catRepo.countTasks(c.id!);
    if (!mounted) return;
    final yakin = await _konfirmasi(
      'Hapus kategori ${c.name}?',
      'Kategori dan $jumlah tugas di dalamnya akan dihapus.',
    );
    if (yakin != true) return;
    await _catRepo.deleteWithTasks(c.id!); // transaksi
    // Dropdown filter tidak boleh menunjuk kategori yang sudah tidak ada
    if (_fCategory == c.id) _fCategory = null;
    _load();
  }

  Future<void> _ekspor() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ada = await CsvExporter().exportAndShare();
      if (!ada) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Belum ada tugas untuk diekspor')),
        );
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Ekspor gagal: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tugas Saya',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Ekspor CSV',
            icon: const Icon(Icons.ios_share),
            onPressed: _ekspor,
          ),
          IconButton(
            tooltip: 'Dashboard',
            icon: const Icon(Icons.insights),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DashboardPage()),
              );
              _load();
            },
          ),
          PopupMenuButton<TaskSort>(
            tooltip: 'Urutkan',
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (s) {
              _sort = s;
              _load();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: TaskSort.dueDate,
                child: Text('Tenggat terdekat'),
              ),
              PopupMenuItem(
                value: TaskSort.priority,
                child: Text('Prioritas tertinggi'),
              ),
              PopupMenuItem(
                value: TaskSort.createdAt,
                child: Text('Terbaru dibuat'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        onPressed: _categories.isEmpty ? null : () => _bukaForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          _filterBar(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : CustomScrollView(slivers: _groups()),
          ),
        ],
      ),
    );
  }

  Widget _filterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Cari judul atau deskripsi',
              isDense: true,
              border: OutlineInputBorder(),
            ),
            onChanged: (v) {
              _keyword = v;
              _load();
            },
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                DropdownButton<int?>(
                  value: _fCategory,
                  items: [
                    const DropdownMenuItem(child: Text('Semua kategori')),
                    for (final c in _categories)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (v) {
                    setState(() => _fCategory = v);
                    _load();
                  },
                ),
                const SizedBox(width: 12),
                DropdownButton<Priority?>(
                  value: _fPriority,
                  items: [
                    const DropdownMenuItem(child: Text('Semua prioritas')),
                    for (final p in Priority.values)
                      DropdownMenuItem(value: p, child: Text(p.label)),
                  ],
                  onChanged: (v) {
                    setState(() => _fPriority = v);
                    _load();
                  },
                ),
                const SizedBox(width: 12),
                DropdownButton<bool?>(
                  value: _fCompleted,
                  items: const [
                    DropdownMenuItem(child: Text('Semua status')),
                    DropdownMenuItem(value: false, child: Text('Belum')),
                    DropdownMenuItem(value: true, child: Text('Selesai')),
                  ],
                  onChanged: (v) {
                    setState(() => _fCompleted = v);
                    _load();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _groups() {
    final slivers = <Widget>[];
    for (final c in _categories) {
      final items = _tasks.where((t) => t.categoryId == c.id).toList();
      if (items.isEmpty) continue;
      slivers.add(SliverToBoxAdapter(child: _header(c)));
      slivers.add(
        SliverList.builder(
          itemCount: items.length,
          itemBuilder: (context, i) => _taskTile(items[i]),
        ),
      );
    }
    if (slivers.isEmpty) {
      slivers.add(
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.task_alt_rounded,
                  size: 64,
                  color: Colors.indigo.withValues(alpha: 0.35),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Tidak ada tugas',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text('Ubah filter atau tambahkan tugas baru'),
              ],
            ),
          ),
        ),
      );
    }
    // ruang kosong agar item terakhir tidak tertutup FAB
    slivers.add(const SliverToBoxAdapter(child: SizedBox(height: 88)));
    return slivers;
  }

  Widget _header(TaskCategory c) {
    final belum = _pending[c.id] ?? 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: c.color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: c.color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                c.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            Badge.count(count: belum, isLabelVisible: belum > 0),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Hapus kategori',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.more_horiz_rounded),
              onPressed: () => _hapusKategori(c),
            ),
          ],
        ),
      ),
    );
  }

  Widget _taskTile(Task t) {
    final tenggat = t.dueDate == null
        ? 'Tanpa tenggat'
        : 'Tenggat ${formatTanggal(t.dueDate!)}';
    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) =>
          _konfirmasi('Hapus tugas?', '"${t.title}" akan dihapus.'),
      onDismissed: (_) async {
        setState(() => _tasks.remove(t)); // hapus dari list DULU
        await _taskRepo.deleteTask(t.id!);
        _load();
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 3, 16, 3),
        child: Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: t.isOverdue
                  ? Colors.red.withValues(alpha: 0.18)
                  : const Color(0xFFE8EAF2),
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            leading: Checkbox(
              value: t.isCompleted,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              onChanged: (_) async {
                await _taskRepo.toggleComplete(t);
                _load();
              },
            ),
            title: Text(
              t.title,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                decoration: t.isCompleted ? TextDecoration.lineThrough : null,
                color: t.isCompleted ? Colors.grey : null,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                t.isOverdue ? '$tenggat · TERLAMBAT' : tenggat,
                style: TextStyle(
                  color: t.isOverdue ? Colors.red : Colors.grey[600],
                ),
              ),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: t.priority.color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                t.priority.label,
                style: TextStyle(
                  color: t.priority.color,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            onTap: () => _bukaForm(t),
          ),
        ),
      ),
    );
  }
}
