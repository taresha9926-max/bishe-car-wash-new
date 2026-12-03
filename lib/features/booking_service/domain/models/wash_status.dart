import 'package:flutter/material.dart';
import 'package:bishe_car_wash/core/constants/phosphor_icons.dart';
import 'package:bishe_car_wash/core/constants/app_colors.dart';
import 'package:bishe_car_wash/core/localization/app_strings.dart';

enum WashStatus {
  pending,
  confirmed,
  assignedToBay,
  washing,
  drying,
  readyForPickup,
  completed,
  cancelled;

  String localizedName(String langCode) {
    final lang = AppLanguage.fromCode(langCode);
    switch (this) {
      case WashStatus.pending:
        return AppStrings.get('statusPending', lang);
      case WashStatus.confirmed:
        return AppStrings.get('statusConfirmed', lang);
      case WashStatus.assignedToBay:
        return AppStrings.get('statusAssignedToBay', lang);
      case WashStatus.washing:
        return AppStrings.get('statusWashing', lang);
      case WashStatus.drying:
        return AppStrings.get('statusDrying', lang);
      case WashStatus.readyForPickup:
        return AppStrings.get('statusReadyForPickup', lang);
      case WashStatus.completed:
        return AppStrings.get('statusCompleted', lang);
      case WashStatus.cancelled:
        return AppStrings.get('statusCancelled', lang);
    }
  }

  String get displayName => localizedName('EN');

  Color get color {
    switch (this) {
      case WashStatus.pending:
        return AppColors.statusPending;
      case WashStatus.confirmed:
        return AppColors.statusConfirmed;
      case WashStatus.assignedToBay:
        return const Color(0xFF6366F1); // Indigo
      case WashStatus.washing:
        return AppColors.statusWashing;
      case WashStatus.drying:
        return AppColors.statusDrying;
      case WashStatus.readyForPickup:
        return AppColors.statusReady;
      case WashStatus.completed:
        return AppColors.statusCompleted;
      case WashStatus.cancelled:
        return AppColors.statusCancelled;
    }
  }

  IconData get icon {
    switch (this) {
      case WashStatus.pending:
        return PhosphorIconsRegular.clipboardText;
      case WashStatus.confirmed:
        return PhosphorIconsRegular.checkCircle;
      case WashStatus.assignedToBay:
        return PhosphorIconsRegular.garage;
      case WashStatus.washing:
        return PhosphorIconsRegular.drop;
      case WashStatus.drying:
        return PhosphorIconsRegular.wind;
      case WashStatus.readyForPickup:
        return PhosphorIconsRegular.wrench;
      case WashStatus.completed:
        return PhosphorIconsRegular.checkCircle;
      case WashStatus.cancelled:
        return PhosphorIconsRegular.xCircle;
    }
  }

  int get stepIndex {
    switch (this) {
      case WashStatus.pending:
        return 0;
      case WashStatus.confirmed:
        return 1;
      case WashStatus.assignedToBay:
        return 2;
      case WashStatus.washing:
        return 3;
      case WashStatus.drying:
        return 4;
      case WashStatus.readyForPickup:
        return 5;
      case WashStatus.completed:
        return 6;
      case WashStatus.cancelled:
        return -1;
    }
  }

  bool get isOngoing =>
      this == WashStatus.assignedToBay ||
      this == WashStatus.washing ||
      this == WashStatus.drying ||
      this == WashStatus.readyForPickup;
}
