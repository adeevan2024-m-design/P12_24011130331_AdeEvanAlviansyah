import 'package:flutter_test/flutter_test.dart';

import 'package:onboarding_app/main.dart';

void main() {
  testWidgets('instalasi baru menampilkan onboarding', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Data Tersimpan'), findsOneWidget);
    expect(find.text('Lewati'), findsOneWidget);
  });
}
