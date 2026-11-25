import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/request_repository.dart';
import '../../models/models.dart';
import '../../state/auth_store.dart';
import '../../state/toast_store.dart';

/// Sends an item request (B4) — shared by the School Supplies, Hygiene and
/// Reviewer Hub carts and the Inventory Borrow / Request button.
///
/// Shows [successMessage] (the prototype's own copy) when the server accepts
/// it, or the failure's copy when it doesn't (e.g. "Sorry — Extra Bag just ran
/// out"). Returns whether it was sent, so a cart only clears on success.
Future<bool> submitItemRequest(
  BuildContext context,
  List<ItemRequestLine> lines, {
  required String successMessage,
}) async {
  final toastStore = context.read<ToastStore>();
  // Guests browse only (BACKEND.md D3).
  if (context.read<AuthStore>().currentUser?.guest ?? false) {
    toastStore.show('Sign in with your student account to request items.', ToastType.error);
    return false;
  }
  try {
    await context.read<RequestRepository>().submitItems(lines);
    toastStore.show(successMessage, ToastType.success);
    return true;
  } on RequestException catch (e) {
    toastStore.show(e.message, ToastType.error);
    if (e.failure == RequestFailure.unknown) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, library: 'item requests'));
    }
    return false;
  }
}
