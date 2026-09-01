import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/fixtures/fixtures.dart';
import '../state/toast_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/back_button.dart';
import '../widgets/screen.dart';
import '../widgets/service_card.dart';
import 'home/icons.dart';
import 'printing/print_settings_card.dart';
import 'printing/print_total_card.dart';
import 'printing/upload_button.dart';

final _printingService = services.firstWhere((s) => s.id == 'printing');
final _random = Random();

/// Phase 11 — Free Printing.
///
/// Ports INDEX.HTML's `#printingView` (~line 1333) end to end: the photo
/// hero (reusing [ServiceCard]'s hero variant exactly like the source, still
/// the documented missing-photo gradient fallback — see `service_card.dart`),
/// local file selection, the print settings editor (paper/color/quality/
/// arrangement/pages/copies), the live-updating total (`updatePrintTotal()`,
/// ~line 2259, ported verbatim), and submit, via acicstance-app's
/// `app/screens/Printing.tsx`. Front-end only throughout — file selection,
/// price/points math, and "sending to print" are all local/simulated; there
/// is no backend printing service (Migration.md Phase 11's explicit "not
/// backend printing" rule).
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

  @override
  Widget build(BuildContext context) {
    // Ports `updatePrintTotal()` (~line 2259 of INDEX.HTML) verbatim: unit
    // price floors at ₱0.50 no matter how many negative modifiers (Draft +
    // Black & White) stack on top of the cheapest paper.
    final unit = max(
      0.5,
      paperTypes[_state.paperIdx].rate + qualities[_state.qualityIdx].add + colorTypes[_state.colorIdx].add,
    );
    final total = unit * _state.copies;
    final points = (total * 10).round();

    return Screen(
      scroll: true,
      bottom: false,
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ServiceCard(
            service: _printingService,
            icon: serviceIcon('printing'),
            variant: ServiceCardVariant.hero,
            topOverlay: AppBackButton(onPressed: widget.onBack, semanticLabel: 'Back to Home'),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl).copyWith(top: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, block) in <Widget>[
                  UploadButton(fileName: _fileName, onPressed: _pickFile),
                  PrintSettingsCard(state: _state, onChanged: (s) => setState(() => _state = s)),
                  PrintTotalCard(total: total, points: points),
                  AppButton(label: 'Submit print request', onPressed: _submit),
                ].indexed) ...[
                  if (i > 0) SizedBox(height: AppSpacing.lg),
                  block,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
