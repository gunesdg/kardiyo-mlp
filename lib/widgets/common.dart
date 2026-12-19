import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../model/clinical_fields.dart';
import '../theme.dart';

/// Kenarlıklı yüzey kutusu.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.borderWidth = 1,
    this.color,
    this.radius = 20,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final double borderWidth;
  final Color? color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? p.border, width: borderWidth),
      ),
      child: child,
    );
  }
}

/// Bölüm başlığı.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.size = 21, this.padding = const EdgeInsets.fromLTRB(4, 20, 4, 8)});
  final String text;
  final double size;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w700, fontSize: size, color: Palette.of(context).ink),
        ),
      ),
    );
  }
}

/// Büyük, seçilebilir düğme (radyo düğmesi gibi davranır).
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.sublabel,
    this.alignStart = false,
    this.showDot = true,
    this.minHeight = 52,
  });

  final String label;
  final String? sublabel;
  final bool selected;
  final VoidCallback onTap;
  final bool alignStart;
  final bool showDot;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final fg = selected ? p.selectedFg : p.ink;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: selected ? p.selectedBg : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? p.selectedBg : p.idleBorder, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: alignStart ? MainAxisAlignment.start : MainAxisAlignment.center,
                children: [
                  if (showDot) ...[
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: selected ? p.selectedFg : p.muted, width: 2),
                      ),
                      child: selected
                          ? Center(
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(shape: BoxShape.circle, color: p.selectedFg),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: alignStart ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                      children: [
                        Text(
                          label,
                          textAlign: alignStart ? TextAlign.start : TextAlign.center,
                          style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700, height: 1.2),
                        ),
                        if (sublabel != null)
                          Text(sublabel!, style: TextStyle(color: fg, fontSize: 13, height: 1.2)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Seçenek grubu: yatay (eşit genişlik) veya dikey liste.
class ChoiceGroup extends StatelessWidget {
  const ChoiceGroup({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelect,
    this.vertical = false,
    this.sublabels,
    this.showDot = true,
  });

  final List<String> labels;
  final List<String>? sublabels;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;
  final bool vertical;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      for (var i = 0; i < labels.length; i++)
        ChoiceTile(
          label: labels[i],
          sublabel: sublabels?[i],
          selected: selectedIndex == i,
          alignStart: vertical,
          showDot: showDot,
          onTap: () => onSelect(i),
        ),
    ];
    if (vertical) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            tiles[i],
          ],
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(child: tiles[i]),
          ],
        ],
      ),
    );
  }
}

/// −/+ düğmeli sayı girişi. Ortadaki değere dokununca klavyeyle yazılabilir.
class NumberStepper extends StatelessWidget {
  const NumberStepper({super.key, required this.field, required this.value, required this.onChanged});

  final ClinicalField field;
  final double? value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final l = L.of(context);
    final label = field.label(l.en);

    Widget roundButton({required String text, required String semantics, required bool filled, required VoidCallback onTap}) {
      return Semantics(
        button: true,
        label: semantics,
        excludeSemantics: true,
        child: Material(
          color: filled ? p.selectedBg : p.surface,
          shape: CircleBorder(side: BorderSide(color: p.selectedBg, width: 2)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: SizedBox(
              width: 56,
              height: 56,
              child: Center(
                child: Text(text,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: filled ? p.selectedFg : p.selectedBg)),
              ),
            ),
          ),
        ),
      );
    }

    void step(int dir) {
      final v = value;
      onChanged(v == null ? field.start : v + dir * field.step);
    }

    return Row(
      children: [
        roundButton(text: '−', semantics: l.t('$label azalt', 'Decrease $label'), filled: false, onTap: () => step(-1)),
        const SizedBox(width: 10),
        Expanded(
          child: Semantics(
            button: true,
            label: l.t('$label: ${value == null ? 'girilmedi' : field.format(value!, false)} ${field.unit(false)}. Yazmak için dokunun.',
                '$label: ${value == null ? 'not entered' : field.format(value!, true)} ${field.unit(true)}. Tap to type.'),
            excludeSemantics: true,
            child: Material(
              color: p.surfaceAlt,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () async {
                  final v = await showDialog<double>(
                    context: context,
                    builder: (_) => _NumberDialog(field: field, initial: value, en: l.en),
                  );
                  if (v != null) onChanged(v);
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Center(
                    child: value == null
                        ? Text(l.t('Değer girin', 'Enter value'),
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: p.pending))
                        : Text.rich(
                            TextSpan(children: [
                              TextSpan(
                                text: field.format(value!, l.en),
                                style: TextStyle(fontFamily: displayFont, fontSize: 28, fontWeight: FontWeight.w700, color: p.ink),
                              ),
                              TextSpan(text: '  ${field.unit(l.en)}', style: TextStyle(fontSize: 15, color: p.muted)),
                            ]),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        roundButton(text: '+', semantics: l.t('$label artır', 'Increase $label'), filled: true, onTap: () => step(1)),
      ],
    );
  }
}

class _NumberDialog extends StatefulWidget {
  const _NumberDialog({required this.field, required this.initial, required this.en});
  final ClinicalField field;
  final double? initial;
  final bool en;

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final TextEditingController _c;
  String? _error;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.initial == null ? '' : widget.field.format(widget.initial!, widget.en));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _submit() {
    final f = widget.field;
    final l = L(widget.en);
    final v = double.tryParse(_c.text.trim().replaceAll(',', '.'));
    if (v == null) {
      setState(() => _error = l.t('Bir sayı yazın.', 'Type a number.'));
      return;
    }
    if (v < f.min || v > f.max) {
      setState(() => _error = l.t('${l.num(f.min, f.decimals)} ile ${l.num(f.max, f.decimals)} arasında olmalı.',
          'Must be between ${l.num(f.min, f.decimals)} and ${l.num(f.max, f.decimals)}.'));
      return;
    }
    Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.field;
    final l = L(widget.en);
    final p = Palette.of(context);
    return AlertDialog(
      backgroundColor: p.surface,
      title: Text(f.label(widget.en), style: TextStyle(fontFamily: displayFont, fontWeight: FontWeight.w700, color: p.ink)),
      content: TextField(
        controller: _c,
        autofocus: true,
        keyboardType: TextInputType.numberWithOptions(decimal: f.decimals > 0),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
        style: TextStyle(fontSize: 24, color: p.ink),
        decoration: InputDecoration(
          suffixText: f.unit(widget.en),
          errorText: _error,
          helperText: l.t('${l.num(f.min, f.decimals)} – ${l.num(f.max, f.decimals)} arası',
              '${l.num(f.min, f.decimals)} – ${l.num(f.max, f.decimals)}'),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.t('Vazgeç', 'Cancel'))),
        FilledButton(onPressed: _submit, child: Text(l.t('Kaydet', 'Save'))),
      ],
    );
  }
}

/// Yatay ilerleme çubuğu, isteğe bağlı eşik işaretiyle.
class ScaleBar extends StatelessWidget {
  const ScaleBar({super.key, required this.value, required this.color, this.marker, this.height = 14});
  final double value;
  final Color color;
  final double? marker;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      return SizedBox(
        height: height + 12,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 6,
              height: height,
              child: Container(decoration: BoxDecoration(color: p.border, borderRadius: BorderRadius.circular(height / 2))),
            ),
            Positioned(
              left: 0,
              top: 6,
              height: height,
              width: (w * value.clamp(0.0, 1.0)).toDouble(),
              child: Container(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(height / 2))),
            ),
            if (marker != null)
              Positioned(
                left: (w * marker!) - 1.5,
                top: 0,
                bottom: 0,
                width: 3,
                child: Container(decoration: BoxDecoration(color: p.ink, borderRadius: BorderRadius.circular(2))),
              ),
          ],
        ),
      );
    });
  }
}

/// Kenar boşluklu numaralı rozet.
class NumberBadge extends StatelessWidget {
  const NumberBadge(this.n, {super.key, this.color, this.size = 30});
  final int n;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color ?? p.selectedBg),
        child: Text('$n', style: TextStyle(color: p.selectedFg, fontSize: 14, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
