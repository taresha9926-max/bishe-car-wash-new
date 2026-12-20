import 'package:flutter_test/flutter_test.dart';
import 'package:bishe_car_wash/features/booking_service/data/repositories/wash_repository_impl.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_desk_line.dart';

void main() {
  group('Audit fixes (sync)', () {
    test('A shop return can be put back in the store only once', () async {
      final repo = WashRepositoryImpl();
      final line = RetailDeskLine(
        id: 'RDC-1',
        desk: 'cashier',
        itemId: 'RTL-1',
        itemName: 'Perfume',
        qtyTaken: 3,
        unitCost: 100,
        issuedAt: DateTime.now(),
        issuedBy: 'Storekeeper',
      );
      await repo.upsertRetailDeskLine(line);
      expect(await repo.claimRetailReturn('RDC-1'), isTrue);
      expect(await repo.claimRetailReturn('RDC-1'), isFalse); // a second phone gets nothing
    });
  });
}
