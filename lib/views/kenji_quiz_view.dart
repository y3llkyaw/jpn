import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:nekogo/models/kenji.dart';
import 'package:nekogo/view_model/kanji_viewmodel.dart';
import 'package:provider/provider.dart';

class KenjiQuizView extends StatefulWidget {
  const KenjiQuizView({super.key});

  @override
  State<KenjiQuizView> createState() => _KenjiQuizViewState();
}

class _KenjiQuizViewState extends State<KenjiQuizView> {
  late List<Kenji> kanjis;
  int _currentIndex = 0;
  // Track which cards have been revealed
  final Set<int> _revealed = {};

  @override
  void initState() {
    super.initState();
    kanjis = context.read<KanjiViewmodel>().kenjis.toList();
  }

  void _revealAnswer(int index) {
    setState(() {
      _revealed.add(index);
    });
  }

  void _shuffle() {
    setState(() {
      kanjis.shuffle();
      _revealed.clear();
      _currentIndex = 0;
    });
    ScaffoldMessenger.of(context).clearSnackBars();
  }

  void _reset() {
    setState(() {
      _revealed.clear();
    });
    ScaffoldMessenger.of(context).clearSnackBars();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kanji Quiz'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: kanjis.isNotEmpty
              ? LinearProgressIndicator(value: _revealed.length / kanjis.length)
              : const SizedBox(),
        ),
      ),
      body: kanjis.isEmpty
          ? Center(
              child: Text(
                'No kanji loaded',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
              ),
            )
          : Column(
              children: [
                // Controls row
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      // Progress label
                      Text(
                        '${_currentIndex + 1} / ${kanjis.length}',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                      const Spacer(),
                      // Revealed count
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                        ),
                        child: Text(
                          '${_revealed.length} revealed',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Action buttons
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: _shuffle,
                          icon: const Icon(Icons.shuffle_rounded, size: 18),
                          label: const Text('Shuffle'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: _reset,
                          icon: const Icon(
                            Icons.visibility_off_rounded,
                            size: 18,
                          ),
                          label: const Text('Hide All'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Carousel
                Expanded(
                  child: CarouselSlider.builder(
                    itemCount: kanjis.length,
                    options: CarouselOptions(
                      enlargeCenterPage: true,
                      height: MediaQuery.of(context).size.height * 0.6,
                      viewportFraction: 0.82,
                      enableInfiniteScroll: false,
                      onPageChanged: (index, reason) {
                        setState(() => _currentIndex = index);
                      },
                    ),
                    itemBuilder: (context, index, real) {
                      final kenji = kanjis[index];
                      final isRevealed = _revealed.contains(index);

                      return GestureDetector(
                        onTap: () => _revealAnswer(index),
                        child: AnimatedContainer(
                          width: MediaQuery.of(context).size.width * 0.8,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isRevealed
                                ? cs.surfaceContainerLow
                                : cs.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: cs.outlineVariant,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Index
                              Text(
                                '#${index + 1}',
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(color: cs.outline),
                              ),
                              const SizedBox(height: 16),
                              // Kanji character
                              Text(
                                kenji.kanji,
                                style: TextStyle(
                                  fontSize: 96,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 24),
                              // Meaning (hidden or shown)
                              AnimatedOpacity(
                                opacity: isRevealed ? 1.0 : 0.0,
                                duration: const Duration(milliseconds: 300),
                                child: Column(
                                  children: [
                                    Text(
                                      kenji.meaning,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(color: cs.primary),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 8),
                                    if (kenji.kunYomi.isNotEmpty)
                                      Text(
                                        'Kun: ${kenji.kunYomi}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: cs.onSurfaceVariant,
                                            ),
                                      ),
                                    if (kenji.onYomi.isNotEmpty)
                                      Text(
                                        'On: ${kenji.onYomi.join(", ")}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: cs.onSurfaceVariant,
                                            ),
                                      ),
                                  ],
                                ),
                              ),
                              if (!isRevealed) ...[
                                const SizedBox(height: 16),
                                Text(
                                  'Tap to reveal',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: cs.outline),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
