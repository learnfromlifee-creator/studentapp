import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class NextClass {
  final ClassSlot slot;
  final DateTime start;
  NextClass(this.slot, this.start);
}

class _Line {
  final int t;
  final String text;
  final String color;
  _Line(this.t, this.text, this.color);
}

class AppStore extends ChangeNotifier {
  List<Subject> subjects = [];
  List<ClassSlot> classes = [];
  List<Note> notes = [];
  List<TaskItem> tasks = [];
  List<Exam> exams = [];
  String degree = 'Mechanical Engineering';
  int semStartMs = 0;
  int semEndMs = 0;
  SharedPreferences? _p;

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    final raw = _p!.getString('ff_data_v1');
    if (raw == null) {
      _seed();
      await _p!.setString('ff_data_v1', jsonEncode(_encode()));
    } else {
      try {
        _decode(raw);
      } catch (_) {
        _seed();
      }
    }
    notifyListeners();
    _syncWidget();
  }

  void _seed() {
    final now = DateTime.now();
    degree = 'Mechanical Engineering';
    semStartMs = DateTime(now.year, now.month - 2, 1).millisecondsSinceEpoch;
    semEndMs = DateTime(now.year, now.month + 3, 1).millisecondsSinceEpoch;
    List<Topic> mk(String p, int total, int done) =>
        [for (int i = 1; i <= total; i++) Topic('$p $i', done: i <= done)];
    subjects = [
      Subject(id: 's1', name: 'Applied Physics', color: 0xFFFF8A00, topics: mk('Chapter', 10, 9)),
      Subject(id: 's2', name: 'Mathematics', color: 0xFF3B82F6, topics: mk('Unit', 8, 5)),
      Subject(id: 's3', name: 'Statics', color: 0xFFA855F7, topics: mk('Chapter', 11, 5)),
    ];
    classes = [
      for (int wd = 1; wd <= 5; wd++) ...[
        ClassSlot(id: 'c${wd}_1', subject: 'Applied Physics', weekday: wd, startMin: 540, endMin: 600, room: 'A-101', color: 0xFFFF8A00),
        ClassSlot(id: 'c${wd}_2', subject: 'Mathematics', weekday: wd, startMin: 720, endMin: 780, room: 'A-101', color: 0xFF3B82F6),
        ClassSlot(id: 'c${wd}_3', subject: 'Statics', weekday: wd, startMin: 840, endMin: 900, room: 'B-204', color: 0xFFA855F7),
      ]
    ];
    final today = ymd(now);
    notes = [
      Note(id: 'n1', title: 'Applied Physics', body: 'Lecture: Waves & Optics', subject: 'Applied Physics', date: today, timeMin: 540, color: 0xFFFF8A00),
      Note(id: 'n2', title: 'Mathematics', body: 'Functions revision', subject: 'Mathematics', date: today, timeMin: 690, color: 0xFF3B82F6),
      Note(id: 'n3', title: 'Personal Diary', body: 'Be consistent in studies', subject: 'General', date: today, timeMin: 1200, color: 0xFF22C55E),
    ];
    tasks = [
      TaskItem(id: 't1', title: 'Complete Statics Assignment', subject: 'Statics', dueMs: DateTime(now.year, now.month, now.day + 1).millisecondsSinceEpoch, priority: 2),
      TaskItem(id: 't2', title: 'Prepare Physics Paper', subject: 'Applied Physics', dueMs: DateTime(now.year, now.month, now.day + 10).millisecondsSinceEpoch, priority: 1),
      TaskItem(id: 't3', title: 'Revise Functions', subject: 'Mathematics', priority: 0, done: true),
    ];
    final ex = now.add(const Duration(days: 42));
    exams = [
      Exam(id: 'e1', title: 'Physics Paper', subject: 'Applied Physics', whenMs: DateTime(ex.year, ex.month, ex.day, 9).millisecondsSinceEpoch),
    ];
  }

  Map<String, dynamic> _encode() => {
        'degree': degree,
        'semStart': semStartMs,
        'semEnd': semEndMs,
        'subjects': subjects.map((e) => e.toJson()).toList(),
        'classes': classes.map((e) => e.toJson()).toList(),
        'notes': notes.map((e) => e.toJson()).toList(),
        'tasks': tasks.map((e) => e.toJson()).toList(),
        'exams': exams.map((e) => e.toJson()).toList(),
      };

  void _decode(String raw) {
    final m = jsonDecode(raw) as Map<String, dynamic>;
    List<T> ls<T>(String k, T Function(Map<String, dynamic>) f) =>
        ((m[k] as List?) ?? [])
            .map((e) => f(Map<String, dynamic>.from(e as Map)))
            .toList();
    degree = (m['degree'] as String?) ?? degree;
    semStartMs = (m['semStart'] as int?) ?? semStartMs;
    semEndMs = (m['semEnd'] as int?) ?? semEndMs;
    subjects = ls('subjects', Subject.fromJson);
    classes = ls('classes', ClassSlot.fromJson);
    notes = ls('notes', Note.fromJson);
    tasks = ls('tasks', TaskItem.fromJson);
    exams = ls('exams', Exam.fromJson);
  }

  Future<void> commit() async {
    notifyListeners();
    await _p?.setString('ff_data_v1', jsonEncode(_encode()));
    _syncWidget();
  }

  String exportJson() => jsonEncode(_encode());

  bool importJson(String raw) {
    try {
      _decode(raw);
      commit();
      return true;
    } catch (_) {
      return false;
    }
  }

  void clearAll() {
    subjects = [];
    classes = [];
    notes = [];
    tasks = [];
    exams = [];
    commit();
  }

  Future<void> refreshWidget() => _syncWidget();

  int colorFor(String subject) {
    for (final s in subjects) {
      if (s.name == subject) return s.color;
    }
    return 0xFFFF8A00;
  }

  double get semesterProgress {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (semEndMs <= semStartMs) return 0;
    return ((now - semStartMs) / (semEndMs - semStartMs)).clamp(0.0, 1.0).toDouble();
  }

  double get overallProgress {
    final withTopics = subjects.where((s) => s.topics.isNotEmpty).toList();
    if (withTopics.isEmpty) return 0;
    return withTopics.map((s) => s.progress).reduce((a, b) => a + b) /
        withTopics.length;
  }

  List<ClassSlot> classesOn(int weekday) {
    final l = classes.where((c) => c.weekday == weekday).toList();
    l.sort((a, b) => a.startMin.compareTo(b.startMin));
    return l;
  }

  NextClass? nextClass() {
    final now = DateTime.now();
    final nowMin = now.hour * 60 + now.minute;
    for (int d = 0; d < 8; d++) {
      final day = DateTime(now.year, now.month, now.day + d);
      final list = classes
          .where((c) => c.weekday == day.weekday && (d > 0 || c.startMin > nowMin))
          .toList();
      list.sort((a, b) => a.startMin.compareTo(b.startMin));
      if (list.isNotEmpty) {
        final c = list.first;
        return NextClass(c, DateTime(day.year, day.month, day.day, c.startMin ~/ 60, c.startMin % 60));
      }
    }
    return null;
  }

  List<_Line> _todayLines() {
    final now = DateTime.now();
    final today = ymd(now);
    final lines = <_Line>[];
    for (final c in classes.where((c) => c.weekday == now.weekday)) {
      lines.add(_Line(c.startMin, '${fmtMin(c.startMin)} - ${c.subject}', hexOf(c.color)));
    }
    for (final n in notes.where((n) => n.date == today && !n.archived)) {
      lines.add(_Line(n.timeMin, '${fmtMin(n.timeMin)} - ${n.title}', hexOf(n.color)));
    }
    for (final t in tasks.where((t) => !t.done && t.dueMs > 0 && ymd(DateTime.fromMillisecondsSinceEpoch(t.dueMs)) == today)) {
      lines.add(_Line(1439, 'Task: ${t.title}', '#FF8A00'));
    }
    lines.sort((a, b) => a.t.compareTo(b.t));
    return lines;
  }

  Future<void> _syncWidget() async {
    try {
      final now = DateTime.now();
      final nc = nextClass();
      final lines = _todayLines();
      Future<void> put(String k, String v) =>
          HomeWidget.saveWidgetData<String>(k, v);
      await put('degree', degree);
      await put('date1', DateFormat('EEE, d MMM').format(now));
      await put('date2', '${now.year}');
      await put('next_name', nc?.slot.subject ?? 'No class');
      await put('next_ms', nc == null ? '0' : nc.start.millisecondsSinceEpoch.toString());
      for (int i = 0; i < 4; i++) {
        await put('d${i + 1}', i < lines.length ? lines[i].text : '');
        await put('c${i + 1}', i < lines.length ? lines[i].color : '#FF8A00');
      }
      await put('q_sub', '${subjects.length}');
      await put('q_asg', '${tasks.where((t) => !t.done).length}');
      await put('q_exm', '${exams.where((e) => e.whenMs > now.millisecondsSinceEpoch).length}');
      await put('progress', '${(semesterProgress * 100).round()}');
      await HomeWidget.updateWidget(androidName: 'FineFixWidgetProvider');
    } catch (e) {
      debugPrint('widget sync: $e');
    }
  }
}

final AppStore store = AppStore();

