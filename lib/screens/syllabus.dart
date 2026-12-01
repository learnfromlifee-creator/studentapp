import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../forms.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';

class SyllabusScreen extends StatefulWidget {
  const SyllabusScreen({super.key});
  @override
  State<SyllabusScreen> createState() => _SyllabusScreenState();
}

class _SyllabusScreenState extends State<SyllabusScreen> {
  String _filter = 'All';

  Widget _all() {
    final overall = store.overallProgress;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final ex = [...store.exams]..sort((a, b) => a.whenMs.compareTo(b.whenMs));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      GlowCard(
        child: Row(children: [
          SizedBox(
            width: 112,
            height: 112,
            child: Stack(alignment: Alignment.center, children: [
              CustomPaint(size: const Size(112, 112), painter: RingPainter(overall)),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${(overall * 100).round()}%', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                const Text('Overall', style: TextStyle(color: FF.muted, fontSize: 11)),
              ]),
            ]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Subject Progress', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 8),
              if (store.subjects.isEmpty) const Text('Add a subject to get started', style: TextStyle(color: FF.muted)),
              for (final s in store.subjects)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: Color(s.color), borderRadius: BorderRadius.circular(3))),
                    const SizedBox(width: 6),
                    Expanded(flex: 5, child: Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5))),
                    Expanded(
                      flex: 4,
                      child: Container(
                        height: 7,
                        decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(6)),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: s.progress.clamp(0.0, 1.0).toDouble(),
                          child: Container(decoration: BoxDecoration(color: Color(s.color), borderRadius: BorderRadius.circular(6), boxShadow: [BoxShadow(color: fade(Color(s.color), .6), blurRadius: 6)])),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text('${(s.progress * 100).round()}%', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                  ]),
                ),
            ]),
          ),
        ]),
      ),
      SectionTitle('Upcoming Exams', action: 'Add', onAction: () => showAddExam(context)),
      if (ex.isEmpty) const EmptyState(Icons.emoji_events_rounded, 'No upcoming exams.'),
      for (final e in ex)
        Builder(builder: (context) {
          final dt = DateTime.fromMillisecondsSinceEpoch(e.whenMs);
          final days = DateTime(dt.year, dt.month, dt.day).difference(today).inDays;
          final over = days < 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlowCard(
              glow: false,
              radius: 16,
              onLongPress: () => confirmDelete(context, e.title, () {
                store.exams.remove(e);
                store.commit();
              }),
              child: Row(children: [
                const Icon(Icons.event_note_rounded, color: FF.orange, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    Text(DateFormat('d MMM yyyy  •  hh:mm a').format(dt), style: const TextStyle(color: FF.muted, fontSize: 12.5)),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: over ? Colors.white12 : const Color(0xFF5A1414), borderRadius: BorderRadius.circular(14), border: Border.all(color: over ? Colors.white24 : FF.red)),
                  child: Text(over ? 'Over' : (days == 0 ? 'Today' : '$days Days Left'), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: over ? Colors.white54 : const Color(0xFFFF8A8A))),
                ),
              ]),
            ),
          );
        }),
    ]);
  }

  Widget _subject(Subject s) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      GlowCard(
        child: Row(children: [
          SizedBox(
            width: 84,
            height: 84,
            child: Stack(alignment: Alignment.center, children: [
              CustomPaint(size: const Size(84, 84), painter: RingPainter(s.progress, stroke: 9)),
              Text('${(s.progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            ]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(s.color))),
              Text('${s.topics.where((t) => t.done).length} of ${s.topics.length} topics done', style: const TextStyle(color: FF.muted)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      GradientButton(label: 'Add Topic', icon: Icons.add_rounded, onTap: () => showAddTopic(context, s)),
      SectionTitle('Topics'),
      if (s.topics.isEmpty) const EmptyState(Icons.checklist_rounded, 'No topics yet. Add one above.'),
      for (final t in s.topics)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GlowCard(
            glow: false,
            radius: 14,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            onTap: () {
              t.done = !t.done;
              store.commit();
            },
            child: Row(children: [
              Icon(t.done ? Icons.check_circle_rounded : Icons.circle_outlined, color: t.done ? FF.green : Colors.white38),
              const SizedBox(width: 10),
              Expanded(child: Text(t.title, style: TextStyle(decoration: t.done ? TextDecoration.lineThrough : null, color: t.done ? Colors.white54 : Colors.white, fontWeight: FontWeight.w600))),
              IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white38, size: 20),
                onPressed: () {
                  s.topics.remove(t);
                  store.commit();
                },
              ),
            ]),
          ),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final chosen = store.subjects.where((s) => s.name == _filter).toList();
        if (_filter != 'All' && chosen.isEmpty) _filter = 'All';
        return SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            const FFHeader(subtitle: 'Syllabus • Study Plan'),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                PillChip(label: 'All', icon: Icons.menu_book_rounded, selected: _filter == 'All', onTap: () => setState(() => _filter = 'All')),
                for (final s in store.subjects) ...[
                  const SizedBox(width: 8),
                  PillChip(label: s.name, selected: _filter == s.name, onTap: () => setState(() => _filter = s.name)),
                ],
                const SizedBox(width: 8),
                GestureDetector(onTap: () => showAddSubject(context), child: const Icon(Icons.add_circle_rounded, color: FF.orange, size: 36)),
              ]),
            ),
            const SizedBox(height: 14),
            if (_filter == 'All') _all() else _subject(chosen.first),
          ]),
        );
      },
    );
  }
}

