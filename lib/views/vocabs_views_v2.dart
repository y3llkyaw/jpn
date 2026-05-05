import 'package:carousel_slider/carousel_slider.dart';
import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:nekogo/helpers/helper.dart';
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

class _VocabsViewV2State extends State<VocabsViewV2> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VocabViewmodel>().setCurrentVocab(widget.lessonNo);
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<VocabViewmodel>();
    return Scaffold(
      appBar: AppBar(title: Text("Vocab")),
      body: viewModel.pageIndex == 0
          ? ListView.builder(
              itemCount: viewModel.viewVocabs?.length ?? 0,
              itemBuilder: (context, index) {
                final vocab = viewModel.viewVocabs![index];
                return ListTile(
                  isThreeLine: true,
                  leading: Text("${index + 1}"),
                  title: Text(vocab.word),
                  subtitle: Text(vocab.meaning),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Chip(label: Text(Helper.vocabTypeToString(vocab.type))),
                    ],
                  ),
                );
              },
            )
          : Column(
              children: [
                SwitchListTile(
                  title: Text("Speak Example"),
                  value: viewModel.isSpeakExample,
                  onChanged: (v) {
                    viewModel.toggleSpeakExample();
                  },
                ),
                Padding(
                  padding: EdgeInsetsGeometry.symmetric(horizontal: 30),
                  child: Row(
                    children: [
                      Icon(Icons.speed),
                      Expanded(
                        child: Slider(
                          value: viewModel.speechRate,
                          divisions: 10,
                          onChanged: (value) {
                            viewModel.setSpeechRate(value);
                          },
                        ),
                      ),
                      Text(viewModel.speechRate.toStringAsFixed(1)),
                    ],
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => viewModel.shuffle(),
                        label: Text("Shuffle"),
                        icon: Icon(Icons.shuffle),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => viewModel.resetVocabs(),
                        label: Text("Reset"),
                        icon: Icon(Icons.refresh),
                      ),
                    ),
                    SizedBox(width: 12),
                  ],
                ),
                Expanded(
                  child: CarouselSlider.builder(
                    options: CarouselOptions(
                      onPageChanged: (index, reason) {
                        if (viewModel.isSpeakExample) {
                          viewModel.ttsService.speak(
                            "${viewModel.viewVocabs![index].word} : ${viewModel.viewVocabs![index].example ?? ""}",
                          );
                        } else {
                          viewModel.ttsService.speak(
                            viewModel.viewVocabs![index].word,
                          );
                        }
                      },
                      aspectRatio: 1,
                      height: MediaQuery.of(context).size.height / 2.5,
                    ),
                    itemCount: 10,
                    itemBuilder: (context, index, real) {
                      return VocabFlashCard(
                        vocab: viewModel.viewVocabs![index],
                        index: index,
                        ttsService: viewModel.ttsService,
                        cardKey: viewModel.cardKeys[index],
                        lessonNo: widget.lessonNo,
                      );
                    },
                  ),
                ),
              ],
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: viewModel.pageIndex,
        onTap: (value) {
          viewModel.changePageIndex(value);
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: "List"),
          BottomNavigationBarItem(
            icon: Icon(Icons.view_carousel),
            label: "Vocabs Cards",
          ),
        ],
      ),
    );
  }
}

class VocabFlashCard extends StatelessWidget {
  final Vocabulary vocab;
  final int? index;
  final TtsService ttsService;
  final GlobalKey<FlipCardState> cardKey;
  final int lessonNo;

  const VocabFlashCard({
    required this.cardKey,
    super.key,
    required this.vocab,
    required this.index,
    required this.ttsService,
    required this.lessonNo,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        ttsService.speak(vocab.word);
        // cardKey.currentState!.toggleCard();
      },
      child: FlipCard(
        key: cardKey,
        front: Container(
          margin: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 15,
                spreadRadius: 2,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Column(
              children: [
                // Top Color Accent Line
                Container(
                  height: 8,
                  color: Helper.vocabTypeToColor(vocab.type),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        // Index and Type Badge
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              index != null ? "#${index! + 1}" : "",
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Helper.vocabTypeToColor(
                                  vocab.type,
                                ).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                Helper.vocabTypeToString(vocab.type),
                                style: TextStyle(
                                  color: Helper.vocabTypeToColor(vocab.type),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () {
                            showBottomSheet(
                              context: context,
                              builder: (context) {
                                return BottomSheets(vocab: vocab);
                              },
                            );
                            // context.read<VocabViewmodel>().updateVocab(
                            //   vocab,
                            //   lessonNo,
                            // );
                          },
                          icon: Icon(Icons.report),
                        ),
                        Spacer(),

                        // Target Word (Largest, highest contrast)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            vocab.word,
                            style: TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        SizedBox(height: 8),

                        // Pronunciation (Muted)
                        Text(
                          vocab.romaji ?? '',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[500],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Spacer(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        back: Container(
          margin: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 15,
                spreadRadius: 2,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Column(
              children: [
                // Top Color Accent Line
                Container(
                  height: 8,
                  color: Helper.vocabTypeToColor(vocab.type),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Spacer(),
                        // Meaning
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            vocab.reading ?? "",
                            style: TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        Text(
                          vocab.meaning,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 24),

                        // Example context
                        if (vocab.example != null)
                          Expanded(
                            child: SingleChildScrollView(
                              child: Text(
                                vocab.example!
                                    .replaceAll("(", "")
                                    .replaceAll(")", ""),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[700],
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ),
                        if (vocab.example == null) Spacer(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
