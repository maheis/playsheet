import 'package:flutter_test/flutter_test.dart';

import 'package:playsheet/src/models.dart';

void main() {
  test('Wizard is registered and uses the correct round counts', () {
    expect(gameBlocks.where((block) => block.id == 'wizard'), isNotEmpty);
    expect(wizardRoundCountForPlayerCount(3), 20);
    expect(wizardRoundCountForPlayerCount(4), 15);
    expect(wizardRoundCountForPlayerCount(5), 12);
    expect(wizardRoundCountForPlayerCount(6), 10);
  });
}
