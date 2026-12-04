import 'package:ai_language_translator/domain/model/subscription_plan.dart';
import 'package:ai_language_translator/utility/constant/app_keys.dart';
import 'package:ai_language_translator/utility/enumeration/plan_type.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

extension SubscriptionPlanExtension on SubscriptionPlan {
  static List<SubscriptionPlan> get mockData => [
    SubscriptionPlan(
      type: PlanType.monthly,
      product: ProductDetails(
        id: AppKeys.iap.monthly,
        title: 'Monthly Plan',
        description: '',
        price: '\$4.99',
        rawPrice: 4.99,
        currencyCode: 'USD',
      ),
    ),
    SubscriptionPlan(
      type: PlanType.yearly,
      isDefault: true,
      product: ProductDetails(
        id: AppKeys.iap.yearly,
        title: 'Yearly Plan',
        description: '',
        price: '\$39.99',
        rawPrice: 39.99,
        currencyCode: 'USD',
      ),
    ),
  ];
}
