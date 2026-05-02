import 'package:carousel_slider/carousel_slider.dart';
import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:nekogo/models/kenji.dart';
import 'package:nekogo/models/vocabulary.dart';
import 'package:nekogo/services/tts_service.dart';
import 'package:nekogo/view_model/kenji_viewmodel.dart';
import 'package:nekogo/views/vocabs_view.dart';
import 'package:provider/provider.dart';

class KenjiView extends StatefulWidget {
  const KenjiView({super.key});

  @override
  State<KenjiView> createState() => _KenjiViewState();
}

class _KenjiViewState extends State<KenjiView> {
  late List<GlobalKey<FlipCardState>> cardKeys;
  late List<GlobalKey<FlipCardState>> cardKeysVocab;
  late List<Kenji> viewKenjis = [];
  late List<Kenji> originKenjis = [];
  late List<Vocabulary> vocabs = [];
  late List<Vocabulary> viewVocabs = [];

  bool isKenji = true;
  final TtsService ttsService = TtsService();

  @override
  void initState() {
    super.initState();
    context.read<KenjiViewmodel>().loadData();
    originKenjis = context.read<KenjiViewmodel>().kenjis;

    for (var e in originKenjis) {
      vocabs.addAll(e.vocabulary);
    }

    viewKenjis = originKenjis.toList();
    viewVocabs = vocabs.toList();

    cardKeys = List.generate(
      viewKenjis.length,
      (_) => GlobalKey<FlipCardState>(),
    );

    cardKeysVocab = List.generate(
      vocabs.length,
      (_) => GlobalKey<FlipCardState>(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Kanji Page"),
        centerTitle: true,
        actions: [
          AnimatedSwitcher(
            duration: (Duration(milliseconds: 300)),
            child: Switch(
              value: isKenji,
              onChanged: (v) {
                setState(() {
                  isKenji = v;
                });
              },
            ),
          ),
        ],
      ),
      body: isKenji
          ? Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ElevatedButton.icon(
                      icon: Icon(Icons.shuffle),
                      label: Text("shuffle"),
                      onPressed: () {
                        setState(() {
                          viewKenjis.shuffle();
                        });
                      },
                    ),
                    ElevatedButton.icon(
                      label: Text("reset view"),
                      icon: Icon(Icons.refresh),
                      onPressed: () {
                        setState(() {
                          viewKenjis = originKenjis.toList();
                        });
                      },
                    ),
                  ],
                ),
                CarouselSlider.builder(
                  itemCount: viewKenjis.length,
                  itemBuilder: (context, index, realIndex) {
                    return FlashCard(
                      kenji: viewKenjis[index],
                      index: index,
                      cardKey: cardKeys[index],
                    );
                  },
                  options: CarouselOptions(
                    height: 400,
                    viewportFraction: 0.8,
                    initialPage: 0,
                    enableInfiniteScroll: true,
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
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
                          viewVocabs = vocabs.toList();
                        });
                      },
                    ),
                  ],
                ),
                CarouselSlider.builder(
                  itemCount: viewVocabs.length,
                  itemBuilder: (context, index, realIndex) {
                    return VocabFlashCard(
                      cardKey: cardKeysVocab[index],
                      vocab: viewVocabs[index],
                      index: index,
                      ttsService: ttsService,
                    );
                  },
                  options: CarouselOptions(
                    height: 400,
                    viewportFraction: 0.8,
                    initialPage: 0,
                    enableInfiniteScroll: true,
                  ),
                ),
              ],
            ),
    );
  }
}

class FlashCard extends StatelessWidget {
  final Kenji kenji;
  final int index;
  final GlobalKey<FlipCardState> cardKey;
  const FlashCard({
    required this.kenji,
    required this.cardKey,
    super.key,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // ttsService.speak(vocab.word);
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
                  // color: Helper.vocabTypeToColor(vocab.type),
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
                              "#${index + 1}",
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
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "Kenji",
                                style: TextStyle(
                                  color: Colors.black87,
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
                            kenji.kanji,
                            style: TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        SizedBox(height: 8),

                        // Text(
                        //   kenji.meaning,
                        //   style: TextStyle(
                        //     fontSize: 18,
                        //     color: Colors.grey[500],
                        //     fontWeight: FontWeight.w500,
                        //   ),
                        // ),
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
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Top Color Accent Line
                  Container(
                    height: 8,
                    // color: Helper.vocabTypeToColor(vocab.type),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          // Meaning
                          Text(
                            kenji.meaning,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            kenji.kunYomi,
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: kenji.onYomi
                                .map(
                                  (e) => Text(
                                    e,
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),

                          SizedBox(height: 24),

                          // Example context
                          if (kenji.vocabulary.isNotEmpty)
                            Expanded(
                              child: SingleChildScrollView(
                                child: Center(
                                  child: Table(
                                    columnWidths: const {
                                      0: IntrinsicColumnWidth(),
                                      1: IntrinsicColumnWidth(),
                                      2: FlexColumnWidth(),
                                    },
                                    defaultVerticalAlignment:
                                        TableCellVerticalAlignment.middle,
                                    children: kenji.vocabulary
                                        .map(
                                          (e) => TableRow(
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 12.0,
                                                  bottom: 8.0,
                                                ),
                                                child: Text(
                                                  e.word,
                                                  style: const TextStyle(
                                                    color: Colors.black,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 24,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 12.0,
                                                  bottom: 8.0,
                                                ),
                                                child: Text(
                                                  e.reading ?? '',
                                                  style: const TextStyle(
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 8.0,
                                                ),
                                                child: Text(
                                                  e.meaning,
                                                  style: const TextStyle(
                                                    color: Colors.black,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
