import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'model/clinical_fields.dart';
import 'model/mlp_model.dart';

/// Tema, yazı boyutu, kontrast ve dil ayarları. Cihazda saklanır.
class AppSettings extends ChangeNotifier {
  ThemeMode themeMode = ThemeMode.system;

  /// 0 = Normal, 1 = Büyük, 2 = Çok büyük.
  int textSize = 0;
  bool highContrast = false;
  bool english = false;

  static const textScales = [1.0, 1.18, 1.36];
  double get textScale => textScales[textSize];

  SharedPreferences? _prefs;

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      _prefs = p;
      themeMode = ThemeMode.values[(p.getInt('themeMode') ?? ThemeMode.system.index).clamp(0, 2)];
      textSize = (p.getInt('textSize') ?? 0).clamp(0, 2);
      highContrast = p.getBool('highContrast') ?? false;
      english = p.getBool('english') ?? false;
    } catch (_) {
      // Ayarlar okunamazsa varsayılanlarla devam edilir.
    }
  }

  void _save() {
    final p = _prefs;
    if (p == null) return;
    p.setInt('themeMode', themeMode.index);
    p.setInt('textSize', textSize);
    p.setBool('highContrast', highContrast);
    p.setBool('english', english);
  }

  void setThemeMode(ThemeMode m) {
    themeMode = m;
    _save();
    notifyListeners();
  }

  void setTextSize(int s) {
    textSize = s.clamp(0, 2);
    _save();
    notifyListeners();
  }

  void setHighContrast(bool v) {
    highContrast = v;
    _save();
    notifyListeners();
  }

  void setEnglish(bool v) {
    english = v;
    _save();
    notifyListeners();
  }
}

/// Teşhis ekranında girilen bulgular ve seçilen karar eşiği.
class PatientState extends ChangeNotifier {
  final List<double?> values = List<double?>.filled(MlpModel.inputCount, null);

  /// Varsayılan eşik: raporda en yüksek F1 skoruyla seçilen τ = 0,5.
  double tau = 0.5;

  ForwardResult? _cache;

  int get answered => values.where((v) => v != null).length;
  bool get isComplete => answered == MlpModel.inputCount;

  ForwardResult? get result {
    if (!isComplete) return null;
    return _cache ??= MlpModel.forward(values.map((v) => v!).toList());
  }

  void setValue(int index, double v) {
    final f = ClinicalFields.all[index];
    if (!f.isChoice) {
      v = v.clamp(f.min, f.max).toDouble();
      final factor = _pow10(f.decimals);
      v = (v * factor).roundToDouble() / factor;
    }
    values[index] = v;
    _cache = null;
    notifyListeners();
  }

  void setTau(double t) {
    tau = t;
    notifyListeners();
  }

  void clear() {
    for (var i = 0; i < values.length; i++) {
      values[i] = null;
    }
    _cache = null;
    notifyListeners();
  }

  void loadExample() {
    for (var i = 0; i < values.length; i++) {
      values[i] = ClinicalFields.example[i];
    }
    _cache = null;
    notifyListeners();
  }

  static double _pow10(int n) {
    var r = 1.0;
    for (var i = 0; i < n; i++) {
      r *= 10;
    }
    return r;
  }
}

/// Ayarları ve hasta durumunu ağaç boyunca paylaştırır.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.settings,
    required this.patient,
    required this.tab,
    required super.child,
  });

  final AppSettings settings;
  final PatientState patient;

  /// Alt menüde açık sekme (0 Teşhis, 1 Sinir Ağı, 2 Model Lab, 3 Ayarlar).
  final ValueNotifier<int> tab;

  static AppScope of(BuildContext context) {
    final s = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(s != null, 'AppScope bulunamadı');
    return s!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      settings != oldWidget.settings || patient != oldWidget.patient || tab != oldWidget.tab;
}
