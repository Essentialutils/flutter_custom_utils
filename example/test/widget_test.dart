import 'package:flutter_custom_utils_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the showcase header and first section', (tester) async {
    await tester.pumpWidget(const ExampleApp());

    expect(find.text('flutter_custom_utils'), findsWidgets);
    expect(find.text('Strings'), findsOneWidget);
  });
}
