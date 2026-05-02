import 'package:flutter/foundation.dart';
import 'package:nekogo/models/kenji.dart';
import 'package:nekogo/services/kenji_services.dart';

class KenjiViewmodel extends ChangeNotifier {
  final KenjiServices _services = KenjiServices();

  List<Kenji> _kenjis = [];
  List<Kenji> get kenjis => _kenjis;

  Future<void> loadData() async {
    _kenjis = await _services.loadJsonData();
    notifyListeners();
  }
}
