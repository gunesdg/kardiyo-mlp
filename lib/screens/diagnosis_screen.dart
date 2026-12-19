import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n.dart';
import '../model/clinical_fields.dart';
import '../model/mlp_model.dart';
import '../theme.dart';
import '../widgets/common.dart';

class DiagnosisScreen extends StatefulWidget {
  const DiagnosisScreen({super.key});

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {
  final List<GlobalKey> _cardKeys = List.generate(MlpModel.inputCount, (_) => GlobalKey());

  void _goToNextUnanswered(PatientState patient) {
    final idx = patient.values.indexWhere((v) => v == null);
    if (idx < 0) return;
    final ctx = _cardKeys[idx].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 350), alignment: 0.1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final patient = scope.patient;
    final p = Palette.of(context);
    final l = L.of(context);

    return ListenableBuilder(
      listenable: patient,
      builder: (context, _) {
        var number = 0;
        final items = <Widget>[];
        for (final g in ClinicalFields.groups) {
          items.add(SectionTitle(g.title(l.en)));
          for (final f in g.fields) {
            number++;
            items.add(Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _QuestionCard(
                key: _cardKeys[f.index],
                number: number,
                field: f,
                value: patient.values[f.index],
                onChanged: (v) => patient.setValue(f.index, v),
              ),
            ));
          }
        }
        items.add(Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 24),
          child: Text(
            l.t('Olasılık her cevapta yeniden hesaplanır. Bu bir ders projesidir, tıbbi tanı yerine geçmez.',
                'The probability is recalculated with every answer. This is a course project, not a medical diagnosis.'),
            style: TextStyle(fontSize: 14, height: 1.45, color: p.muted),
          ),
        ));

        return SafeArea(
          bottom: false,
          child: Column(
            children: [
              _ResultHeader(patient: patient, onNext: () => _goToNextUnanswered(patient)),
              Expanded(
                // Tüm kartlar hep oluşturulsun ki "sıradaki soruya git" çalışsın.
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: items),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ResultHeader extends StatelessWidget {
  const _ResultHeader({required this.patient, required this.onNext});
  final PatientState patient;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = L.of(context);
    final r = patient.result;

    final topRow = Row(
      children: [
        IconButton(
          tooltip: l.t('Girişe dön', 'Back to start'),
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(Icons.arrow_back, color: p.ink),
        ),
        Expanded(
          child: Text(
            l.t('${patient.answered} / 13 bulgu girildi', '${patient.answered} / 13 findings entered'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.muted),
          ),
        ),
        PopupMenuButton<String>(
          tooltip: l.t('Diğer seçenekler', 'More options'),
          icon: Icon(Icons.more_vert, color: p.ink),
          onSelected: (v) {
            if (v == 'example') patient.loadExample();
            if (v == 'clear') patient.clear();
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'example', child: Text(l.t('Örnek hastayı yükle', 'Load example patient'))),
            PopupMenuItem(value: 'clear', child: Text(l.t('Tüm cevapları temizle', 'Clear all answers'))),
          ],
        ),
      ],
    );

    Widget card;
    if (r == null) {
      final left = MlpModel.inputCount - patient.answered;
      card = Panel(
        borderColor: p.pending,
        borderWidth: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.t('Sonuç için $left soru kaldı', '$left questions left for a result'),
              style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 22, color: p.ink),
            ),
            const SizedBox(height: 4),
            Text(
              l.t('13 bulgunun hepsi girildiğinde olasılık burada canlı olarak görünür.',
                  'Once all 13 findings are entered, the probability appears here live.'),
              style: TextStyle(fontSize: 15, height: 1.35, color: p.muted),
            ),
            const SizedBox(height: 8),
            ScaleBar(value: patient.answered / MlpModel.inputCount, color: p.pending, height: 10),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: onNext,
                  child: Text(l.t('Sıradaki soruya git', 'Go to next question')),
                ),
                if (patient.answered == 0)
                  TextButton(
                    onPressed: patient.loadExample,
                    child: Text(l.t('Örnek hastayı yükle', 'Load example patient')),
                  ),
              ],
            ),
          ],
        ),
      );
    } else {
      final over = r.probability >= patient.tau;
      final tone = over ? p.risk : p.safe;
      final toneBg = over ? p.riskBg : p.safeBg;
      final verdict = over ? l.t('Riskli (Sınıf 1)', 'At risk (class 1)') : l.t('Eşik altı (Sınıf 0)', 'Below threshold (class 0)');
      final sub = over ? l.t('Olasılık eşiği aştı', 'Probability is above the threshold') : l.t('Olasılık eşiğe ulaşmadı', 'Probability is below the threshold');
      card = Semantics(
        liveRegion: true,
        label: '${l.t('Hastalık olasılığı', 'Disease probability')} ${l.pct(r.probability, 1)}. $verdict. $sub.',
        child: Panel(
          borderColor: tone,
          borderWidth: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.t('Hastalık olasılığı', 'Disease probability'), style: TextStyle(fontSize: 15, color: p.muted)),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              l.pct(r.probability, 1),
                              style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w800, fontSize: 50, height: 1.05, color: tone),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(color: toneBg, borderRadius: BorderRadius.circular(999)),
                            child: Text(verdict, textAlign: TextAlign.end, style: TextStyle(color: tone, fontWeight: FontWeight.w700, fontSize: 15)),
                          ),
                          const SizedBox(height: 4),
                          Text(sub, textAlign: TextAlign.end, style: TextStyle(fontSize: 14, color: p.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              ExcludeSemantics(child: ScaleBar(value: r.probability, color: tone, marker: patient.tau)),
              ExcludeSemantics(
                child: Row(
                  children: [
                    Text(l.pct(0, 0), style: TextStyle(fontSize: 13, color: p.muted)),
                    Expanded(
                      child: Text('${l.t('eşik', 'threshold')} τ = ${l.num(patient.tau, 1)}',
                          textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: p.muted)),
                    ),
                    Text(l.pct(1, 0), style: TextStyle(fontSize: 13, color: p.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      color: p.paper,
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          topRow,
          Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: card),
          if (r != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Semantics(
                label: l.t('Karar eşiği', 'Decision threshold'),
                child: ChoiceGroup(
                  showDot: false,
                  labels: [l.t('Tarama', 'Screening'), l.t('Dengeli', 'Balanced'), l.t('Kesin', 'Strict')],
                  sublabels: ['τ = ${l.num(0.3, 1)}', 'τ = ${l.num(0.5, 1)}', 'τ = ${l.num(0.7, 1)}'],
                  selectedIndex: const [0.3, 0.5, 0.7].indexOf(patient.tau),
                  onSelect: (i) => patient.setTau(const [0.3, 0.5, 0.7][i]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({super.key, required this.number, required this.field, required this.value, required this.onChanged});
  final int number;
  final ClinicalField field;
  final double? value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = L.of(context);
    final pending = value == null;
    final help = field.help(l.en);

    Widget control;
    if (field.isChoice) {
      final idx = value == null ? null : field.options.indexWhere((o) => o.value == value);
      control = ChoiceGroup(
        vertical: field.vertical,
        labels: [for (final o in field.options) l.en ? o.en : o.tr],
        selectedIndex: idx,
        onSelect: (i) => onChanged(field.options[i].value),
      );
    } else {
      control = NumberStepper(field: field, value: value, onChanged: onChanged);
    }

    return Panel(
      borderColor: pending ? p.pending : p.border,
      borderWidth: pending ? 2 : 1,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NumberBadge(number, color: pending ? p.pending : p.selectedBg),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(field.label(l.en),
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.25, color: p.ink)),
                    ),
                    if (help.isNotEmpty)
                      Text(help, style: TextStyle(fontSize: 14, height: 1.35, color: p.muted)),
                  ],
                ),
              ),
              if (pending)
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), border: Border.all(color: p.pending)),
                  child: Text(l.t('Cevap bekliyor', 'Needs answer'),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.pending)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          control,
        ],
      ),
    );
  }
}
