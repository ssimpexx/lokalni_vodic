import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lokalni_vodic/main.dart';

void main() {
  testWidgets('Prikaz prijave in registracije', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const LokalniVodicApp());
    await tester.pumpAndSettle();

    expect(find.text('Prijava'), findsWidgets);

    final registracija = find.text(
      'Še nimaš računa? Registracija',
    );

    expect(registracija, findsOneWidget);

    await tester.tap(registracija);
    await tester.pumpAndSettle();

    expect(find.text('Ustvari račun'), findsOneWidget);
    expect(find.text('Ime in priimek'), findsOneWidget);
    expect(find.text('Ponovi geslo'), findsOneWidget);
  });
}