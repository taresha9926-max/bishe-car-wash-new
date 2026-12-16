import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import '../constants/app_colors.dart';
import '../utils/auto_care_assets.dart';
import '../utils/currency_formatter.dart';

/// Shared period-filtered Profit & Loss (P&L) financial statement card used across
/// Admin Overview & Cash and Consolidated Financial Reports.
class FinancialPnlStatementCard extends StatelessWidget {
  final dynamic state;
  final bool isMobile;
  final String? periodSubtitle;
  final double totalRevenue;
  final double vatDeducted;
  final double commissionPool;
  final double totalPettyCash;
  final double totalSupplies;
  final int rangeDays;

  const FinancialPnlStatementCard({
    super.key,
    required this.state,
    required this.isMobile,
    this.periodSubtitle,
    required this.totalRevenue,
    this.vatDeducted = 0.0,
    required this.commissionPool,
    required this.totalPettyCash,
    required this.totalSupplies,
    this.rangeDays = 1,
  });

  @override
  Widget build(BuildContext context) {
    final netAfterVat = totalRevenue - vatDeducted;
    final cogs = commissionPool + totalSupplies;
    final grossProfit = netAfterVat - cogs;
    // The Admin's real monthly expenses (rent, chemicals, government tax, misc) for the
    // days of this period; VAT is the line above (from Brighten's accounts).
    final periodExpenses = (state.totalDailyOverheadAccrual as double) * rangeDays;
    final netOperatingProfit = grossProfit - totalPettyCash - periodExpenses;
    final monthlySalaryObligation = state.monthlyTotalBaseSalary as double;
    final periodSalaryObligation = rangeDays == 30
        ? monthlySalaryObligation
        : (monthlySalaryObligation / 30.0) * rangeDays;
    final netRetainedProfit = netOperatingProfit - periodSalaryObligation;

    return Container(
      padding: EdgeInsets.all(isMobile ? 14 : 18),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AutoCareAssets.buildPhotoThumbnail(
                imageUrl: AutoCareAssets.cashMoneyUrl,
                width: 38,
                height: 38,
                borderRadius: 10,
                fallbackIcon: PhosphorIconsRegular.wallet,
                fallbackColor: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.tr('pnlStatementTitle'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    ),
                    Text(
                      periodSubtitle ?? state.tr('pnlStatementSub'),
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (netOperatingProfit >= 0 ? AppColors.statusReady : AppColors.statusCancelled).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  netOperatingProfit >= 0 ? state.tr('profitableBadge') : state.tr('deficitBadge'),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: netOperatingProfit >= 0 ? AppColors.statusReady : AppColors.statusCancelled,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 12),
          // Daily Gross Revenue KPI with subtle gradient depth and crisp white typography
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF090D14), Color(0xFF111827)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardGlassBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    state.tr('grossRevenueRow'),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70,
                    ),
                  ),
                ),
                Text(
                  CurrencyFormatter.format(totalRevenue),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (vatDeducted > 0) ...[
            _buildSubRow('• ${state.tr("vatDeduction15Label")}', '- ${CurrencyFormatter.format(vatDeducted)}'),
            const SizedBox(height: 4),
            _buildRow(state.tr('netTaxableWashRevenue'), CurrencyFormatter.format(netAfterVat), Colors.teal.shade800, isBold: true),
          ],
          const SizedBox(height: 6),
          _buildRow(state.tr('cogsRow'), '- ${CurrencyFormatter.format(cogs)}', Colors.orange.shade900, isHeader: true),
          _buildSubRow('• ${state.tr("washerCommissionSub")}', '- ${CurrencyFormatter.format(commissionPool)}'),
          _buildSubRow('• ${state.tr("consumablesSub")}', '- ${CurrencyFormatter.format(totalSupplies)}'),
          const Divider(height: 12),
          _buildRow(state.tr('grossOperatingProfitRow'), CurrencyFormatter.format(grossProfit), grossProfit >= 0 ? Colors.green.shade700 : Colors.red, isBold: true),
          const SizedBox(height: 8),
          _buildRow(state.tr('opexRow'), '- ${CurrencyFormatter.format(totalPettyCash + periodExpenses)}', Colors.deepOrange.shade900, isHeader: true),
          _buildSubRow('• ${state.tr("pettyCashOpexSub")}', '- ${CurrencyFormatter.format(totalPettyCash)}'),
          _buildSubRow('• ${state.tr("pnlMonthlyExpensesShare")} • $rangeDays ${state.tr("pnlDaysWord")}', '- ${CurrencyFormatter.format(periodExpenses)}'),
          const Divider(thickness: 1.5, height: 16),
          _buildRow(state.tr('netOperatingProfitRow'), CurrencyFormatter.format(netOperatingProfit), netOperatingProfit >= 0 ? Colors.teal.shade800 : Colors.red, isBold: true, isLarge: true),
          const Divider(height: 16),
          _buildRow(
            rangeDays == 30
                ? state.tr('salaryReserveRow')
                : '${state.tr("salaryReserveRow")} ($rangeDays-day Accrual)',
            CurrencyFormatter.format(periodSalaryObligation),
            Colors.blueGrey,
            isHeader: true,
          ),
          const SizedBox(height: 4),
          _buildRow(state.tr('netRetainedProfitRow'), CurrencyFormatter.format(netRetainedProfit), netRetainedProfit >= 0 ? Colors.indigo.shade800 : Colors.red, isBold: true),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, Color color, {bool isHeader = false, bool isBold = false, bool isLarge = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: isLarge ? 14 : (isHeader || isBold ? 13 : 12),
              fontWeight: isHeader || isBold || isLarge ? FontWeight.w800 : FontWeight.w600,
              color: isLarge ? color : AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: isLarge ? 15 : 13,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildSubRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 3, left: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary))),
          const SizedBox(width: 8),
          Text(value, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
