import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_data_hub/app/di/service_locator.dart';
import 'package:health_data_hub/features/phenotype/presentation/pages/phenotype_page.dart';
import 'package:health_data_hub/features/phenotype/presentation/widgets/avatar_button.dart';
import 'package:health_data_hub/features/phenotype/presentation/widgets/mode_switch.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await setupDependencies();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: PhenotypePage()));
    // The seed json is read off the asset bundle, so give it a couple of frames.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> openOrgan(WidgetTester tester, String label) async {
    await tester.tap(find.byType(AvatarButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text(label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('lands on the whole body overview', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Health Conditions Overview'), findsOneWidget);
    // The Genotype / Phenotype toggle only lives on this screen.
    expect(find.byType(ModeSwitch), findsOneWidget);
  });

  testWidgets('the drawer swaps the report and drops the toggle', (
    tester,
  ) async {
    await pumpScreen(tester);
    await openOrgan(tester, 'Heart');

    expect(find.text('Heart Conditions Overview'), findsOneWidget);
    expect(find.text('Heart Attack (Myocardial Infarction)'), findsOneWidget);
    expect(find.byType(ModeSwitch), findsNothing);
  });

  testWidgets('risk assessment shows up after scrolling', (tester) async {
    await pumpScreen(tester);
    await openOrgan(tester, 'Heart');

    await tester.dragUntilVisible(
      find.text('Chronic Heart Disease Risk Assessment'),
      find.byType(CustomScrollView),
      const Offset(0, -320),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Mentzer'), findsOneWidget);
  });
}
