import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/content/service_styles.dart';
import 'package:acicstance_flutter/data/fixture_data/services.dart';

/// The fixture services and the app-side style map describe the same look;
/// this catches the two drifting apart.
void main() {
  test('every fixture service has a matching style', () {
    for (final s in services) {
      final style = serviceStyles[s.id];
      expect(style, isNotNull, reason: s.id);
      expect(style!.route, s.route, reason: '${s.id} route');
      expect(style.iconGrad, s.iconGrad, reason: '${s.id} iconGrad');
      expect(style.gradLight, s.gradLight, reason: '${s.id} gradLight');
      expect(style.gradDark, s.gradDark, reason: '${s.id} gradDark');
      expect(style.imageAsset, s.imageAsset, reason: '${s.id} imageAsset');
    }
  });

  test('an unknown service id gets the default look and no destination', () {
    final s = styledService(id: 'brandNew', name: 'New', description: 'd');
    expect(s.route, isNull);
    expect(s.iconGrad, defaultServiceStyle.iconGrad);
  });
}
