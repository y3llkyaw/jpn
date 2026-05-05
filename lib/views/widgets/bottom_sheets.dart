import 'package:flutter/material.dart';
import 'package:nekogo/helpers/helper.dart';
import 'package:nekogo/models/enums.dart';
import 'package:nekogo/models/vocabulary.dart';

class BottomSheets extends StatefulWidget {
  const BottomSheets({super.key, required this.vocab});
  final Vocabulary vocab;

  @override
  State<BottomSheets> createState() => _BottomSheetsState();
}

class _BottomSheetsState extends State<BottomSheets> {
  final vocabController = TextEditingController();
  final meaningController = TextEditingController();
  final exampleController = TextEditingController();

  @override
  void dispose() {
    vocabController.dispose();
    meaningController.dispose();
    exampleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vocab = widget.vocab;
    vocabController.text = widget.vocab.word;
    meaningController.text = widget.vocab.meaning;
    exampleController.text = widget.vocab.example ?? "";
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.5,
      child: Column(
        children: [
          BottomSheet(
            showDragHandle: true,
            onClosing: () {},
            builder: (context) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  spacing: 10,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: TextEditingController(text: vocab.word),
                      decoration: InputDecoration(
                        labelText: "Word",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    TextField(
                      controller: TextEditingController(text: vocab.meaning),
                      decoration: InputDecoration(
                        labelText: "Word",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    TextField(
                      controller: TextEditingController(text: vocab.example),
                      decoration: InputDecoration(
                        labelText: "Word",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    DropdownButton(
                      value: vocab.type,
                      items: VocabType.values
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(Helper.vocabTypeToString(e)),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {},
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: Text("Cancel"),
                        ),
                        OutlinedButton(onPressed: () {}, child: Text("Update")),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
