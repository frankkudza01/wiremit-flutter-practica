import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';

abstract interface class DashboardRepository {
  Future<Dashboard> load();
}

class DashboardLoadException implements Exception {
  @override
  String toString() => 'Could not load the dashboard';
}
