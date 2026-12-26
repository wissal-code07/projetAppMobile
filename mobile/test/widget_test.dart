import 'package:flutter_test/flutter_test.dart';
import 'package:projet_mobile/main.dart';

void main() {
  testWidgets("l'application s'ouvre sur la connexion", (tester) async {
    await tester.pumpWidget(const ProjetApp());
    expect(find.text('Connexion'), findsOneWidget);
  });
}
