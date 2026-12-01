import 'package:flutter/material.dart';
import '../forms.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});
  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  int _tab = 0;
  bool _all = false;

  Widget _noteTile(Note n) {
    final c = Color(n.color);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlowCard(
        glow: false,
        radius: 16,
        padding: EdgeInsets.zero,
        onTap: () => showAddNote(context, edit: n),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(width: 5, decoration: BoxDecoration(color: c, borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)))),
            const SizedBox(width: 12),
            Icon(n.pinned ? Icons.push_pin_rounded : Icons.menu_book_rounded, color: Colors.white70, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(n.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(n.body.isEmpty ? n.subject : n.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: FF.muted, fontSize: 13)),
                ]),
              ),
            ),
            Center(child: Text(fmtMin(n.timeMin), style: const TextStyle(fontSize: 12.5, color: Colors.white70))),
            PopupMenuButton<String>(
              color: const Color(0xFF1E1E24),
              icon: const Icon(Icons.more_vert_rounded, color: Colors.white54, size: 20),
              onSelected: (v) {
                if (v == 'edit') showAddNote(context, edit: n);
                if (v == 'pin') {
                  n.pinned = !n.pinned;
                  store.commit();
                }
                if (v == 'archive') {
                  n.archived = !n.archived;
                  store.commit();
                }
                if (v == 'delete') {
                  store.notes.remove(n);
                  store.commit();
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'pin', child: Text(n.pinned ? 'Unpin' : 'Pin')),
                PopupMenuItem(value: 'archive', child: Text(n.archived ? 'Restore' : 'Archive')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ]),
        ),
      ),
    );
  }

  Widget _myDiary() {
    final today = ymd(DateTime.now());
    final active = store.notes.where((n) => !n.archived).toList();
    active.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      final c = b.date.compareTo(a.date);
      return c != 0 ? c : a.timeMin.compareTo(b.timeMin);
    });
    final todayList = active.where((n) => n.date == today).toList();
    final earlier = active.where((n) => n.date != today).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AddCard(icon: Icons.edit_note_rounded, title: 'Add New Note', subtitle: 'Write your thoughts...', onTap: () => showAddNote(context)),
      SectionTitle("Today's Notes", action: _all ? 'Show less' : 'View All', onAction: () => setState(() => _all = !_all)),
      if (todayList.isEmpty) const EmptyState(Icons.edit_note_rounded, 'Aaj ka koi note nahi.\nUpar se naya note likho.'),
      for (final n in todayList) _noteTile(n),
      if (_all && earlier.isNotEmpty) ...[
        const SectionTitle('Earlier'),
        for (final n in earlier) _noteTile(n),
      ],
    ]);
  }

  Widget _subjects() {
    return Column(children: [
      AddCard(icon: Icons.school_rounded, title: 'Add Subject', subtitle: 'Name, color and syllabus topics', onTap: () => showAddSubject(context)),
      const SizedBox(height: 12),
      if (store.subjects.isEmpty) const EmptyState(Icons.school_rounded, 'Abhi koi subject nahi.'),
      for (final s in store.subjects)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GlowCard(
            glow: false,
            radius: 16,
            child: Row(children: [
              Container(width: 14, height: 14, decoration: BoxDecoration(color: Color(s.color), shape: BoxShape.circle, boxShadow: [BoxShadow(color: fade(Color(s.color), .7), blurRadius: 8)])),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  Text('${s.topics.length} topics • ${store.notes.where((n) => n.subject == s.name).length} notes', style: const TextStyle(color: FF.muted, fontSize: 12.5)),
                ]),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.white54),
                onPressed: () => confirmDelete(context, s.name, () {
                  store.subjects.remove(s);
                  store.commit();
                }),
              ),
            ]),
          ),
        ),
    ]);
  }

  Widget _archive() {
    final list = store.notes.where((n) => n.archived).toList();
    if (list.isEmpty) return const EmptyState(Icons.archive_rounded, 'Archive khali hai.\nNote ke 3 dots se Archive karo.');
    return Column(children: [for (final n in list) _noteTile(n)]);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
          const FFHeader(subtitle: 'Diary • Notes • Journal'),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: PillChip(fit: true, label: 'My Diary', icon: Icons.menu_book_rounded, selected: _tab == 0, onTap: () => setState(() => _tab = 0))),
            const SizedBox(width: 8),
            Expanded(child: PillChip(fit: true, label: 'Subjects', icon: Icons.school_rounded, selected: _tab == 1, onTap: () => setState(() => _tab = 1))),
            const SizedBox(width: 8),
            Expanded(child: PillChip(fit: true, label: 'Archive', icon: Icons.archive_rounded, selected: _tab == 2, onTap: () => setState(() => _tab = 2))),
          ]),
          const SizedBox(height: 14),
          if (_tab == 0) _myDiary(),
          if (_tab == 1) _subjects(),
          if (_tab == 2) _archive(),
        ]),
      ),
    );
  }
}

