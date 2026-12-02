import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathfitfinder/models/auth_models.dart';
import 'package:pathfitfinder/screens/auth_screen.dart';
import 'package:pathfitfinder/services/auth_service.dart';

class RecordingResetService implements AuthService {
  final resetEmails = <String>[];

  @override
  Future<void> register(RegistrationRequest request) async {}

  @override
  Future<void> login({required String email, required String password}) async {}

  @override
  Future<void> sendPasswordReset(String email) async => resetEmails.add(email);
}

void main() {
  testWidgets('forgot password validates the email and sends a reset link', (
    tester,
  ) async {
    final service = RecordingResetService();
    await tester.pumpWidget(
      MaterialApp(home: AuthScreen(login: true, authService: service)),
    );

    await tester.tap(find.byKey(const Key('forgot-password')));
    await tester.pumpAndSettle();
    expect(find.text('Reset your password'), findsOneWidget);

    // Non-UST email is rejected before anything is sent.
    await tester.enterText(
      find.byKey(const Key('reset-email')),
      'me@gmail.com',
    );
    await tester.tap(find.byKey(const Key('send-reset-link')));
    await tester.pumpAndSettle();
    expect(service.resetEmails, isEmpty);
    expect(find.text('Reset your password'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('reset-email')),
      'Juan.DelaCruz.CICS@ust.edu.ph',
    );
    await tester.tap(find.byKey(const Key('send-reset-link')));
    await tester.pumpAndSettle();
    expect(service.resetEmails, ['juan.delacruz.cics@ust.edu.ph']);
    expect(find.text('Reset your password'), findsNothing);
    expect(find.textContaining('password reset link was sent'), findsOneWidget);
  });

  testWidgets('forgot password link only appears on the login screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: AuthScreen(authService: RecordingResetService())),
    );
    expect(find.byKey(const Key('forgot-password')), findsNothing);
  });
}
