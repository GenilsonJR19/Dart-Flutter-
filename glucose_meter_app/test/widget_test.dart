import 'package:flutter_test/flutter_test.dart';
import 'package:glucose_meter_app/main.dart';

void main() {
  testWidgets('shows glucose meter title', (tester) async {
    await tester.pumpWidget(const GlucoseMeterApp());

    expect(find.text('Glucose Meter'), findsOneWidget);
    expect(find.text('Reading history'), findsOneWidget);
  });
}
