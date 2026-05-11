import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:nekogo/view_model/kanji_viewmodel.dart';
import 'package:nekogo/views/widgets/kenji_animation_widget.dart';
import 'package:provider/provider.dart';

class KenjiView extends StatefulWidget {
  const KenjiView({super.key});

  @override
  State<KenjiView> createState() => _KenjiViewState();
}

class _KenjiViewState extends State<KenjiView> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<KanjiViewmodel>(context);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: viewModel.currentPageIndex,
        onTap: (value) => viewModel.setCurrentPageIndex(value),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: "List"),
          BottomNavigationBarItem(
            icon: Icon(Icons.view_carousel),
            label: "Vocabs Cards",
          ),
        ],
      ),
      appBar: AppBar(
        title: const Text('Kanji View'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: viewModel.kenjis.isNotEmpty
              ? LinearProgressIndicator(
                  value: (_currentIndex + 1) / viewModel.kenjis.length,
                  backgroundColor: cs.primary.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                )
              : const SizedBox(),
        ),
      ),
      body: viewModel.currentPageIndex == 0
          ? ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: viewModel.kenjis.length,
              itemBuilder: (context, index) {
                final kenji = viewModel.kenjis[index];
                final svg = viewModel.svgMap[kenji.kanji] ?? '';
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  color: cs.surfaceContainerHigh,
                  elevation: 0,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      viewModel.setCurrentPageIndex(1);
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Row(
                        children: [
                          // Index badge
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: cs.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Kanji animation
                          KenjiAnimationWidget(svg: svg, size: 72),
                          const SizedBox(width: 16),
                          // Info column
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  kenji.meaning,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: cs.onSurface,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    if (kenji.kunYomi.isNotEmpty) ...[
                                      _readingChip(cs, 'Kun', kenji.kunYomi),
                                      const SizedBox(width: 6),
                                    ],
                                    if (kenji.onYomi.isNotEmpty)
                                      _readingChip(
                                        cs,
                                        'On',
                                        kenji.onYomi.join(', '),
                                      ),
                                  ],
                                ),
                                if (kenji.vocabulary.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    '${kenji.vocabulary.length} vocab',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: cs.outline),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: cs.outlineVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            )
          : Center(
              child: viewModel.kenjis.isEmpty
                  ? const CircularProgressIndicator()
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            '${_currentIndex + 1} / ${viewModel.kenjis.length}',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: cs.outline,
                                ),
                          ),
                        ),
                        Expanded(
                          child: CarouselSlider.builder(
                            options: CarouselOptions(
                              height: MediaQuery.of(context).size.height * 0.75,
                              viewportFraction: 0.85,
                              enlargeCenterPage: true,
                              enableInfiniteScroll: false,
                              onPageChanged: (index, reason) {
                                setState(() {
                                  _currentIndex = index;
                                });
                              },
                            ),
                            itemCount: viewModel.kenjis.length,
                            itemBuilder: (context, index, real) {
                              final kenji = viewModel.kenjis[index];
                              return Container(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(32),
                                  border: Border.all(
                                    color: cs.outlineVariant.withValues(
                                      alpha: 0.3,
                                    ),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: cs.primary.withValues(alpha: 0.12),
                                      blurRadius: 30,
                                      offset: const Offset(0, 12),
                                    ),
                                    BoxShadow(
                                      color: cs.shadow.withValues(alpha: 0.25),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          height:
                                              MediaQuery.of(
                                                context,
                                              ).size.height *
                                              0.25,
                                          child: KenjiAnimationWidget(
                                            svg:
                                                viewModel.svgMap[kenji.kanji] ??
                                                '',
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          kenji.meaning.toUpperCase(),
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 1.2,
                                                color: cs.primary,
                                              ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 24),
                                        _buildInfoRow(
                                          context,
                                          cs,
                                          'Kun',
                                          kenji.kunYomi,
                                        ),
                                        const SizedBox(height: 12),
                                        _buildInfoRow(
                                          context,
                                          cs,
                                          'On',
                                          kenji.onYomi.join(', '),
                                        ),
                                        if (kenji.vocabulary.isNotEmpty) ...[
                                          const SizedBox(height: 24),
                                          Divider(
                                            color: cs.outlineVariant.withValues(
                                              alpha: 0.3,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'Examples',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: cs.outline,
                                                ),
                                          ),
                                          const SizedBox(height: 12),
                                          ...kenji.vocabulary
                                              .take(2)
                                              .map(
                                                (v) => _buildVocabRow(
                                                  context,
                                                  cs,
                                                  v,
                                                ),
                                              ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
            ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    ColorScheme cs,
    String label,
    String value,
  ) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.primaryContainer.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: cs.onPrimaryContainer,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVocabRow(BuildContext context, ColorScheme cs, dynamic vocab) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            vocab.word,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vocab.reading ?? '',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.tertiary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  vocab.meaning,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _readingChip(ColorScheme cs, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: cs.primaryContainer.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label ',
            style: TextStyle(
              color: cs.primary,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(color: cs.onSurface, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
