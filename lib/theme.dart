import 'package:flutter/material.dart';

/// Uygulamanın renk belirteçleri. Açık tema EKG kâğıdından, koyu tema
/// hasta monitöründen esinlenir.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.ink,
    required this.muted,
    required this.risk,
    required this.riskBg,
    required this.safe,
    required this.safeBg,
    required this.warn,
    required this.warnBg,
    required this.paper,
    required this.grid,
    required this.trace,
    required this.selectedBg,
    required this.selectedFg,
    required this.idleBorder,
    required this.dead,
    required this.pending,
  });

  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color ink;
  final Color muted;
  final Color risk;
  final Color riskBg;
  final Color safe;
  final Color safeBg;
  final Color warn;
  final Color warnBg;
  final Color paper;
  final Color grid;
  final Color trace;
  final Color selectedBg;
  final Color selectedFg;
  final Color idleBorder;

  /// ReLU ile sıfırlanan bağlantılar.
  final Color dead;

  /// Cevap bekleyen soru vurgusu.
  final Color pending;

  static const light = Palette(
    bg: Color(0xFFFFFBFA),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFFFF4F1),
    border: Color(0xFFE9DAD6),
    ink: Color(0xFF1B2236),
    muted: Color(0xFF4A5166),
    risk: Color(0xFFB3261E),
    riskBg: Color(0xFFFBE3DF),
    safe: Color(0xFF0B6E69),
    safeBg: Color(0xFFDDF1EE),
    warn: Color(0xFF7A4A00),
    warnBg: Color(0xFFFFF1D6),
    paper: Color(0xFFFFF4F1),
    grid: Color(0xFFF2D3CC),
    trace: Color(0xFFB3261E),
    selectedBg: Color(0xFF1B2236),
    selectedFg: Color(0xFFFFFFFF),
    idleBorder: Color(0xFFD9CBC7),
    dead: Color(0xFFB9B0AE),
    pending: Color(0xFF1B5FD1),
  );

  static const lightHigh = Palette(
    bg: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF4F4F4),
    border: Color(0xFF000000),
    ink: Color(0xFF000000),
    muted: Color(0xFF1B2236),
    risk: Color(0xFF8E1B14),
    riskBg: Color(0xFFFBE3DF),
    safe: Color(0xFF00504C),
    safeBg: Color(0xFFDDF1EE),
    warn: Color(0xFF5A3600),
    warnBg: Color(0xFFFFF1D6),
    paper: Color(0xFFFFFFFF),
    grid: Color(0xFFE0C2BB),
    trace: Color(0xFF8E1B14),
    selectedBg: Color(0xFF000000),
    selectedFg: Color(0xFFFFFFFF),
    idleBorder: Color(0xFF1B2236),
    dead: Color(0xFF6B6F7D),
    pending: Color(0xFF0B3FA0),
  );

  static const dark = Palette(
    bg: Color(0xFF0D1620),
    surface: Color(0xFF15222E),
    surfaceAlt: Color(0xFF0F1B26),
    border: Color(0xFF2A3E50),
    ink: Color(0xFFEAF1F6),
    muted: Color(0xFFA9BACA),
    risk: Color(0xFFFF8A80),
    riskBg: Color(0xFF3A1E22),
    safe: Color(0xFF5ED3C6),
    safeBg: Color(0xFF12332F),
    warn: Color(0xFFFFCC80),
    warnBg: Color(0xFF3A2E14),
    paper: Color(0xFF0A1219),
    grid: Color(0xFF13212C),
    trace: Color(0xFF3DDC97),
    selectedBg: Color(0xFFEAF1F6),
    selectedFg: Color(0xFF0D1620),
    idleBorder: Color(0xFF3A5266),
    dead: Color(0xFF4A5D6E),
    pending: Color(0xFF8AB4FF),
  );

  static const darkHigh = Palette(
    bg: Color(0xFF000000),
    surface: Color(0xFF0D1620),
    surfaceAlt: Color(0xFF000000),
    border: Color(0xFFFFFFFF),
    ink: Color(0xFFFFFFFF),
    muted: Color(0xFFE3EAF0),
    risk: Color(0xFFFFB4AB),
    riskBg: Color(0xFF4A1E22),
    safe: Color(0xFF7FF5E6),
    safeBg: Color(0xFF0E3A35),
    warn: Color(0xFFFFE0A8),
    warnBg: Color(0xFF3A2E14),
    paper: Color(0xFF000000),
    grid: Color(0xFF1E3140),
    trace: Color(0xFF5CFFB0),
    selectedBg: Color(0xFFFFFFFF),
    selectedFg: Color(0xFF000000),
    idleBorder: Color(0xFFE3EAF0),
    dead: Color(0xFF7A8C9C),
    pending: Color(0xFFA8C8FF),
  );

  static Palette of(BuildContext context) => Theme.of(context).extension<Palette>()!;

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) {
    if (other is! Palette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      bg: l(bg, other.bg),
      surface: l(surface, other.surface),
      surfaceAlt: l(surfaceAlt, other.surfaceAlt),
      border: l(border, other.border),
      ink: l(ink, other.ink),
      muted: l(muted, other.muted),
      risk: l(risk, other.risk),
      riskBg: l(riskBg, other.riskBg),
      safe: l(safe, other.safe),
      safeBg: l(safeBg, other.safeBg),
      warn: l(warn, other.warn),
      warnBg: l(warnBg, other.warnBg),
      paper: l(paper, other.paper),
      grid: l(grid, other.grid),
      trace: l(trace, other.trace),
      selectedBg: l(selectedBg, other.selectedBg),
      selectedFg: l(selectedFg, other.selectedFg),
      idleBorder: l(idleBorder, other.idleBorder),
      dead: l(dead, other.dead),
      pending: l(pending, other.pending),
    );
  }
}

/// Başlık ve büyük sayılar için yazı tipi.
const String displayFont = 'Bricolage';

ThemeData buildTheme({required bool dark, required bool highContrast}) {
  final p = dark ? (highContrast ? Palette.darkHigh : Palette.dark) : (highContrast ? Palette.lightHigh : Palette.light);
  final scheme = ColorScheme(
    brightness: dark ? Brightness.dark : Brightness.light,
    primary: p.ink,
    onPrimary: p.selectedFg,
    secondary: p.safe,
    onSecondary: p.bg,
    error: p.risk,
    onError: p.bg,
    surface: p.surface,
    onSurface: p.ink,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: dark ? Brightness.dark : Brightness.light,
    fontFamily: 'Atkinson',
    scaffoldBackgroundColor: p.bg,
    extensions: [p],
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink).copyWith(
          bodyLarge: TextStyle(fontFamily: 'Atkinson', fontSize: 17, height: 1.4, color: p.ink),
          bodyMedium: TextStyle(fontFamily: 'Atkinson', fontSize: 15, height: 1.4, color: p.ink),
        ),
    dividerColor: p.border,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
      indicatorColor: p.riskBg,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: 'Atkinson',
          fontSize: 13,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w400,
          color: s.contains(WidgetState.selected) ? p.risk : p.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(color: s.contains(WidgetState.selected) ? p.risk : p.muted),
      ),
    ),
  );
}
