import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../models/gloss_unit.dart';
import '../models/text_set.dart';

class GlossProvider with ChangeNotifier {
  final TextSet textSet;

  List<GlossUnit> _units = [];
  int _currentIndex = 0;
  bool _isLoading = true;

  GlossProvider(this.textSet);

  List<GlossUnit> get units => _units;
  int get currentIndex => _currentIndex;
  bool get isLoading => _isLoading;

  GlossUnit get currentUnit => _units[_currentIndex];

  String get fullText => _units.map((u) => u.text).join('\n');

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final units = <GlossUnit>[];
      for (var i = 0; i < textSet.textAssetPaths.length; i++) {
        final text = await rootBundle.loadString(textSet.textAssetPaths[i]);
        units.add(GlossUnit(
          id: i + 1,
          text: text.replaceAll('\r\n', '\n').trim(),
          explanation: '',
          audioPath: i < textSet.audioAssetPaths.length
              ? textSet.audioAssetPaths[i]
              : '',
        ));
      }
      _units = units;
    } catch (e) {
      debugPrint('Error loading data for ${textSet.id}: $e');
    }

    _currentIndex = 0;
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
