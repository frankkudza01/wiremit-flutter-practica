import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/features/verification/liveness_mock.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/providers.dart';

class LivenessScreen extends ConsumerStatefulWidget {
  const LivenessScreen({super.key});

  @override
  ConsumerState<LivenessScreen> createState() => _LivenessScreenState();
}

class _LivenessScreenState extends ConsumerState<LivenessScreen> {
  CameraController? _camera;
  LivenessSession? _session;
  var _cameraReady = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _session = LivenessSession(onTick: () => setState(() {}));
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      if (!kIsWeb && Platform.isAndroid) {
        await Permission.camera.request();
      }
      final cameras = await availableCameras();
      final front = cameras.where((c) => c.lensDirection == CameraLensDirection.front);
      final picked = front.isNotEmpty ? front.first : cameras.first;
      final controller = CameraController(
        picked,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) return;
      setState(() {
        _camera = controller;
        _cameraReady = true;
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Camera unavailable — using mock preview.');
    }
  }

  @override
  void dispose() {
    _session?.dispose();
    _camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = _session!;
    return Scaffold(
      appBar: AppBar(title: const Text('Liveness check')),
      body: WmScreen(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.space16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTokens.radius12),
                  child: _cameraReady && _camera != null
                      ? CameraPreview(_camera!)
                      : _MockPreview(progress: session.progress),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTokens.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(session.prompt, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppTokens.space8),
                  Text(
                    _error ?? 'Follow the prompts. Detection is mocked for this build.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppTokens.space16),
                  LinearProgressIndicator(
                    value: session.progress,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(AppTokens.radius8),
                    color: context.palette.primary,
                    backgroundColor: context.palette.border,
                  ),
                  const SizedBox(height: AppTokens.space16),
                  WmPrimaryButton(
                    label: session.running ? 'Checking…' : 'Start check',
                    loading: session.running && session.progress >= 1,
                    onPressed: session.running ? null : () => _session!.start(),
                  ),
                  if (session.passed) ...[
                    const SizedBox(height: AppTokens.space12),
                    WmPrimaryButton(
                      label: 'Finish verification',
                      onPressed: _finish,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _finish() async {
    await ref.read(onboardingProvider.notifier).markLivenessPassed();
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

class _MockPreview extends StatelessWidget {
  const _MockPreview({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.palette.background,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              progress >= 1 ? Icons.check_circle : Icons.face,
              size: 72,
              color: progress >= 1 ? context.palette.success : context.palette.textSecondary,
            ),
            const SizedBox(height: AppTokens.space12),
            Text(
              progress >= 1 ? 'Liveness passed' : 'Mock camera preview',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}