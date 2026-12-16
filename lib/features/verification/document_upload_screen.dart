import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/providers.dart';

class DocumentUploadScreen extends ConsumerStatefulWidget {
  const DocumentUploadScreen({super.key});

  @override
  ConsumerState<DocumentUploadScreen> createState() =>
      _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends ConsumerState<DocumentUploadScreen> {
  var _busy = false;
  String? _pickedName;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload ID')),
      body: WmScreen(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Use a government-issued photo ID. We only store a verification '
              'flag locally for this demo.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: WmTokens.space24),
            if (_pickedName != null)
              Container(
                padding: const EdgeInsets.all(WmTokens.space16),
                decoration: BoxDecoration(
                  color: WmTokens.surface,
                  borderRadius: BorderRadius.circular(WmTokens.radius12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.description_outlined, color: WmTokens.primary),
                    const SizedBox(width: WmTokens.space12),
                    Expanded(child: Text(_pickedName!)),
                  ],
                ),
              ),
            if (_error != null) ...[
              const SizedBox(height: WmTokens.space12),
              Text(_error!, style: const TextStyle(color: WmTokens.error)),
            ],
            const Spacer(),
            WmSecondaryButton(
              label: 'Choose file',
              onPressed: _busy ? null : _pick,
            ),
            const SizedBox(height: WmTokens.space12),
            WmPrimaryButton(
              label: 'Continue',
              loading: _busy,
              onPressed: _pickedName != null && !_busy ? _save : null,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pick() async {
    setState(() => _error = null);
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result == null || result.files.isEmpty) return;
    final name = result.files.single.name;
    setState(() => _pickedName = name);
  }

  Future<void> _save() async {
    final name = _pickedName;
    if (name == null) return;
    setState(() => _busy = true);
    await ref.read(onboardingProvider.notifier).markDocumentUploaded(name);
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}