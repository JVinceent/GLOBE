import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/repositories/catalog_repository.dart';
import '../data/repositories/request_repository.dart';
import '../models/print_request.dart';
import '../models/printing.dart';
import '../state/auth_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_dialog.dart';
import '../widgets/back_button.dart';
import '../widgets/load_builder.dart';
import '../widgets/screen.dart';
import '../widgets/service_hero.dart';
import 'home/icons.dart';
import 'printing/print_settings_card.dart';
import 'printing/print_total_card.dart';
import 'printing/upload_button.dart';

/// Opens the device's file picker. Returns null when the user backs out.
/// Bytes are read up front so the same code uploads on web and mobile.
Future<PrintFile?> pickPrintFile() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png', 'gif', 'webp'],
    withData: true,
  );
  final file = result?.files.singleOrNull;
  final bytes = file?.bytes;
  if (file == null || bytes == null) return null;
  return PrintFile(name: file.name, bytes: bytes);
}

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
/// B3 the server recomputes it on submit (CLAUDE.md rule 3). Submit
/// uploads the file and returns the server's real ticket via
/// [RequestRepository.submitPrint].
class PrintingScreen extends StatefulWidget {
  const PrintingScreen({super.key, required this.onBack, this.pickFile = pickPrintFile});

  final VoidCallback onBack;

  /// Injectable so tests can "pick" a file without the platform picker.
  final Future<PrintFile?> Function() pickFile;

  @override
  State<PrintingScreen> createState() => _PrintingScreenState();
}

class _PrintingScreenState extends State<PrintingScreen> {
  PrintState _state = const PrintState();
  PrintFile? _file;
  bool _busy = false;

  Future<void> _pickFile() async {
    final file = await widget.pickFile();
    if (file == null || !mounted) return;
    if (file.size > maxPrintFileBytes) {
      await showAppMessage(
        context,
        title: 'File too large',
        description: const RequestException(RequestFailure.fileTooLarge).message,
      );
      return;
    }
    setState(() => _file = file);
  }

  Future<void> _submit(PrintOptions options) async {
    if (_busy) return;
    final file = _file;
    if (file == null) {
      await showAppMessage(context, title: 'Select a file', description: 'Choose the file you want to print.');
      return;
    }
    // Guests browse only (BACKEND.md D3).
    if (context.read<AuthStore>().currentUser?.guest ?? false) {
      await showAppMessage(context, title: 'Sign in to print', description: 'Use your student account to submit a print request.');
      return;
    }
    final customPages = _state.customPages.trim();
    if (_state.pagesIdx == 1 && customPages.isEmpty) {
      await showAppMessage(context, title: 'Enter a page range', description: 'Enter the pages to print, for example 1-3, 5.');
      return;
    }

    final submission = PrintSubmission(
      file: file,
      paper: options.paperTypes[_state.paperIdx].name,
      color: options.colorTypes[_state.colorIdx].name,
      quality: options.qualities[_state.qualityIdx].name,
      arrangement: options.arrangements[_state.arrangeIdx].name,
      pageRange: _state.pagesIdx == 1 ? customPages : null,
      copies: _state.copies,
    );
    setState(() => _busy = true);
    try {
      if (!await confirmAppAction(
        context,
        title: 'Send to print?',
        actionLabel: 'Send to print',
        description: 'Submit ${file.name} for printing with your selected settings.',
      ) || !mounted) {
        return;
      }
      final receipt = await context.read<RequestRepository>().submitPrint(submission);
      if (!mounted) return;
      await showAppMessage(
        context,
        title: 'Print request sent',
        actionLabel: 'Done',
        description: 'Ticket ${receipt.ticketNumber} · ₱${receipt.total.toStringAsFixed(2)}',
      );
      if (!mounted) return;
      // Only the file selection resets, like the source's submit handler
      // (~line 2298-2302 of INDEX.HTML); the route pops anyway.
      setState(() => _file = null);
      widget.onBack();
    } on RequestException catch (e) {
      if (e.failure == RequestFailure.unknown) {
        FlutterError.reportError(FlutterErrorDetails(exception: e, library: 'printing'));
      }
      if (mounted) await showAppMessage(context, title: 'Couldn’t send to print', description: e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The price preview. "or N aCICSt pts" is the same total expressed in
  /// points (10 pts = ₱1, as in the prototype) — what paying with points
  /// would cost, not what the student earns. Earning is a flat +5 when the
  /// job is completed (BACKEND.md D8).
  static ({double total, int points}) _quote(PrintOptions o, PrintState s) {
    final total = quotePrintTotal(
      paper: o.paperTypes[s.paperIdx],
      quality: o.qualities[s.qualityIdx],
      color: o.colorTypes[s.colorIdx],
      copies: s.copies,
    );
    return (total: total, points: (total * 10).round());
  }

  @override
  Widget build(BuildContext context) {
    return Screen(
      scroll: true,
      top: false,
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
                      UploadButton(fileName: _file?.name, onPressed: _pickFile),
                      PrintSettingsCard(
                        options: options,
                        state: _state,
                        onChanged: (s) => setState(() => _state = s),
                      ),
                      PrintTotalCard(total: quote.total, points: quote.points),
                      AppButton(
                        label: 'Submit print request',
                        loading: _busy,
                        onPressed: () => _submit(options),
                      ),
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
