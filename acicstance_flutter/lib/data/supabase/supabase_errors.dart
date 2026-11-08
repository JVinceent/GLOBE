import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../models/print_request.dart';

/// Maps PostgREST / Storage / network errors from request actions to a
/// [RequestException]. RPCs raise stable messages (migrations 0005, 0006); anything
/// unrecognised becomes [RequestFailure.unknown] with the original detail so
/// it still reaches Sentry.
RequestException toRequestException(Object e) {
  if (e is RequestException) return e;
  if (e is http.ClientException || e is sb.AuthRetryableFetchException) {
    return RequestException(RequestFailure.network, '$e');
  }
  if (e is sb.PostgrestException) {
    // DETAIL carries the item's name, for the toast.
    if (e.message == 'out_of_stock') return RequestException(RequestFailure.outOfStock, e.details as String?);
    final failure = switch (e.message) {
      'not_authenticated' => RequestFailure.notSignedIn,
      'invalid_print_option' || 'invalid_copies' => RequestFailure.invalidOptions,
      'invalid_page_range' => RequestFailure.invalidPageRange,
      'too_many_open_requests' => RequestFailure.tooManyOpenRequests,
      'invalid_items' || 'not_requestable' || 'not_reservable' => RequestFailure.invalidItems,
      'no_slots_available' => RequestFailure.noSlotsAvailable,
      'already_reserved' => RequestFailure.alreadyReserved,
      'cannot_demote_self' => RequestFailure.cannotDemoteSelf,
      _ when e.code == '23514' => RequestFailure.invalidStock, // a CHECK, e.g. available > total
      'not_cancellable' => RequestFailure.notCancellable,
      'request_not_found' => RequestFailure.notFound,
      'not_officer' => RequestFailure.notAllowed,
      _ when e.code == '42501' => RequestFailure.notAllowed,
      _ => RequestFailure.unknown,
    };
    return RequestException(failure, '${e.code}: ${e.message}');
  }
  if (e is sb.StorageException) {
    final failure = switch (e.statusCode) {
      '413' => RequestFailure.fileTooLarge,
      '415' => RequestFailure.fileTypeNotAllowed,
      '401' || '403' => RequestFailure.notSignedIn,
      _ when e.message.toLowerCase().contains('mime') => RequestFailure.fileTypeNotAllowed,
      _ when e.message.toLowerCase().contains('size') => RequestFailure.fileTooLarge,
      _ => RequestFailure.unknown,
    };
    return RequestException(failure, '${e.statusCode}: ${e.message}');
  }
  return RequestException(RequestFailure.unknown, '$e');
}

/// Runs [action], converting any failure with [toRequestException].
Future<T> guardRequest<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on Object catch (e) {
    throw toRequestException(e);
  }
}

/// A unique realtime channel name — two screens listening at once must not
/// share (and then tear down) one channel.
String uniqueChannel(String prefix) => '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_seq++}';
var _seq = 0;
