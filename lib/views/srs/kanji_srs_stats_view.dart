import 'package:flutter/material.dart';
import 'package:nekogo/models/kanji_srs_record.dart';
import 'package:nekogo/models/kenji.dart';
import 'package:nekogo/view_model/kanji_viewmodel.dart';
import 'package:nekogo/view_model/srs_viewmodel.dart';
import 'package:provider/provider.dart';

/// Top-level kanji SRS stats screen — shows an overview card then
/// a scrollable list of every kanji with its SRS progress.
class KanjiSrsStatsView extends StatefulWidget {
  const KanjiSrsStatsView({super.key});

  @override
  State<KanjiSrsStatsView> createState() => _KanjiSrsStatsViewState();
}

class _KanjiSrsStatsViewState extends State<KanjiSrsStatsView> {
  String _filter = 'All'; // All | Mastered | Familiar | Learning | Unlearned

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SrsViewModel>().fetchAllKanjiRecords();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Kanji SRS Stats')),
      body: Consumer2<KanjiViewmodel, SrsViewModel>(
        builder: (context, kanjiVm, srsVm, _) {
          if (srsVm.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final kanjis = kanjiVm.kenjis;
          if (kanjis.isEmpty) {
            return const Center(child: Text('No kanji data loaded.'));
          }

          // ── compute overview counts ──────────────────────────────────────
          int mastered = 0, familiar = 0, learning = 0, unlearned = 0;
          for (final k in kanjis) {
            final rec = srsVm.kanjiRecords[k.kanji];
            if (rec == null) {
              unlearned++;
            } else {
              final p = _progress(rec);
              if (p >= 0.8) {
                mastered++;
              } else if (p >= 0.4) {
                familiar++;
              } else {
                learning++;
              }
            }
          }

          // ── filter list ──────────────────────────────────────────────────
          final filtered = kanjis.where((k) {
            if (_filter == 'All') return true;
            final rec = srsVm.kanjiRecords[k.kanji];
            if (_filter == 'Unlearned') return rec == null;
            if (rec == null) return false;
            final p = _progress(rec);
            if (_filter == 'Mastered') return p >= 0.8;
            if (_filter == 'Familiar') return p >= 0.4 && p < 0.8;
            if (_filter == 'Learning') return p < 0.4;
            return true;
          }).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Overview card ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _OverviewCard(
                  total: kanjis.length,
                  mastered: mastered,
                  familiar: familiar,
                  learning: learning,
                  unlearned: unlearned,
                  currentRound: srsVm.kanjiCurrentRound,
                ),
              ),

              const SizedBox(height: 12),

              // ── Filter chips ─────────────────────────────────────────────
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final label in [
                      'All',
                      'Unlearned',
                      'Learning',
                      'Familiar',
                      'Mastered',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(label),
                          selected: _filter == label,
                          onSelected: (_) => setState(() => _filter = label),
                          selectedColor: cs.primaryContainer,
                          labelStyle: TextStyle(
                            fontWeight: _filter == label
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // ── Kanji list ───────────────────────────────────────────────
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No kanji in this category.',
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (context, idx) =>
                            const Divider(height: 1, indent: 16, endIndent: 16),
                        itemBuilder: (context, index) {
                          final kenji = filtered[index];
                          final rec = srsVm.kanjiRecords[kenji.kanji];
                          return _KanjiStatTile(kenji: kenji, record: rec);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  static double _progress(KanjiSrsRecord rec) =>
      (rec.intervalRounds / 10).clamp(0.0, 1.0);
}

// ── Overview summary card ─────────────────────────────────────────────────────

class _OverviewCard extends StatelessWidget {
  final int total, mastered, familiar, learning, unlearned, currentRound;

  const _OverviewCard({
    required this.total,
    required this.mastered,
    required this.familiar,
    required this.learning,
    required this.unlearned,
    required this.currentRound,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final learnedPct = total == 0 ? 0.0 : (mastered + familiar + learning) / total;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title row
            Row(
              children: [
                Icon(Icons.auto_stories_rounded, color: cs.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Overall Progress',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                if (currentRound > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Round $currentRound',
                      style: TextStyle(
                        color: cs.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 14),

            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: learnedPct,
                minHeight: 10,
                backgroundColor: cs.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${((learnedPct) * 100).round()}% encountered  •  $total total kanji',
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),

            const SizedBox(height: 16),

            // Count chips row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _CountChip(
                    label: 'Mastered', count: mastered, color: Colors.green),
                _CountChip(
                    label: 'Familiar', count: familiar, color: Colors.orange),
                _CountChip(
                    label: 'Learning', count: learning, color: Colors.red),
                _CountChip(
                    label: 'New', count: unlearned, color: Colors.grey),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _CountChip(
      {required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
              fontSize: 22, fontWeight: FontWeight.bold, color: color),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}

// ── Per-kanji list tile ────────────────────────────────────────────────────────

class _KanjiStatTile extends StatelessWidget {
  final Kenji kenji;
  final KanjiSrsRecord? record;

  const _KanjiStatTile({required this.kenji, required this.record});

  static double _progress(KanjiSrsRecord rec) =>
      (rec.intervalRounds / 10).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final String strengthLabel;
    final Color strengthColor;
    final double progress;

    if (record == null) {
      strengthLabel = 'Unlearned';
      strengthColor = Colors.grey;
      progress = 0.0;
    } else {
      progress = _progress(record!);
      if (progress >= 0.8) {
        strengthLabel = 'Mastered';
        strengthColor = Colors.green;
      } else if (progress >= 0.4) {
        strengthLabel = 'Familiar';
        strengthColor = Colors.orange;
      } else {
        strengthLabel = 'Learning';
        strengthColor = Colors.red;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row — kanji + meaning + badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Large kanji glyph
              Text(
                kenji.kanji,
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kenji.meaning,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 2),
                    // Readings
                    Wrap(
                      spacing: 6,
                      children: [
                        if (kenji.kunYomi.isNotEmpty)
                          _ReadingChip(
                              label: 'Kun', value: kenji.kunYomi, cs: cs),
                        if (kenji.onYomi.isNotEmpty)
                          _ReadingChip(
                              label: 'On',
                              value: kenji.onYomi.join('・'),
                              cs: cs),
                      ],
                    ),
                  ],
                ),
              ),
              // Strength badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: strengthColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  strengthLabel,
                  style: TextStyle(
                    color: strengthColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(strengthColor),
            ),
          ),

          const SizedBox(height: 10),

          // Stat badges row
          if (record != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StatBadge(
                  icon: Icons.repeat_rounded,
                  label: '${record!.repetitions} Reps',
                ),
                _StatBadge(
                  icon: Icons.timer_outlined,
                  label: '${record!.intervalRounds}r Interval',
                ),
                _StatBadge(
                  icon: Icons.speed_rounded,
                  label: 'EF ${record!.easinessFactor.toStringAsFixed(2)}',
                ),
                _StatBadge(
                  icon: Icons.event_rounded,
                  label: 'Due Round ${record!.reviewInRound}',
                ),
              ],
            )
          else
            Text(
              'Not yet studied in this session',
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

// ── Shared small widgets ───────────────────────────────────────────────────────

class _ReadingChip extends StatelessWidget {
  final String label, value;
  final ColorScheme cs;
  const _ReadingChip(
      {required this.label, required this.value, required this.cs});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
        overflow: TextOverflow.ellipsis,
      ),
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
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.grey.shade600),
        const SizedBox(width: 3),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
        ),
      ],
    );
  }
}
