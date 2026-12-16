class DashboardData {
  const DashboardData({
    required this.user,
    required this.balance,
    required this.virtualCard,
    required this.transactions,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      user: DashboardUser.fromJson(json['user'] as Map<String, dynamic>),
      balance: MoneyBalance.fromJson(json['balance'] as Map<String, dynamic>),
      virtualCard: VirtualCard.fromJson(json['virtualCard'] as Map<String, dynamic>),
      transactions: (json['transactions'] as List<dynamic>)
          .map((e) => TransactionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final DashboardUser user;
  final MoneyBalance balance;
  final VirtualCard virtualCard;
  final List<TransactionItem> transactions;
}

class DashboardUser {
  const DashboardUser({required this.firstName, required this.lastName});

  factory DashboardUser.fromJson(Map<String, dynamic> json) {
    return DashboardUser(
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
    );
  }

  final String firstName;
  final String lastName;

  String get greetingName => firstName;
}

class MoneyBalance {
  const MoneyBalance({required this.currency, required this.amount});

  factory MoneyBalance.fromJson(Map<String, dynamic> json) {
    return MoneyBalance(
      currency: json['currency'] as String,
      amount: (json['amount'] as num).toDouble(),
    );
  }

  final String currency;
  final double amount;
}

class VirtualCard {
  const VirtualCard({
    required this.lastFour,
    required this.expiryMonth,
    required this.expiryYear,
    required this.holderName,
  });

  factory VirtualCard.fromJson(Map<String, dynamic> json) {
    return VirtualCard(
      lastFour: json['lastFour'] as String,
      expiryMonth: json['expiryMonth'] as int,
      expiryYear: json['expiryYear'] as int,
      holderName: json['holderName'] as String,
    );
  }

  final String lastFour;
  final int expiryMonth;
  final int expiryYear;
  final String holderName;

  String get expiryLabel {
    final m = expiryMonth.toString().padLeft(2, '0');
    final y = (expiryYear % 100).toString().padLeft(2, '0');
    return '$m/$y';
  }
}

class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.currency,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
    );
  }

  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final String currency;

  bool get isCredit => amount >= 0;
}