import 'package:flutter_test/flutter_test.dart';
import 'package:grow/features/home/presentation/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the app title and empty state', (tester) async {
    await tester.pumpApp(const HomeScreen());

    expect(find.text('Grow'), findsOneWidget);
    expect(find.text('Nothing planted yet'), findsOneWidget);
    expect(find.text('Your goals will grow here.'), findsOneWidget);
  });
}
