import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:quiz_master/domain/models/presentation_style.dart';
import 'package:quiz_master/l10n/generated/app_localizations.dart';
import 'package:quiz_master/presentations/apps/app_theme.dart';
import 'package:quiz_master/presentations/apps/presentation_theme.dart';

class PresentationStyleEditor extends StatefulWidget {
  const PresentationStyleEditor({
    super.key,
    required this.presentationStyle,
    required this.onChanged,
    this.enabled = true,
  });

  final PresentationStyle presentationStyle;
  final ValueChanged<PresentationStyle> onChanged;
  final bool enabled;

  @override
  State<PresentationStyleEditor> createState() =>
      _PresentationStyleEditorState();
}

class _PresentationStyleEditorState extends State<PresentationStyleEditor> {
  late PresentationStyle _style = widget.presentationStyle;
  int _previewMode = 0;

  @override
  void didUpdateWidget(covariant PresentationStyleEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.presentationStyle != widget.presentationStyle) {
      _style = widget.presentationStyle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final previewTheme = PresentationTheme.fromStyle(
      _style,
      ColorScheme.fromSeed(
        seedColor: Color(_style.seedColorValue),
        brightness: brightness,
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.presentationAppearance,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.presentationAppearanceDescription,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            _buildPreview(context, l10n),
            const SizedBox(height: 12),
            DropdownButton<int>(
              key: const ValueKey('presentationPresetDropdown'),
              value: null,
              isExpanded: true,
              hint: Text(l10n.applyPresentationPreset),
              items: [
                DropdownMenuItem(
                  value: 0,
                  child: Text(l10n.presentationPresetDefault),
                ),
                DropdownMenuItem(
                  value: 1,
                  child: Text(l10n.presentationPresetClassic),
                ),
                DropdownMenuItem(
                  value: 2,
                  child: Text(l10n.presentationPresetHighContrast),
                ),
              ],
              onChanged: widget.enabled
                  ? (value) {
                      if (value != null) _applyPreset(value);
                    }
                  : null,
            ),
            const Divider(height: 24),
            ExpansionTile(
              key: const ValueKey('presentationColorsSection'),
              title: Text(l10n.presentationColors),
              initiallyExpanded: true,
              children: [
                _colorTile(
                  context,
                  label: l10n.presentationSeedColor,
                  color: Color(_style.seedColorValue),
                  hasOverride: true,
                  onColorSelected: (color) => _submit(
                    _style.copyWith(
                      seedColorValue:
                          color?.toARGB32() ??
                          PresentationStyle.defaultSeedColorValue,
                    ),
                  ),
                ),
                _colorTile(
                  context,
                  label: l10n.presentationBackgroundColor,
                  color: previewTheme.backgroundColor,
                  hasOverride: _style.backgroundColorValue != null,
                  onColorSelected: (color) => _submit(
                    _style.copyWith(
                      backgroundColorValue: color?.toARGB32(),
                      clearBackgroundColor: color == null,
                    ),
                  ),
                ),
                _colorTile(
                  context,
                  label: l10n.presentationCardColor,
                  color: previewTheme.cardColor,
                  hasOverride: _style.cardColorValue != null,
                  onColorSelected: (color) => _submit(
                    _style.copyWith(
                      cardColorValue: color?.toARGB32(),
                      clearCardColor: color == null,
                    ),
                  ),
                ),
                _colorTile(
                  context,
                  label: l10n.presentationCardTextColor,
                  color: previewTheme.cardTextColor,
                  hasOverride: _style.cardTextColorValue != null,
                  onColorSelected: (color) => _submit(
                    _style.copyWith(
                      cardTextColorValue: color?.toARGB32(),
                      clearCardTextColor: color == null,
                    ),
                  ),
                ),
                _colorTile(
                  context,
                  label: l10n.presentationCardBorderColor,
                  color: previewTheme.cardBorderColor,
                  hasOverride: _style.cardBorderColorValue != null,
                  onColorSelected: (color) => _submit(
                    _style.copyWith(
                      cardBorderColorValue: color?.toARGB32(),
                      clearCardBorderColor: color == null,
                    ),
                  ),
                ),
                _colorTile(
                  context,
                  label: l10n.presentationTextColor,
                  color: previewTheme.textColor,
                  hasOverride: _style.textColorValue != null,
                  onColorSelected: (color) => _submit(
                    _style.copyWith(
                      textColorValue: color?.toARGB32(),
                      clearTextColor: color == null,
                    ),
                  ),
                ),
                _colorTile(
                  context,
                  label: l10n.presentationSecondaryTextColor,
                  color: previewTheme.secondaryTextColor,
                  hasOverride: _style.secondaryTextColorValue != null,
                  onColorSelected: (color) => _submit(
                    _style.copyWith(
                      secondaryTextColorValue: color?.toARGB32(),
                      clearSecondaryTextColor: color == null,
                    ),
                  ),
                ),
                _colorTile(
                  context,
                  label: l10n.presentationAccentColor,
                  color: previewTheme.accentColor,
                  hasOverride: _style.accentColorValue != null,
                  onColorSelected: (color) => _submit(
                    _style.copyWith(
                      accentColorValue: color?.toARGB32(),
                      clearAccentColor: color == null,
                    ),
                  ),
                ),
                _colorTile(
                  context,
                  label: l10n.presentationEasyStatusColor,
                  color: previewTheme.easyStatusColor,
                  hasOverride: _style.easyStatusColorValue != null,
                  onColorSelected: (color) => _submit(
                    _style.copyWith(
                      easyStatusColorValue: color?.toARGB32(),
                      clearEasyStatusColor: color == null,
                    ),
                  ),
                ),
                _colorTile(
                  context,
                  label: l10n.presentationHardStatusColor,
                  color: previewTheme.hardStatusColor,
                  hasOverride: _style.hardStatusColorValue != null,
                  onColorSelected: (color) => _submit(
                    _style.copyWith(
                      hardStatusColorValue: color?.toARGB32(),
                      clearHardStatusColor: color == null,
                    ),
                  ),
                ),
                _colorTile(
                  context,
                  label: l10n.presentationCompletedStatusColor,
                  color: previewTheme.completedStatusColor,
                  hasOverride: _style.completedStatusColorValue != null,
                  onColorSelected: (color) => _submit(
                    _style.copyWith(
                      completedStatusColorValue: color?.toARGB32(),
                      clearCompletedStatusColor: color == null,
                    ),
                  ),
                ),
              ],
            ),
            ExpansionTile(
              key: const ValueKey('presentationTypographySection'),
              title: Text(l10n.presentationTypography),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: DropdownButtonFormField<PresentationFontFamily>(
                    key: const ValueKey('presentationFontFamilyDropdown'),
                    initialValue: _style.fontFamily,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.presentationFontFamily,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: PresentationFontFamily.system,
                        child: Text(l10n.presentationFontSystem),
                      ),
                      DropdownMenuItem(
                        value: PresentationFontFamily.serif,
                        child: Text(l10n.presentationFontSerif),
                      ),
                      DropdownMenuItem(
                        value: PresentationFontFamily.monospace,
                        child: Text(l10n.presentationFontMonospace),
                      ),
                    ],
                    onChanged: widget.enabled
                        ? (value) {
                            if (value != null) {
                              _submit(_style.copyWith(fontFamily: value));
                            }
                          }
                        : null,
                  ),
                ),
                _scaleSlider(
                  label: l10n.presentationTitleScale,
                  value: _style.titleScale,
                  onChanged: (value) =>
                      _updateDraft(_style.copyWith(titleScale: value)),
                  onChangeEnd: widget.enabled ? (_) => _saveDraft() : null,
                ),
                _scaleSlider(
                  label: l10n.presentationTopicTitleScale,
                  value: _style.topicTitleScale,
                  onChanged: (value) =>
                      _updateDraft(_style.copyWith(topicTitleScale: value)),
                  onChangeEnd: widget.enabled ? (_) => _saveDraft() : null,
                ),
                _scaleSlider(
                  key: const ValueKey('presentationQuestionScaleSlider'),
                  label: l10n.presentationQuestionScale,
                  value: _style.questionScale,
                  onChanged: (value) =>
                      _updateDraft(_style.copyWith(questionScale: value)),
                  onChangeEnd: widget.enabled ? (_) => _saveDraft() : null,
                ),
                _scaleSlider(
                  label: l10n.presentationScoreScale,
                  value: _style.scoreScale,
                  onChanged: (value) =>
                      _updateDraft(_style.copyWith(scoreScale: value)),
                  onChangeEnd: widget.enabled ? (_) => _saveDraft() : null,
                ),
              ],
            ),
            ExpansionTile(
              key: const ValueKey('presentationCardsSection'),
              title: Text(l10n.presentationCardsAndLayout),
              children: [
                _scaleSlider(
                  label: l10n.presentationCardCornerRadius,
                  value: _style.cardCornerRadius,
                  min: 0,
                  max: 32,
                  divisions: 16,
                  suffix: ' px',
                  onChanged: (value) =>
                      _updateDraft(_style.copyWith(cardCornerRadius: value)),
                  onChangeEnd: widget.enabled ? (_) => _saveDraft() : null,
                ),
                _scaleSlider(
                  label: l10n.presentationCardElevation,
                  value: _style.cardElevation,
                  min: 0,
                  max: 12,
                  divisions: 12,
                  suffix: ' px',
                  onChanged: (value) =>
                      _updateDraft(_style.copyWith(cardElevation: value)),
                  onChangeEnd: widget.enabled ? (_) => _saveDraft() : null,
                ),
                _scaleSlider(
                  label: l10n.presentationCardPadding,
                  value: _style.cardPadding,
                  min: 8,
                  max: 40,
                  divisions: 16,
                  suffix: ' px',
                  onChanged: (value) =>
                      _updateDraft(_style.copyWith(cardPadding: value)),
                  onChangeEnd: widget.enabled ? (_) => _saveDraft() : null,
                ),
                _scaleSlider(
                  label: l10n.presentationLayoutSpacing,
                  value: _style.layoutSpacing,
                  min: 0.7,
                  max: 1.5,
                  divisions: 8,
                  suffix: '×',
                  onChanged: (value) =>
                      _updateDraft(_style.copyWith(layoutSpacing: value)),
                  onChangeEnd: widget.enabled ? (_) => _saveDraft() : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(BuildContext context, AppLocalizations l10n) {
    final brightness = Theme.of(context).brightness;
    final previewTheme = buildPresentationAppTheme(
      presentationStyle: _style,
      brightness: brightness,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.presentationStylePreview),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          key: const ValueKey('presentationPreviewMode'),
          segments: [
            ButtonSegment(
              value: 0,
              label: Text(l10n.presentationPreviewTopics),
            ),
            ButtonSegment(
              value: 1,
              label: Text(l10n.presentationPreviewQuestion),
            ),
            ButtonSegment(
              value: 2,
              label: Text(l10n.presentationPreviewWinners),
            ),
          ],
          selected: {_previewMode},
          showSelectedIcon: false,
          onSelectionChanged: widget.enabled
              ? (selected) => setState(() => _previewMode = selected.first)
              : null,
        ),
        const SizedBox(height: 8),
        Theme(
          data: previewTheme,
          child: Builder(
            builder: (previewContext) => Container(
              key: const ValueKey('presentationStylePreview'),
              height: 220,
              width: double.infinity,
              color: PresentationTheme.of(previewContext).backgroundColor,
              padding: EdgeInsets.all(
                PresentationTheme.of(previewContext).cardPadding / 2,
              ),
              child: _buildPreviewContent(previewContext, l10n),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewContent(BuildContext context, AppLocalizations l10n) {
    final theme = PresentationTheme.of(context);
    final cardDecoration = BoxDecoration(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(theme.cardCornerRadius),
      border: Border.all(color: theme.cardBorderColor),
      boxShadow: [
        BoxShadow(
          color: theme.shadowColor.withValues(alpha: 0.18),
          blurRadius: theme.cardElevation * 2,
          offset: Offset(0, theme.cardElevation / 2),
        ),
      ],
    );
    final cardPadding = EdgeInsets.all(theme.cardPadding);

    return switch (_previewMode) {
      0 => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            l10n.presentationPreviewQuizTitle,
            style: TextStyle(
              color: theme.accentColor,
              fontSize: 28 * theme.titleScale,
              fontWeight: FontWeight.bold,
              fontFamily: theme.fontFamily,
            ),
          ),
          SizedBox(height: 8 * theme.layoutSpacing),
          Container(
            decoration: cardDecoration,
            padding: cardPadding,
            child: Column(
              children: [
                Text(
                  l10n.presentationPreviewTopicTitle,
                  style: TextStyle(
                    color: theme.cardTextColor,
                    fontSize: 18 * theme.topicTitleScale,
                    fontWeight: FontWeight.bold,
                    fontFamily: theme.fontFamily,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8 * theme.layoutSpacing),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _statusBadge(
                      l10n.easy,
                      theme.easyStatusColor,
                      theme.easyStatusTextColor,
                    ),
                    SizedBox(width: 8 * theme.layoutSpacing),
                    _statusBadge(
                      l10n.hard,
                      theme.hardStatusColor,
                      theme.hardStatusTextColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      1 => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _statusBadge(
            '${l10n.presentationPreviewTopicTitle} · ${l10n.easy}',
            theme.easyStatusColor,
            theme.easyStatusTextColor,
          ),
          SizedBox(height: 16 * theme.layoutSpacing),
          Text(
            l10n.presentationPreviewQuestionText,
            style: TextStyle(
              color: theme.textColor,
              fontSize: 24 * theme.questionScale,
              fontWeight: FontWeight.w600,
              fontFamily: theme.fontFamily,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      _ => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.emoji_events,
            color: theme.accentColor,
            size: 44 * theme.titleScale,
          ),
          SizedBox(height: 8 * theme.layoutSpacing),
          Text(
            l10n.winner,
            style: TextStyle(
              color: theme.accentColor,
              fontSize: 26 * theme.titleScale,
              fontWeight: FontWeight.bold,
              fontFamily: theme.fontFamily,
            ),
          ),
          Text(
            l10n.presentationPreviewTeam,
            style: TextStyle(
              color: theme.textColor,
              fontSize: 20 * theme.scoreScale,
              fontWeight: FontWeight.w700,
              fontFamily: theme.fontFamily,
            ),
          ),
          Text(
            l10n.points(500),
            style: TextStyle(
              color: theme.accentColor,
              fontSize: 18 * theme.scoreScale,
              fontFamily: theme.fontFamily,
            ),
          ),
        ],
      ),
    };
  }

  Widget _statusBadge(String label, Color background, Color foreground) =>
      Container(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(_style.cardCornerRadius),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: 10 * _style.layoutSpacing,
          vertical: 4 * _style.layoutSpacing,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: foreground,
            fontSize: 14 * _style.scoreScale,
            fontWeight: FontWeight.bold,
            fontFamily: switch (_style.fontFamily) {
              PresentationFontFamily.system => null,
              PresentationFontFamily.serif => 'serif',
              PresentationFontFamily.monospace => 'monospace',
            },
          ),
        ),
      );

  Widget _colorTile(
    BuildContext context, {
    required String label,
    required Color color,
    required bool hasOverride,
    required ValueChanged<Color?> onColorSelected,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      key: ValueKey('presentationColorTile-$label'),
      dense: true,
      leading: CircleAvatar(
        radius: 14,
        backgroundColor: color,
        child: const Icon(Icons.palette, size: 14, color: Colors.white),
      ),
      title: Text(label),
      subtitle: Text(_hexColor(color.toARGB32())),
      trailing: Wrap(
        spacing: 4,
        children: [
          IconButton(
            key: ValueKey('presentationColorReset-$label'),
            tooltip: l10n.presentationRestoreColor,
            onPressed: !widget.enabled || !hasOverride
                ? null
                : () => onColorSelected(null),
            icon: const Icon(Icons.restart_alt),
          ),
          IconButton(
            key: ValueKey('presentationColorPicker-$label'),
            tooltip: label,
            onPressed: widget.enabled
                ? () async {
                    final selectedColor = await showDialog<Color>(
                      context: context,
                      builder: (context) => _PresentationColorPickerDialog(
                        initialColor: color,
                        title: label,
                      ),
                    );
                    if (selectedColor != null) {
                      onColorSelected(selectedColor);
                    }
                  }
                : null,
            icon: const Icon(Icons.colorize),
          ),
        ],
      ),
    );
  }

  Widget _scaleSlider({
    Key? key,
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
    required ValueChanged<double>? onChangeEnd,
    double min = 0.7,
    double max = 1.6,
    int divisions = 9,
    String suffix = '%',
  }) => Padding(
    key: key,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            Text(
              suffix == '%'
                  ? '${(value * 100).round()}%'
                  : '${value.toStringAsFixed(0)}$suffix',
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max).toDouble(),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: widget.enabled ? onChanged : null,
          onChangeEnd: widget.enabled ? onChangeEnd : null,
        ),
      ],
    ),
  );

  void _updateDraft(PresentationStyle style) {
    setState(() => _style = style);
  }

  void _saveDraft() => widget.onChanged(_style);

  void _submit(PresentationStyle style) {
    setState(() => _style = style);
    widget.onChanged(style);
  }

  void _applyPreset(int preset) {
    final style = switch (preset) {
      0 => const PresentationStyle(),
      1 => const PresentationStyle(
        seedColorValue: 0xFF375A7F,
        cardColorValue: 0xFFE6EEF7,
        cardBorderColorValue: 0xFF91A6BB,
        accentColorValue: 0xFF28527A,
        easyStatusColorValue: 0xFF2D6A4F,
        hardStatusColorValue: 0xFF9B2226,
        cardCornerRadius: 12,
        cardElevation: 3,
        cardPadding: 18,
        layoutSpacing: 1,
      ),
      _ => const PresentationStyle(
        seedColorValue: 0xFF111111,
        backgroundColorValue: 0xFF000000,
        cardColorValue: 0xFF1C1C1C,
        cardTextColorValue: 0xFFFFFFFF,
        cardBorderColorValue: 0xFFAAAAAA,
        textColorValue: 0xFFFFFFFF,
        secondaryTextColorValue: 0xFFE0E0E0,
        accentColorValue: 0xFFFFFF00,
        easyStatusColorValue: 0xFF007A3D,
        hardStatusColorValue: 0xFF8C1D18,
        completedStatusColorValue: 0xFF3B3B3B,
        cardCornerRadius: 8,
        cardElevation: 0,
        cardPadding: 20,
      ),
    };
    _submit(style);
  }

  static String _hexColor(int colorValue) =>
      '#${(colorValue & 0x00FFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

class _PresentationColorPickerDialog extends StatefulWidget {
  const _PresentationColorPickerDialog({
    required this.initialColor,
    required this.title,
  });

  final Color initialColor;
  final String title;

  @override
  State<_PresentationColorPickerDialog> createState() =>
      _PresentationColorPickerDialogState();
}

class _PresentationColorPickerDialogState
    extends State<_PresentationColorPickerDialog> {
  late Color _selectedColor = widget.initialColor;

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: ColorPicker(
      key: const ValueKey('presentationColorPicker'),
      pickerColor: _selectedColor,
      onColorChanged: (color) => setState(() => _selectedColor = color),
      colorPickerWidth: 320,
      pickerAreaHeightPercent: 0.55,
      paletteType: PaletteType.hsvWithHue,
      enableAlpha: false,
      displayThumbColor: true,
      hexInputBar: true,
      pickerAreaBorderRadius: BorderRadius.circular(8),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(AppLocalizations.of(context)!.cancel),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(_selectedColor),
        child: Text(AppLocalizations.of(context)!.save),
      ),
    ],
  );
}
