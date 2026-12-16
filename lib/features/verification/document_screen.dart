import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/features/verification/camera_access.dart';
import 'package:wiremit_app/features/verification/document_rules.dart';
import 'package:wiremit_app/features/verification/identity_routes.dart';
import 'package:wiremit_app/providers.dart';

enum DocumentKind { passport, nationalId, licence }

class CapturedDocument {
  const CapturedDocument({
    required this.name,
    required this.bytes,
    this.data,
  });

  final String name;
  final int bytes;
  final Uint8List? data;
}

Future<CapturedDocument?> pickDocumentFile() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: documentExtensions,
    withData: true,
  );
  if (result == null || result.files.isEmpty) return null;
  final file = result.files.single;
  return CapturedDocument(name: file.name, bytes: file.size, data: file.bytes);
}

class DocumentScreen extends ConsumerStatefulWidget {
  const DocumentScreen({
    super.key,
    this.access = const PluginCameraAccess(),
    this.cameras = availableCameras,
    this.pickFile = pickDocumentFile,
  });

  final CameraAccess access;
  final Future<List<CameraDescription>> Function() cameras;
  final Future<CapturedDocument?> Function() pickFile;

  @override
  ConsumerState<DocumentScreen> createState() => _DocumentScreenState();
}

class _DocumentScreenState extends ConsumerState<DocumentScreen> {
  var _kind = DocumentKind.passport;
  var _phase = _Preview.explain;
  var _taking = false;
  var _saving = false;
  var _continuing = false;
  CameraController? _camera;
  CapturedDocument? _file;
  String? _error;

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !_continuing) {
          ref.read(onboardingProvider.notifier).abandonIdentity();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Photo ID')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTokens.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const StepIndicator(count: 3, index: 0),
                const SizedBox(height: AppTokens.space12),
                SegmentedControl(
                  segments: const ['Passport', 'National ID', 'Licence'],
                  index: _kind.index,
                  onChanged: (index) =>
                      setState(() => _kind = DocumentKind.values[index]),
                ),
                const SizedBox(height: AppTokens.space12),
                SizedBox(
                  height: 180,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppTokens.radius12),
                    child: CameraFrame(
                      label: _tip,
                      child: _phase == _Preview.live && _camera != null
                          ? CameraPreview(_camera!)
                          : _PreviewNote(message: _note),
                    ),
                  ),
                ),
              const SizedBox(height: AppTokens.space12),
              Text(_tip, style: text.bodyMedium),
              const SizedBox(height: AppTokens.space8),
              const Wrap(
                spacing: AppTokens.space8,
                runSpacing: AppTokens.space8,
                children: [
                  StatusChip(status: WmStatus.cancelled, label: 'No glare'),
                  StatusChip(
                    status: WmStatus.cancelled,
                    label: 'All corners visible',
                  ),
                  StatusChip(status: WmStatus.cancelled, label: 'In focus'),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: AppTokens.space8),
                Text(
                  _error!,
                  style:
                      text.bodyMedium?.copyWith(color: context.palette.error),
                ),
              ],
              if (_file != null) ...[
                const SizedBox(height: AppTokens.space8),
                Text(_file!.name, style: text.titleMedium),
              ],
              const SizedBox(height: AppTokens.space12),
              ..._actions(),
              const SizedBox(height: AppTokens.space8),
              WmPrimaryButton(
                label: 'Continue',
                loading: _saving,
                onPressed: _file != null && !_saving ? _continue : null,
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  List<Widget> _actions() {
    return switch (_phase) {
      _Preview.explain => [
          WmPrimaryButton(label: 'Use camera', onPressed: _allowCamera),
          const SizedBox(height: AppTokens.space8),
          WmSecondaryButton(label: 'Upload a file', onPressed: _pick),
        ],
      _Preview.denied => [
          WmPrimaryButton(label: 'Try again', onPressed: _allowCamera),
          const SizedBox(height: AppTokens.space8),
          WmSecondaryButton(label: 'Upload a file', onPressed: _pick),
        ],
      _Preview.permanent => [
          WmPrimaryButton(label: 'Open settings', onPressed: _openSettings),
          const SizedBox(height: AppTokens.space8),
          WmSecondaryButton(label: 'Upload a file', onPressed: _pick),
        ],
      _Preview.unavailable => [
          WmSecondaryButton(label: 'Upload a file', onPressed: _pick),
        ],
      _Preview.live => [
          Row(
            children: [
              IconButton(
                tooltip: 'Take photo',
                onPressed: _taking ? null : _shutter,
                icon: const Icon(Icons.camera_alt_outlined),
              ),
              const SizedBox(width: AppTokens.space8),
              Expanded(
                child: WmSecondaryButton(
                  label: 'Upload a file',
                  onPressed: _pick,
                ),
              ),
            ],
          ),
        ],
    };
  }

  String get _tip {
    return switch (_kind) {
      DocumentKind.passport =>
        'Open the photo page and keep all four corners inside the frame.',
      DocumentKind.nationalId =>
        'Photograph the front of the card. Avoid glare on the photo.',
      DocumentKind.licence =>
        'Photograph the front of the licence. The photo must be readable.',
    };
  }

  String get _note {
    return switch (_phase) {
      _Preview.explain =>
        'We use the camera only to photograph your ID. You can upload a file instead.',
      _Preview.denied =>
        'Camera access was denied. You can allow it and try again, or upload a file.',
      _Preview.permanent =>
        'Camera access is turned off. Open Settings to allow it, or upload a file.',
      _Preview.unavailable =>
        'No camera is available. Upload a JPG, PNG, or PDF instead.',
      _Preview.live => '',
    };
  }

  Future<void> _allowCamera() async {
    setState(() => _error = null);
    try {
      final current = await widget.access.current();
      final grant = current == CameraGrant.granted
          ? current
          : await widget.access.request();
      if (!mounted) return;
      if (grant == CameraGrant.denied) {
        setState(() => _phase = _Preview.denied);
        return;
      }
      if (grant == CameraGrant.permanent) {
        setState(() => _phase = _Preview.permanent);
        return;
      }
      final controller = await openCamera(list: widget.cameras, front: false);
      if (!mounted) {
        await controller?.dispose();
        return;
      }
      if (controller == null) {
        setState(() => _phase = _Preview.unavailable);
        return;
      }
      final previous = _camera;
      setState(() {
        _camera = controller;
        _phase = _Preview.live;
      });
      await previous?.dispose();
    } catch (_) {
      if (!mounted) return;
      setState(() => _phase = _Preview.unavailable);
    }
  }

  Future<void> _openSettings() async {
    await widget.access.openSettings();
  }

  Future<void> _shutter() async {
    final camera = _camera;
    if (camera == null || _taking) return;
    setState(() {
      _taking = true;
      _error = null;
    });
    try {
      final shot = await camera.takePicture();
      final raw = await shot.readAsBytes();
      if (!mounted) return;
      _accept('id.jpg', raw.length, data: raw);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not take the photo. Try again.');
      }
    } finally {
      if (mounted) setState(() => _taking = false);
    }
  }

  Future<void> _pick() async {
    setState(() => _error = null);
    final picked = await widget.pickFile();
    if (!mounted || picked == null) return;
    _accept(picked.name, picked.bytes, data: picked.data);
  }

  void _accept(String name, int bytes, {Uint8List? data}) {
    final issue = documentIssue(name, bytes);
    setState(() {
      _error = issue;
      _file = issue == null
          ? CapturedDocument(name: name, bytes: bytes, data: data)
          : null;
    });
  }

  Future<void> _continue() async {
    final file = _file;
    if (file == null) return;
    setState(() => _saving = true);
    final payload = file.data ?? Uint8List.fromList(file.name.codeUnits);
    await ref.read(captureStoreProvider).save('document', payload);
    final label = switch (_kind) {
      DocumentKind.passport => 'Passport',
      DocumentKind.nationalId => 'National ID',
      DocumentKind.licence => 'Licence',
    };
    await ref.read(onboardingProvider.notifier).markDocumentUploaded(
          '$label · ${file.name}',
        );
    if (!mounted) return;
    _continuing = true;
    await Navigator.of(context).pushReplacementNamed(IdentityRoutes.liveness);
  }
}

enum _Preview { explain, live, denied, permanent, unavailable }

class _PreviewNote extends StatelessWidget {
  const _PreviewNote({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.palette.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
    );
  }
}
