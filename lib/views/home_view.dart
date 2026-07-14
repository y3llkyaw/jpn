import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kanjivg/flutter_kanjivg.dart';
import 'package:nekogo/view_model/kanji_viewmodel.dart';
import 'package:nekogo/view_model/vocab_viewmodel.dart';
import 'package:nekogo/views/auth/login_view.dart';
import 'package:nekogo/views/kenji_quiz_view.dart';
import 'package:nekogo/views/kenji_view.dart';
import 'package:nekogo/views/lesson_view.dart';
import 'package:nekogo/views/srs/srs_menu_view.dart';
import 'package:nekogo/views/srs/srs_view.dart';
import 'package:provider/provider.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
  KanjiController? controller;
  final parser = KanjiParser();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VocabViewmodel>().getAllLesson();
      context.read<KanjiViewmodel>().loadData().then((v) {
        final svgMap = context.read<KanjiViewmodel>().svgMap;
        final data =
            svgMap['学'] ??
            svgMap['日']; // Fallback to a common kanji if '學' isn't available

        if (data != null) {
          controller = KanjiController(
            vsync: this,
            duration: const Duration(seconds: 2),
          );
          controller!.load(parser.parse(data));
          controller!.forward();

          if (mounted) {
            setState(() {});
          }
        }
      });
    });
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      onDrawerChanged: (isOpened) {
        controller!.reset();
        controller!.forward();
      },
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Nihongo',
          style: tt.titleLarge?.copyWith(
            letterSpacing: -0.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              DrawerHeader(
                child: Column(
                  children: [
                    controller != null
                        ? KanjiCanvas(
                            controller: controller!,
                            size: 80,
                            color: Theme.of(
                              context,
                            ).textTheme!.bodyLarge!.color!,
                            hintColor: Theme.of(context)
                                .textTheme!
                                .bodyLarge!
                                .color!
                                .withValues(alpha: 0.2),
                          )
                        : Container(),
                    Text(
                      "Nihongo",
                      style: tt.titleLarge?.copyWith(
                        letterSpacing: -0.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),

              ListTile(leading: Icon(Icons.star), title: Text("Level N5")),
              ListTile(
                leading: Icon(Icons.lock_outline),
                title: Text("Level N4"),
              ),
              ListTile(
                leading: Icon(Icons.lock_outline),
                title: Text("Level N3"),
              ),
              ListTile(
                leading: Icon(Icons.lock_outline),
                title: Text("Level N2"),
              ),
              ListTile(
                leading: Icon(Icons.lock_outline),
                title: Text("Level N1"),
              ),
              ListTile(leading: Icon(Icons.info_outline), title: Text("About")),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          children: [
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level N5',
                      style: tt.headlineSmall?.copyWith(
                        color: cs.onSurface,
                        height: 1.3,
                      ),
                    ),
                    Text(
                      'Hello, ${FirebaseAuth.instance.currentUser?.displayName ?? ""}, What would you like to study?',
                      style: tt.bodyMedium?.copyWith(
                        color: cs.onSurface,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
                // CircleAvatar(child: Image.network()),
              ],
            ),
            const SizedBox(height: 24),
            _NavItem(
              icon: Icons.menu_book_outlined,
              title: 'Vocabulary',
              subtitle: 'Flashcards & word lists',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LessonView()),
              ),
            ),
            const Divider(height: 1),
            _NavItem(
              icon: Icons.brush_outlined,
              title: 'Kanji',
              subtitle: 'Stroke order & readings',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KenjiView()),
              ),
            ),
            const Divider(height: 1),

            _NavItem(
              icon: Icons.quiz_outlined,
              title: 'Kanji Quiz',
              subtitle: 'Test your knowledge',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KenjiQuizView()),
              ),
            ),
            const Divider(height: 1),

            _NavItem(
              icon: Icons.timer_outlined,
              title: 'SRS Learning',
              subtitle: 'Review your words at the right time',
              onTap: () {
                if (FirebaseAuth.instance.currentUser != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SrsMenuView()),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginView()),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          children: [
            Icon(icon, color: cs.onSurface, size: 22),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: tt.titleMedium?.copyWith(color: cs.onSurface),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: cs.outline),
          ],
        ),
      ),
    );
  }
}
