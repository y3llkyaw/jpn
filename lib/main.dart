import 'package:flutter/material.dart';
import 'package:nekogo/view_model/kenji_viewmodel.dart';
import 'package:nekogo/views/home_view.dart';
import 'package:nekogo/view_model/vocab_viewmodel.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VocabViewmodel()),
        ChangeNotifierProvider(create: (_) => KenjiViewmodel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Nekogo',
        theme: ThemeData.dark(),
        home: HomeView(),
      ),
    );
  }
}
