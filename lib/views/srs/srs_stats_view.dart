import 'package:flutter/material.dart';
import 'package:nekogo/models/vocabulary.dart';
import 'package:nekogo/view_model/srs_viewmodel.dart';
import 'package:nekogo/view_model/vocab_viewmodel.dart';
import 'package:provider/provider.dart';

class SrsStatsView extends StatefulWidget {
  const SrsStatsView({super.key});

  @override
  State<SrsStatsView> createState() => _SrsStatsViewState();
}

class _SrsStatsViewState extends State<SrsStatsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SrsViewModel>().fetchAllRecords();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Vocabs Stats")),
      body: Consumer2<VocabViewmodel, SrsViewModel>(
        builder: (context, vocabVm, srsVm, child) {
          if (srsVm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final lessons = vocabVm.vocabsBatch;
          if (lessons.isEmpty) {
            return const Center(child: Text("No lessons available."));
          }

          return ListView.builder(
            itemCount: lessons.length,
            itemBuilder: (context, index) {
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  child: Text("${index + 1}"),
                ),
                title: Text("Lesson ${index + 1}"),
                subtitle: Text("${lessons[index].length} Vocabularies"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SrsLessonStrengthView(
                        lessonNumber: index + 1,
                        vocabs: lessons[index],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class SrsLessonStrengthView extends StatelessWidget {
  final int lessonNumber;
  final List<Vocabulary> vocabs;

  const SrsLessonStrengthView({
    super.key,
    required this.lessonNumber,
    required this.vocabs,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Lesson $lessonNumber Strengths"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Classic"),
              Tab(text: "Lesson"),
            ],
          ),
        ),
        body: TabBarView(
          children: [_buildList(context, true), _buildList(context, false)],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, bool isClassic) {
    final srsVm = context.watch<SrsViewModel>();

    return ListView.separated(
      itemCount: vocabs.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final vocab = vocabs[index];
        final record = srsVm.records[vocab.word];

        final String strengthText;
        final Color strengthColor;
        final double progress;

        if (record == null) {
          strengthText = "Unlearned";
          strengthColor = Colors.grey;
          progress = 0.0;
        } else {
          if (isClassic) {
            progress = (record.interval / 21).clamp(0.0, 1.0);
          } else {
            progress = (record.lessonIntervalRounds / 10).clamp(0.0, 1.0);
          }

          if (progress >= 0.8) {
            strengthText = "Mastered";
            strengthColor = Colors.green;
          } else if (progress >= 0.4) {
            strengthText = "Familiar";
            strengthColor = Colors.orange;
          } else {
            strengthText = "Learning";
            strengthColor = Colors.red;
          }
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      vocab.word,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: strengthColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      strengthText,
                      style: TextStyle(
                        color: strengthColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (vocab.reading != null && vocab.reading!.isNotEmpty)
                Text(
                  vocab.reading!,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              const SizedBox(height: 8),
              Text(vocab.meaning),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.shade200,
                color: strengthColor,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 12),
              if (record != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: isClassic
                      ? [
                          _StatBadge(
                            icon: Icons.repeat,
                            label: "${record.repetitions} Reps",
                          ),
                          _StatBadge(
                            icon: Icons.timer,
                            label: "${record.interval}d Interval",
                          ),
                          _StatBadge(
                            icon: Icons.event,
                            label: record.nextReview.isBefore(DateTime.now())
                                ? "Due Now"
                                : "${record.nextReview.difference(DateTime.now()).inDays}d left",
                          ),
                        ]
                      : [
                          _StatBadge(
                            icon: Icons.repeat,
                            label: "${record.lessonRepetitions} Reps",
                          ),
                          _StatBadge(
                            icon: Icons.timer,
                            label: "${record.lessonIntervalRounds}r Interval",
                          ),
                          _StatBadge(
                            icon: Icons.event,
                            label:
                                "Review in Round ${record.lessonReviewInRound}",
                          ),
                        ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey.shade600),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
        ),
      ],
    );
  }
}
