import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/request_repository.dart';
import '../../models/print_request.dart';
import '../../state/toast_store.dart';
import '../../widgets/confirm_sheet.dart';

/// Confirms, then cancels one of the student's requests. Shared by the
/// Inbox's Active Request card and View Request. Returns true when the
/// request was cancelled; screens refresh from [RequestRepository.changes].
Future<bool> confirmAndCancelRequest(BuildContext context, String requestId) async {
  final repo = context.read<RequestRepository>();
  final toast = context.read<ToastStore>();
  final ok = await showConfirmSheet(
    context,
    title: 'Cancel this request?',
    message: 'You’ll lose your place in the queue. You can submit it again later.',
    confirmLabel: 'Cancel request',
  );
  if (!ok) return false;
  try {
    await repo.cancel(requestId);
    toast.show('Request cancelled.', ToastType.success);
    return true;
  } on RequestException catch (e) {
    toast.show(e.message, ToastType.error);
    if (e.failure == RequestFailure.unknown) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, library: 'requests'));
    }
    return false;
  }
}
