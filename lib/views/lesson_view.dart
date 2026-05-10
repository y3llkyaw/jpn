import 'package:flutter/material.dart';
import 'package:nekogo/services/vocab_services.dart';
import 'package:nekogo/view_model/vocab_viewmodel.dart';
import 'package:nekogo/views/vocabs_views_v2.dart';
import 'package:provider/provider.dart';

class LessonView extends StatefulWidget {
  const LessonView({super.key});

  @override
  State<LessonView> createState() => _LessonViewState();
}

class _LessonViewState extends State<LessonView> {
  @override
  void initState() {
    super.initState();
    Provider.of<VocabViewmodel>(context, listen: false).getAllLesson();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<VocabViewmodel>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Lesson Page"), centerTitle: true),
      body: RefreshIndicator(
        onRefresh: () async {
          final VocabServices vs = VocabServices();
          await vs.getAllVocabs();
          // await context.read<VocabViewmodel>().getAllLesson();
        },
        child: ListView.builder(
          itemCount: viewModel.vocabsBatch.length,
          itemBuilder: (context, index) => ListTile(
            title: Text("Lesson ${index + 1}"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return VocabsViewV2(lessonNo: index + 1);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
