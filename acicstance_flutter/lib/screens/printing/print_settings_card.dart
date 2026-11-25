import 'package:flutter/material.dart';
import '../../models/printing.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/icon_button.dart';
import '../../widgets/stepper.dart';
import 'paper_preview.dart';
import 'tile_grid.dart';

/// Plain-data snapshot of the print settings editor's state, ported from
/// acicstance-app's `PrintState` (`app/screens/printing/PrintSettingsCard.tsx`).
/// Owned by [PrintingScreen] and passed down; every field mirrors the
/// source's `printState` object (~line 2172 of INDEX.HTML) exactly.
class PrintState {
  const PrintState({
    this.paperIdx = 0,
    this.colorIdx = 0,
    this.qualityIdx = 2, // High Quality — matches the source's default.
    this.arrangeIdx = 0,
    this.pagesIdx = 0,
    this.customPages = '',
    this.copies = 1,
  });

  final int paperIdx;
  final int colorIdx;
  final int qualityIdx;
  final int arrangeIdx;
  final int pagesIdx;
  final String customPages;
  final int copies;

  PrintState copyWith({
    int? paperIdx,
    int? colorIdx,
    int? qualityIdx,
    int? arrangeIdx,
    int? pagesIdx,
    String? customPages,
    int? copies,
  }) {
    return PrintState(
      paperIdx: paperIdx ?? this.paperIdx,
      colorIdx: colorIdx ?? this.colorIdx,
      qualityIdx: qualityIdx ?? this.qualityIdx,
      arrangeIdx: arrangeIdx ?? this.arrangeIdx,
      pagesIdx: pagesIdx ?? this.pagesIdx,
      customPages: customPages ?? this.customPages,
      copies: copies ?? this.copies,
    );
  }
}

/// Ports `.print-settings-card` (~line 1354 of INDEX.HTML) — the whole
/// print-settings editor: a compact summary by default, or the full set of
/// option tile grids when expanded via the pencil toggle, via
/// acicstance-app's `app/screens/printing/PrintSettingsCard.tsx`. Mirrors
/// the source's "two mutually-exclusive states... the pencil toggles either
/// way; Save Settings only ever closes" comment (~line 2246) exactly.
class PrintSettingsCard extends StatefulWidget {
  const PrintSettingsCard({super.key, required this.options, required this.state, required this.onChanged});

  /// Selectable options and their prices (from CatalogRepository).
  final PrintOptions options;

  final PrintState state;
  final ValueChanged<PrintState> onChanged;

  @override
  State<PrintSettingsCard> createState() => _PrintSettingsCardState();
}

class _PrintSettingsCardState extends State<PrintSettingsCard> {
  bool _editing = false;
  late final TextEditingController _customPagesController;
  final _customPagesFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _customPagesController = TextEditingController(text: widget.state.customPages);
  }

  @override
  void didUpdateWidget(covariant PrintSettingsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Mirrors the source's `justSwitchedToCustom` effect (~line 2216):
    // autofocus the custom-pages field the moment pagesIdx transitions to 1.
    if (widget.state.pagesIdx == 1 && oldWidget.state.pagesIdx != 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _customPagesFocus.requestFocus();
      });
    }
    if (widget.state.customPages != _customPagesController.text) {
      _customPagesController.text = widget.state.customPages;
    }
  }

  @override
  void dispose() {
    _customPagesController.dispose();
    _customPagesFocus.dispose();
    super.dispose();
  }

  void _setOpen(bool open) => setState(() => _editing = open);

  void _change(PrintState Function(PrintState) patch) => widget.onChanged(patch(widget.state));

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.of(context);
    final colors = theme.colors;
    final state = widget.state;

    final pagesValue = state.pagesIdx == 1
        ? (state.customPages.trim().isEmpty ? 'Custom Pages' : state.customPages.trim())
        : 'All Pages';
    final summaryRows = <(String, String)>[
      ('Paper type', widget.options.paperTypes[state.paperIdx].name),
      ('Color type', widget.options.colorTypes[state.colorIdx].name),
      ('Print quality', widget.options.qualities[state.qualityIdx].name),
      ('Page arrangement', widget.options.arrangements[state.arrangeIdx].name),
      ('Pages to print', pagesValue),
      ('Copies', '${state.copies}'),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PRINT SETTINGS',
                style: AppFont.interBold(fontSize: AppFontSize.base, color: colors.textTertiary).copyWith(letterSpacing: 1),
              ),
              AppIconButton(
                shape: AppIconButtonShape.tile,
                size: 30,
                active: _editing,
                semanticLabel: 'Edit print settings',
                onPressed: () => _setOpen(!_editing),
                child: Icon(Icons.edit_outlined, size: 15, color: _editing ? Colors.white : colors.blueLight),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_editing ? _buildSummary(colors, summaryRows) : _buildEditor(theme, state),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(ThemeColors colors, List<(String, String)> rows) {
    return Padding(
      padding: EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        children: [
          for (final (i, row) in rows.indexed)
            Container(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
              decoration: i < rows.length - 1
                  ? BoxDecoration(border: Border(bottom: BorderSide(color: colors.border)))
                  : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(row.$1, style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textTertiary)),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      row.$2,
                      textAlign: TextAlign.right,
                      style: AppFont.interRegular(fontSize: AppFontSize.base, color: colors.textPrimary)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEditor(AppTheme theme, PrintState state) {
    final colors = theme.colors;

    Widget label(String text) => Text(
          text.toUpperCase(),
          style: AppFont.interBold(fontSize: 10.5, color: colors.textTertiary).copyWith(letterSpacing: 1),
        );

    return Padding(
      padding: EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, block) in <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label('Paper type'),
                SizedBox(height: AppSpacing.sm),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PaperPreview(label: widget.options.paperTypes[state.paperIdx].size),
                      SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: TileGrid(
                          options: widget.options.paperTypes,
                          selectedIndex: state.paperIdx,
                          onSelect: (i) => _change((s) => s.copyWith(paperIdx: i)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label('Color type'),
                SizedBox(height: AppSpacing.sm),
                TileGrid(
                  options: widget.options.colorTypes,
                  selectedIndex: state.colorIdx,
                  onSelect: (i) => _change((s) => s.copyWith(colorIdx: i)),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label('Print quality'),
                SizedBox(height: AppSpacing.sm),
                TileGrid(
                  options: widget.options.qualities,
                  selectedIndex: state.qualityIdx,
                  onSelect: (i) => _change((s) => s.copyWith(qualityIdx: i)),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label('Page arrangement'),
                SizedBox(height: AppSpacing.sm),
                TileGrid(
                  options: widget.options.arrangements,
                  selectedIndex: state.arrangeIdx,
                  onSelect: (i) => _change((s) => s.copyWith(arrangeIdx: i)),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label('Pages to print'),
                SizedBox(height: AppSpacing.sm),
                TileGrid(
                  options: widget.options.pagesOptions,
                  selectedIndex: state.pagesIdx,
                  onSelect: (i) => _change((s) => s.copyWith(pagesIdx: i)),
                ),
                if (state.pagesIdx == 1) ...[
                  SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _customPagesController,
                    focusNode: _customPagesFocus,
                    onChanged: (v) => _change((s) => s.copyWith(customPages: v)),
                    style: AppFont.interRegular(fontSize: 13, color: colors.textPrimary),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'e.g. 1-3, 5, 8-10',
                      hintStyle: AppFont.interRegular(fontSize: 13, color: colors.textTertiary),
                      filled: true,
                      fillColor: colors.surface2,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: colors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: colors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: colors.borderFocus),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                label('Copies'),
                AppStepper(
                  value: state.copies,
                  min: 1,
                  max: 50,
                  onChanged: (n) => _change((s) => s.copyWith(copies: n)),
                ),
              ],
            ),
            AppButton(label: 'Save Settings', onPressed: () => _setOpen(false)),
          ].indexed) ...[
            if (i > 0) SizedBox(height: AppSpacing.xl),
            block,
          ],
        ],
      ),
    );
  }
}
