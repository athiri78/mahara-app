import 'package:flutter_test/flutter_test.dart';
import 'package:mahara/catalog.dart';

void main() {
  test('les annonces discriminatoires sont détectées', () {
    expect(isDiscriminatory('Cherche maçon, hommes uniquement'), isTrue);
    expect(isDiscriminatory('Cherche maçon confirmé'), isFalse);
  });

  test('neuf secteurs et douze régions', () {
    expect(kSectors.length, 9);
    expect(kRegions.length, 12);
  });
}
