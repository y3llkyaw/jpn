import 'package:carousel_slider/carousel_slider.dart';
import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:nekogo/helpers/helper.dart';
import 'package:nekogo/models/enums.dart';
import 'package:nekogo/models/vocabulary.dart';
import 'package:nekogo/services/tts_service.dart';
import 'package:nekogo/view_model/vocab_viewmodel.dart';
import 'package:nekogo/views/widgets/bottom_sheets.dart';
import 'package:provider/provider.dart';

class VocabsViewV2 extends StatefulWidget {
  const VocabsViewV2({super.key, required this.lessonNo});
  final int lessonNo;

  @override
  State<VocabsViewV2> createState() => _VocabsViewV2State();
}

class _VocabsViewV2State extends State<VocabsViewV2>
    with SingleTickerProviderStateMixin {
  late AnimationController _playPauseController;

  final CarouselSliderController _carouselController =
      CarouselSliderController();

  @override
  void initState() {
    super.initState();
    _playPauseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<VocabViewmodel>();
      vm.setCurrentVocab(widget.lessonNo);
      vm.addListener(_onViewModelChanged);
    });
  }

  void _onViewModelChanged() {
    if (!mounted) return;
    final vm = context.read<VocabViewmodel>();
    if (vm.isAutoPlaying && vm.currentlySpeakingIndex != null) {
      if (vm.pageIndex == 1) {
        _carouselController.animateToPage(
          vm.currentlySpeakingIndex!,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  @override
  void dispose() {
    _playPauseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<VocabViewmodel>();
    final cs = Theme.of(context).colorScheme;

    if (viewModel.isAutoPlaying) {
      _playPauseController.forward();
    } else {
      _playPauseController.reverse();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Lesson ${widget.lessonNo}'),
        actions: [
          IconButton(
            onPressed: () => viewModel.toggleAutoPlay(),
            icon: AnimatedIcon(
              icon: AnimatedIcons.play_pause,
              progress: _playPauseController,
            ),
          ),
        ],
      ),
      body: viewModel.pageIndex == 0
          ? _buildListView(context, viewModel, cs)
          : _buildCarouselView(context, viewModel, cs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: viewModel.pageIndex,
        onTap: (value) => viewModel.changePageIndex(value),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list_rounded),
            label: 'List',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.style_rounded),
            label: 'Flashcards',
          ),
        ],
      ),
    );
  }

  // ─── List View ─────────────────────────────────────────────────────────
  Widget _buildListView(
    BuildContext context,
    VocabViewmodel viewModel,
    ColorScheme cs,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      itemCount: viewModel.viewVocabs?.length ?? 0,
      itemBuilder: (context, index) {
        final vocab = viewModel.viewVocabs![index];
        final typeColor = Helper.vocabTypeToColor(vocab.type);

        return Column(
          children: [
            Container(
              color: index == viewModel.currentlySpeakingIndex
                  ? cs.primaryContainer.withValues(alpha: 0.4)
                  : Colors.transparent,
              child: InkWell(
                onTap: () => viewModel.ttsService.speak(vocab.word),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                  child: Row(
                    children: [
                      // Index
                      SizedBox(
                        width: 28,
                        child: Text(
                          '${index + 1}',
                          textAlign: TextAlign.center,
                          style: Theme.of(
                            context,
                          ).textTheme.labelMedium?.copyWith(color: cs.outline),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Word column
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vocab.word,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: cs.onSurface),
                            ),
                            if ((vocab.romaji ?? '').isNotEmpty)
                              Text(
                                vocab.romaji!,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: cs.onSurfaceVariant),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Meaning + type
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              vocab.meaning,
                              textAlign: TextAlign.end,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: cs.onSurface),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: typeColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                Helper.vocabTypeToString(vocab.type),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: typeColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Edit
                      IconButton(
                        icon: Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: cs.onSurfaceVariant,
                        ),
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (context) => BottomSheets(
                              vocab: vocab,
                              lessonNo: widget.lessonNo,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Divider(),
          ],
        );
      },
    );
  }

  // ─── Carousel / Flashcard View ─────────────────────────────────────────
  Widget _buildCarouselView(
    BuildContext context,
    VocabViewmodel viewModel,
    ColorScheme cs,
  ) {
    return Column(
      children: [
        // Controls section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              // Speak toggle + speed
              Row(
                children: [
                  Icon(Icons.volume_up_rounded, color: cs.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SwitchListTile(
                      title: const Text('Speak Example'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: viewModel.isSpeakExample,
                      onChanged: (v) => viewModel.toggleSpeakExample(),
                    ),
                  ),
                ],
              ),
              // Speed slider
              Row(
                children: [
                  Icon(Icons.speed_rounded, color: cs.onSurfaceVariant),
                  Expanded(
                    child: Slider(
                      value: viewModel.speechRate,
                      divisions: 10,
                      onChanged: (value) => viewModel.setSpeechRate(value),
                    ),
                  ),
                  SizedBox(
                    width: 32,
                    child: Text(
                      viewModel.speechRate.toStringAsFixed(1),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Action buttons + filter
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => viewModel.shuffle(),
                      label: const Text('Shuffle'),
                      icon: const Icon(Icons.shuffle_rounded, size: 18),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => viewModel.resetVocabs(),
                      label: const Text('Reset'),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Filter chip
                  PopupMenuButton<FilterType?>(
                    initialValue: viewModel.filterType,
                    onSelected: (v) => viewModel.changeFilterType(v),
                    icon: Icon(Icons.filter_list_rounded, color: cs.primary),
                    tooltip: 'Filter',
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: null, child: Text('All')),
                      const PopupMenuItem(
                        value: FilterType.noun,
                        child: Text('Noun'),
                      ),
                      const PopupMenuItem(
                        value: FilterType.verb,
                        child: Text('Verbs'),
                      ),
                      const PopupMenuItem(
                        value: FilterType.adji,
                        child: Text('Adjective'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        // Carousel
        Expanded(
          child: CarouselSlider.builder(
            carouselController: _carouselController,
            options: CarouselOptions(
              onPageChanged: (index, reason) {
                if (reason == CarouselPageChangedReason.manual) {
                  if (viewModel.isSpeakExample) {
                    viewModel.ttsService.speak(
                      '${viewModel.viewVocabs![index].word} : ${viewModel.viewVocabs![index].example?.split("\n")[0] ?? ""}',
                    );
                  } else {
                    viewModel.ttsService.speak(
                      viewModel.viewVocabs![index].word,
                    );
                  }
                }
              },
              enlargeCenterPage: true,
              aspectRatio: 1,
              height: MediaQuery.of(context).size.height / 1.4,
            ),
            itemCount: viewModel.viewVocabs?.length ?? 0,
            itemBuilder: (context, index, real) {
              return VocabFlashCard(
                vocab: viewModel.viewVocabs![index],
                index: index,
                ttsService: viewModel.ttsService,
                lessonNo: widget.lessonNo,
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── Flashcard Widget ──────────────────────────────────────────────────────
class VocabFlashCard extends StatelessWidget {
  final Vocabulary vocab;
  final int? index;
  final TtsService ttsService;
  final int lessonNo;

  const VocabFlashCard({
    super.key,
    required this.vocab,
    required this.index,
    required this.ttsService,
    required this.lessonNo,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typeColor = Helper.vocabTypeToColor(vocab.type);

    return FlipCard(
      front: _buildFront(context, cs, typeColor),
      back: _buildBack(context, cs, typeColor),
    );
  }

  Widget _buildFront(BuildContext context, ColorScheme cs, Color typeColor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surfaceBright,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cs.outlineVariant, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            // Top accent bar
            Container(height: 6, color: typeColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  children: [
                    // Header row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          index != null ? '#${index! + 1}' : '',
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge?.copyWith(color: cs.outline),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: typeColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            Helper.vocabTypeToString(vocab.type),
                            style: TextStyle(
                              color: typeColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Edit icon
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (context) =>
                                BottomSheets(vocab: vocab, lessonNo: lessonNo),
                          );
                        },
                        icon: Icon(
                          Icons.edit_note_rounded,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Main word
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        vocab.word,
                        style: Theme.of(
                          context,
                        ).textTheme.displaySmall?.copyWith(color: cs.onSurface),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Romaji
                    Text(
                      vocab.romaji ?? '',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    // Tap hint
                    Text(
                      'Tap to flip',
                      style: Theme.of(
                        context,
                      ).textTheme.labelSmall?.copyWith(color: cs.outline),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBack(BuildContext context, ColorScheme cs, Color typeColor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surfaceBright,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: cs.outlineVariant, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          children: [
            Container(height: 6, color: typeColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    // Reading
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        vocab.reading ?? '',
                        style: Theme.of(
                          context,
                        ).textTheme.displaySmall?.copyWith(color: cs.onSurface),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Meaning
                    Text(
                      vocab.meaning,
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(color: cs.primary),
                    ),
                    const SizedBox(height: 24),
                    // Example
                    if (vocab.example != null)
                      Expanded(
                        child: SingleChildScrollView(
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              vocab.example!
                                  .replaceAll('(', '')
                                  .replaceAll(')', ''),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: cs.onSurfaceVariant,
                                    height: 1.5,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    if (vocab.example == null) const Spacer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
