import 'package:bishe_car_wash/features/auth_roles/domain/models/user_role.dart';
import 'package:bishe_car_wash/features/booking_service/presentation/state/app_state_notifier.dart';
import 'package:bishe_car_wash/features/inventory/domain/models/retail_desk_line.dart';

/// Puts [qty] of a shop item on a desk's signed stock card, the way the app does it:
/// the Storekeeper hands it over (the store stock goes down), the desk signs.
/// [restock] first adds the same quantity to the store (default); pass false when the
/// test already filled the store. The current role is kept.
Future<void> stockDesk(AppStateNotifier state, String itemId, int qty,
    {String desk = 'cashier', bool restock = true}) async {
  final prev = state.currentRole;
  if (restock) await state.restockRetailItem(itemId: itemId, addedQuantity: qty);
  state.switchRole(UserRole.storekeeper);
  final line = await state.issueRetailToDesk(desk: desk, itemId: itemId, qty: qty);
  if (line == null) throw StateError('Could not hand $qty x $itemId to the $desk (store stock too low?)');
  state.switchRole(desk == 'manager' ? UserRole.manager : UserRole.cashier);
  await state.signRetailLine(line.id);
  assert(state.retailDeskLinesOf(desk, status: RetailDeskLine.signed).any((l) => l.id == line.id));
  state.switchRole(prev);
}
