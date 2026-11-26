import 'package:deafconnect_app/main.dart';
import 'package:deafconnect_app/app_theme.dart';
import 'package:deafconnect_app/screens/scanner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('each primary page keeps its own title in the themed app bar', (
    tester,
  ) async {
    final pages = [
      (
        page: const LearnPage(),
        title: 'Learn ISL',
        subtitle: 'Build confidence one phrase at a time.',
      ),
      (
        page: const EmergencyPage(),
        title: 'Emergency Help',
        subtitle: 'Support and safety, whenever you need it.',
      ),
      (
        page: const ProfilePage(),
        title: 'My Profile',
        subtitle: 'Your DeafConnect account and preferences.',
      ),
    ];

    for (final page in pages) {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: page.page),
      );
      await tester.pumpAndSettle();

      final title = find.text(page.title);
      final subtitle = find.text(page.subtitle);

      expect(title, findsOneWidget);
      expect(subtitle, findsOneWidget);
      expect(
        find.ancestor(of: title, matching: find.byType(AppBar)),
        findsOneWidget,
      );
      expect(
        find.ancestor(of: subtitle, matching: find.byType(AppBar)),
        findsOneWidget,
      );
    }

    expect(AppTheme.light.appBarTheme.centerTitle, isFalse);
    expect(AppTheme.light.appBarTheme.toolbarHeight, 76);
  });

  testWidgets('scanner is not initialized before its tab is selected', (
    tester,
  ) async {
    await tester.pumpWidget(const DeafConnectApp());

    expect(find.byType(ScannerScreen), findsNothing);

    await tester.tap(find.byTooltip('Scanner'));
    await tester.pump();

    expect(find.byType(ScannerScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Scanner'));
    await tester.pump();

    expect(find.byType(ScannerScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Home'));
    await tester.pump();

    expect(find.byType(ScannerScreen), findsNothing);
  });

  testWidgets('lesson completion updates progress once and remains visible', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LearnPage()));

    expect(find.text('0 of 14 phrases completed'), findsOneWidget);
    expect(find.text('0% complete'), findsOneWidget);

    await tester.tap(find.text('Everyday greetings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hello'));
    await tester.pumpAndSettle();

    expect(
      find.text('Verified ISL media has not been added yet.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Mark as Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Completed • Tap to review'), findsOneWidget);

    await tester.tap(find.text('Hello'));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to Learn ISL'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 14 phrases completed'), findsOneWidget);
    expect(find.text('7% complete'), findsOneWidget);
  });

  testWidgets('essential questions open their phrase lesson details', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LearnPage()));

    await tester.tap(find.text('Essential questions'));
    await tester.pumpAndSettle();
    expect(find.text('What is your name?'), findsOneWidget);

    await tester.tap(find.text('What is your name?'));
    await tester.pumpAndSettle();

    expect(find.text('What is your name?'), findsOneWidget);
    expect(find.text('Mark as Completed'), findsOneWidget);
    expect(
      find.text('Verified ISL media has not been added yet.'),
      findsOneWidget,
    );
  });
}
