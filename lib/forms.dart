import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import 'models.dart';
import 'store.dart';
import 'theme.dart';

Future<void> _sheet(BuildContext context, String title,
    List<Widget> Function(BuildContext ctx, StateSetter setS) fields,
    {required bool Function() onSave, String saveLabel = 'Save'}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF121216),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            border: Border.all(color: fade(FF.orange, .6)),
            boxShadow: [BoxShadow(color: fade(FF.orange, .3), blurRadius: 24)],
          ),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 44, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)))),
                const SizedBox(height: 14),
                Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: FF.orange)),
                const SizedBox(height: 12),
                ...fields(ctx, setS),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: GradientButton(
                    label: saveLabel,
                    onTap: () {
                      if (onSave()) Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

InputDecoration _dec(String label) => InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: FF.muted),
      filled: true,
      fillColor: const Color(0xFF1B1B21),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: fade(FF.orange, .25))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: FF.orange)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );

Widget _tf(TextEditingController c, String label, {int lines = 1}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        minLines: lines,
        maxLines: lines == 1 ? 1 : 6,
        style: const TextStyle(color: Colors.white),
        decoration: _dec(label),
      ),
    );

Widget _row(BuildContext ctx, IconData icon, String label, String value, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlowCard(
        glow: false,
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: onTap,
        child: Row(children: [
          Icon(icon, color: FF.orange, size: 20),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(color: FF.muted)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      ),
    );

Widget _dateRow(BuildContext ctx, String label, DateTime value, void Function(DateTime) set) =>
    _row(ctx, Icons.event_rounded, label, DateFormat('EEE, d MMM yyyy').format(value), () async {
      final r = await showDatePicker(context: ctx, initialDate: value, firstDate: DateTime(2020), lastDate: DateTime(2100));
      if (r != null) set(r);
    });

Widget _timeRow(BuildContext ctx, String label, int minutes, void Function(int) set) =>
    _row(ctx, Icons.schedule, label, fmtMin(minutes), () async {
      final r = await showTimePicker(context: ctx, initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60));
      if (r != null) set(r.hour * 60 + r.minute);
    });

List<Widget> _subjectField(TextEditingController c, StateSetter setS) => [
      _tf(c, 'Subject'),
      if (store.subjects.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in store.subjects)
              PillChip(label: s.name, selected: c.text == s.name, onTap: () => setS(() => c.text = s.name)),
          ]),
        ),
    ];

Future<void> confirmDelete(BuildContext context, String what, VoidCallback onYes) {
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF1A1A1F),
      title: Text('Delete $what?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onYes();
            },
            child: const Text('Delete', style: TextStyle(color: FF.red))),
      ],
    ),
  );
}

Future<void> showAddNote(BuildContext context, {Note? edit}) {
  final e = edit;
  final title = TextEditingController(text: e?.title ?? '');
  final body = TextEditingController(text: e?.body ?? '');
  final subj = TextEditingController(text: e?.subject ?? (store.subjects.isNotEmpty ? store.subjects.first.name : 'General'));
  var date = e != null ? DateTime.parse(e.date) : DateTime.now();
  final nt = TimeOfDay.now();
  var timeMin = e?.timeMin ?? (nt.hour * 60 + nt.minute);
  return _sheet(context, e == null ? 'New Note' : 'Edit Note', (ctx, setS) => [
        _tf(title, 'Title'),
        _tf(body, 'Write your thoughts...', lines: 4),
        ..._subjectField(subj, setS),
        _dateRow(ctx, 'Date', date, (d) => setS(() => date = d)),
        _timeRow(ctx, 'Time', timeMin, (m) => setS(() => timeMin = m)),
      ], onSave: () {
    if (title.text.trim().isEmpty) return false;
    final color = store.colorFor(subj.text.trim());
    if (e == null) {
      store.notes.insert(0, Note(id: newId(), title: title.text.trim(), body: body.text.trim(), subject: subj.text.trim(), date: ymd(date), timeMin: timeMin, color: color));
    } else {
      e.title = title.text.trim();
      e.body = body.text.trim();
      e.subject = subj.text.trim();
      e.date = ymd(date);
      e.timeMin = timeMin;
      e.color = color;
    }
    store.commit();
    return true;
  });
}

Future<void> showAddTask(BuildContext context, {TaskItem? edit}) {
  final e = edit;
  final title = TextEditingController(text: e?.title ?? '');
  final subj = TextEditingController(text: e?.subject ?? '');
  var pr = e?.priority ?? 1;
  final tomorrow = DateTime.now().add(const Duration(days: 1));
  var due = (e != null && e.dueMs > 0) ? DateTime.fromMillisecondsSinceEpoch(e.dueMs) : tomorrow;
  const labels = ['Low', 'Medium', 'High'];
  return _sheet(context, e == null ? 'New Task' : 'Edit Task', (ctx, setS) => [
        _tf(title, 'Task / Assignment'),
        ..._subjectField(subj, setS),
        const Text('Priority', style: TextStyle(color: FF.muted)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          for (final i in [2, 1, 0]) PillChip(label: labels[i], selected: pr == i, onTap: () => setS(() => pr = i)),
        ]),
        const SizedBox(height: 12),
        _dateRow(ctx, 'Due date', due, (d) => setS(() => due = d)),
      ], onSave: () {
    if (title.text.trim().isEmpty) return false;
    final ms = DateTime(due.year, due.month, due.day).millisecondsSinceEpoch;
    if (e == null) {
      store.tasks.insert(0, TaskItem(id: newId(), title: title.text.trim(), subject: subj.text.trim(), dueMs: ms, priority: pr));
    } else {
      e.title = title.text.trim();
      e.subject = subj.text.trim();
      e.dueMs = ms;
      e.priority = pr;
    }
    store.commit();
    return true;
  });
}

Future<void> showAddClass(BuildContext context, {ClassSlot? edit, int? day}) {
  final e = edit;
  final subj = TextEditingController(text: e?.subject ?? '');
  final room = TextEditingController(text: e?.room ?? '');
  final teacher = TextEditingController(text: e?.teacher ?? '');
  var wd = e?.weekday ?? day ?? DateTime.now().weekday;
  var st = e?.startMin ?? 540;
  var en = e?.endMin ?? 600;
  return _sheet(context, e == null ? 'New Class' : 'Edit Class', (ctx, setS) => [
        ..._subjectField(subj, setS),
        const Text('Day', style: TextStyle(color: FF.muted)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (int i = 1; i <= 7; i++) PillChip(label: weekNames[i - 1], selected: wd == i, onTap: () => setS(() => wd = i)),
        ]),
        const SizedBox(height: 12),
        _timeRow(ctx, 'Start', st, (m) => setS(() => st = m)),
        _timeRow(ctx, 'End', en, (m) => setS(() => en = m)),
        _tf(room, 'Room (e.g. A-101)'),
        _tf(teacher, 'Teacher (optional)'),
      ], onSave: () {
    if (subj.text.trim().isEmpty || en <= st) return false;
    final color = store.colorFor(subj.text.trim());
    if (e == null) {
      store.classes.add(ClassSlot(id: newId(), subject: subj.text.trim(), weekday: wd, startMin: st, endMin: en, room: room.text.trim(), teacher: teacher.text.trim(), color: color));
    } else {
      e.subject = subj.text.trim();
      e.weekday = wd;
      e.startMin = st;
      e.endMin = en;
      e.room = room.text.trim();
      e.teacher = teacher.text.trim();
      e.color = color;
    }
    store.commit();
    return true;
  });
}

Future<void> showAddExam(BuildContext context) {
  final title = TextEditingController();
  final subj = TextEditingController();
  var date = DateTime.now().add(const Duration(days: 14));
  var tm = 540;
  return _sheet(context, 'New Exam', (ctx, setS) => [
        _tf(title, 'Exam name (e.g. Physics Paper)'),
        ..._subjectField(subj, setS),
        _dateRow(ctx, 'Date', date, (d) => setS(() => date = d)),
        _timeRow(ctx, 'Time', tm, (m) => setS(() => tm = m)),
      ], onSave: () {
    if (title.text.trim().isEmpty) return false;
    store.exams.add(Exam(id: newId(), title: title.text.trim(), subject: subj.text.trim(), whenMs: DateTime(date.year, date.month, date.day, tm ~/ 60, tm % 60).millisecondsSinceEpoch));
    store.commit();
    return true;
  });
}

Future<void> showAddSubject(BuildContext context) {
  final name = TextEditingController();
  final topics = TextEditingController();
  var color = FF.palette.first;
  return _sheet(context, 'New Subject', (ctx, setS) => [
        _tf(name, 'Subject name'),
        const Text('Color', style: TextStyle(color: FF.muted)),
        const SizedBox(height: 8),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final c in FF.palette)
            GestureDetector(
              onTap: () => setS(() => color = c),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: Color(c), shape: BoxShape.circle, border: Border.all(color: color == c ? Colors.white : Colors.transparent, width: 2.5)),
              ),
            ),
        ]),
        const SizedBox(height: 14),
        _tf(topics, 'Syllabus topics (one per line)', lines: 5),
      ], onSave: () {
    if (name.text.trim().isEmpty) return false;
    final list = topics.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).map((e) => Topic(e)).toList();
    store.subjects.add(Subject(id: newId(), name: name.text.trim(), color: color, topics: list));
    store.commit();
    return true;
  });
}

Future<void> showAddTopic(BuildContext context, Subject s) {
  final c = TextEditingController();
  return _sheet(context, 'Add topic to ${s.name}', (ctx, setS) => [_tf(c, 'Topic name')], onSave: () {
    if (c.text.trim().isEmpty) return false;
    s.topics.add(Topic(c.text.trim()));
    store.commit();
    return true;
  });
}

Future<void> showSettings(BuildContext context) {
  final degree = TextEditingController(text: store.degree);
  var ss = DateTime.fromMillisecondsSinceEpoch(store.semStartMs);
  var se = DateTime.fromMillisecondsSinceEpoch(store.semEndMs);
  void msg(BuildContext ctx, String t) => ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(t)));
  return _sheet(context, 'Settings', (ctx, setS) => [
        _tf(degree, 'Degree / Program name'),
        _dateRow(ctx, 'Semester start', ss, (d) => setS(() => ss = d)),
        _dateRow(ctx, 'Semester end', se, (d) => setS(() => se = d)),
        const SizedBox(height: 4),
        _row(ctx, Icons.widgets_rounded, 'Home screen par widget lagao', '', () async {
          try {
            await HomeWidget.requestPinWidget(androidName: 'FineFixWidgetProvider');
          } catch (_) {
            msg(ctx, 'Home screen par lamba dabao > Widgets > FineFix chuno');
          }
        }),
        _row(ctx, Icons.sync_rounded, 'Widget refresh karo', '', () async {
          await store.refreshWidget();
          msg(ctx, 'Widget refresh ho gaya');
        }),
        _row(ctx, Icons.ios_share_rounded, 'Data copy karo (dost ko bhejo)', '', () async {
          await Clipboard.setData(ClipboardData(text: store.exportJson()));
          msg(ctx, 'Copy ho gaya, ab WhatsApp par paste karke bhej do');
        }),
        _row(ctx, Icons.download_rounded, 'Clipboard se data import karo', '', () async {
          final d = await Clipboard.getData('text/plain');
          final ok = d?.text != null && store.importJson(d!.text!);
          msg(ctx, ok ? 'Import ho gaya' : 'Clipboard mein sahi data nahi mila');
        }),
        _row(ctx, Icons.delete_sweep_rounded, 'Demo data saaf karo', '', () {
          confirmDelete(ctx, 'all data', () => store.clearAll());
        }),
      ], onSave: () {
    store.degree = degree.text.trim().isEmpty ? store.degree : degree.text.trim();
    store.semStartMs = DateTime(ss.year, ss.month, ss.day).millisecondsSinceEpoch;
    store.semEndMs = DateTime(se.year, se.month, se.day).millisecondsSinceEpoch;
    store.commit();
    return true;
  });
}

