import 'package:flutter/material.dart';
import 'package:nekogo/models/kenji.dart';
import 'package:nekogo/services/tts_service.dart';
import 'package:nekogo/view_model/kanji_viewmodel.dart';
import 'package:nekogo/view_model/srs_viewmodel.dart';
import 'package:nekogo/views/widgets/kenji_animation_widget.dart';
import 'package:provider/provider.dart';

class KanjiSrsView extends StatefulWidget {
  const KanjiSrsView({super.key});

  @override
  State<KanjiSrsView> createState() => _KanjiSrsViewState();
}

class _KanjiSrsViewState extends State<KanjiSrsView> {
  bool _showAnswer = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final allKanjis = context.read<KanjiViewmodel>().kenjis;
      context.read<SrsViewModel>().loadKanjiSession(allKanjis);
    });
  }

  Future<bool> _onWillPop(SrsViewModel srsVm) async {
    // If loading or session is done, allow pop immediately
    if (srsVm.isLoading || srsVm.dueKanjis.isEmpty) return true;

    final shouldPop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Kanji Learning?'),
        content: const Text(
          'Are you sure you want to exit? Your progress for the remaining kanji will be saved for later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
    return shouldPop ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SrsViewModel>(
      builder: (context, srsVm, child) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            final allow = await _onWillPop(srsVm);
            if (allow && context.mounted) {
              Navigator.of(context).pop();
            }
          },
          child: Scaffold(
            appBar: AppBar(title: const Text('Kanji SRS Learning')),
            body: _buildBody(context, srsVm),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, SrsViewModel srsVm) {
    if (srsVm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (srsVm.dueKanjis.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 72,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            const Text(
              'All done for this round!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Great work reviewing your kanji.',
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh_rounded),
              label: const Text(
                'Learn Next Round',
                style: TextStyle(fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              onPressed: () {
                final allKanjis = context.read<KanjiViewmodel>().kenjis;
                srsVm.loadKanjiSession(allKanjis);
              },
            ),
          ],
        ),
      );
    }

    final currentKenji = srsVm.dueKanjis.first;
    final svgMap = context.watch<KanjiViewmodel>().svgMap;
    final svg = svgMap[currentKenji.kanji] ?? '';
    final record = srsVm.kanjiRecords[currentKenji.kanji];

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Stats row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Remaining: ${srsVm.dueKanjis.length}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
                ),
              ),
              _RoundBadge(label: 'Round ${srsVm.kanjiCurrentRound}'),
            ],
          ),
          const SizedBox(height: 16),

          // Flashcard
          Expanded(
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 28,
                  horizontal: 24,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (svg.isNotEmpty)
                        SizedBox(
                          height: 120,
                          child: KenjiAnimationWidget(
                            svg: svg,
                            size: 100,
                            thickness: 5,
                          ),
                        ),

                      // Kanji large glyph
                      if (!svg.isNotEmpty)
                        Text(
                          currentKenji.kanji,
                          style: const TextStyle(
                            fontSize: 96,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),

                      // Stroke animation (always visible)
                      if (_showAnswer) ...[
                        const Divider(height: 36),

                        // Meaning
                        Text(
                          currentKenji.meaning,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),

                        // Readings
                        if (currentKenji.kunYomi.isNotEmpty)
                          _ReadingRow(
                            label: 'Kun',
                            value: currentKenji.kunYomi,
                          ),
                        const SizedBox(height: 8),
                        if (currentKenji.onYomi.isNotEmpty)
                          _ReadingRow(
                            label: 'On',
                            value: currentKenji.onYomi.join('・'),
                          ),
                        const SizedBox(height: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10,
                          children: currentKenji.vocabulary
                              .map((e) => Text("${e.word}\n ${e.meaning}"))
                              .toList(),
                        ),
                        // SRS info
                        if (record != null) ...[
                          const SizedBox(height: 20),
                          Text(
                            'Reps: ${record.repetitions}  •  EF: ${record.easinessFactor.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ] else ...[
                        const SizedBox(height: 12),
                        Text(
                          'Tap "Show Answer" to reveal meaning & readings',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Action buttons
          if (!_showAnswer)
            ElevatedButton(
              onPressed: () {
                TtsService().speak(
                  "${currentKenji.kunYomi},${currentKenji.onYomi.join(", ")}",
                );
                setState(() => _showAnswer = true);
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Show Answer', style: TextStyle(fontSize: 18)),
            )
          else
            Row(
              children: [
                _GradeButton(
                  label: 'Again',
                  grade: 1,
                  color: Colors.red,
                  kenji: currentKenji,
                  onGraded: () => setState(() => _showAnswer = false),
                ),
                _GradeButton(
                  label: 'Hard',
                  grade: 3,
                  color: Colors.orange,
                  kenji: currentKenji,
                  onGraded: () => setState(() => _showAnswer = false),
                ),
                _GradeButton(
                  label: 'Good',
                  grade: 4,
                  color: Colors.green,
                  kenji: currentKenji,
                  onGraded: () => setState(() => _showAnswer = false),
                ),
                _GradeButton(
                  label: 'Easy',
                  grade: 5,
                  color: Colors.blue,
                  kenji: currentKenji,
                  onGraded: () => setState(() => _showAnswer = false),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────────

class _RoundBadge extends StatelessWidget {
  final String label;
  const _RoundBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: cs.onPrimaryContainer,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ReadingRow extends StatelessWidget {
  final String label;
  final String value;
  const _ReadingRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                color: cs.onSurfaceVariant,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GradeButton extends StatelessWidget {
  final String label;
  final int grade;
  final Color color;
  final Kenji kenji;
  final VoidCallback onGraded;

  const _GradeButton({
    required this.label,
    required this.grade,
    required this.color,
    required this.kenji,
    required this.onGraded,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton(
          onPressed: () {
            context.read<SrsViewModel>().submitKanjiGrade(kenji, grade);
            onGraded();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
