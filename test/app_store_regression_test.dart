import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lokalni_vodic/app_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Stari statusi se preberejo s stabilno kodo', () {
    final primeri = {
      'Čaka na potrditev': StatusRezervacije.caka,
      'Potrjena': StatusRezervacije.potrjena,
      'Zavrnjena': StatusRezervacije.zavrnjena,
      'Preklicana': StatusRezervacije.preklicana,
    };

    for (final primer in primeri.entries) {
      expect(StatusRezervacije.izZapisa(primer.key), primer.value);

      expect(StatusRezervacije.izZapisa(primer.value.koda), primer.value);
    }
  });

  test('Neobstoječa rezervacija vrne razumljivo napako', () async {
    final store = await AppStore.open();

    await expectLater(store.preklici('ni-je'), throwsA(isA<Exception>()));

    await expectLater(store.odloci('ni-je', true), throwsA(isA<Exception>()));
  });

  test('Vodnik prevzame samo izbrano vzorčno turo', () async {
    final store = await AppStore.open();

    await store.registracija(
      ime: 'Prvi vodnik',
      email: 'prvi@example.com',
      geslo: 'geslo123',
      vloga: 'Vodnik',
    );

    final id = store.trenutniUporabnik!.id;

    expect(store.ture.every((t) => t.vodnikId == 'demo'), isTrue);

    final izbrana = store.ture.first.id;
    await store.prevzemiVzorenoTuro(izbrana);

    expect(store.najdiTuro(izbrana)!.vodnikId, id);
    expect(store.ture.where((t) => t.vodnikId == 'demo'), isNotEmpty);

    await store.odjava();

    await store.registracija(
      ime: 'Drugi vodnik',
      email: 'drugi@example.com',
      geslo: 'geslo123',
      vloga: 'Vodnik',
    );

    await expectLater(
      store.prevzemiVzorenoTuro(izbrana),
      throwsA(isA<Exception>()),
    );
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('Neuspešno shranjevanje povrne stanje v pomnilniku', () async {
    SharedPreferences.setMockInitialValues({
      'lokalni_vodic_v1': jsonEncode({
        'uporabniki': [
          {
            'id': 'u',
            'ime': 'Test',
            'email': 'test@example.com',
            'vloga': 'Turist',
            'salt': '',
            'hash': '',
          },
        ],
        'ture': [],
        'rezervacije': [],
        'ocene': [],
        'trenutniId': 'u',
      }),
    });

    final store = await AppStore.open(zapis: (_, _) async => false);

    await expectLater(store.odjava(), throwsA(isA<Exception>()));

    expect(store.trenutniUporabnik?.id, 'u');
  });
}
