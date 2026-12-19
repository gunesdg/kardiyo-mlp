import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n.dart';
import '../model/clinical_fields.dart';
import '../model/mlp_model.dart';
import '../theme.dart';
import '../widgets/common.dart';

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  int _selected = 0;
  bool _autoPicked = false;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final patient = scope.patient;
    final p = Palette.of(context);
    final l = L.of(context);

    return ListenableBuilder(
      listenable: patient,
      builder: (context, _) {
        final r = patient.result;
        if (r != null && !_autoPicked) {
          // İlk açılışta sonuca en çok katkı yapan nöronu seç.
          var best = 0;
          for (var i = 1; i < MlpModel.hiddenCount; i++) {
            if (r.contribution[i].abs() > r.contribution[best].abs()) best = i;
          }
          _selected = best;
          _autoPicked = true;
        }

        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              SectionTitle(l.t('Sinir ağının içi', 'Inside the network'), size: 28, padding: const EdgeInsets.fromLTRB(4, 4, 4, 4)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  l.t('Girdiğiniz hasta için 13 → 8 → 1 ağda sinyalin yolu. Bir gizli nörona dokunun.',
                      'How the signal travels through the 13 → 8 → 1 network for your patient. Tap a hidden neuron.'),
                  style: TextStyle(fontSize: 16, height: 1.4, color: p.muted),
                ),
              ),
              const SizedBox(height: 12),
              if (r == null) _EmptyState(patient: patient) else ..._content(context, r, patient.tau),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _content(BuildContext context, ForwardResult r, double tau) {
    final p = Palette.of(context);
    final l = L.of(context);
    final sel = _selected;
    final effects = r.inputEffects(sel);
    final order = List<int>.generate(MlpModel.inputCount, (j) => j)
      ..sort((a, b) => effects[b].abs().compareTo(effects[a].abs()));
    final top = order.take(3).toList();
    final maxEffect = top.isEmpty ? 1.0 : math.max(effects[top.first].abs(), 1e-9);
    final over = r.probability >= tau;

    Color signColor(double v) => v > 0 ? p.risk : (v < 0 ? p.safe : p.muted);

    Widget legendItem(Widget mark, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
          mark,
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 14, color: p.muted)),
        ]);

    Widget stat(String title, String value, String sub, Color color) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 13, color: p.muted)),
              Text(value, style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 20, color: color)),
              Text(sub, style: TextStyle(fontSize: 12, color: p.muted)),
            ]),
          ),
        );

    final names = [for (final f in ClinicalFields.all) f.label(l.en)];

    return [
      Wrap(spacing: 14, runSpacing: 6, children: [
        legendItem(Container(width: 22, height: 4, color: p.risk), l.t('Riski artırır', 'Raises risk')),
        legendItem(Container(width: 22, height: 4, color: p.safe), l.t('Koruyucu', 'Protective')),
        legendItem(Container(width: 22, height: 2, color: p.dead), l.t('ReLU ile sıfırlandı', 'Zeroed by ReLU')),
      ]),
      const SizedBox(height: 12),
      Semantics(
        label: l.t(
            'Ağ şeması: 13 girdi, 8 gizli nöron, 1 çıktı. ${r.activeCount} gizli nöron aktif. Çıktı olasılığı ${l.pct(r.probability, 1)}.',
            'Network diagram: 13 inputs, 8 hidden neurons, 1 output. ${r.activeCount} hidden neurons active. Output probability ${l.pct(r.probability, 1)}.'),
        child: Container(
          height: 440,
          decoration: BoxDecoration(
            color: p.paper,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(builder: (context, c) {
            final size = Size(c.maxWidth, c.maxHeight);
            final layout = _NetLayout(size);
            return GestureDetector(
              onTapUp: (d) {
                for (var i = 0; i < MlpModel.hiddenCount; i++) {
                  if ((d.localPosition - layout.hidden(i)).distance < 28) {
                    setState(() => _selected = i);
                    return;
                  }
                }
              },
              child: CustomPaint(
                size: size,
                painter: _NetworkPainter(
                  result: r,
                  selected: sel,
                  palette: p,
                  layout: layout,
                  shortNames: [for (final f in ClinicalFields.all) f.short(l.en)],
                  outputText: l.num(r.probability, 2),
                  outputColor: over ? p.risk : p.safe,
                  hiddenLabel: l.t('ReLU gizli', 'ReLU hidden'),
                  outputLabel: l.t('Sigmoid', 'Sigmoid'),
                  textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
                ),
              ),
            );
          }),
        ),
      ),
      const SizedBox(height: 10),
      Text(l.t('Nöron seçin', 'Choose a neuron'), style: TextStyle(fontSize: 14, color: p.muted)),
      const SizedBox(height: 6),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (var i = 0; i < MlpModel.hiddenCount; i++)
            SizedBox(
              width: 72,
              child: ChoiceTile(
                label: 'N${i + 1}',
                selected: i == sel,
                showDot: false,
                minHeight: 48,
                onTap: () => setState(() => _selected = i),
              ),
            ),
        ],
      ),
      const SizedBox(height: 14),
      Panel(
        borderColor: p.ink,
        borderWidth: 2,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: Text('${l.t('Nöron', 'Neuron')} N${sel + 1}',
                  style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 22, color: p.ink)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: r.activation[sel] > 0 ? p.selectedBg : p.surfaceAlt,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                r.activation[sel] > 0 ? l.t('Aktif', 'Active') : l.t('ReLU ile sıfırlandı', 'Zeroed by ReLU'),
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700, color: r.activation[sel] > 0 ? p.selectedFg : p.muted),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            stat(l.t('Ham toplam', 'Raw sum'), l.num(r.hidden[sel], 3), 'W₁·z + b₁', p.ink),
            const SizedBox(width: 8),
            stat(l.t('ReLU çıktısı', 'ReLU output'), l.num(r.activation[sel], 3), 'max(0, Σ)', p.ink),
            const SizedBox(width: 8),
            stat(l.t('Sonuca katkı', 'Effect'), l.signed(r.contribution[sel], 3), 'W₂ · a', signColor(r.contribution[sel])),
          ]),
          const SizedBox(height: 14),
          Text(l.t('Bu nöronu en çok etkileyen bulgular', 'Findings that drive this neuron most'),
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink)),
          const SizedBox(height: 8),
          for (final j in top)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                SizedBox(width: 130, child: Text(names[j], style: TextStyle(fontSize: 15, color: p.ink))),
                Expanded(
                  child: ScaleBar(value: effects[j].abs() / maxEffect, color: signColor(effects[j]), height: 10),
                ),
                SizedBox(
                  width: 60,
                  child: Text(l.signed(effects[j], 2),
                      textAlign: TextAlign.end,
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: signColor(effects[j]))),
                ),
              ]),
            ),
          if (r.activation[sel] == 0)
            Text(
              l.t('Ham toplam negatif olduğu için ReLU bu nöronu 0 yaptı; sonuca katkısı yok.',
                  'The raw sum is negative, so ReLU set this neuron to 0; it adds nothing to the result.'),
              style: TextStyle(fontSize: 14, height: 1.4, color: p.muted),
            ),
        ]),
      ),
      SectionTitle(l.t('Hesap adım adım', 'Step-by-step calculation')),
      ..._steps(context, r, tau),
      SectionTitle(l.t('Z-skor tablosu', 'Z-score table')),
      _zTable(context, r),
    ];
  }

  List<Widget> _steps(BuildContext context, ForwardResult r, double tau) {
    final p = Palette.of(context);
    final l = L.of(context);
    final over = r.probability >= tau;
    final active = r.activeCount;
    final rows = [
      (l.t('Standartlaştırma', 'Standardisation'), l.t('Her bulgu z = (x − μ) / σ ile ölçeklendi.', 'Each finding is scaled with z = (x − μ) / σ.')),
      (
        l.t('Gizli katman', 'Hidden layer'),
        l.t('8 nöronun $active tanesi aktif; ${8 - active} nöron ReLU ile 0 oldu.',
            '$active of 8 neurons are active; ${8 - active} were set to 0 by ReLU.')
      ),
      ('Logit', 'b₂ + Σ W₂·a = ${l.num(r.logit, 3)}'),
      ('Sigmoid', 'ŷ = 1 / (1 + e^(−logit)) = ${l.num(r.probability, 4)}'),
      (
        l.t('Karar', 'Decision'),
        'ŷ = ${l.num(r.probability, 3)} ${over ? '≥' : '<'} τ = ${l.num(tau, 1)}  →  ${l.t('Sınıf', 'Class')} ${over ? 1 : 0}'
      ),
    ];
    return [
      for (var i = 0; i < rows.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Panel(
            radius: 16,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              NumberBadge(i + 1, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(rows[i].$1, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.ink)),
                  const SizedBox(height: 2),
                  Text(rows[i].$2, style: TextStyle(fontSize: 15, height: 1.4, color: p.muted)),
                ]),
              ),
            ]),
          ),
        ),
    ];
  }

  Widget _zTable(BuildContext context, ForwardResult r) {
    final p = Palette.of(context);
    final l = L.of(context);
    final patient = AppScope.of(context).patient;
    TextStyle head = TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.muted);
    Widget cell(String t, {bool left = false, TextStyle? style}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          child: Text(t, textAlign: left ? TextAlign.start : TextAlign.end, style: style ?? TextStyle(fontSize: 14, color: p.ink)),
        );
    return Panel(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Table(
        columnWidths: const {0: FlexColumnWidth(2.4), 1: FlexColumnWidth(1.3), 2: FlexColumnWidth(1.3), 3: FlexColumnWidth(1.1), 4: FlexColumnWidth(1.1)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(children: [
            cell(l.t('Bulgu', 'Finding'), left: true, style: head),
            cell(l.t('Değer', 'Value'), style: head),
            cell('μ', style: head),
            cell('σ', style: head),
            cell('z', style: head),
          ]),
          for (final f in ClinicalFields.all)
            TableRow(
              decoration: BoxDecoration(border: Border(top: BorderSide(color: p.border))),
              children: [
                cell(f.label(l.en), left: true),
                cell(l.num(patient.values[f.index]!, f.decimals)),
                cell(l.num(MlpModel.mu[f.index], 1), style: TextStyle(fontSize: 14, color: p.muted)),
                cell(l.num(MlpModel.sigma[f.index], 2), style: TextStyle(fontSize: 14, color: p.muted)),
                cell(l.num(r.z[f.index], 2),
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700, color: r.z[f.index] > 0 ? p.risk : p.safe)),
              ],
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.patient});
  final PatientState patient;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = L.of(context);
    return Panel(
      borderColor: p.pending,
      borderWidth: 2,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.t('Önce 13 bulguyu girin', 'Enter all 13 findings first'),
            style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 22, color: p.ink)),
        const SizedBox(height: 6),
        Text(
          l.t('Ağın içini görmek için Teşhis ekranındaki soruların hepsini cevaplayın (şu an ${patient.answered} / 13).',
              'Answer every question on the Diagnosis screen to see inside the network (now ${patient.answered} / 13).'),
          style: TextStyle(fontSize: 16, height: 1.4, color: p.muted),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton(
            onPressed: () => AppScope.of(context).tab.value = 0,
            child: Text(l.t('Teşhis ekranına git', 'Go to Diagnosis')),
          ),
          OutlinedButton(onPressed: patient.loadExample, child: Text(l.t('Örnek hastayı yükle', 'Load example patient'))),
        ]),
      ]),
    );
  }
}

class _NetLayout {
  _NetLayout(this.size);
  final Size size;

  Offset input(int j) => Offset(60, 18 + j * (size.height - 36) / 12);
  Offset hidden(int i) => Offset(size.width * 0.54, 30 + i * (size.height - 60) / 7);
  Offset get output => Offset(size.width - 44, size.height / 2);
}

class _NetworkPainter extends CustomPainter {
  _NetworkPainter({
    required this.result,
    required this.selected,
    required this.palette,
    required this.layout,
    required this.shortNames,
    required this.outputText,
    required this.outputColor,
    required this.hiddenLabel,
    required this.outputLabel,
    required this.textScaler,
  });

  final ForwardResult result;
  final int selected;
  final Palette palette;
  final _NetLayout layout;
  final List<String> shortNames;
  final String outputText;
  final Color outputColor;
  final String hiddenLabel;
  final String outputLabel;
  final TextScaler textScaler;

  void _text(Canvas c, String s, Offset at, TextStyle st, {TextAlign align = TextAlign.left, double maxWidth = 80}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: st),
      textDirection: TextDirection.ltr,
      textAlign: align,
      textScaler: textScaler,
      maxLines: 2,
    )..layout(maxWidth: maxWidth);
    double dx = at.dx;
    if (align == TextAlign.right) dx -= tp.width;
    if (align == TextAlign.center) dx -= tp.width / 2;
    tp.paint(c, Offset(dx, at.dy - tp.height / 2));
  }

  Paint _edgePaint(double value, bool dead, {bool highlight = false}) {
    final mag = value.abs();
    final color = dead ? palette.dead : (value > 0 ? palette.risk : palette.safe);
    final alpha = dead ? 90 : (70 + (mag * 185).clamp(0, 185)).round();
    return Paint()
      ..color = color.withAlpha(highlight ? 255 : alpha)
      ..strokeWidth = dead ? 1 : (1 + mag * 3).clamp(1.0, 5.0).toDouble() + (highlight ? 1 : 0)
      ..style = PaintingStyle.stroke;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final r = result;

    // Girdi → gizli bağlantılar.
    for (var i = 0; i < MlpModel.hiddenCount; i++) {
      final dead = r.activation[i] == 0;
      final effects = r.inputEffects(i);
      for (var j = 0; j < MlpModel.inputCount; j++) {
        canvas.drawLine(layout.input(j), layout.hidden(i), _edgePaint(effects[j], dead, highlight: i == selected && !dead));
      }
    }
    // Gizli → çıktı bağlantıları.
    for (var i = 0; i < MlpModel.hiddenCount; i++) {
      final dead = r.activation[i] == 0;
      canvas.drawLine(layout.hidden(i), layout.output, _edgePaint(r.contribution[i], dead, highlight: i == selected && !dead));
    }

    final labelStyle = TextStyle(fontFamily: 'Atkinson', fontSize: 12, fontWeight: FontWeight.w700, color: palette.muted);

    // Girdi düğümleri ve etiketleri.
    for (var j = 0; j < MlpModel.inputCount; j++) {
      final c = layout.input(j);
      final up = r.z[j] > 0;
      canvas.drawCircle(c, 8, Paint()..color = up ? palette.riskBg : palette.safeBg);
      canvas.drawCircle(
          c,
          8,
          Paint()
            ..color = up ? palette.risk : palette.safe
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
      _text(canvas, shortNames[j], Offset(c.dx - 14, c.dy), labelStyle, align: TextAlign.right, maxWidth: 46);
    }

    // Gizli nöronlar.
    for (var i = 0; i < MlpModel.hiddenCount; i++) {
      final c = layout.hidden(i);
      final live = r.activation[i] > 0;
      if (i == selected) {
        canvas.drawCircle(
            c,
            26,
            Paint()
              ..color = palette.pending
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3);
      }
      canvas.drawCircle(c, 20, Paint()..color = live ? palette.selectedBg : palette.surfaceAlt);
      canvas.drawCircle(
          c,
          20,
          Paint()
            ..color = live ? palette.selectedBg : palette.dead
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
      _text(canvas, 'N${i + 1}', c,
          TextStyle(fontFamily: 'Atkinson', fontSize: 13, fontWeight: FontWeight.w700, color: live ? palette.selectedFg : palette.muted),
          align: TextAlign.center, maxWidth: 40);
    }
    _text(canvas, hiddenLabel, Offset(layout.hidden(0).dx, size.height - 10), labelStyle, align: TextAlign.center, maxWidth: 110);

    // Çıktı düğümü.
    final o = layout.output;
    canvas.drawCircle(o, 30, Paint()..color = outputColor);
    _text(canvas, 'ŷ', Offset(o.dx, o.dy - 11), TextStyle(fontFamily: 'Atkinson', fontSize: 12, color: palette.bg),
        align: TextAlign.center, maxWidth: 50);
    _text(canvas, outputText, Offset(o.dx, o.dy + 6),
        TextStyle(fontFamily: displayFont, fontSize: 16, fontWeight: FontWeight.w800, color: palette.bg),
        align: TextAlign.center, maxWidth: 56);
    _text(canvas, outputLabel, Offset(o.dx, o.dy + 46), labelStyle, align: TextAlign.center, maxWidth: 80);
  }

  @override
  bool shouldRepaint(_NetworkPainter old) =>
      old.result != result || old.selected != selected || old.palette != palette || old.outputText != outputText;
}
