import 'dart:developer';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:nekogo/helpers/helper.dart';
import 'package:nekogo/models/vocabulary.dart';
import 'package:nekogo/services/tts_service.dart';

class LessonView extends StatefulWidget {
  const LessonView({
    super.key,
    required this.vocabularies,
    required this.lessonNo,
  });
  final int lessonNo;
  final List<Vocabulary> vocabularies;

  @override
  State<LessonView> createState() => _LessonViewState();
}

class _LessonViewState extends State<LessonView>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late TtsService _ttsService;
  var speechRate = 0.5;
  int page = 1;
  bool isExample = false;

  late List<Vocabulary> viewVocabs;
  final CarouselSliderController carouselController =
      CarouselSliderController();

  late List<GlobalKey<FlipCardState>> cardKeys;

  @override
  void initState() {
    super.initState();
    viewVocabs = widget.vocabularies.toList();
    cardKeys = List.generate(
      viewVocabs.length,
      (_) => GlobalKey<FlipCardState>(),
    );
    _ttsService = TtsService();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Lesson ${widget.lessonNo}"),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          log("refresh");
        },
        child: page == 0
            ? ListView.builder(
                itemCount: widget.vocabularies.length,
                itemBuilder: (context, index) {
                  final vocab = widget.vocabularies[index];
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
                spacing: 10,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsetsGeometry.only(
                      left: MediaQuery.of(context).size.width / 20,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Icon(Icons.speed),
                        Expanded(
                          child: Slider(
                            label: "Speech Rate",
                            value: speechRate,
                            onChanged: (value) {
                              setState(() {
                                speechRate = value;
                                _ttsService.flutterTts.setSpeechRate(value);
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("speak exp"),
                          Switch(
                            value: isExample,
                            onChanged: (value) {
                              setState(() {
                                isExample = value;
                              });
                            },
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        icon: Icon(Icons.shuffle),
                        label: Text("shuffle"),
                        onPressed: () {
                          setState(() {
                            viewVocabs.shuffle();
                          });
                        },
                      ),
                      ElevatedButton.icon(
                        label: Text("reset view"),
                        icon: Icon(Icons.refresh),
                        onPressed: () {
                          setState(() {
                            viewVocabs = widget.vocabularies.toList();
                          });
                        },
                      ),
                    ],
                  ),
                  Expanded(
                    flex: 2,
                    child: CarouselSlider.builder(
                      carouselController: carouselController,
                      itemCount: viewVocabs.length,
                      itemBuilder: (context, index, fa) {
                        final vocab = viewVocabs[index];
                        return VocabFlashCard(
                          cardKey: cardKeys[index],
                          vocab: vocab,
                          index: index,
                          ttsService: _ttsService,
                        );
                      },
                      options: CarouselOptions(
                        enlargeCenterPage: true,
                        height: MediaQuery.of(context).size.height / 1.8,
                        enlargeFactor: 0.3,
                        viewportFraction: 0.9,
                        aspectRatio: 1,
                        onPageChanged: (int index, reason) {
                          if (index != 0) {
                            if (cardKeys[index - 1].currentState?.isFront ==
                                false) {
                              cardKeys[index - 1].currentState!.toggleCard();
                            }
                          }
                          if (isExample) {
                            _ttsService.speak(
                              viewVocabs[index].example?.split("\n").first ??
                                  "",
                            );
                          } else {
                            _ttsService.speak(viewVocabs[index].word);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: page,
        onTap: (value) {
          setState(() {
            page = value;
          });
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
  const VocabFlashCard({
    required this.cardKey,
    super.key,
    required this.vocab,
    required this.index,
    required this.ttsService,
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
