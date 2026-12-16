import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/debug/debug_flags.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/tokens.dart';
import 'package:wiremit_app/features/verification/camera_access.dart';
import 'package:wiremit_app/features/verification/identity_routes.dart';
import 'package:wiremit_app/features/verification/liveness_ring.dart';
import 'package:wiremit_app/features/verification/liveness_session.dart';
import 'package:wiremit_app/providers.dart';

class LivenessScreen extends ConsumerStatefulWidget {
  const LivenessScreen({
    super.key,
    this.access = const PluginCameraAccess(),
    this.cameras = availableCameras,
    this.session,
  });

  final CameraAccess access;
  final Future<List<CameraDescription>> Function() cameras;
  final LivenessSession? session;

  @override
  ConsumerState<LivenessScreen> createState() => _LivenessScreenState();
}

class _LivenessScreenState extends ConsumerState<LivenessScreen> {
  late LivenessSession _session;
  late LivenessView _view;
  Timer? _timer;
  CameraController? _camera;
  var _cameraNote = 'Allow the camera to see yourself in the oval.';
  var _canAskCamera = true;
  var _failureShown = false;
  String? _announced;

  @override
  void initState() {
    super.initState();
    _session = widget.session ?? LivenessSession(fail: DebugFlags.failLiveness);
    _session.start();
    _view = _session.view;
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _announce(_view.prompt);
      _openCameraIfGranted();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _session.dispose();
    _camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final progress = reduce ? _view.stepProgress : _view.progress;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Liveness check')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTokens.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StepIndicator(count: 3, index: 1),
              const SizedBox(height: AppTokens.space12),
              Center(
                child: Semantics(
                  label: 'Liveness progress ${(progress * 100).round()} percent',
                  child: SizedBox(
                    width: 220,
                    height: 220,
                    child: ProgressRing(
                      value: progress,
                      child: ClipOval(
                        child: ColoredBox(
                          color: context.palette.background,
                          child: _camera == null
                              ? _CameraNote(message: _cameraNote)
                              : CameraPreview(_camera!),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              Semantics(
                liveRegion: true,
                child: Text(_view.prompt, style: text.titleLarge),
              ),
              const SizedBox(height: AppTokens.space12),
              Wrap(
                spacing: AppTokens.space8,
                runSpacing: AppTokens.space8,
                children: [
                  for (final check in _view.order)
                    _CheckChip(
                      label: chipLabel(check),
                      done: _view.passed.contains(check),
                      active: _view.current == check,
                    ),
                ],
              ),
              const SizedBox(height: AppTokens.space16),
              if (_view.status == LivenessStatus.passed)
                WmPrimaryButton(
                  label: 'Continue to review',
                  onPressed: _finish,
                )
              else if (_view.status == LivenessStatus.failed)
                WmPrimaryButton(label: 'Try again', onPressed: _restart)
              else if (_canAskCamera && _camera == null)
                WmSecondaryButton(
                  label: 'Allow camera',
                  onPressed: _allowCamera,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _tick() {
    final previous = _view;
    _session.sync();
    final next = _session.view;
    if (!mounted || identical(previous, next)) return;
    _apply(previous, next);
  }

  void _apply(LivenessView previous, LivenessView next) {
    setState(() => _view = next);
    if (next.prompt != previous.prompt) _announce(next.prompt);
    if (next.passed.length > previous.passed.length) {
      HapticFeedback.selectionClick();
    }
    if (next.status == LivenessStatus.passed &&
        previous.status != LivenessStatus.passed) {
      HapticFeedback.mediumImpact();
    }
    if (next.status == LivenessStatus.failed && !_failureShown) {
      _failureShown = true;
      Navigator.of(context).pushNamed(IdentityRoutes.failed).then((retry) {
        if (!mounted) return;
        _failureShown = false;
        if (retry == true) _restart();
      });
    }
  }

  void _announce(String message) {
    if (_announced == message) return;
    _announced = message;
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
  }

  void _restart() {
    _session.dispose();
    _session = LivenessSession(fail: DebugFlags.failLiveness);
    _session.start();
    _announced = null;
    setState(() => _view = _session.view);
    _announce(_view.prompt);
  }

  Future<void> _finish() async {
    await ref.read(onboardingProvider.notifier).markLivenessPassed();
    if (!mounted) return;
    await Navigator.of(context).pushReplacementNamed(IdentityRoutes.review);
  }

  Future<void> _openCameraIfGranted() async {
    try {
      if (await widget.access.current() != CameraGrant.granted) return;
      await _startCamera();
    } catch (_) {
      if (mounted) {
        setState(
            () => _cameraNote = 'Camera unavailable. You can still continue.');
      }
    }
  }

  Future<void> _allowCamera() async {
    try {
      final current = await widget.access.current();
      final grant = current == CameraGrant.granted
          ? current
          : await widget.access.request();
      if (!mounted) return;
      if (grant == CameraGrant.permanent) {
        setState(() {
          _canAskCamera = false;
          _cameraNote = 'Camera access is turned off. You can still continue.';
        });
        await widget.access.openSettings();
        return;
      }
      if (grant != CameraGrant.granted) {
        setState(() {
          _cameraNote = 'Camera access was denied. You can still continue.';
        });
        return;
      }
      await _startCamera();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _canAskCamera = false;
        _cameraNote = 'Camera unavailable. You can still continue.';
      });
    }
  }

  Future<void> _startCamera() async {
    final controller = await openCamera(list: widget.cameras, front: true);
    if (!mounted) {
      await controller?.dispose();
      return;
    }
    if (controller == null) {
      setState(() {
        _canAskCamera = false;
        _cameraNote = 'No front camera on this device. You can still continue.';
      });
      return;
    }
    final previous = _camera;
    setState(() => _camera = controller);
    await previous?.dispose();
  }
}

class _CheckChip extends StatelessWidget {
  const _CheckChip({
    required this.label,
    required this.done,
    required this.active,
  });

  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final ink = done
        ? colors.success
        : active
            ? colors.primary
            : colors.textSecondary;
    final stateLabel = done
        ? 'completed'
        : active
            ? 'in progress'
            : 'pending';
    return Semantics(
      label: '$label, $stateLabel',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space12,
          vertical: AppTokens.space8,
        ),
        decoration: BoxDecoration(
          color: ink.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        ),
        child: ExcludeSemantics(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ink),
          ),
        ),
      ),
    );
  }
}

class _CameraNote extends StatelessWidget {
  const _CameraNote({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}
