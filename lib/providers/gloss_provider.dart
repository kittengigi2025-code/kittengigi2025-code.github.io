import 'package:flutter/material.dart';
import '../models/gloss_unit.dart';

class GlossProvider with ChangeNotifier {
  List<GlossUnit> _units = [];
  int _currentIndex = 0;
  bool _isLoading = true;

  List<GlossUnit> get units => _units;
  int get currentIndex => _currentIndex;
  bool get isLoading => _isLoading;

  GlossUnit get currentUnit => _units[_currentIndex];

  String get fullText => _units.map((u) => u.text).join('\n');

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      // In a real app, you might iterate through files or load a manifest.
      // Here we simulate loading 10 units for demonstration.
      _units = List.generate(10, (index) {
        int id = index + 1;
        return GlossUnit(
          id: id,
          text: '天地玄黄，宇宙洪荒。 (Unit $id)',
          explanation: '这是第 $id 单元的详细解析。',
          audioPath: 'assets/audio/unit_$id.mp3',
        );
      });
      
      // Example of how you would actually read a file:
      // final content = await rootBundle.loadString('assets/text/unit_1.md');
      // ... parse content ...

    } catch (e) {
      debugPrint('Error loading data: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  void nextUnit() {
    if (_currentIndex < _units.length - 1) {
      _currentIndex++;
      notifyListeners();
    }
  }

  void previousUnit() {
    if (_currentIndex > 0) {
      _currentIndex--;
      notifyListeners();
    }
  }
}
