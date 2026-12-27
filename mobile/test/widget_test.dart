import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projet_mobile/features/auth/login_screen.dart';
import 'package:projet_mobile/features/auth/validators.dart';

void main() {
  test('vérification des champs', () {
    expect(Validators.email('nom@exemple.com'), isNull);
    expect(Validators.email('nom@exemple'), isNotNull);
    expect(Validators.newPassword('12345'), isNotNull);
    expect(Validators.newPassword('123456'), isNull);
    expect(Validators.required('   '), isNotNull);
  });

  testWidgets('la connexion refuse les champs vides', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.tap(find.text('Se connecter'));
    await tester.pump();
    expect(find.text('Champ obligatoire'), findsNWidgets(2));
  });
}
