import 'package:flutter_test/flutter_test.dart';

import 'package:acervohabitus/main.dart';

void main() {
  testWidgets('AcervoHabitusApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AcervoHabitusApp());
    expect(find.text('Resumo'), findsWidgets);
  });
}
