import 'dart:async';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'forms.dart';
import 'screens/diary.dart';
import 'screens/syllabus.dart';
import 'screens/tasks.dart';
import 'screens/timetable.dart';
import 'theme.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  StreamSubscription<Uri?>? _sub;
  final _pages = const [DiaryScreen(), TimetableScreen(), SyllabusScreen(), TasksScreen()];

  @override
  void initState() {
    super.initState();
    try {
      HomeWidget.initiallyLaunchedFromHomeWidget().then(_handle);
      _sub = HomeWidget.widgetClicked.listen(_handle);
    } catch (_) {}
  }

  void _handle(Uri? uri) {
    if (uri == null || !mounted) return;
    final seg = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
    setState(() {
      if (seg == 'diary') _tab = 0;
      if (seg == 'timetable') _tab = 1;
      if (seg == 'syllabus') _tab = 2;
      if (seg == 'tasks') _tab = 3;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (seg == 'addnote') showAddNote(context);
      if (seg == 'settings') showSettings(context);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _quickAdd() {
    final items = <List<Object>>[
      [Icons.edit_note_rounded, 'Note', 0],
      [Icons.add_task_rounded, 'Task', 1],
      [Icons.class_rounded, 'Class', 2],
      [Icons.emoji_events_rounded, 'Exam', 3],
      [Icons.menu_book_rounded, 'Subject', 4],
      [Icons.settings_rounded, 'Settings', 5],
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF121216),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border.all(color: fade(FF.orange, .6)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Quick Add', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: FF.orange)),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final it in items)
                GlowCard(
                  padding: const EdgeInsets.all(8),
                  onTap: () {
                    Navigator.pop(ctx);
                    final k = it[2] as int;
                    if (k == 0) showAddNote(context);
                    if (k == 1) showAddTask(context);
                    if (k == 2) showAddClass(context);
                    if (k == 3) showAddExam(context);
                    if (k == 4) showAddSubject(context);
                    if (k == 5) showSettings(context);
                  },
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(it[0] as IconData, color: FF.orange, size: 32),
                    const SizedBox(height: 6),
                    Text(it[1] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ]),
                ),
            ],
          ),
        ]),
      ),
    );
  }

  Widget _item(int i, IconData ic, String label) {
    final sel = _tab == i;
    final c = sel ? FF.orange : Colors.white60;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tab = i),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(ic, color: c, size: 24, shadows: sel ? [Shadow(color: FF.orange, blurRadius: 12)] : null),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: c)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(key: ValueKey(_tab), child: _pages[_tab]),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0E0E11),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border(top: BorderSide(color: fade(FF.orange, .7), width: 1.4)),
          boxShadow: [BoxShadow(color: fade(FF.orange, .25), blurRadius: 20)],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 70,
            child: Row(children: [
              _item(0, Icons.menu_book_rounded, 'Diary'),
              _item(1, Icons.calendar_month_rounded, 'Timetable'),
              SizedBox(
                width: 78,
                child: Center(
                  child: GestureDetector(
                    onTap: _quickAdd,
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black,
                        border: Border.all(color: FF.orange, width: 2),
                        boxShadow: [BoxShadow(color: fade(FF.orange, .6), blurRadius: 18)],
                      ),
                      child: const Center(child: FLogo(size: 38)),
                    ),
                  ),
                ),
              ),
              _item(2, Icons.school_rounded, 'Syllabus'),
              _item(3, Icons.check_box_rounded, 'Tasks'),
            ]),
          ),
        ),
      ),
    );
  }
}

