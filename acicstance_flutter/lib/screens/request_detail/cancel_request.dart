import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/request_repository.dart';
import '../../models/print_request.dart';
import '../../widgets/app_dialog.dart';

/// Confirms, then cancels one of the student's requests. Shared by the
/// Inbox's Active Request card and View Request. Returns true when the
/// request was cancelled; screens refresh from [RequestRepository.changes].
Future<bool> confirmAndCancelRequest(BuildContext context, String requestId) async {
  final repo = context.read<RequestRepository>();
  final ok = await confirmAppAction(
    context,
    title: 'Cancel this request?',
    description: 'You’ll lose your place in the queue. You can submit it again later.',
    actionLabel: 'Cancel request',
    cancelLabel: 'Keep request',
  );
  if (!ok || !context.mounted) return false;
  try {
    await repo.cancel(requestId);
    if (context.mounted) {
      await showAppMessage(
        context,
        title: 'Request cancelled',
        description: 'You can submit a new request when you’re ready.',
        actionLabel: 'Done',
      );
    }
    return true;
  } on RequestException catch (e) {
    if (e.failure == RequestFailure.unknown) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, library: 'requests'));
    }
    if (context.mounted) await showAppMessage(context, title: 'Couldn’t cancel the request', description: e.message);
    return false;
  }
}
