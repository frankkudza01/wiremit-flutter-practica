import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/core/theme/theme_mode.dart';
import 'package:wiremit_app/features/dashboard/dashboard_screen.dart';
import 'package:wiremit_app/features/verification/document_screen.dart';
import 'package:wiremit_app/features/verification/identity_routes.dart';
import 'package:wiremit_app/features/verification/liveness_failed_screen.dart';
import 'package:wiremit_app/features/verification/liveness_screen.dart';
import 'package:wiremit_app/features/verification/review_screen.dart';
import 'package:wiremit_app/features/verification/submitted_screen.dart';

class WiremitApp extends ConsumerWidget {
  const WiremitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    return MaterialApp(
      title: 'Wiremit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      home: const DashboardScreen(),
      routes: {
        IdentityRoutes.document: (_) => const DocumentScreen(),
        IdentityRoutes.liveness: (_) => const LivenessScreen(),
        IdentityRoutes.failed: (_) => const LivenessFailedScreen(),
        IdentityRoutes.review: (_) => const ReviewScreen(),
        IdentityRoutes.submitted: (_) => const SubmittedScreen(),
      },
    );
  }
}
