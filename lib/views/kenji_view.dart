import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:nekogo/models/kenji.dart';
import 'package:nekogo/models/vocabulary.dart';
import 'package:nekogo/services/tts_service.dart';
import 'package:nekogo/view_model/kenji_viewmodel.dart';
import 'package:nekogo/views/widgets/kanji_animation_widget.dart';
import 'package:provider/provider.dart';

class KenjiView extends StatefulWidget {
  const KenjiView({super.key});

  @override
  State<KenjiView> createState() => _KenjiViewState();
}

class _KenjiViewState extends State<KenjiView> {
  late List<Kenji> viewKenjis = [];
  late List<Kenji> originKenjis = [];
  late List<Vocabulary> vocabs = [];
  late List<Vocabulary> viewVocabs = [];

  late List<Vocabulary> currentVocabs;

  bool isKenji = true;
  int indexPage = 0;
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

    currentVocabs = viewKenjis.first.vocabulary;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Kanji Page"), centerTitle: true),
      body: Column(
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
                    currentVocabs = viewKenjis[indexPage].vocabulary;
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
          Expanded(
            child: CarouselSlider.builder(
              itemCount: viewKenjis.length,
              itemBuilder: (context, index, realIndex) {
                return FlashCard(kenji: viewKenjis[index], index: index);
              },
              options: CarouselOptions(
                onPageChanged: (index, reason) {
                  setState(() {
                    currentVocabs = viewKenjis[index].vocabulary;
                    indexPage = index;
                  });
                },
                height: 350,
                viewportFraction: 0.8,
                initialPage: 0,
                enableInfiniteScroll: true,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: currentVocabs.length,
              itemBuilder: (context, indext) {
                return ListTile(
                  leading: Text("${indext + 1}"),
                  onTap: () {
                    ttsService.speak(currentVocabs[indext].word);
                  },
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  title: Text(currentVocabs[indext].word),
                  subtitle: Text(currentVocabs[indext].meaning),
                  trailing: Icon(Icons.speaker_notes),
                );
              },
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
  const FlashCard({required this.kenji, super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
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

                      // Animated stroke-order drawing
                      KanjiAnimationWidget(
                        kanji: kenji,
                        size: 140,
                        strokeColor: Colors.black87,
                        hintColor: Colors.black12,
                        thickness: 6,
                        duration: const Duration(seconds: 4),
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
    );
  }
}
