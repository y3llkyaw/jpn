import 'package:flutter/material.dart';
import 'package:nekogo/views/srs/kanji_srs_view.dart';
import 'package:nekogo/views/srs/kanji_srs_stats_view.dart';
import 'package:nekogo/views/srs/srs_view.dart';
import 'package:nekogo/views/srs/srs_stats_view.dart';
import 'package:nekogo/view_model/vocab_viewmodel.dart';
import 'package:nekogo/view_model/kanji_viewmodel.dart';
import 'package:nekogo/view_model/srs_viewmodel.dart';
import 'package:provider/provider.dart';

class SrsMenuView extends StatefulWidget {
  const SrsMenuView({super.key});

  @override
  State<SrsMenuView> createState() => _SrsMenuViewState();
}

class _SrsMenuViewState extends State<SrsMenuView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Srs Learning Menu")),
      body: Consumer<VocabViewmodel>(
        builder: (context, vocabVm, child) {
          final lessons = vocabVm.vocabsBatch;

          return ListView(
            children: [
              _NavItem(
                icon: Icons.calendar_today,
                title: "Classic Daily Review",
                subtitle: "Learn based on spaced repetition dates",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SrsView(isClassicMode: true),
                    ),
                  );
                },
              ),
              _NavItem(
                icon: Icons.trending_up,
                title: "Check Vocabs Stats",
                subtitle: "View SRS stats by lesson",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SrsStatsView(),
                    ),
                  );
                },
              ),
              Divider(),
              _NavItem(
                icon: Icons.brush,
                title: "Kanji SRS",
                subtitle:
                    "Review ${context.watch<KanjiViewmodel>().kenjis.length} kanji • 40 per session",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const KanjiSrsView(),
                    ),
                  ).then((_) => setState(() {}));
                },
              ),
              _NavItem(
                icon: Icons.bar_chart_rounded,
                title: "Kanji SRS Stats",
                subtitle: "View progress for every kanji",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const KanjiSrsStatsView(),
                    ),
                  );
                },
              ),
              Divider(),

              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  "Learn by Lesson",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              if (lessons.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text("No lessons available."),
                  ),
                ),
              ...List.generate(lessons.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: FutureBuilder<int>(
                    future: context.read<SrsViewModel>().getLessonRound(index),
                    builder: (context, snapshot) {
                      final round = snapshot.data ?? 0;
                      return _NavItem(
                        icon: Icons.menu_book,
                        title: "Lesson ${index + 1}",
                        subtitle:
                            "${lessons[index].length} Vocabularies • Round $round",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SrsView(
                                lessonIndex: index,
                                lessonVocabs: lessons[index],
                              ),
                            ),
                          ).then((_) {
                            // Refresh when coming back from the lesson view
                            setState(() {});
                          });
                        },
                      );
                    },
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        child: Row(
          children: [
            Icon(icon, color: cs.onSurface, size: 22),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: tt.titleMedium?.copyWith(color: cs.onSurface),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: cs.outline),
          ],
        ),
      ),
    );
  }
}
