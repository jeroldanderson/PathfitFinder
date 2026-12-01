import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../dataconnect_generated/generated.dart';
import '../models/auth_models.dart';
import '../services/firebase_auth_service.dart';
import 'shared.dart';
import 'verification_document_picker.dart';

/// Lets a signed-in student send a new document for review.
class VerificationRetryDialog extends StatefulWidget {
  const VerificationRetryDialog({super.key, required this.userId});

  final String userId;

  @override
  State<VerificationRetryDialog> createState() =>
      _VerificationRetryDialogState();
}

class _VerificationRetryDialogState extends State<VerificationRetryDialog> {
  XFile? _document;
  String? _error;
  bool _submitting = false;
  VerificationDocType _documentType = VerificationDocType.UST_ID;

  Future<void> _submit() async {
    if (_submitting) return;
    final document = _document;
    if (document == null) {
      setState(() => _error = 'Add your UST ID or Registration Form image.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await FirebaseAuthService().resubmitVerification(
        userId: widget.userId,
        documentType: _documentType,
        localPath: document.path,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on AuthFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Could not submit the document. Check your connection or refresh your profile status and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_submitting,
    child: AlertDialog(
      title: const Text('Submit a new document'),
      scrollable: true,
      content: SizedBox(
        width: 350,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Take a clear photo of your UST ID or Registration Form, or choose one from your gallery.',
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<VerificationDocType>(
              initialValue: _documentType,
              decoration: const InputDecoration(labelText: 'Document type'),
              items: const [
                DropdownMenuItem(
                  value: VerificationDocType.UST_ID,
                  child: Text('UST ID'),
                ),
                DropdownMenuItem(
                  value: VerificationDocType.REG_FORM,
                  child: Text('Registration Form'),
                ),
              ],
              onChanged: _submitting
                  ? null
                  : (value) {
                      if (value != null) setState(() => _documentType = value);
                    },
            ),
            const SizedBox(height: 16),
            VerificationDocumentPicker(
              document: _document,
              error: _error,
              enabled: !_submitting,
              onChanged: (document) => setState(() {
                _document = document;
                _error = null;
              }),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              'Submit for review',
              loading: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting
              ? null
              : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
      ],
    ),
  );
}
