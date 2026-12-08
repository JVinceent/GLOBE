import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/request_repository.dart';
import '../../models/models.dart';
import '../../state/auth_store.dart';
import '../../widgets/app_dialog.dart';

/// Sends an item request (B4) — shared by the School Supplies, Hygiene and
/// Reviewer Hub carts and the Inventory Borrow / Request button.
///
/// Confirms the selected items before sending. The cart clears on success.
Future<bool> submitItemRequest(
  BuildContext context,
  List<ItemRequestLine> lines, {
  required String successMessage,
}) async {
  // Guests browse only (BACKEND.md D3).
  if (context.read<AuthStore>().currentUser?.guest ?? false) {
    await showAppMessage(
      context,
      title: 'Sign in to request items',
      description: 'Use your student account to send this request.',
    );
    return false;
  }
  final items = lines.map((line) => '${line.qty} × ${line.name}').join('\n');
  if (!await confirmAppAction(
    context,
    title: 'Send this request?',
    description: items,
    actionLabel: 'Send request',
  ) || !context.mounted) {
    return false;
  }
  try {
    await context.read<RequestRepository>().submitItems(lines);
    if (context.mounted) {
      await showAppMessage(context, title: 'Request sent', description: successMessage, actionLabel: 'Done');
    }
    return true;
  } on RequestException catch (e) {
    if (e.failure == RequestFailure.unknown) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, library: 'item requests'));
    }
    if (context.mounted) {
      await showAppMessage(context, title: 'Couldn’t send your request', description: e.message);
    }
    return false;
  }
}
