import 'package:flutter_test/flutter_test.dart';
import 'package:km_errand/main.dart';
void main() {
  testWidgets('app loads', (tester) async {
    await tester.pumpWidget(const KmErrandApp());
    expect(find.text('KMErrand'), findsOneWidget);
  });
}
