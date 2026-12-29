import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:svn_rail3d/screens/home_screen.dart';

void main() {
  testWidgets('Home screen renders and tracks a train number', (tester) async {
    await tester.pumpWidget(MaterialApp(home: const HomeScreen()));

    expect(find.text('Svn.Rail3D'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.enterText(find.byType(TextField), '12951');
    await tester.tap(find.widgetWithText(FilledButton, 'Track live'));
    await tester.pump(const Duration(seconds: 2));

    expect(find.textContaining('12951'), findsWidgets);
  });
}
