import 'package:flutter/material.dart';
import 'package:nekogo/services/vocab_services.dart';
import 'package:nekogo/view_model/lesson_viewmodel.dart';
import 'package:nekogo/view_model/vocab_viewmodel.dart';
import 'package:nekogo/views/categorize_view.dart';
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
    final lessonViewModel = Provider.of<LessonViewmodel>(context);

    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabularies Lessons'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              lessonViewModel.toggleView();
            },
            icon: AnimatedIcon(
              icon: AnimatedIcons.list_view,
              progress: AlwaysStoppedAnimation<double>(
                lessonViewModel.isList ? 1.0 : 0.0,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: cs.primary,
        onRefresh: () async {
          await VocabServices().getAllVocabs();
        },
        child: viewModel.vocabsBatch.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_outlined, size: 48, color: cs.outline),
                    const SizedBox(height: 16),
                    Text(
                      'No lessons yet',
                      style: tt.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            : lessonViewModel.isList == false
            ? ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                itemCount: viewModel.vocabsBatch.length,
                itemBuilder: (context, index) {
                  final lessonNo = index + 1;
                  final vocabCount = viewModel.vocabsBatch[index].length;

                  return Column(
                    children: [
                      InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VocabsViewV2(lessonNo: lessonNo),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Row(
                            children: [
                              // Plain number — no color badge
                              SizedBox(
                                width: 32,
                                child: Text(
                                  '$lessonNo',
                                  style: tt.titleSmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Lesson $lessonNo',
                                      style: tt.titleMedium?.copyWith(
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$vocabCount words',
                                      style: tt.bodySmall?.copyWith(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 14,
                                color: cs.outline,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (index < viewModel.vocabsBatch.length - 1)
                        Divider(height: 1, color: cs.outlineVariant),
                    ],
                  );
                },
              )
            : Container(
                child: Column(
                  children: [
                    ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CategorizeView(
                            title: "Nouns",
                            vocabs: viewModel.categoryVocabs["noun"]!,
                          ),
                        ),
                      ),
                      title: Text("Nouns"),
                      subtitle: Text(
                        "${viewModel.categoryVocabs["noun"]?.length} words",
                      ),
                      leading: Text("#"),
                      trailing: Icon(Icons.arrow_forward_ios_rounded),
                    ),
                    ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CategorizeView(
                            title: "Verbs",
                            vocabs:
                                viewModel.categoryVocabs["verb1"]! +
                                viewModel.categoryVocabs["verb2"]! +
                                viewModel.categoryVocabs["verb3"]!,
                          ),
                        ),
                      ),
                      title: Text("Verbs"),
                      leading: Text("#"),
                      subtitle: Text(
                        "${(viewModel.categoryVocabs["verb1"]?.length ?? 0) + (viewModel.categoryVocabs["verb2"]?.length ?? 0) + (viewModel.categoryVocabs["verb3"]?.length ?? 0)} words",
                      ),
                      trailing: Icon(Icons.arrow_forward_ios_rounded),
                    ),
                    ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CategorizeView(
                            title: "Adjectives",
                            vocabs:
                                viewModel.categoryVocabs["na-adjective"]! +
                                viewModel.categoryVocabs["i-adjective"]!,
                          ),
                        ),
                      ),
                      title: Text("Adjectives"),
                      leading: Text("#"),
                      subtitle: Text(
                        "${(viewModel.categoryVocabs["na-adjective"]?.length ?? 0) + (viewModel.categoryVocabs["i-adjective"]?.length ?? 0)} words",
                      ),
                      trailing: Icon(Icons.arrow_forward_ios_rounded),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

Widget _buildListTile({
  required String title,
  required int count,
  required BuildContext context,
}) {
  final cs = Theme.of(context).colorScheme;
  final tt = Theme.of(context).textTheme;
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    child: Row(
      children: [
        // Plain number — no color badge
        SizedBox(
          width: 32,
          child: Text(
            '#',
            style: tt.titleSmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: tt.titleMedium?.copyWith(color: cs.onSurface)),
              const SizedBox(height: 2),
              Text(
                '$count words',
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
        Icon(Icons.arrow_forward_ios_rounded, size: 14, color: cs.outline),
      ],
    ),
  );
}
