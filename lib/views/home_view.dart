import 'package:flutter/material.dart';
import 'package:nekogo/view_model/kanji_viewmodel.dart';
import 'package:nekogo/view_model/vocab_viewmodel.dart';
import 'package:nekogo/views/kenji_view.dart';
import 'package:nekogo/views/lesson_view.dart';
import 'package:provider/provider.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VocabViewmodel>().getAllLesson();
      context.read<KanjiViewmodel>().loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Home Page"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(
              child: Wrap(
                runAlignment: WrapAlignment.center,
                spacing: 20,
                runSpacing: 20,
                children: [
                  CardButton(
                    title: "学",
                    label: "Kenji",
                    onClick: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Under the maintainence'),
                          duration: const Duration(seconds: 2),
                          behavior: SnackBarBehavior
                              .floating, // Makes it look like a toast
                        ),
                      );

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const KenjiView(),
                        ),
                      );
                    },
                  ),
                  CardButton(
                    title: "語",
                    label: "Vocabulary",
                    onClick: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => LessonView()),
                      );
                    },
                  ),
                  CardButton(title: "語", label: "Vocabulary", onClick: () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CardButton extends StatelessWidget {
  const CardButton({
    super.key,
    required this.title,
    required this.label,
    required this.onClick,
  });
  final String title;
  final String label;
  final VoidCallback onClick;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 150,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onClick,
        child: Card(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold),
                ),
                Text(label),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
