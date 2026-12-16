import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const balanceHiddenKey = 'balance_hidden';

class BalanceVisibility extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(balanceHiddenKey) ?? false;
  }

  Future<void> setHidden(bool hidden) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(balanceHiddenKey, hidden);
    state = AsyncData(hidden);
  }
}

final balanceHiddenProvider =
    AsyncNotifierProvider<BalanceVisibility, bool>(BalanceVisibility.new);
