import 'package:flutter/material.dart';
import 'package:nekogo/helpers/helper.dart';
import 'package:nekogo/models/enums.dart';
import 'package:nekogo/models/vocabulary.dart';
import 'package:nekogo/view_model/vocab_viewmodel.dart';
import 'package:provider/provider.dart';

class BottomSheets extends StatefulWidget {
  const BottomSheets({super.key, required this.vocab, required this.lessonNo});
  final Vocabulary vocab;
  final int lessonNo;

  @override
  State<BottomSheets> createState() => _BottomSheetsState();
}

class _BottomSheetsState extends State<BottomSheets> {
  late final TextEditingController wordController;
  late final TextEditingController meaningController;
  late final TextEditingController exampleController;
  late VocabType _selectedType;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    wordController = TextEditingController(text: widget.vocab.word);
    meaningController = TextEditingController(text: widget.vocab.meaning);
    exampleController = TextEditingController(text: widget.vocab.example ?? '');
    _selectedType = widget.vocab.type;
  }

  @override
  void dispose() {
    wordController.dispose();
    meaningController.dispose();
    exampleController.dispose();
    super.dispose();
  }

  Future<void> _onUpdate() async {
    final updatedVocab = Vocabulary(
      id: widget.vocab.id,
      word: wordController.text.trim(),
      kanji: widget.vocab.kanji,
      romaji: widget.vocab.romaji,
      meaning: meaningController.text.trim(),
      imageUrl: widget.vocab.imageUrl,
      reading: widget.vocab.reading,
      example: exampleController.text.trim().isEmpty
          ? null
          : exampleController.text.trim(),
      type: _selectedType,
    );

    setState(() => _isUpdating = true);
    try {
      await context.read<VocabViewmodel>().updateVocab(
        updatedVocab,
        widget.lessonNo,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Update failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(
            'Edit Vocabulary',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          TextField(
            controller: wordController,
            decoration: const InputDecoration(
              labelText: 'Word',
              border: OutlineInputBorder(),
            ),
          ),
          TextField(
            controller: meaningController,
            decoration: const InputDecoration(
              labelText: 'Meaning',
              border: OutlineInputBorder(),
            ),
          ),
          TextField(
            controller: exampleController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Example',
              border: OutlineInputBorder(),
            ),
          ),
          DropdownButtonFormField<VocabType>(
            initialValue: _selectedType,
            decoration: const InputDecoration(
              labelText: 'Type',
              border: OutlineInputBorder(),
            ),
            items: VocabType.values
                .map(
                  (e) => DropdownMenuItem(
                    value: e,
                    child: Text(Helper.vocabTypeToString(e)),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _selectedType = value);
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _isUpdating ? null : _onUpdate,
                  child: _isUpdating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Update'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
