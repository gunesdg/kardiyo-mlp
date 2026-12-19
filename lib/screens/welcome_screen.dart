import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/ecg.dart';
import 'home_shell.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _open(BuildContext context, int tab) {
    AppScope.of(context).tab.value = tab;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HomeShell()));
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = L.of(context);

    Widget fact(String value, String label, Color color) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 22, color: color)),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: 13, height: 1.3, color: p.muted)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.bg,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // EKG kâğıdı üzerinde başlık şeridi.
            Container(
              decoration: BoxDecoration(color: p.paper, border: Border(bottom: BorderSide(color: p.grid))),
              child: CustomPaint(
                painter: EcgGridPainter(color: p.grid),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(Icons.favorite_border, color: p.risk, size: 24),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text('Kardiyo MLP',
                                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: p.ink)),
                            ),
                            IconButton.outlined(
                              tooltip: l.t('Ayarlar', 'Settings'),
                              onPressed: () => _open(context, 3),
                              style: IconButton.styleFrom(
                                backgroundColor: p.surface,
                                side: BorderSide(color: p.border),
                                minimumSize: const Size(48, 48),
                              ),
                              icon: Icon(Icons.settings_outlined, color: p.ink),
                            ),
                          ],
                        ),
                        AnimatedEcgTrace(color: p.trace, height: 140),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l.t('Kalbiniz için\n13 soruluk bir hesap', 'A 13-question\ncheck for your heart'),
                      style: TextStyle(
                          fontFamily: displayFont, fontWeight: FontWeight.w800, fontSize: 34, height: 1.08, color: p.ink),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l.t('Klinik bulgularınızı girin; sıfırdan yazdığımız sinir ağı kalp-damar hastalığı olasılığını anında hesaplasın.',
                        'Enter your clinical findings and our from-scratch neural network estimates the probability of heart disease instantly.'),
                    style: TextStyle(fontSize: 18, height: 1.45, color: p.muted),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      fact(l.en ? '83.5%' : '%83,5', l.t('5 katlı çapraz doğrulama', '5-fold cross-validation'), p.safe),
                      const SizedBox(width: 8),
                      fact('13-8-1', l.t('nöronlu ağ yapısı', 'neuron network'), p.ink),
                      const SizedBox(width: 8),
                      fact('297', l.t('hasta kaydıyla eğitildi', 'patient records'), p.ink),
                    ],
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 60,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.risk,
                        foregroundColor: p.bg,
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(fontFamily: 'Atkinson', fontSize: 19, fontWeight: FontWeight.w700),
                      ),
                      onPressed: () => _open(context, 0),
                      icon: const Icon(Icons.monitor_heart_outlined),
                      label: Text(l.t('Teşhise başla', 'Start diagnosis')),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 56,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.ink,
                        side: BorderSide(color: p.ink, width: 2),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(fontFamily: 'Atkinson', fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      onPressed: () => _open(context, 1),
                      child: Text(l.t('Sinir ağının içine bak', 'Look inside the network')),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l.t('Akademik bir ders projesidir, tıbbi tanı yerine geçmez.\nSonucu mutlaka bir hekimle değerlendirin.',
                        'An academic course project, not a medical diagnosis.\nAlways discuss results with a doctor.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, height: 1.45, color: p.muted),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.t('Yapay Zekanın Matematiksel Temelleri dersi\nAli Alper Ünsal, Ayça Engindeniz, Irmak Atay, Ecegüneş Dağ',
                        'Mathematical Foundations of AI course\nAli Alper Ünsal, Ayça Engindeniz, Irmak Atay, Ecegüneş Dağ'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, height: 1.45, color: p.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
