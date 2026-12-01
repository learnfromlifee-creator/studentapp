import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../forms.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';

class _Ev {
  final String time;
  final String title;
  final String sub;
  final Color color;
  final IconData icon;
  const _Ev(this.time, this.title, this.sub, this.color, this.icon);
}

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});
  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  int _tab = 0;
  Timer? _timer;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _sel = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _in(Duration d) {
    if (d.inDays >= 1) return 'in ${d.inDays}d ${d.inHours % 24}h';
    if (d.inHours >= 1) return 'in ${d.inHours}h ${d.inMinutes % 60}m';
    return 'in ${d.inMinutes}m';
  }

  Widget _nextCard() {
    final now = DateTime.now();
    final nowMin = now.hour * 60 + now.minute;
    final ongoing = store.classesOn(now.weekday).where((c) => c.startMin <= nowMin && nowMin < c.endMin).toList();
    String label = 'Next Class';
    String name = 'No class scheduled';
    String sub = 'Add a class to see it here';
    String time = '--';
    String room = '--';
    if (ongoing.isNotEmpty) {
      final c = ongoing.first;
      label = 'Ongoing Class';
      name = c.subject;
      sub = 'ends at ${fmtMin(c.endMin)}';
      time = '${fmtMin(c.startMin)}';
      room = c.room.isEmpty ? '--' : c.room;
    } else {
      final nc = store.nextClass();
      if (nc != null) {
        name = nc.slot.subject;
        sub = _in(nc.start.difference(now));
        time = fmtMin(nc.slot.startMin);
        room = nc.slot.room.isEmpty ? '--' : nc.slot.room;
      }
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(colors: [Color(0xFF3A2105), Color(0xFF14100B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: FF.orange, width: 1.4),
        boxShadow: [BoxShadow(color: fade(FF.orange, .35), blurRadius: 22)],
      ),
      child: Row(children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: Colors.black54, border: Border.all(color: fade(FF.orange, .6))),
          child: const Icon(Icons.access_time_rounded, color: FF.orange, size: 40),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: Colors.white70)),
            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: FF.orange, fontSize: 21, fontWeight: FontWeight.w800)),
            Text(sub, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ]),
        ),
        Container(width: 1, height: 56, color: fade(FF.orange, .5)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Time', style: TextStyle(color: Colors.white70, fontSize: 12)),
          Text(time, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(height: 4),
          const Text('Room', style: TextStyle(color: Colors.white70, fontSize: 12)),
          Text(room, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        ]),
      ]),
    );
  }

  Widget _classRow(ClassSlot c, {int? nowMin, bool compact = false}) {
    final done = nowMin != null && c.endMin <= nowMin;
    final live = nowMin != null && c.startMin <= nowMin && nowMin < c.endMin;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => showAddClass(context, edit: c),
        onLongPress: () => confirmDelete(context, c.subject, () {
          store.classes.remove(c);
          store.commit();
        }),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: compact ? 10 : 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: live ? FF.gradient : null,
            color: live ? null : const Color(0xFF15151A),
            border: Border.all(color: fade(FF.orange, live ? 1 : .15)),
            boxShadow: live ? [BoxShadow(color: fade(FF.orange, .4), blurRadius: 14)] : [],
          ),
          child: Row(children: [
            Container(width: 5, height: 30, decoration: BoxDecoration(color: Color(c.color), borderRadius: BorderRadius.circular(4))),
            const SizedBox(width: 10),
            Text('${fmtMin(c.startMin)} – ${fmtMin(c.endMin)}', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
            const SizedBox(width: 12),
            Expanded(child: Text(c.subject + (c.room.isEmpty ? '' : '  •  ${c.room}'), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800))),
            if (nowMin != null)
              done
                  ? const Icon(Icons.check_circle_rounded, color: FF.green)
                  : Icon(live ? Icons.radio_button_unchecked_rounded : Icons.circle_outlined, color: live ? Colors.white : Colors.white38),
          ]),
        ),
      ),
    );
  }

  Widget _today() {
    final now = DateTime.now();
    final nowMin = now.hour * 60 + now.minute;
    final list = store.classesOn(now.weekday);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _nextCard(),
      SectionTitle("Today's Classes", action: 'Add', onAction: () => showAddClass(context, day: now.weekday)),
      if (list.isEmpty) const EmptyState(Icons.weekend_rounded, 'No classes today. Enjoy your free time.'),
      for (final c in list) _classRow(c, nowMin: nowMin),
    ]);
  }

  Widget _weekly() {
    final today = DateTime.now().weekday;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (int d = 1; d <= 7; d++) ...[
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 8),
          child: Row(children: [
            Text(['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][d - 1], style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: d == today ? FF.orange : Colors.white)),
            const Spacer(),
            GestureDetector(onTap: () => showAddClass(context, day: d), child: const Icon(Icons.add_circle_outline_rounded, color: FF.orange)),
          ]),
        ),
        if (store.classesOn(d).isEmpty) const Text('Free day', style: TextStyle(color: FF.muted)),
        for (final c in store.classesOn(d)) _classRow(c, compact: true),
      ],
    ]);
  }

  List<_Ev> _others(DateTime d) {
    final key = ymd(d);
    final out = <_Ev>[];
    for (final e in store.exams) {
      final dt = DateTime.fromMillisecondsSinceEpoch(e.whenMs);
      if (ymd(dt) == key) out.add(_Ev(DateFormat('hh:mm a').format(dt), 'Exam: ${e.title}', e.subject, FF.red, Icons.emoji_events_rounded));
    }
    for (final t in store.tasks) {
      if (t.dueMs > 0 && !t.done && ymd(DateTime.fromMillisecondsSinceEpoch(t.dueMs)) == key) {
        out.add(_Ev('Due', t.title, t.subject, FF.blue, Icons.check_box_outline_blank_rounded));
      }
    }
    for (final n in store.notes) {
      if (n.date == key && !n.archived) out.add(_Ev(fmtMin(n.timeMin), n.title, n.subject, Color(n.color), Icons.menu_book_rounded));
    }
    return out;
  }

  Widget _monthly() {
    final first = DateTime(_month.year, _month.month, 1);
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = first.weekday - 1;
    final todayKey = ymd(DateTime.now());
    final cells = <Widget>[];
    for (int i = 0; i < lead; i++) {
      cells.add(const SizedBox());
    }
    for (int d = 1; d <= days; d++) {
      final date = DateTime(_month.year, _month.month, d);
      final sel = ymd(date) == ymd(_sel);
      final isToday = ymd(date) == todayKey;
      final has = _others(date).isNotEmpty;
      cells.add(GestureDetector(
        onTap: () => setState(() => _sel = date),
        child: Container(
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            gradient: sel ? FF.gradient : null,
            shape: BoxShape.circle,
            border: (isToday && !sel) ? Border.all(color: FF.orange) : null,
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('$d', style: TextStyle(fontWeight: FontWeight.w700, color: sel ? Colors.white : Colors.white70)),
            if (has) Container(width: 5, height: 5, margin: const EdgeInsets.only(top: 2), decoration: BoxDecoration(color: sel ? Colors.white : FF.orange, shape: BoxShape.circle)),
          ]),
        ),
      ));
    }
    final dayClasses = store.classesOn(_sel.weekday);
    final others = _others(_sel);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      GlowCard(
        child: Column(children: [
          Row(children: [
            IconButton(onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1, 1)), icon: const Icon(Icons.chevron_left_rounded, color: FF.orange)),
            Expanded(child: Center(child: Text(DateFormat('MMMM yyyy').format(_month), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)))),
            IconButton(onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1, 1)), icon: const Icon(Icons.chevron_right_rounded, color: FF.orange)),
          ]),
          Row(children: [for (final w in weekNames) Expanded(child: Center(child: Text(w, style: const TextStyle(color: FF.muted, fontSize: 12))))]),
          const SizedBox(height: 4),
          GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: cells),
        ]),
      ),
      SectionTitle(DateFormat('EEEE, d MMM').format(_sel)),
      if (dayClasses.isEmpty && others.isEmpty) const EmptyState(Icons.event_available_rounded, 'Nothing planned for this day.'),
      for (final c in dayClasses) _classRow(c, compact: true),
      for (final e in others)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GlowCard(
            glow: false,
            radius: 14,
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Icon(e.icon, color: e.color),
              const SizedBox(width: 10),
              Expanded(child: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700))),
              Text(e.time, style: const TextStyle(color: FF.muted, fontSize: 12.5)),
            ]),
          ),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
          const FFHeader(subtitle: 'Time Table • Classes'),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: PillChip(fit: true, label: 'Today', icon: Icons.today_rounded, selected: _tab == 0, onTap: () => setState(() => _tab = 0))),
            const SizedBox(width: 8),
            Expanded(child: PillChip(fit: true, label: 'Weekly', icon: Icons.view_week_rounded, selected: _tab == 1, onTap: () => setState(() => _tab = 1))),
            const SizedBox(width: 8),
            Expanded(child: PillChip(fit: true, label: 'Monthly', icon: Icons.calendar_month_rounded, selected: _tab == 2, onTap: () => setState(() => _tab = 2))),
          ]),
          const SizedBox(height: 14),
          if (_tab == 0) _today(),
          if (_tab == 1) _weekly(),
          if (_tab == 2) _monthly(),
        ]),
      ),
    );
  }
}

