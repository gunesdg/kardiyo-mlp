import 'package:flutter/widgets.dart';

import 'app_state.dart';

/// Basit iki dilli metin yardımcısı. Türkçe varsayılan dildir.
class L {
  const L(this.en);
  final bool en;

  static L of(BuildContext context) => L(AppScope.of(context).settings.english);

  /// Türkçe ve İngilizce metinden uygun olanı döndürür.
  String t(String tr, String english) => en ? english : tr;

  /// Ondalık sayıyı dile göre biçimlendirir (Türkçede virgül).
  String num(double v, int decimals) {
    final s = v.abs().toStringAsFixed(decimals);
    final sign = v < 0 && s.replaceAll(RegExp('[0.]'), '').isNotEmpty ? '−' : '';
    return sign + (en ? s : s.replaceAll('.', ','));
  }

  /// İşaretli sayı (+0,12 / −0,34).
  String signed(double v, int decimals) {
    final body = num(v, decimals);
    if (v > 0 && v.abs().toStringAsFixed(decimals).replaceAll(RegExp('[0.]'), '').isNotEmpty) {
      return '+$body';
    }
    return body;
  }

  /// Yüzde (%67,6 / 67.6%).
  String pct(double p, int decimals) => en ? '${num(p * 100, decimals)}%' : '%${num(p * 100, decimals)}';
}
