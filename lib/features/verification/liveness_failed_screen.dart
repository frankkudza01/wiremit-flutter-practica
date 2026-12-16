import 'package:material_ui/material_ui.dart';
import 'package:wm_ui/wm_ui.dart';
import 'package:wiremit_app/core/theme/tokens.dart';

class LivenessFailedScreen extends StatelessWidget {
  const LivenessFailedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Liveness failed')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTokens.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'We could not confirm it was you.',
                style: text.titleLarge,
              ),
              const SizedBox(height: AppTokens.space12),
              Text(
                'Face a window or lamp, hold the phone at eye level, and keep '
                'your face inside the oval. Take off glasses or a hat if the '
                'check keeps failing, and hold each pose until it counts.',
                style: text.bodyMedium,
              ),
              const SizedBox(height: AppTokens.space32),
              WmPrimaryButton(
                label: 'Try again',
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
