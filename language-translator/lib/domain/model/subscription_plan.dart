import 'package:ai_language_translator/utility/enumeration/plan_type.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class SubscriptionPlan {
  SubscriptionPlan({
    required this.product,
    required this.type,
    this.isDefault = false,
    this.storeProduct,
    this.offerToken,
  });

  final ProductDetails product;
  final PlanType type;
  final bool isDefault;

  // We keep a reference to the original store product if needed
  final Object? storeProduct;
  final String? offerToken;

  SubscriptionPlan copyWith({
    ProductDetails? product,
    String? subtitle,
    String? badge,
    bool? isDefault,
    Object? storeProduct,
    String? offerToken,
    PlanType? type,
    String? currencyCode,
    String? currencySymbol,
  }) {
    return SubscriptionPlan(
      product: product ?? this.product,
      isDefault: isDefault ?? this.isDefault,
      storeProduct: storeProduct ?? this.storeProduct,
      offerToken: offerToken ?? this.offerToken,
      type: type ?? this.type,
    );
  }
}
