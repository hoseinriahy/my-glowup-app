import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/jalali.dart';
import '../models/models.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import 'widgets/date_picker_fa.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> with SingleTickerProviderStateMixin {
  List<TaskItem> _tasks = [];
  bool _loading = true;
  int _filter = 0; // 0 امروز، 1 آینده، 2 انجام‌شده، 3 عقب‌افتاده
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _load();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await DatabaseService.instance.getTasks();
      if (!mounted) return;
      setState(() { _tasks = list; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMsg(context, 'خطا در خواندن کارها', error: true);
    }
  }

  List<TaskItem> get _filtered {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    switch (_filter) {
      case 0:
        return _tasks.where((t) => !t.done && !t.dueAt.isBefore(today) && t.dueAt.isBefore(tomorrow)).toList();
      case 1:
        return _tasks.where((t) => !t.done && !t.dueAt.isBefore(tomorrow)).toList();
      case 2:
        return _tasks.where((t) => t.done).toList();
      default:
        return _tasks.where((t) => !t.done && t.dueAt.isBefore(now)).toList();
    }
  }

  Future<void> _toggle(TaskItem t) async {
    try {
      final updated = TaskItem(id: t.id, title: t.title, description: t.description, priority: t.priority, dueAt: t.dueAt, done: !t.done, category: t.category);
      await DatabaseService.instance.updateTask(updated);
      if (updated.done) {
        await NotificationService.instance.cancel(updated.id!);
      } else {
        await NotificationService.instance.scheduleTask(updated);
      }
      _anim.forward(from: 0);
      await _load();
      if (mounted) showMsg(context, updated.done ? 'کار انجام شد ✅' : 'کار به حالت انجام‌نشده برگشت');
    } catch (_) {
      if (mounted) showMsg(context, 'خطا در تغییر وضعیت کار', error: true);
    }
  }

  Future<void> _delete(TaskItem t) async {
    try {
      await DatabaseService.instance.deleteTask(t.id!);
      await NotificationService.instance.cancel(t.id!);
      await _load();
      if (mounted) showMsg(context, 'کار حذف شد');
    } catch (_) {
      if (mounted) showMsg(context, 'خطا در حذف کار', error: true);
    }
  }

  Future<void> _openEditor([TaskItem? task]) async {
    final result = await showModalBottomSheet<TaskItem>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => TaskEditor(task: task),
    );
    if (result == null) return;
    try {
      if (result.id == null) {
        final id = await DatabaseService.instance.insertTask(result);
        result.id = id;
      } else {
        await DatabaseService.instance.updateTask(result);
      }
      await NotificationService.instance.scheduleTask(result);
      await _load();
      if (mounted) showMsg(context, task == null ? 'کار اضافه شد' : 'کار ویرایش شد');
    } catch (_) {
      if (mounted) showMsg(context, 'خطا در ذخیره کار', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['امروز', 'آینده', 'انجام‌شده', 'عقب‌افتاده'];
    return Scaffold(
      appBar: AppBar(title: const Text('کارها و یادآوری‌ها')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: const Text('کار جدید'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(labels.length, (i) {
                  final selected = _filter == i;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(labels[i]),
                      selected: selected,
                      onSelected: (_) => setState(() => _filter = i),
                    ),
                  );
                }),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                    ? Center(child: Text('موردی در «${labels[_filter]}» وجود ندارد.', style: TextStyle(color: Colors.grey.shade600)))
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 90),
                        itemCount: _filtered.length,
                        itemBuilder: (context, index) {
                          final t = _filtered[index];
                          return SizeTransition(
                            sizeFactor: CurvedAnimation(parent: _anim, curve: Curves.easeOut),
                            child: Dismissible(
                              key: ValueKey('task_${t.id}'),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                decoration: BoxDecoration(color: AppTheme.danger, borderRadius: BorderRadius.circular(16)),
                                alignment: Alignment.centerLeft,
                                child: const Icon(Icons.delete, color: Colors.white),
                              ),
                              confirmDismiss: (_) async {
                                return await showDialog<bool>(
                                      context: context,
                                      builder: (c) => AlertDialog(
                                        title: const Text('حذف کار'),
                                        content: Text('آیا «${t.title}» حذف شود؟'),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('انصراف')),
                                          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('حذف', style: TextStyle(color: AppTheme.danger))),
                                        ],
                                      ),
                                    ) ??
                                    false;
                              },
                              onDismissed: (_) => _delete(t),
                              child: Card(
                                child: ListTile(
                                  onTap: () => _openEditor(t),
                                  leading: Transform.scale(
                                    scale: 1.15,
                                    child: Checkbox(
                                      value: t.done,
                                      activeColor: AppTheme.primary,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                      onChanged: (_) => _toggle(t),
                                    ),
                                  ),
                                  title: Text(
                                    t.title,
                                    style: TextStyle(
                                      decoration: t.done ? TextDecoration.lineThrough : null,
                                      color: t.done ? Colors.grey : Colors.black87,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (t.description.isNotEmpty) Text(t.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(Icons.schedule, size: 14, color: Colors.grey.shade600),
                                          const SizedBox(width: 3),
                                          Text('${Jalali.relativeDay(t.dueAt)} • ${Jalali.format(t.dueAt, time: true)}', style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: _priorityColor(t.priority).withOpacity(0.15),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(_priorityLabel(t.priority), style: TextStyle(fontSize: 10, color: _priorityColor(t.priority))),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Color _priorityColor(int p) => p == 2 ? AppTheme.danger : (p == 1 ? AppTheme.secondary : Colors.green);
  String _priorityLabel(int p) => p == 2 ? 'فوری' : (p == 1 ? 'متوسط' : 'کم');
}

class TaskEditor extends StatefulWidget {
  final TaskItem? task;
  const TaskEditor({super.key, this.task});
  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _title;
  late TextEditingController _desc;
  late TextEditingController _category;
  int _priority = 1;
  late DateTime _due;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _title = TextEditingController(text: t?.title ?? '');
    _desc = TextEditingController(text: t?.description ?? '');
    _category = TextEditingController(text: t?.category ?? 'عمومی');
    _priority = t?.priority ?? 1;
    _due = t?.dueAt ?? DateTime.now().add(const Duration(hours: 1));
  }

  @override
  void dispose() {
    _title.dispose(); _desc.dispose(); _category.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final picked = await pickJalaliDateTime(context, _due);
    if (picked != null) setState(() => _due = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final t = TaskItem(
      id: widget.task?.id,
      title: _title.text.trim(),
      description: _desc.text.trim(),
      priority: _priority,
      dueAt: _due,
      done: widget.task?.done ?? false,
      category: _category.text.trim().isEmpty ? 'عمومی' : _category.text.trim(),
    );
    Navigator.pop(context, t);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 16),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.task == null ? 'کار جدید' : 'ویرایش کار', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'عنوان کار', prefixIcon: Icon(Icons.title)),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'عنوان را وارد کنید' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _desc,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'توضیح (اختیاری)', prefixIcon: Icon(Icons.notes)),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _category,
                decoration: const InputDecoration(labelText: 'دسته‌بندی', prefixIcon: Icon(Icons.folder_outlined)),
              ),
              const SizedBox(height: 12),
              const Text('اولویت', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('کم')),
                  ButtonSegment(value: 1, label: Text('متوسط')),
                  ButtonSegment(value: 2, label: Text('فوری')),
                ],
                selected: {_priority},
                onSelectionChanged: (s) => setState(() => _priority = s.first),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDateTime,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
                  child: Row(
                    children: [
                      const Icon(Icons.event, color: AppTheme.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text('سررسید: ${Jalali.format(_due, time: true)}')),
                      const Icon(Icons.edit_calendar, size: 18, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('ذخیره')),
            ],
          ),
        ),
      ),
    );
  }
}
