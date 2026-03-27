import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:googleplye/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  String counterValue(WidgetTester tester) {
    return tester.widget<Text>(find.byKey(const Key('countText'))).data ?? '';
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('increments and resets the active tasbeeh counter', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TasbeehApp());
    await tester.pumpAndSettle();

    expect(counterValue(tester), '0');

    await tapVisible(tester, find.byKey(const Key('incrementButton')));

    expect(counterValue(tester), '1');

    await tapVisible(tester, find.byKey(const Key('resetButton')));

    expect(counterValue(tester), '0');
  });

  testWidgets('adds a new tasbeeh and keeps a separate count per phrase', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TasbeehApp());
    await tester.pumpAndSettle();

    await tapVisible(tester, find.byKey(const Key('incrementButton')));
    await tapVisible(tester, find.byKey(const Key('incrementButton')));

    expect(counterValue(tester), '2');

    await tapVisible(tester, find.byKey(const Key('addPhraseButton')));
    await tester.enterText(find.byType(TextField), 'لا إله إلا الله');
    await tapVisible(tester, find.text('حفظ'));

    expect(counterValue(tester), '0');

    await tapVisible(tester, find.byKey(const Key('incrementButton')));
    expect(counterValue(tester), '1');

    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'سبحان الله'));
    expect(counterValue(tester), '2');

    await tapVisible(
      tester,
      find.widgetWithText(ChoiceChip, 'لا إله إلا الله'),
    );
    expect(counterValue(tester), '1');
  });

  testWidgets('restores saved state after rebuilding the app', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TasbeehApp());
    await tester.pumpAndSettle();

    await tapVisible(tester, find.byKey(const Key('incrementButton')));
    await tapVisible(tester, find.byKey(const Key('incrementButton')));
    await tapVisible(tester, find.byKey(const Key('incrementButton')));

    expect(counterValue(tester), '3');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await tester.pumpWidget(const TasbeehApp());
    await tester.pumpAndSettle();

    expect(counterValue(tester), '3');
  });
}
