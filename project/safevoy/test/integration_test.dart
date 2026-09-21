import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safevoy/main.dart';

void main() {
  group('SafeVoy App Integration Tests', () {
    testWidgets('App loads and shows onboarding screen',
        (WidgetTester tester) async {
      await tester.pumpWidget(const SafeVoyApp());
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Navigate through onboarding flow',
        (WidgetTester tester) async {
      await tester.pumpWidget(const SafeVoyApp());
      await tester.pumpAndSettle();

      // Find skip button
      final skipButton = find.text('Skip');
      expect(skipButton, findsWidgets);

      // Tap skip
      await tester.tap(skipButton.first);
      await tester.pumpAndSettle();

      // Should be on login screen
      expect(find.text('Welcome Back'), findsOneWidget);
    });

    testWidgets('Login form validation', (WidgetTester tester) async {
      await tester.pumpWidget(const SafeVoyApp());
      await tester.pumpAndSettle();

      // Skip onboarding
      await tester.tap(find.text('Skip').first);
      await tester.pumpAndSettle();

      // Try to login with empty fields
      final signInButton = find.text('Sign In');
      await tester.tap(signInButton);
      await tester.pumpAndSettle();

      // Should show error messages
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('Login form email validation', (WidgetTester tester) async {
      await tester.pumpWidget(const SafeVoyApp());
      await tester.pumpAndSettle();

      // Skip onboarding
      await tester.tap(find.text('Skip').first);
      await tester.pumpAndSettle();

      // Enter invalid email
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'invalid-email');

      // Enter password
      final passwordField = find.byType(TextField).at(1);
      await tester.enterText(passwordField, 'password123');

      // Try to login
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      // Should show email error
      expect(find.text('Please enter a valid email'), findsOneWidget);
    });

    testWidgets('Dashboard loads with 4 tabs', (WidgetTester tester) async {
      await tester.pumpWidget(const SafeVoyApp());
      await tester.pumpAndSettle();

      // Skip onboarding
      await tester.tap(find.text('Skip').first);
      await tester.pumpAndSettle();

      // Valid login
      await tester.enterText(find.byType(TextField).first, 'test@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'password123');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify bottom nav has 4 tabs
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.byIcon(Icons.home), findsWidgets);
      expect(find.byIcon(Icons.translate), findsWidgets);
      expect(find.byIcon(Icons.location_on), findsWidgets);
      expect(find.byIcon(Icons.school), findsWidgets);
    });

    testWidgets('Bottom navigation switches screens', (WidgetTester tester) async {
      await tester.pumpWidget(const SafeVoyApp());
      await tester.pumpAndSettle();

      // Skip to login
      await tester.tap(find.text('Skip').first);
      await tester.pumpAndSettle();

      // Login
      await tester.enterText(find.byType(TextField).first, 'test@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'password123');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Start on Home tab (should see welcome card)
      expect(find.text('Welcome Back! 👋'), findsOneWidget);

      // Tap Translate tab
      await tester.tap(find.byIcon(Icons.translate));
      await tester.pumpAndSettle();
      expect(find.text('Quick Phrases'), findsOneWidget);

      // Tap Map tab
      await tester.tap(find.byIcon(Icons.location_on));
      await tester.pumpAndSettle();
      expect(find.text('Safety Map'), findsOneWidget);

      // Tap Learn tab
      await tester.tap(find.byIcon(Icons.school));
      await tester.pumpAndSettle();
      expect(find.text('Learning Path'), findsOneWidget);
    });

    testWidgets('HomeScreen has all sections', (WidgetTester tester) async {
      await tester.pumpWidget(const SafeVoyApp());
      await tester.pumpAndSettle();

      // Skip to login and login
      await tester.tap(find.text('Skip').first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'test@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'password123');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify main sections
      expect(find.text('Welcome Back! 👋'), findsOneWidget);
      expect(find.text('Quick Access'), findsOneWidget);
      expect(find.text('Recent Alerts'), findsOneWidget);

      // Verify stats
      expect(find.text('Safe Hours'), findsOneWidget);
      expect(find.text('Alerts'), findsOneWidget);
      expect(find.text('Trusted'), findsOneWidget);

      // Verify quick action cards
      expect(find.text('Translate'), findsOneWidget);
      expect(find.text('Scam Map'), findsOneWidget);
      expect(find.text('Learning'), findsOneWidget);
      expect(find.text('Vendors'), findsOneWidget);
    });
  });
}
