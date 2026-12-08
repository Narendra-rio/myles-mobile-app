import 'package:flutter_test/flutter_test.dart';
import 'package:aplikasi_saya/main.dart';

void main() {
  testWidgets('MyLes app loads without error', (WidgetTester tester) async {
    await tester.pumpWidget(const MyLesApp());
    expect(find.byType(MyLesApp), findsOneWidget);
  });
}