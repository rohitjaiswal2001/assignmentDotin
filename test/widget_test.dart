import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_data_hub/app/di/service_locator.dart';
import 'package:health_data_hub/features/phenotype/presentation/pages/phenotype_page.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await setupDependencies();
  });

  testWidgets('phenotype screen loads the heart report', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: PhenotypePage()),
    );

    // json is read from the bundle, give it a frame or two.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Phenotype'), findsOneWidget);
    expect(find.text('Heart Conditions Overview'), findsOneWidget);
    expect(find.text('Chronic Heart Disease Risk Assessment'), findsOneWidget);
  });
}
