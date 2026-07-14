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
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: cs.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Edit Vocabulary',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: wordController,
            decoration: const InputDecoration(labelText: 'Word'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: meaningController,
            decoration: const InputDecoration(labelText: 'Meaning'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: exampleController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Example'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<VocabType>(
            initialValue: _selectedType,
            decoration: const InputDecoration(labelText: 'Type'),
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
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    side: BorderSide(color: cs.outlineVariant, width: 2),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _isUpdating ? null : _onUpdate,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isUpdating
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: cs.onPrimary,
                          ),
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
