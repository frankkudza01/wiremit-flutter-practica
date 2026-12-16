import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:wiremit_app/core/debug/debug_flags.dart';
import 'package:wiremit_app/features/dashboard/data/dashboard_dto.dart';
import 'package:wiremit_app/features/dashboard/data/dashboard_mapper.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard_repository.dart';

class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({
    this.assetPath = 'assets/mock/dashboard.json',
    this.wait = const Duration(milliseconds: 900),
  });

  final String assetPath;
  final Duration wait;

  @override
  Future<Dashboard> load() async {
    await Future<void>.delayed(wait);
    if (DebugFlags.failDashboard) {
      throw DashboardLoadException();
    }
    final raw = await rootBundle.loadString(assetPath);
    final dto = await compute(parseDashboardDto, raw);
    return DashboardMapper.fromDto(dto);
  }
}
