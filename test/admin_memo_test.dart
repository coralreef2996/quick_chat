import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quick_chat/admin_screen.dart';

void main() {
  testWidgets('AdminChatMemosScreen opens from Tab 2 and handles back', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AdminHomeScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Switch to Tab 2 (分析・職員用メモ)
    final tab2Finder = find.text('分析\n職員用メモ');
    expect(tab2Finder, findsOneWidget);
    await tester.tap(tab2Finder);
    await tester.pumpAndSettle();

    // 2. Find and tap 連絡メモ表示 button
    final memoBtnFinder = find.widgetWithText(ElevatedButton, '連絡メモ表示');
    expect(memoBtnFinder, findsOneWidget);
    await tester.tap(memoBtnFinder);
    await tester.pumpAndSettle();

    // 3. Verify AdminChatMemosScreen content
    expect(find.text('【管理】連絡メモ (閲覧/代理記録)'), findsOneWidget);
    expect(find.text('新規連絡メモ作成'), findsOneWidget);

    // 4. Test adding a memo
    final saveBtnFinder = find.widgetWithText(ElevatedButton, 'メモを保存');
    await tester.ensureVisible(saveBtnFinder);
    await tester.tap(saveBtnFinder);
    await tester.pumpAndSettle();

    // 5. Verify Back navigation
    final backBtnFinder = find.byTooltip('戻る');
    expect(backBtnFinder, findsOneWidget);
    await tester.tap(backBtnFinder);
    await tester.pumpAndSettle();

    // 6. Verify returned to Tab 2 list
    expect(find.text('【管理】連絡メモ (閲覧/代理記録)'), findsNothing);
    expect(find.widgetWithText(ElevatedButton, '連絡メモ表示'), findsOneWidget);
  });
}
