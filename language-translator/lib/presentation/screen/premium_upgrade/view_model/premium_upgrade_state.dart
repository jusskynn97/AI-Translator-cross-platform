part of 'premium_upgrade_view_model.dart';

class PremiumUpgradeState extends BaseState {
  const PremiumUpgradeState({
    this.currentCarouselPage = 0,
    this.shouldAnimateToPage = false,
    this.subscriptionPlans = const [],
    this.selectedPlanId,
    this.showCloseButton = false,
    this.isPurchaseLoading = false,
    this.isRestoreLoading = false,
    this.isPurchaseSuccess = false,
    this.isRestoreSuccess = false,
    this.isRestoreFailure = false,
    super.status,
    super.errorMessage,
  });

  final int currentCarouselPage;
  final bool shouldAnimateToPage;
  final List<SubscriptionPlan> subscriptionPlans;
  final String? selectedPlanId;
  final bool showCloseButton;
  final bool isPurchaseLoading;
  final bool isRestoreLoading;
  final bool isPurchaseSuccess;
  final bool isRestoreSuccess;
  final bool isRestoreFailure;

  @override
  PremiumUpgradeState copyWith({
    int? currentCarouselPage,
    bool? shouldAnimateToPage,
    List<SubscriptionPlan>? subscriptionPlans,
    String? selectedPlanId,
    bool? showCloseButton,
    bool? isPurchaseLoading,
    bool? isRestoreLoading,
    bool? isPurchaseSuccess,
    bool? isRestoreSuccess,
    bool? isRestoreFailure,
    ViewStatus? status,
    Nullable<String>? errorMessage,
  }) {
    return PremiumUpgradeState(
      currentCarouselPage: currentCarouselPage ?? this.currentCarouselPage,
      shouldAnimateToPage: shouldAnimateToPage ?? this.shouldAnimateToPage,
      subscriptionPlans: subscriptionPlans ?? this.subscriptionPlans,
      selectedPlanId: selectedPlanId ?? this.selectedPlanId,
      showCloseButton: showCloseButton ?? this.showCloseButton,
      isPurchaseLoading: isPurchaseLoading ?? this.isPurchaseLoading,
      isRestoreLoading: isRestoreLoading ?? this.isRestoreLoading,
      isPurchaseSuccess: isPurchaseSuccess ?? this.isPurchaseSuccess,
      isRestoreSuccess: isRestoreSuccess ?? this.isRestoreSuccess,
      isRestoreFailure: isRestoreFailure ?? this.isRestoreFailure,
      status: status ?? this.status,
      errorMessage: errorMessage != null
          ? errorMessage.value
          : this.errorMessage,
    );
  }
}
