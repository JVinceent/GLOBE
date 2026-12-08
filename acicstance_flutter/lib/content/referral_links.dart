import 'package:flutter/foundation.dart';

const referralInviteRoute = '/r/:code';

Uri? referralWebBase() {
  const configured = String.fromEnvironment('REFERRAL_WEB_URL');
  final base = configured.isNotEmpty ? Uri.tryParse(configured) : (kIsWeb ? Uri.base : null);
  if (base == null || !{'http', 'https'}.contains(base.scheme) || base.host.isEmpty || base.userInfo.isNotEmpty) {
    return null;
  }
  if (configured.isEmpty && {'localhost', '127.0.0.1', '::1'}.contains(base.host)) return null;
  return base;
}

Uri referralInviteLink(Uri base, String code) => Uri(
  scheme: base.scheme,
  host: base.host,
  port: base.hasPort ? base.port : null,
  path: base.path.isEmpty ? '/' : base.path,
  fragment: '/r/${Uri.encodeComponent(code)}',
);
