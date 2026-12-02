import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pathfitfinder/widgets/shared.dart';
import 'package:pathfitfinder/widgets/verification_retry_dialog.dart';

void main() {
  testWidgets(
    'resubmission offers both photo sources and requires a document',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: VerificationRetryDialog(userId: 'student')),
        ),
      );

      expect(find.text('Take photo'), findsOneWidget);
      expect(find.text('Upload image'), findsOneWidget);
      expect(find.text('Document type'), findsNothing);
      await tester.tap(find.text('Submit for review'));
      await tester.pumpAndSettle();
      expect(
        find.text('Add your UST ID or Registration Form image.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('blocked actions explain what to do for each status', (
    tester,
  ) async {
    for (final (status, action, title, guidance) in [
      (
        'REJECTED',
        'message a seller',
        'Verification rejected',
        'Submit a new document',
      ),
      (
        'UNVERIFIED',
        'publish a listing',
        'Verification required',
        'Submit a new document',
      ),
      ('PENDING', 'publish a listing', 'Verification pending', 'under review'),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showVerificationRequired(
                  context,
                  status: status,
                  action: action,
                ),
                child: const Text('Test verification notice'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Test verification notice'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(find.textContaining(action), findsOneWidget);
      expect(find.textContaining(guidance), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
    }
  });
}
