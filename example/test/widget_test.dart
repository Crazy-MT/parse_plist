import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parse_plist_example/main.dart';

void main() {
  testWidgets('parse custom array and report malformed input', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('解析 XML'));
    await tester.pump();
    expect(find.textContaining('"Hello"'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '<plist>');
    await tester.tap(find.text('解析 XML'));
    await tester.pump();
    expect(find.text('解析失败'), findsOneWidget);
  });
}
