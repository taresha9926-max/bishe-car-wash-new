import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../booking_service/domain/models/loyalty.dart';
import '../../../cashier/presentation/widgets/loyalty_badge_card.dart';

/// Admin → Customers & credit → Loyalty: the Silver / Gold / Platinum rules. Only the Super
/// Admin edits them; other Admins see them read-only.
class LoyaltyRulesCard extends StatefulWidget {
  final dynamic state;
  const LoyaltyRulesCard({super.key, required this.state});

  @override
  State<LoyaltyRulesCard> createState() => _LoyaltyRulesCardState();
}

class _LoyaltyRulesCardState extends State<LoyaltyRulesCard> {
  late bool _enabled;
  late final List<TextEditingController> _washes;
  late final List<TextEditingController> _money;
  late final List<TextEditingController> _pct;
  late final TextEditingController _keepDays;
  bool _saving = false;

  static String _num(num v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  @override
  void initState() {
    super.initState();
    final r = widget.state.loyaltyRules as LoyaltyRules;
    _enabled = r.enabled;
    _washes = [for (final v in r.washes) TextEditingController(text: '$v')];
    _money = [for (final v in r.money) TextEditingController(text: _num(v))];
    _pct = [for (final v in r.percent) TextEditingController(text: _num(v))];
    _keepDays = TextEditingController(text: '${r.keepDays}');
  }

  @override
  void dispose() {
    for (final c in [..._washes, ..._money, ..._pct, _keepDays]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final state = widget.state;
    final messenger = ScaffoldMessenger.of(context);
    final rules = LoyaltyRules(
      enabled: _enabled,
      washes: [for (final c in _washes) int.tryParse(c.text.trim()) ?? 0],
      money: [for (final c in _money) double.tryParse(c.text.trim()) ?? 0],
      percent: [for (final c in _pct) double.tryParse(c.text.trim()) ?? -1],
      keepDays: int.tryParse(_keepDays.text.trim()) ?? 0,
    );
    setState(() => _saving = true);
    try {
      await state.saveLoyaltyRules(rules);
      messenger.showSnackBar(SnackBar(backgroundColor: AppColors.statusCompleted, content: Text(state.tr('loyaltySaved'))));
    } catch (e) {
      messenger.showSnackBar(SnackBar(
        backgroundColor: Colors.redAccent,
        content: Text(e is StateError ? e.message : '$e'),
      ));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final canEdit = state.isSuperAdmin == true;
    Widget field(TextEditingController c, String key) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: TextField(
            key: ValueKey(key),
            controller: c,
            enabled: canEdit && !_saving,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w700),
            decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 9)),
          ),
        );
    Widget head(String key) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(state.tr(key), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.textSecondary)),
          ),
        );
    const levels = [LoyaltyLevel.silver, LoyaltyLevel.gold, LoyaltyLevel.platinum];
    return Container(
      key: const ValueKey('loyalty_rules_card'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(state.tr('loyaltySettingsTitle'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 4),
          Text(state.tr('loyaltySettingsHint'), style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
          if (!canEdit) ...[
            const SizedBox(height: 6),
            Text(state.tr('loyaltySuperAdminOnly'), style: const TextStyle(fontSize: 11.5, color: Color(0xFFFBBF24))),
          ],
          SwitchListTile(
            key: const ValueKey('loyalty_enabled_switch'),
            contentPadding: EdgeInsets.zero,
            value: _enabled,
            activeThumbColor: AppColors.primary,
            title: Text(state.tr('loyaltyEnabled'), style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w700)),
            onChanged: canEdit && !_saving ? (v) => setState(() => _enabled = v) : null,
          ),
          Row(children: [head('loyaltyColLevel'), head('loyaltyColWashes'), head('loyaltyColMoney'), head('loyaltyColPercent')]),
          const SizedBox(height: 6),
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(state.tr(levels[i].trKey),
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: LoyaltyBadgeCard.colorOf(levels[i]))),
                    ),
                  ),
                  Expanded(child: field(_washes[i], 'loyalty_washes_$i')),
                  Expanded(child: field(_money[i], 'loyalty_money_$i')),
                  Expanded(child: field(_pct[i], 'loyalty_pct_$i')),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(state.tr('loyaltyKeepDaysLabel'), style: const TextStyle(fontSize: 12, color: Colors.white)),
              ),
              Expanded(child: field(_keepDays, 'loyalty_keep_days')),
            ],
          ),
          if (canEdit) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const ValueKey('loyalty_save'),
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                child: Text(state.tr('saveChanges'), style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
