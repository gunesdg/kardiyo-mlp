// Kalp hastalığı MLP modeli (13 → 8 → 1).
//
// Ağırlıklar ekip arkadaşımızın derlediği app-release.apk içindeki Dart
// sabitlerinden birebir alınmıştır (μ, σ, W1, b1, W2).
//
// b2 APK içinde bulunamadı. Eski uygulamanın verdiği iki sonuçtan
// (58 yaş örnek hasta: %67,57 · 38 yaş test hastası: %97,15) hesaplandı:
// b2 ∈ [0.46659, 0.46704]; aralığın ortası kullanılır. Olası en büyük
// sapma ±0,006 yüzde puanıdır. Gerçek değer bulunursa yalnızca [b2]
// satırını değiştirmek yeterlidir.

import 'dart:math' as math;

class MlpModel {
  MlpModel._();

  /// Girdi sırası: age, sex, cp, trestbps, chol, fbs, restecg, thalach,
  /// exang, oldpeak, slope, ca, thal.
  static const List<double> mu = [54.805907, 0.675105, 3.172996, 133.050633, 247.337553, 0.126582, 1.021097, 149.270042, 0.333333, 1.114346, 1.603376, 0.632911, 4.78903];
  static const List<double> sigma = [8.939806, 0.468335, 0.980629, 18.061474, 49.539355, 0.332504, 0.991301, 22.680008, 0.471405, 1.197309, 0.618687, 0.888424, 1.937256];

  /// Gizli katman ağırlıkları, 8 × 13 (her satır bir gizli nöron).
  static const List<List<double>> w1 = [
    [0.138211, -0.032285, 0.291345, 0.418695, -0.039357, -0.096051, 0.447875, 0.154578, -0.054385, 0.236761, -0.108264, 0.011604, 0.189861],
    [-0.550437, -0.558073, -0.276796, -0.221633, 0.04974, -0.23306, -0.266637, 0.475529, -0.103634, -0.026896, -0.452927, -0.272947, -0.240794],
    [-0.250453, 0.122006, 0.039019, -0.015054, -0.024172, 0.421082, -0.017829, -0.519559, 0.411699, -0.089959, 0.198047, -0.390252, -0.14343],
    [-0.072048, 0.267244, 0.278572, -0.108475, -0.075864, -0.449426, -0.166717, -0.302633, 0.424326, 0.344518, -0.209824, 0.343758, 0.148182],
    [-0.180773, 0.167081, 0.248046, 0.255181, -0.253373, -0.04694, 0.070821, 0.285278, -0.138343, -0.063339, -0.301973, -0.363672, 0.183198],
    [0.329027, -0.032087, 0.397284, 0.144025, -0.102625, 0.094907, 0.48949, -0.078384, 0.545076, -0.571096, 0.276369, 0.27468, 0.081938],
    [-0.128328, -0.603189, -0.230072, -0.052438, 0.185866, -0.229237, -0.178947, 0.018116, 0.010074, -0.039717, -0.300703, -0.051229, -0.329456],
    [0.209636, -0.220285, -0.28813, -0.120144, -0.608615, 0.233223, 0.098343, 0.160256, -0.067821, -0.471576, -0.073298, -0.434321, -0.333793],
  ];
  static const List<double> b1 = [0.040988, 0.073834, -0.092691, 0.328772, -0.005404, 0.095574, -0.000304, 0.397666];
  static const List<double> w2 = [0.311919, -0.571481, 0.241183, 0.679559, -0.151152, 0.413002, -0.562046, -0.889794];
  static const double b2 = 0.466814;

  static const int inputCount = 13;
  static const int hiddenCount = 8;

  static ForwardResult forward(List<double> x) {
    assert(x.length == inputCount);
    final z = List<double>.generate(inputCount, (i) => (x[i] - mu[i]) / sigma[i]);
    final h = List<double>.filled(hiddenCount, 0);
    final a = List<double>.filled(hiddenCount, 0);
    final contrib = List<double>.filled(hiddenCount, 0);
    var logit = b2;
    for (var i = 0; i < hiddenCount; i++) {
      var s = b1[i];
      for (var j = 0; j < inputCount; j++) {
        s += w1[i][j] * z[j];
      }
      h[i] = s;
      a[i] = math.max(0, s);
      contrib[i] = w2[i] * a[i];
      logit += contrib[i];
    }
    final p = 1 / (1 + math.exp(-logit));
    return ForwardResult(z: z, hidden: h, activation: a, contribution: contrib, logit: logit, probability: p);
  }
}

class ForwardResult {
  const ForwardResult({
    required this.z,
    required this.hidden,
    required this.activation,
    required this.contribution,
    required this.logit,
    required this.probability,
  });

  final List<double> z;
  final List<double> hidden;
  final List<double> activation;
  final List<double> contribution;
  final double logit;
  final double probability;

  int get activeCount => activation.where((v) => v > 0).length;

  /// Gizli nöron [i] üzerinde W1[i][j]·z[j] katkıları.
  List<double> inputEffects(int i) =>
      List<double>.generate(MlpModel.inputCount, (j) => MlpModel.w1[i][j] * z[j]);
}
