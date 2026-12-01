import 'package:intl/intl.dart';

String ymd(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
String newId() => DateTime.now().microsecondsSinceEpoch.toString();
String fmtMin(int m) {
  final h = m ~/ 60;
  final mm = m % 60;
  final h12 = (h % 12 == 0) ? 12 : h % 12;
  return '${h12.toString().padLeft(2, '0')}:${mm.toString().padLeft(2, '0')} ${h < 12 ? 'AM' : 'PM'}';
}

String hexOf(int c) =>
    '#${(c & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
const weekNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class Topic {
  String title;
  bool done;
  Topic(this.title, {this.done = false});
  Map<String, dynamic> toJson() => {'t': title, 'd': done};
  factory Topic.fromJson(Map<String, dynamic> j) =>
      Topic(j['t'] as String, done: (j['d'] as bool?) ?? false);
}

class Subject {
  String id;
  String name;
  int color;
  List<Topic> topics;
  Subject(
      {required this.id,
      required this.name,
      required this.color,
      List<Topic>? topics})
      : topics = topics ?? [];
  double get progress => topics.isEmpty
      ? 0.0
      : topics.where((t) => t.done).length / topics.length;
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'color': color,
        'topics': topics.map((e) => e.toJson()).toList()
      };
  factory Subject.fromJson(Map<String, dynamic> j) => Subject(
      id: j['id'] as String,
      name: j['name'] as String,
      color: j['color'] as int,
      topics: ((j['topics'] as List?) ?? [])
          .map((e) => Topic.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList());
}

class ClassSlot {
  String id;
  String subject;
  int weekday;
  int startMin;
  int endMin;
  String room;
  String teacher;
  int color;
  ClassSlot(
      {required this.id,
      required this.subject,
      required this.weekday,
      required this.startMin,
      required this.endMin,
      this.room = '',
      this.teacher = '',
      this.color = 0xFF22C55E});
  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'weekday': weekday,
        'start': startMin,
        'end': endMin,
        'room': room,
        'teacher': teacher,
        'color': color
      };
  factory ClassSlot.fromJson(Map<String, dynamic> j) => ClassSlot(
      id: j['id'] as String,
      subject: j['subject'] as String,
      weekday: j['weekday'] as int,
      startMin: j['start'] as int,
      endMin: j['end'] as int,
      room: (j['room'] as String?) ?? '',
      teacher: (j['teacher'] as String?) ?? '',
      color: (j['color'] as int?) ?? 0xFF22C55E);
}

class Note {
  String id;
  String title;
  String body;
  String subject;
  String date;
  int timeMin;
  int color;
  bool pinned;
  bool archived;
  Note(
      {required this.id,
      required this.title,
      this.body = '',
      this.subject = 'General',
      required this.date,
      required this.timeMin,
      this.color = 0xFFFF8A00,
      this.pinned = false,
      this.archived = false});
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'subject': subject,
        'date': date,
        'time': timeMin,
        'color': color,
        'pinned': pinned,
        'archived': archived
      };
  factory Note.fromJson(Map<String, dynamic> j) => Note(
      id: j['id'] as String,
      title: j['title'] as String,
      body: (j['body'] as String?) ?? '',
      subject: (j['subject'] as String?) ?? 'General',
      date: j['date'] as String,
      timeMin: (j['time'] as int?) ?? 0,
      color: (j['color'] as int?) ?? 0xFFFF8A00,
      pinned: (j['pinned'] as bool?) ?? false,
      archived: (j['archived'] as bool?) ?? false);
}

class TaskItem {
  String id;
  String title;
  String subject;
  int dueMs;
  int priority;
  bool done;
  TaskItem(
      {required this.id,
      required this.title,
      this.subject = '',
      this.dueMs = 0,
      this.priority = 1,
      this.done = false});
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'due': dueMs,
        'pr': priority,
        'done': done
      };
  factory TaskItem.fromJson(Map<String, dynamic> j) => TaskItem(
      id: j['id'] as String,
      title: j['title'] as String,
      subject: (j['subject'] as String?) ?? '',
      dueMs: (j['due'] as int?) ?? 0,
      priority: (j['pr'] as int?) ?? 1,
      done: (j['done'] as bool?) ?? false);
}

class Exam {
  String id;
  String title;
  String subject;
  int whenMs;
  Exam(
      {required this.id,
      required this.title,
      this.subject = '',
      required this.whenMs});
  Map<String, dynamic> toJson() =>
      {'id': id, 'title': title, 'subject': subject, 'when': whenMs};
  factory Exam.fromJson(Map<String, dynamic> j) => Exam(
      id: j['id'] as String,
      title: j['title'] as String,
      subject: (j['subject'] as String?) ?? '',
      whenMs: j['when'] as int);
}

