import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:nekogo/models/vocabulary.dart';
import 'package:nekogo/view_model/vocab_viewmodel.dart';
import 'package:nekogo/views/widgets/bottom_sheets.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class CategorizeView extends StatefulWidget {
  const CategorizeView({super.key, required this.title, required this.vocabs});

  final String title;
  final List<Vocabulary> vocabs;
  @override
  State<CategorizeView> createState() => _CategorizeViewState();
}

class _CategorizeViewState extends State<CategorizeView> {
  List<Vocabulary> _vocabs = [];
  final Map<String, int> _letterToIndex = {};
  final List<String> _letters = [];
  final ItemScrollController itemScrollController = ItemScrollController();
  final ItemPositionsListener itemPositionsListener =
      ItemPositionsListener.create();

  @override
  void initState() {
    _vocabs = widget.vocabs.toList();
    _vocabs.sort((a, b) {
      final rA = (a.romaji?.isNotEmpty == true ? a.romaji! : a.word)
          .toUpperCase();
      final rB = (b.romaji?.isNotEmpty == true ? b.romaji! : b.word)
          .toUpperCase();
      return rA.compareTo(rB);
    });

    for (int i = 0; i < _vocabs.length; i++) {
      final r = _vocabs[i].romaji;
      final letter = (r?.isNotEmpty == true ? r![0] : _vocabs[i].word[0])
          .toUpperCase();
      if (!_letterToIndex.containsKey(letter)) {
        _letterToIndex[letter] = i;
        _letters.add(letter);
      }
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    log(_vocabs.length.toString());
    final viewModel = context.read<VocabViewmodel>();

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Row(
        children: [
          Expanded(
            child: ScrollablePositionedList.builder(
              itemCount: _vocabs.length,
              itemBuilder: (context, index) {
                final vocab = _vocabs[index];
                return ListTile(
                  onTap: () => viewModel.ttsService.speak(vocab.word),
                  leading: Text("${index + 1}"),
                  title: Text(vocab.word),
                  subtitle: Text(vocab.meaning),
                  trailing: IconButton(
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    onPressed: () {
                      // Find which lesson this vocabulary belongs to
                      int lessonNo = 1;
                      for (int i = 0; i < viewModel.vocabsBatch.length; i++) {
                        if (viewModel.vocabsBatch[i].any(
                          (v) => v.id == vocab.id && v.word == vocab.word,
                        )) {
                          lessonNo = i + 1;
                          break;
                        }
                      }

                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (context) =>
                            BottomSheets(vocab: vocab, lessonNo: lessonNo),
                      );
                    },
                  ),
                );
              },
              itemScrollController: itemScrollController,
              itemPositionsListener: itemPositionsListener,
            ),
          ),
          if (_letters.isNotEmpty)
            Container(
              width: 32,
              color: Colors.transparent,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: _letters.map((letter) {
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        itemScrollController.jumpTo(
                          index: _letterToIndex[letter]!,
                        );
                      },
                      child: Container(
                        alignment: Alignment.center,
                        color: Colors.transparent,
                        child: Text(
                          letter,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
