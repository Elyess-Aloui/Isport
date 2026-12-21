import 'package:flutter_test/flutter_test.dart';
import 'package:isport_mobile/main.dart';

void main() {
  testWidgets('iSport landing screen builds', (WidgetTester tester) async {
    await tester.pumpWidget(const IsportMobileApp());
    await tester.pump();
    expect(find.text('iSport'), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text("S'inscrire"), findsOneWidget);
  });
}
