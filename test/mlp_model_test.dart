import 'package:flutter_test/flutter_test.dart';
import 'package:kardiyo_mlp/model/clinical_fields.dart';
import 'package:kardiyo_mlp/model/mlp_model.dart';

void main() {
  // Eski uygulamanın (app-release.apk) ekranda gösterdiği sonuçlar.
  test('örnek hasta eski uygulamayla aynı sonucu verir (%67,57)', () {
    final r = MlpModel.forward(ClinicalFields.example);
    expect(r.probability * 100, closeTo(67.57, 0.006));
  });

  test('38 yaşındaki test hastası eski uygulamayla aynı sonucu verir (%97,15)', () {
    final r = MlpModel.forward([38, 1, 4, 180, 220, 1, 1, 85, 1, 0.5, 1, 3, 7]);
    expect(r.probability * 100, closeTo(97.15, 0.006));
  });

  test('ağ boyutları 13-8-1', () {
    expect(MlpModel.mu.length, 13);
    expect(MlpModel.sigma.length, 13);
    expect(MlpModel.w1.length, 8);
    for (final row in MlpModel.w1) {
      expect(row.length, 13);
    }
    expect(MlpModel.b1.length, 8);
    expect(MlpModel.w2.length, 8);
  });
}
