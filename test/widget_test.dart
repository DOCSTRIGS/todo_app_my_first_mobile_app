// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:todo_app/main.dart';

void main() {
  testWidgets('Add / Edit / Undo flows', (WidgetTester tester) async {
    // Mock SharedPreferences
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Login
    await tester.enterText(find.byKey(const Key('login_name')), 'Alice');
    await tester.enterText(find.byKey(const Key('login_password')), 'pwd');
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();

    // Add a sale
    await tester.enterText(find.byKey(const Key('new_sale_field')), 'Test TV 42');
    await tester.tap(find.byKey(const Key('add_sale_button')));
    await tester.pumpAndSettle();
    expect(find.text('Test TV 42'), findsOneWidget);

    // Edit the sale
    await tester.tap(find.byKey(const Key('edit_button_0')));
    await tester.pumpAndSettle();
    // Update product
    await tester.enterText(find.byKey(const Key('dialog_edit_field')), 'Test TV 43');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('Test TV 43'), findsOneWidget);
    expect(find.text('Test TV 42'), findsNothing);

    // Undo edit via SnackBar
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Test TV 42'), findsOneWidget);

    // Delete and undo deletion
    await tester.tap(find.byKey(const Key('delete_button_0')));
    await tester.pumpAndSettle();
    expect(find.text('Test TV 42'), findsNothing);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Test TV 42'), findsOneWidget);
  });
}
