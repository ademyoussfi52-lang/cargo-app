import 'package:cargo/features/trajets/position.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('chaque problème de position a son message', () {
    final messages = ProblemePosition.values.map(messagePosition).toList();

    expect(messages.toSet(), hasLength(ProblemePosition.values.length));
    expect(messages.every((m) => m.isNotEmpty), isTrue);
    expect(
      messagePosition(ProblemePosition.refuseeDefinitivement),
      contains('réglages'),
    );
  });
}
