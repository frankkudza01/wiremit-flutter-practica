enum ActivityStatus { pending, paid, active, failed, cancelled }

class Customer {
  const Customer({required this.firstName, required this.lastName});

  final String firstName;
  final String lastName;

  String get greetingName => firstName;
}

class Money {
  const Money({required this.currency, required this.amount});

  final String currency;
  final double amount;
}

class IssuedCard {
  const IssuedCard({
    required this.brand,
    required this.lastFour,
    required this.expiryMonth,
    required this.expiryYear,
    required this.holderName,
  });

  final String brand;
  final String lastFour;
  final int expiryMonth;
  final int expiryYear;
  final String holderName;

  String get expiryLabel {
    final month = expiryMonth.toString().padLeft(2, '0');
    final year = (expiryYear % 100).toString().padLeft(2, '0');
    return '$month/$year';
  }
}

class Activity {
  const Activity({
    required this.id,
    required this.name,
    required this.amount,
    required this.currency,
    required this.status,
    required this.occurredAt,
  });

  final String id;
  final String name;
  final double amount;
  final String currency;
  final ActivityStatus status;
  final DateTime occurredAt;

  bool get isCredit => amount >= 0;
}

class Dashboard {
  const Dashboard({
    required this.customer,
    required this.balance,
    required this.card,
    required this.activity,
  });

  final Customer customer;
  final Money balance;
  final IssuedCard card;
  final List<Activity> activity;
}
