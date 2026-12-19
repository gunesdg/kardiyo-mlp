import 'package:flutter/material.dart';

import '../l10n.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Model Lab: tüm sayılar "Yapay Zeka Final Raporu"ndan alınmıştır.
class ModelLabScreen extends StatefulWidget {
  const ModelLabScreen({super.key});

  @override
  State<ModelLabScreen> createState() => _ModelLabScreenState();
}

class _ThresholdRow {
  const _ThresholdRow(this.tau, this.fn, this.fp, this.acc, this.prec, this.rec, this.f1);
  final double tau;
  final int fn;
  final int fp;
  final double acc;
  final double prec;
  final double rec;
  final double f1;
}

class _ModelLabScreenState extends State<ModelLabScreen> {
  bool _finalRun = true;
  int _tauIndex = 1;

  /// Raporda Şekil 21: Final model klinik eşik değer analizi (λ = 5,0, durma epoch'u 351).
  static const _thresholds = [
    _ThresholdRow(0.3, 2, 16, 70.00, 52.94, 90.00, 66.67),
    _ThresholdRow(0.5, 3, 8, 81.67, 68.00, 85.00, 75.56),
    _ThresholdRow(0.7, 7, 6, 78.33, 68.42, 65.00, 66.67),
  ];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = L.of(context);

    String pc(double v) => l.en ? '${l.num(v, 2)}%' : '%${l.num(v, 2)}';

    Widget bar(String title, double value, String? note, Color color) {
      // Ölçek %70–%90.
      final f = ((value - 70) / 20).clamp(0.0, 1.0).toDouble();
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Semantics(
          label: '$title: ${pc(value)}${note == null ? '' : ', $note'}',
          excludeSemantics: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink)),
            Row(children: [
              Expanded(child: ScaleBar(value: f, color: color, height: 18)),
              SizedBox(
                width: 84,
                child: Text(pc(value),
                    textAlign: TextAlign.end,
                    style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 18, color: color)),
              ),
            ]),
            if (note != null) Text(note, style: TextStyle(fontSize: 13, color: p.muted)),
          ]),
        ),
      );
    }

    Widget tile(String value, String label) => Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: p.border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 21, color: p.ink)),
            Text(label, style: TextStyle(fontSize: 14, height: 1.3, color: p.muted)),
          ]),
        );

    Widget source(String fig) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(l.t('Kaynak: final raporu, $fig.', 'Source: final report, $fig.'), style: TextStyle(fontSize: 13, color: p.muted)),
        );

    final t = _thresholds[_tauIndex];

    final steps = [
      (
        l.t('Veri temizliği', 'Data cleaning'),
        l.t('UCI Cleveland verisinde eksik değerli 6 kayıt atıldı (303 → 297). Hastalık derecesi 0 / 1 olarak ikiye indirildi.',
            'Six records with missing values were removed from UCI Cleveland (303 → 297). Disease severity was reduced to 0 / 1.')
      ),
      (
        l.t('Bölme ve standartlaştırma', 'Split and standardise'),
        l.t('%80 eğitim (237), %20 test (60). μ ve σ yalnızca eğitim verisinden hesaplandı.',
            '80% training (237), 20% test (60). μ and σ were computed from training data only.')
      ),
      (
        l.t('Ağı sıfırdan kurmak', 'Building the network from scratch'),
        l.t('NumPy ile 13 → 8 → 1 MLP; He ve Xavier başlatma, BCE kaybı, geri yayılım.',
            'A 13 → 8 → 1 MLP in NumPy; He and Xavier initialisation, BCE loss, backpropagation.')
      ),
      (
        l.t('Ezberlemeyi fark etmek', 'Spotting overfitting'),
        l.t('λ = 1,0 ile 1500 turluk ilk eğitimde test kaybı 200. turdan sonra yükseldi. Eğitim doğruluğu %89,45, test doğruluğu %78,33 kaldı.',
            'In the first 1500-epoch run with λ = 1.0 the test loss rose after epoch 200. Training accuracy was 89.45%, test accuracy 78.33%.')
      ),
      (
        l.t('Düzeltme ve doğrulama', 'Fix and validate'),
        l.t('Erken durdurma (351. epoch), λ taraması (5,0 seçildi) ve 5 katlı çapraz doğrulama: %83,48 ile kardiyolog ortalaması geçildi.',
            'Early stopping (epoch 351), λ search (5.0 chosen) and 5-fold cross-validation: 83.48% beat the cardiologist average.')
      ),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          SectionTitle('Model Lab', size: 28, padding: const EdgeInsets.fromLTRB(4, 4, 4, 4)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l.t('Modelin nasıl eğitildiği ve ne kadar başarılı olduğu. Tüm sayılar proje final raporundan.',
                  'How the model was trained and how well it performs. All numbers come from the project final report.'),
              style: TextStyle(fontSize: 16, height: 1.4, color: p.muted),
            ),
          ),
          SectionTitle(l.t('Doğruluk kıyaslaması', 'Accuracy comparison')),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              bar(l.t('5 katlı çapraz doğrulama ortalaması', '5-fold cross-validation mean'), 83.48,
                  l.t('± 3,52 · modelin asıl başarı ölçüsü', '± 3.52 · the main measure of success'), p.safe),
              bar(l.t('Uzman kardiyolog ortalaması', 'Cardiologist average'), 82.50,
                  l.t('± 2,50 · Detrano ve ark., 1989', '± 2.50 · Detrano et al., 1989'), p.ink),
              bar(l.t('Eğitim seti', 'Training set'), 86.08, null, p.muted),
              bar(l.t('Test seti (60 hasta)', 'Test set (60 patients)'), 81.67, null, p.muted),
              Text(l.t('Çubuklar %70 ile %90 arasını gösterir.', 'Bars show the range 70% to 90%.'),
                  style: TextStyle(fontSize: 13, color: p.muted)),
              source(l.t('Şekil 23', 'Figure 23')),
            ]),
          ),
          SectionTitle(l.t('Eğitim ayarları', 'Training settings')),
          LayoutBuilder(builder: (context, c) {
            final w = (c.maxWidth - 8) / 2;
            final tiles = [
              tile('297 / 303', l.t('eksiksiz hasta kaydı kullanıldı', 'complete patient records used')),
              tile('13 → 8 → 1', l.t('ReLU gizli katman, Sigmoid çıktı', 'ReLU hidden layer, sigmoid output')),
              tile('η = ${l.num(0.05, 2)}', l.t('öğrenme oranı, tam yığın gradyan inişi', 'learning rate, full-batch gradient descent')),
              tile('λ = ${l.num(5.0, 1)}', l.t('L2 katsayısı; taramada en düşük kayıp 0,3989', 'L2 coefficient; lowest search loss 0.3989')),
              tile(l.t('351. epoch', 'Epoch 351'), l.t('erken durdurmada en iyi ağırlıklar', 'best weights from early stopping')),
              tile('τ = ${l.num(0.5, 1)}', l.t('varsayılan eşik, en yüksek F1 skoru', 'default threshold, highest F1 score')),
            ];
            return Wrap(spacing: 8, runSpacing: 8, children: [for (final tl in tiles) SizedBox(width: w, child: tl)]);
          }),
          SectionTitle(l.t('Eğitim eğrileri', 'Training curves')),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ChoiceGroup(
                showDot: false,
                labels: [l.t('İlk deneme', 'First run'), l.t('Final model', 'Final model')],
                sublabels: [
                  l.t('λ = 1,0 · 1500 tur', 'λ = 1.0 · 1500 epochs'),
                  l.t('λ = 5,0 · erken durdurma', 'λ = 5.0 · early stopping'),
                ],
                selectedIndex: _finalRun ? 1 : 0,
                onSelect: (i) => setState(() => _finalRun = i == 1),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: ColoredBox(
                  color: Colors.white,
                  child: Image.asset(
                    _finalRun ? 'assets/figures/sekil20_erken_durdurma.png' : 'assets/figures/sekil19_ilk_egitim.png',
                    semanticLabel: _finalRun
                        ? l.t('Final eğitimin kayıp grafiği: λ = 5,0, erken durdurma. Test kaybı 351. epochta en düşük seviyede.',
                            'Final training loss chart: λ = 5.0, early stopping. Test loss is lowest at epoch 351.')
                        : l.t('İlk eğitimin kayıp grafiği: λ = 1,0, 1500 epoch. Eğitim kaybı düşerken test kaybı yaklaşık 200. epochtan sonra yükseliyor.',
                            'First training loss chart: λ = 1.0, 1500 epochs. Training loss falls while test loss rises after about epoch 200.'),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _finalRun
                    ? l.t('Test kaybı 50 tur boyunca anlamlı düşmeyince eğitim durdu ve en düşük test kaybının görüldüğü 351. epoch\'taki ağırlıklar geri yüklendi.',
                        'Training stopped when the test loss did not improve for 50 epochs, and the weights from epoch 351, with the lowest test loss, were restored.')
                    : l.t('1500 turun sonunda eğitim kaybı 0,266\'ya inerken test kaybı 0,727\'ye çıktı. Model eğitim verisini ezberlemeye başladı.',
                        'After 1500 epochs the training loss fell to 0.266 while the test loss rose to 0.727. The model had started to memorise the training data.'),
                style: TextStyle(fontSize: 15, height: 1.45, color: p.muted),
              ),
              source(_finalRun ? l.t('Şekil 20', 'Figure 20') : l.t('Şekil 18 ve 19', 'Figures 18 and 19')),
            ]),
          ),
          SectionTitle(l.t('Karar eşiği ne değiştirir?', 'What does the threshold change?')),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.t('60 hastalık test setinde (20\'si hasta) her eşiğin sonucu:', 'Results for each threshold on the 60-patient test set (20 with disease):'),
                  style: TextStyle(fontSize: 15, height: 1.4, color: p.muted)),
              const SizedBox(height: 10),
              ChoiceGroup(
                showDot: false,
                labels: [l.t('Tarama', 'Screening'), l.t('Dengeli', 'Balanced'), l.t('Kesin', 'Strict')],
                sublabels: [for (final r in _thresholds) 'τ = ${l.num(r.tau, 1)}'],
                selectedIndex: _tauIndex,
                onSelect: (i) => setState(() => _tauIndex = i),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: p.riskBg, borderRadius: BorderRadius.circular(12)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${t.fn}', style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 26, color: p.risk)),
                      Text(l.t('hasta kaçırıldı (FN)', 'patients missed (FN)'), style: TextStyle(fontSize: 14, color: p.ink)),
                    ]),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: p.warnBg, borderRadius: BorderRadius.circular(12)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${t.fp}', style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 26, color: p.warn)),
                      Text(l.t('yanlış alarm (FP)', 'false alarms (FP)'), style: TextStyle(fontSize: 14, color: p.ink)),
                    ]),
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              for (final m in [
                (l.t('Doğruluk', 'Accuracy'), t.acc),
                (l.t('Kesinlik', 'Precision'), t.prec),
                (l.t('Duyarlılık', 'Recall'), t.rec),
                (l.t('F1 skoru', 'F1 score'), t.f1),
              ])
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.border))),
                  child: Row(children: [
                    Expanded(child: Text(m.$1, style: TextStyle(fontSize: 16, color: p.ink))),
                    Text(pc(m.$2), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink)),
                  ]),
                ),
              source(l.t('Şekil 21 (λ = 5,0, durma epoch\'u 351)', 'Figure 21 (λ = 5.0, stopping epoch 351)')),
            ]),
          ),
          SectionTitle(l.t('Geliştirme süreci', 'How we built it')),
          for (var i = 0; i < steps.length; i++)
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SizedBox(
                  width: 36,
                  child: Column(children: [
                    NumberBadge(i + 1, size: 32, color: i == steps.length - 1 ? p.safe : null),
                    if (i < steps.length - 1) Expanded(child: Container(width: 2, color: p.border)),
                  ]),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16, top: 4),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(steps[i].$1, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.ink)),
                      const SizedBox(height: 2),
                      Text(steps[i].$2, style: TextStyle(fontSize: 15, height: 1.4, color: p.muted)),
                    ]),
                  ),
                ),
              ]),
            ),
        ],
      ),
    );
  }
}
