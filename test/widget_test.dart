import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:prakt5/main.dart';

void main() {
  testWidgets('JotApp launches and shows notes screen', (WidgetTester tester) async {
    await tester.pumpWidget(const JotApp());

    expect(find.text('Мои заметки'), findsOneWidget);
    expect(find.byType(MemoListPage), findsOneWidget);
  });
}
