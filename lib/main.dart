import 'package:flutter/material.dart';
import 'package:nekogo/services/kanjivg_database.dart';
import 'package:nekogo/theme.dart';
import 'package:nekogo/view_model/auth_viewmodel.dart';
import 'package:nekogo/view_model/kanji_viewmodel.dart';
import 'package:nekogo/view_model/lesson_viewmodel.dart';
import 'package:nekogo/view_model/srs_viewmodel.dart';
import 'package:nekogo/views/home_view.dart';
import 'package:nekogo/view_model/vocab_viewmodel.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Copies kanjivg.db from assets → device storage on first launch, then opens it.
  await KanjiVgDatabase.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VocabViewmodel()),
        ChangeNotifierProvider(create: (_) => LessonViewmodel()),
        ChangeNotifierProvider(create: (_) => KanjiViewmodel()),
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => SrsViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Nekogo',
        // Apply Inter as the base text theme via Google Fonts.
        // Noto Serif JP is applied per-widget where Japanese text appears.
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const HomeView(),
      ),
    );
  }
}
