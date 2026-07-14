import 'package:flutter/material.dart';
import 'package:nekogo/models/vocabulary.dart';
import 'package:nekogo/services/tts_service.dart';
import 'package:nekogo/view_model/vocab_viewmodel.dart';
import 'package:nekogo/view_model/srs_viewmodel.dart';
import 'package:provider/provider.dart';

class SrsView extends StatefulWidget {
  final int? lessonIndex;
  final List<Vocabulary>? lessonVocabs;
  final bool isClassicMode;

  const SrsView({
    super.key,
    this.lessonIndex,
    this.lessonVocabs,
    this.isClassicMode = false,
  });

  @override
  State<SrsView> createState() => _SrsViewState();
}

class _SrsViewState extends State<SrsView> {
  bool _showAnswer = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isClassicMode) {
        final vocabViewModel = context.read<VocabViewmodel>();
        final allVocabs = vocabViewModel.vocabsBatch.expand((e) => e).toList();
        context.read<SrsViewModel>().loadDueItemsByDate(allVocabs);
      } else {
        context.read<SrsViewModel>().loadDueItems(
          widget.lessonVocabs!,
          widget.lessonIndex!,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final srsViewModel = context.read<SrsViewModel>();
        if (srsViewModel.isLoading || srsViewModel.dueVocabs.isEmpty) {
          if (context.mounted) {
            Navigator.of(context).pop();
          }
          return;
        }

        final shouldPop = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Exit Learning?"),
            content: const Text(
              "Are you sure you want to exit? Your progress for the remaining words will be saved for later.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text("Exit"),
              ),
            ],
          ),
        );

        if (shouldPop == true && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isClassicMode
                ? "Classic SRS Learning"
                : "Lesson ${widget.lessonIndex! + 1} SRS",
          ),
        ),
        body: Consumer<SrsViewModel>(
          builder: (context, srsViewModel, child) {
            if (srsViewModel.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (srsViewModel.dueVocabs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "You're all caught up for now!",
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 24),
                    if (!widget.isClassicMode)
                      ElevatedButton(
                        onPressed: () {
                          srsViewModel.loadDueItems(
                            widget.lessonVocabs!,
                            widget.lessonIndex!,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                        ),
                        child: const Text(
                          "Learn Next Round",
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                  ],
                ),
              );
            }

            final currentVocab = srsViewModel.dueVocabs.first;
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Learning Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Remaining: ${srsViewModel.dueVocabs.length}",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          widget.isClassicMode
                              ? "Daily Review"
                              : "Lesson Learning",
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    currentVocab.word,
                                    style: const TextStyle(
                                      fontSize: 48,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                            if (_showAnswer &&
                                currentVocab.reading != null &&
                                currentVocab.reading!.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Text(
                                currentVocab.reading!,
                                style: TextStyle(
                                  fontSize: 24,
                                  color: Colors.grey.shade600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                            if (_showAnswer) ...[
                              const SizedBox(height: 24),
                              Text(
                                currentVocab.meaning,
                                style: const TextStyle(fontSize: 24),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                              const Divider(),
                              Text(
                                currentVocab.example ?? "",
                                style: const TextStyle(fontSize: 18),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (!_showAnswer)
                    ElevatedButton(
                      onPressed: () {
                        TtsService().speak(
                          currentVocab.example?.split("\n")[0].toString() ?? "",
                        );
                        setState(() {
                          _showAnswer = true;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        "Show Answer",
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                  else
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildGradeButton(
                          context,
                          srsViewModel,
                          currentVocab,
                          "Again",
                          1,
                          Colors.red,
                        ),
                        _buildGradeButton(
                          context,
                          srsViewModel,
                          currentVocab,
                          "Hard",
                          3,
                          Colors.orange,
                        ),
                        _buildGradeButton(
                          context,
                          srsViewModel,
                          currentVocab,
                          "Good",
                          4,
                          Colors.green,
                        ),
                        _buildGradeButton(
                          context,
                          srsViewModel,
                          currentVocab,
                          "Easy",
                          5,
                          Colors.blue,
                        ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildGradeButton(
    BuildContext context,
    SrsViewModel viewModel,
    currentVocab,
    String label,
    int grade,
    Color color,
  ) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: ElevatedButton(
          onPressed: () {
            viewModel.submitGrade(
              currentVocab,
              grade,
              isClassicMode: widget.isClassicMode,
            );
            setState(() {
              _showAnswer = false;
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
