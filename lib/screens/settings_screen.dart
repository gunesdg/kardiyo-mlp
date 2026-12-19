import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).settings;
    final p = Palette.of(context);
    final l = L.of(context);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          SectionTitle(l.t('Ayarlar', 'Settings'), size: 28, padding: const EdgeInsets.fromLTRB(4, 4, 4, 12)),

          // Seçimlerin etkisini hemen gösteren önizleme.
          ExcludeSemantics(
            child: Panel(
              borderColor: p.ink,
              borderWidth: 2,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.t('Önizleme', 'Preview'), style: TextStyle(fontSize: 14, color: p.muted)),
                const SizedBox(height: 6),
                Text(l.t('İstirahat tansiyonu', 'Resting blood pressure'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.ink)),
                Text(l.t('Dinlenirken ölçülen büyük tansiyon', 'Systolic pressure at rest'),
                    style: TextStyle(fontSize: 15, color: p.muted)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Text('140', style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: 26, color: p.ink)),
                    Text('  mmHg', style: TextStyle(fontSize: 15, color: p.muted)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: p.riskBg, borderRadius: BorderRadius.circular(999)),
                      child: Text(l.pct(0.676, 1), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: p.risk)),
                    ),
                  ]),
                ),
              ]),
            ),
          ),

          SectionTitle(l.t('Görünüm', 'Appearance'), size: 18),
          ChoiceGroup(
            labels: [l.t('Açık', 'Light'), l.t('Koyu', 'Dark'), l.t('Sistem', 'System')],
            selectedIndex: [ThemeMode.light, ThemeMode.dark, ThemeMode.system].indexOf(s.themeMode),
            onSelect: (i) => s.setThemeMode([ThemeMode.light, ThemeMode.dark, ThemeMode.system][i]),
          ),

          SectionTitle(l.t('Yazı boyutu', 'Text size'), size: 18),
          ChoiceGroup(
            showDot: false,
            labels: const ['Aa', 'Aa', 'Aa'],
            sublabels: [l.t('Normal', 'Normal'), l.t('Büyük', 'Large'), l.t('Çok büyük', 'Extra large')],
            selectedIndex: s.textSize,
            onSelect: s.setTextSize,
          ),

          const SizedBox(height: 16),
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: s.highContrast,
                onChanged: s.setHighContrast,
                activeTrackColor: p.safe,
                title: Text(l.t('Yüksek kontrast', 'High contrast'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.ink)),
                subtitle: Text(l.t('Kenarlıklar ve yazılar koyulaşır', 'Darker borders and text'),
                    style: TextStyle(fontSize: 14, color: p.muted)),
              ),
              Divider(color: p.border, height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(l.t('Dil', 'Language'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: p.ink)),
                  const SizedBox(height: 8),
                  ChoiceGroup(
                    labels: const ['Türkçe', 'English'],
                    selectedIndex: s.english ? 1 : 0,
                    onSelect: (i) => s.setEnglish(i == 1),
                  ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l.t('Ayarlar bu cihazda saklanır. Telefonunuzun yazı boyutu ayarı da dikkate alınır.',
                  'Settings are stored on this device. Your phone\'s text size setting is also respected.'),
              style: TextStyle(fontSize: 14, height: 1.45, color: p.muted),
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle(l.t('Hakkında', 'About'), size: 18),
          Text(
            l.t(
                'Kardiyo MLP, Yapay Zekanın Matematiksel Temelleri dersi için UCI Heart Disease (Cleveland) verisiyle NumPy kullanılarak sıfırdan eğitilen 13-8-1 sinir ağını kullanır. Akademik bir projedir; tıbbi tanı yerine geçmez.\n\nYazı tipleri: Atkinson Hyperlegible Next ve Bricolage Grotesque (SIL Open Font License 1.1).',
                'Kardiyo MLP uses a 13-8-1 neural network trained from scratch with NumPy on the UCI Heart Disease (Cleveland) data for the Mathematical Foundations of AI course. It is an academic project, not a medical diagnosis.\n\nFonts: Atkinson Hyperlegible Next and Bricolage Grotesque (SIL Open Font License 1.1).'),
            style: TextStyle(fontSize: 14, height: 1.5, color: p.muted),
          ),
        ],
      ),
    );
  }
}
