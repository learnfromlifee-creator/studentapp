import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../forms.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});
  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  int _tab = 0;

  String _due(TaskItem t) {
    if (t.dueMs == 0) return 'No due date';
    final d = DateTime.fromMillisecondsSinceEpoch(t.dueMs);
    final now = DateTime.now();
    final diff = DateTime(d.year, d.month, d.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    if (diff == 0) return 'Due: Today';
    if (diff == 1) return 'Due: Tomorrow';
    if (diff < 0) return 'Overdue: ${DateFormat('d MMM').format(d)}';
    return 'Due: ${DateFormat('d MMM yyyy').format(d)}';
  }

  Widget _tile(TaskItem t) {
    const colors = [FF.green, FF.blue, FF.red];
    const names = ['Low', 'Medium', 'High'];
    final c = colors[t.priority.clamp(0, 2).toInt()];
    final overdue = !t.done && t.dueMs > 0 && DateTime.fromMillisecondsSinceEpoch(t.dueMs).isBefore(DateTime.now().subtract(const Duration(days: 1)));
    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(color: const Color(0xFF5A1414), borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        store.tasks.remove(t);
        store.commit();
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: GlowCard(
          glow: false,
          radius: 16,
          padding: EdgeInsets.zero,
          onTap: () => showAddTask(context, edit: t),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(width: 5, decoration: BoxDecoration(color: c, borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)))),
              GestureDetector(
                onTap: () {
                  t.done = !t.done;
                  store.commit();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Icon(t.done ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, color: t.done ? FF.green : Colors.white54, size: 28),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(t.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, decoration: t.done ? TextDecoration.lineThrough : null, color: t.done ? Colors.white54 : Colors.white)),
                    const SizedBox(height: 2),
                    Text(_due(t) + (t.subject.isEmpty ? '' : '  •  ${t.subject}'), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: overdue ? FF.red : FF.muted)),
                  ]),
                ),
              ),
              Center(
                child: Container(
                  margin: const EdgeInsets.only(right: 12, left: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: fade(c, .2), borderRadius: BorderRadius.circular(12), border: Border.all(color: fade(c, .8))),
                  child: Text(t.done ? 'Done' : names[t.priority.clamp(0, 2).toInt()], style: TextStyle(color: c, fontWeight: FontWeight.w800, fontSize: 12)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        var list = [...store.tasks];
        if (_tab == 0) list = list.where((t) => !t.done).toList();
        if (_tab == 1) list = list.where((t) => t.done).toList();
        list.sort((a, b) {
          if (a.done != b.done) return a.done ? 1 : -1;
          final p = b.priority.compareTo(a.priority);
          if (p != 0) return p;
          return (a.dueMs == 0 ? 1 << 50 : a.dueMs).compareTo(b.dueMs == 0 ? 1 << 50 : b.dueMs);
        });
        return SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            const FFHeader(subtitle: 'Tasks • Assignments'),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: PillChip(fit: true, label: 'Pending', icon: Icons.schedule_rounded, selected: _tab == 0, onTap: () => setState(() => _tab = 0))),
              const SizedBox(width: 8),
              Expanded(child: PillChip(fit: true, label: 'Completed', icon: Icons.check_circle_rounded, selected: _tab == 1, onTap: () => setState(() => _tab = 1))),
              const SizedBox(width: 8),
              Expanded(child: PillChip(fit: true, label: 'All Tasks', icon: Icons.list_rounded, selected: _tab == 2, onTap: () => setState(() => _tab = 2))),
            ]),
            const SizedBox(height: 14),
            AddCard(icon: Icons.add_task_rounded, title: 'Add New Task', subtitle: 'Enter your task...', onTap: () => showAddTask(context)),
            const SectionTitle('My Tasks'),
            if (list.isEmpty) const EmptyState(Icons.task_alt_rounded, 'No pending tasks. Great job.'),
            for (final t in list) _tile(t),
          ]),
        );
      },
    );
  }
}

