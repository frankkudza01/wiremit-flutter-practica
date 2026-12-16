import 'dart:convert';

class DashboardDto {
  const DashboardDto({
    required this.customer,
    required this.balance,
    required this.card,
    required this.activity,
  });

  factory DashboardDto.fromJson(Map<String, dynamic> json) {
    return DashboardDto(
      customer: CustomerDto.fromJson(json['customer'] as Map<String, dynamic>),
      balance: BalanceDto.fromJson(json['balance'] as Map<String, dynamic>),
      card: CardDto.fromJson(json['card'] as Map<String, dynamic>),
      activity: (json['activity'] as List<dynamic>)
          .map((item) => ActivityDto.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final CustomerDto customer;
  final BalanceDto balance;
  final CardDto card;
  final List<ActivityDto> activity;
}

class CustomerDto {
  const CustomerDto({required this.firstName, required this.lastName});

  factory CustomerDto.fromJson(Map<String, dynamic> json) {
    return CustomerDto(
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
    );
  }

  final String firstName;
  final String lastName;
}

class BalanceDto {
  const BalanceDto({required this.currency, required this.amount});

  factory BalanceDto.fromJson(Map<String, dynamic> json) {
    return BalanceDto(
      currency: json['currency'] as String,
      amount: (json['amount'] as num).toDouble(),
    );
  }

  final String currency;
  final double amount;
}

class CardDto {
  const CardDto({
    required this.brand,
    required this.lastFour,
    required this.expiry,
    required this.holderName,
  });

  factory CardDto.fromJson(Map<String, dynamic> json) {
    return CardDto(
      brand: json['brand'] as String,
      lastFour: json['lastFour'] as String,
      expiry: json['expiry'] as String,
      holderName: json['holderName'] as String,
    );
  }

  final String brand;
  final String lastFour;
  final String expiry;
  final String holderName;
}

class ActivityDto {
  const ActivityDto({
    required this.id,
    required this.name,
    required this.amount,
    required this.currency,
    required this.status,
    required this.occurredAt,
  });

  factory ActivityDto.fromJson(Map<String, dynamic> json) {
    return ActivityDto(
      id: json['id'] as String,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      status: json['status'] as String,
      occurredAt: json['occurredAt'] as String,
    );
  }

  final String id;
  final String name;
  final double amount;
  final String currency;
  final String status;
  final String occurredAt;
}

DashboardDto parseDashboardDto(String raw) {
  return DashboardDto.fromJson(
    (jsonDecode(raw) as Map<String, dynamic>),
  );
}
