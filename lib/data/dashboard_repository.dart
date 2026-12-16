import 'dart:convert';

import 'package:flutter/services.dart';

import 'models/dashboard_models.dart';

abstract interface class DashboardRepository {
  Future<DashboardData> loadDashboard();
}

class AssetDashboardRepository implements DashboardRepository {
  AssetDashboardRepository({this.assetPath = 'assets/mock/dashboard_seed.json'});

  final String assetPath;

  @override
  Future<DashboardData> loadDashboard() async {
    final raw = await rootBundle.loadString(assetPath);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return DashboardData.fromJson(json);
  }
}