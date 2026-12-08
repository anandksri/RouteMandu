import 'package:flutter_test/flutter_test.dart';

import 'package:routemandu/main.dart';

void main() {
  testWidgets('shows transit route foundation', (WidgetTester tester) async {
    await tester.pumpWidget(const RouteManduApp());

    expect(find.text('RouteMandu'), findsOneWidget);
    expect(find.text('Where do you want\nto go?'), findsOneWidget);
    expect(find.text('Find routes'), findsOneWidget);
    expect(find.text('Network operating normally'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pump();

    expect(find.text('Explore'), findsWidgets);
  });
}
