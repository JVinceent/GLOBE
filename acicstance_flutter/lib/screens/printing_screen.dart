import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/repositories/catalog_repository.dart';
import '../models/printing.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/back_button.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/service_hero.dart';
import 'home/icons.dart';
import 'printing/print_settings_card.dart';
import 'printing/print_total_card.dart';
import 'printing/upload_button.dart';

final _random = Random();

/// Phase 11 — Free Printing.
///
/// Ports INDEX.HTML's `#printingView` (~line 1333) end to end: the photo
/// hero (reusing [ServiceCard]'s hero variant exactly like the source, still
/// the documented missing-photo gradient fallback — see `service_card.dart`),
/// local file selection, the print settings editor (paper/color/quality/
/// arrangement/pages/copies), the live-updating total (`updatePrintTotal()`,
/// ~line 2259, ported verbatim), and submit, via acicstance-app's
/// `app/screens/Printing.tsx`. Options and prices come from
/// [CatalogRepository]; the total here is a PREVIEW only — from BACKEND.md
/// B3 the server recomputes it on submit (CLAUDE.md rule 3). Upload and
/// "sending to print" are still simulated until B3.
class PrintingScreen extends StatefulWidget {
  const PrintingScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<PrintingScreen> createState() => _PrintingScreenState();
}

class _PrintingScreenState extends State<PrintingScreen> {
  PrintState _state = const PrintState();
  String? _fileName;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png', 'gif', 'webp'],
    );
    if (result == null || result.files.isEmpty) return;
    setState(() => _fileName = result.files.single.name);
  }

  void _submit() {
    final toastStore = context.read<ToastStore>();
    if (_fileName == null) {
      toastStore.show('Select a file to print first.', ToastType.error);
      return;
    }
    final ticket = '#24-${1000 + _random.nextInt(9000)}';
    toastStore.show('Sent to print — ticket $ticket.', ToastType.success);
    widget.onBack();
    // Ports the submit handler's reset scope exactly (~line 2298-2302 of
    // INDEX.HTML): only the file selection is cleared — paper/color/
    // quality/arrangement/pages/copies are untouched there too. (They reset
    // to defaults anyway on next visit here, same as every other screen in
    // this migration, simply because the route is popped — not because of
    // anything this handler does.)
    setState(() => _fileName = null);
  }

  /// Ports `updatePrintTotal()` (~line 2259 of INDEX.HTML) verbatim: unit
  /// price floors at ₱0.50 no matter how many negative modifiers (Draft +
  /// Black & White) stack on top of the cheapest paper. Points rule is
  /// pending BACKEND.md D8.
  static ({double total, int points}) _quote(PrintOptions o, PrintState s) {
    final unit = max(0.5, o.paperTypes[s.paperIdx].rate + o.qualities[s.qualityIdx].add + o.colorTypes[s.colorIdx].add);
    final total = unit * s.copies;
    return (total: total, points: (total * 10).round());
  }

  @override
  Widget build(BuildContext context) {
    return Screen(
      scroll: true,
      bottom: false,
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ServiceHero(
            serviceId: 'printing',
            icon: serviceIcon('printing'),
            backButton: AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Home'),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.sm),
            child: LoadBuilder<PrintOptions>(
              load: context.read<CatalogRepository>().printOptions,
              builder: (context, options) {
                final quote = _quote(options, _state);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, block) in <Widget>[
                      UploadButton(fileName: _fileName, onPressed: _pickFile),
                      PrintSettingsCard(
                        options: options,
                        state: _state,
                        onChanged: (s) => setState(() => _state = s),
                      ),
                      PrintTotalCard(total: quote.total, points: quote.points),
                      AppButton(label: 'Submit print request', onPressed: _submit),
                    ].indexed) ...[
                      if (i > 0) SizedBox(height: AppSpacing.lg),
                      block,
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
