import 'package:wiremit_app/features/dashboard/data/dashboard_dto.dart';
import 'package:wiremit_app/features/dashboard/domain/dashboard.dart';

class DashboardMapper {
  const DashboardMapper._();

  static Dashboard fromDto(DashboardDto dto) {
    final expiry = dto.card.expiry.split('/');
    return Dashboard(
      customer: Customer(
        firstName: dto.customer.firstName,
        lastName: dto.customer.lastName,
      ),
      balance:
          Money(currency: dto.balance.currency, amount: dto.balance.amount),
      card: IssuedCard(
        brand: dto.card.brand,
        lastFour: dto.card.lastFour,
        expiryMonth: int.parse(expiry[0]),
        expiryYear: 2000 + int.parse(expiry[1]),
        holderName: dto.card.holderName,
      ),
      activity: [
        for (final item in dto.activity)
          Activity.labelled(
            id: item.id,
            name: item.name,
            amount: item.amount,
            currency: item.currency,
            status: ActivityStatus.values.byName(item.status),
            occurredAt: DateTime.parse(item.occurredAt),
          ),
      ],
    );
  }
}
