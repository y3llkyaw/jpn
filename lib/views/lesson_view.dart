import 'package:flutter/material.dart';
import 'package:nekogo/view_model/vocab_viewmodel.dart';
import 'package:nekogo/views/vocabs_view.dart';
import 'package:provider/provider.dart';

class VocabsView extends StatefulWidget {
  const VocabsView({super.key});

  @override
  State<VocabsView> createState() => _VocabsViewState();
}

class _VocabsViewState extends State<VocabsView> {
  @override
  void initState() {
    context.read<VocabViewmodel>().getAllLesson();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final homeViewModel = Provider.of<VocabViewmodel>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Vocabularies Page"), centerTitle: true),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<VocabViewmodel>().getAllLesson();
        },
        child: ListView.builder(
          itemCount: homeViewModel.vocabs.length,
          itemBuilder: (context, index) => ListTile(
            title: Text("Lesson ${index + 1}"),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return LessonView(
                    vocabularies: homeViewModel.vocabs[index],
                    lessonNo: index + 1,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
