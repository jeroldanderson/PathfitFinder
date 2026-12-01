import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/media_service.dart';
import '../theme.dart';
import 'shared.dart';

/// Shared camera and gallery picker for sign-up and document resubmission.
class VerificationDocumentPicker extends StatefulWidget {
  const VerificationDocumentPicker({
    super.key,
    required this.document,
    required this.onChanged,
    this.error,
    this.mediaService,
    this.enabled = true,
  });

  final XFile? document;
  final ValueChanged<XFile?> onChanged;
  final String? error;
  final MediaService? mediaService;
  final bool enabled;

  @override
  State<VerificationDocumentPicker> createState() =>
      _VerificationDocumentPickerState();
}

class _VerificationDocumentPickerState
    extends State<VerificationDocumentPicker> {
  late final _media = widget.mediaService ?? MediaService();
  String? _pickerError;
  bool _picking = false;

  String? get _displayError => _pickerError ?? widget.error;

  Future<void> _pick(bool camera) async {
    if (_picking || !widget.enabled) return;
    setState(() {
      _picking = true;
      _pickerError = null;
    });
    try {
      final image = await _media.pick(camera: camera);
      if (mounted && image != null) widget.onChanged(image);
    } catch (_) {
      if (mounted) {
        setState(
          () => _pickerError =
              'Unable to open ${camera ? 'camera' : 'photos'}. Check permissions and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      DashedPanel(
        child: Column(
          children: [
            if (widget.document != null) ...[
              Row(
                children: [
                  Photo(widget.document!.path, width: 54, height: 54),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.document!.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove document',
                    onPressed: widget.enabled && !_picking
                        ? _removeDocument
                        : null,
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: _uploadButton(
                    'Take photo',
                    '181d3.svg',
                    () => _pick(true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _uploadButton(
                    'Upload image',
                    '961b6.svg',
                    () => _pick(false),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      if (_displayError != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            _displayError!,
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
              fontSize: 12,
            ),
          ),
        ),
      const SizedBox(height: 12),
      const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DesignIcon('d447d.svg', size: 14),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              'Private verification only. Never shown on your profile.',
              style: TextStyle(fontSize: 10, color: muted),
            ),
          ),
        ],
      ),
    ],
  );

  void _removeDocument() {
    setState(() => _pickerError = null);
    widget.onChanged(null);
  }

  Widget _uploadButton(String label, String icon, VoidCallback onTap) =>
      Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: _picking || !widget.enabled ? null : onTap,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 80,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DesignIcon(icon, size: 23),
                const SizedBox(height: 10),
                Text(
                  _picking ? 'Opening…' : label,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      );
}
