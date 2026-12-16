import 'package:material_ui/material_ui.dart';
import 'package:wiremit_app/core/theme/theme.dart';
import 'package:wiremit_app/features/dashboard/dashboard_screen.dart';

class WiremitApp extends StatelessWidget {
  const WiremitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wiremit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const DashboardScreen(),
    );
  }
}