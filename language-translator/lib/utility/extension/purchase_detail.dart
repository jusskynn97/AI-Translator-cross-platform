import 'package:ai_language_translator/utility/constant/app_keys.dart';
import 'package:ai_language_translator/utility/extension/date_time.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

extension PurchaseDetailsExtension on PurchaseDetails {
  DateTime get purchaseTime => transactionDate.toDateTime();

  DateTime get expiryTime {
    final purchase = purchaseTime;

    if (productID.contains(AppKeys.iap.androidMonthlyPlanId) ||
        productID.contains(AppKeys.iap.monthly)) {
      return DateTime(
        purchase.year,
        purchase.month + 1,
        purchase.day,
        purchase.hour,
        purchase.minute,
        purchase.second,
        purchase.millisecond,
        purchase.microsecond,
      );
    }

    if (productID.contains(AppKeys.iap.androidYearlyPlanId) ||
        productID.contains(AppKeys.iap.yearly)) {
      return DateTime(
        purchase.year + 1,
        purchase.month,
        purchase.day,
        purchase.hour,
        purchase.minute,
        purchase.second,
        purchase.millisecond,
        purchase.microsecond,
      );
    }

    return purchase;
  }
}
