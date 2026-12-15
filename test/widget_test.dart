import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:acervohabitus/models/models.dart';
import 'package:acervohabitus/pages/onboarding_page.dart';
import 'package:acervohabitus/theme/app_theme.dart';

void main() {
  testWidgets('OnboardingPage renders step 1 fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: OnboardingPage(onCompleted: () {}),
      ),
    );
    expect(find.text('Configuração Inicial'), findsOneWidget);
    expect(find.text('Identificação do Atirador'), findsOneWidget);
  });

  test('ShooterDocument validityStatus calculates expired and valid', () {
    final expiredDoc = ShooterDocument(
      title: 'CR',
      type: 'CR',
      number: '123',
      expirationDate: DateTime.now().subtract(const Duration(days: 5)),
    );
    expect(expiredDoc.validityStatus, DocumentValidityStatus.expired);

    final validDoc = ShooterDocument(
      title: 'CRAF',
      type: 'CRAF',
      number: '456',
      expirationDate: DateTime.now().add(const Duration(days: 120)),
    );
    expect(validDoc.validityStatus, DocumentValidityStatus.valid);
  });
}
