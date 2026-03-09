import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pride_one/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets("App launches and shows first screen", (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Example: Check if some text exists
    expect(find.text("Flutter"), findsWidgets);
  });
}
