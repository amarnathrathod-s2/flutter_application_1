import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:flutter_application_1/main.dart' as app;
import 'package:flutter_application_1/services/avatar_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('profile workflow generates and saves avatar', (WidgetTester tester) async {
    // Configure proxy so avatar generation uses the local proxy started by test harness.
    if (Platform.isAndroid) {
      AvatarService.proxyUrl = 'http://10.0.2.2:3000'; // Android emulator host
    } else {
      AvatarService.proxyUrl = 'http://localhost:3000';
    }
      // Use a deterministic generator in integration test to avoid network
      // flakiness. This stub will save a known GLB url.
      AvatarService.generateAvatarHandler = (profileData, {client, proxyUrl}) async {
        final result = AvatarResult('https://modelviewer.dev/shared-assets/models/RobotExpressive.glb', fallback: false);
        await AvatarService.saveAvatarUrl(result.url);
        return result;
      };

    app.main();

    // Wait for Home Page to be visible
    await tester.pumpAndSettle();
    final homeTitle = find.text('Home Page');
    for (int i = 0; i < 10 && homeTitle.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(homeTitle, findsOneWidget);

    // Navigate to Account (bottom nav label 'Account')
    final accountLabel = find.text('Account');
    expect(accountLabel, findsOneWidget);
    await tester.tap(accountLabel);
    await tester.pumpAndSettle();

    // The profile setup page should appear. Wait until the First Name field is present
    final firstNameLabel = find.text('First Name');
    for (int i = 0; i < 10 && firstNameLabel.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(firstNameLabel, findsWidgets);

    // Find the First Name and Last Name fields by their label text
    final firstNameField = find.ancestor(of: find.text('First Name'), matching: find.byType(TextField));
    final lastNameField = find.ancestor(of: find.text('Last Name'), matching: find.byType(TextField));

    expect(firstNameField, findsWidgets);
    await tester.enterText(firstNameField.first, 'Integration');
    await tester.pumpAndSettle();

    if (lastNameField.evaluate().isNotEmpty) {
      await tester.enterText(lastNameField.first, 'Test');
      await tester.pumpAndSettle();
    }

    // Move to the next step (gender) and select 'Female'
    final nextBtn = find.widgetWithText(ElevatedButton, 'Next');
    expect(nextBtn, findsOneWidget);
    await tester.tap(nextBtn);
    await tester.pumpAndSettle();

    final femaleOption = find.text('Female');
    for (int i = 0; i < 5 && femaleOption.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(femaleOption, findsWidgets);
    await tester.tap(femaleOption.first);
    await tester.pumpAndSettle();

    // Progress through the wizard until Save Profile appears
    while (find.text('Save Profile').evaluate().isEmpty) {
      final nextBtn = find.widgetWithText(ElevatedButton, 'Next');
      expect(nextBtn, findsOneWidget);
      await tester.tap(nextBtn);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }

    // Tap Save Profile
    final saveBtn = find.widgetWithText(ElevatedButton, 'Save Profile');
    expect(saveBtn, findsOneWidget);
    await tester.tap(saveBtn);

    // Wait for async generation and navigation back to Home
    await tester.pumpAndSettle(const Duration(seconds: 8));

    // Validate that an avatar URL has been saved
    final url = await AvatarService.loadAvatarUrl();
    expect(url, isNotNull);
    expect(url!.contains('.glb'), isTrue);
    // Clean up test hook
    AvatarService.generateAvatarHandler = null;
  }, timeout: const Timeout(Duration(seconds: 120)));
}
