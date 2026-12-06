import 'dart:async';
import 'dart:io';
import 'package:ai_language_translator/domain/model/subscription_plan.dart';
import 'package:ai_language_translator/domain/repository/settings_repository.dart';
import 'package:ai_language_translator/presentation/common/base/base_view_model.dart';
import 'package:ai_language_translator/service/iap/iap_service.dart';
import 'package:ai_language_translator/utility/constant/app_keys.dart';
import 'package:ai_language_translator/utility/enumeration/plan_type.dart';
import 'package:ai_language_translator/utility/enumeration/view_status.dart';
import 'package:ai_language_translator/utility/extension/date_time.dart';
import 'package:ai_language_translator/utility/extension/purchase_detail.dart';
import 'package:ai_language_translator/utility/extension/subscription_plan.dart';
import 'package:ai_language_translator/utility/helper/nullable.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:injectable/injectable.dart';

part 'premium_upgrade_state.dart';

@injectable
class PremiumUpgradeViewModel extends BaseCubit<PremiumUpgradeState> {
  PremiumUpgradeViewModel(this._iapService, this._settingRepository)
    : super(const PremiumUpgradeState()) {
    init();
  }

  final IapService _iapService;
  final SettingsRepository _settingRepository;

  Timer? _closeButtonTimer;

  Future<void> init() async {
    _iapService.purchaseStream.listen(_onPurchaseUpdate);
    emit(
      state.copyWith(
        selectedPlanId: Platform.isAndroid
            ? AppKeys.iap.androidYearlyPlanId
            : AppKeys.iap.yearly,
        status: .loading,
        subscriptionPlans: SubscriptionPlanExtension.mockData,
      ),
    );

    await _fetchProducts();
    _startCloseButtonTimer();
  }

  Future<void> _fetchProducts() async {
    final response = await _iapService.getProducts(AppKeys.iap.productIds);
    final List<SubscriptionPlan> loadedPlans = [];

    for (final product in response.productDetails) {
      bool isDefault = false;
      PlanType planType = .monthly;

      if (product.id.contains(AppKeys.iap.androidMonthlyPlanId) ||
          product.id.contains(AppKeys.iap.monthly)) {
        planType = .monthly;
      } else if (product.id.contains(AppKeys.iap.androidYearlyPlanId) ||
          product.id.contains(AppKeys.iap.yearly)) {
        isDefault = true;
        planType = .yearly;
      } else {
        continue;
      }

      loadedPlans.add(
        SubscriptionPlan(
          product: product,
          isDefault: isDefault,
          storeProduct: product,
          type: planType,
        ),
      );
    }

    // Sort subscription plans for display order: Weekly -> Monthly -> Yearly
    loadedPlans.sort((a, b) {
      int getOrder(String planId) {
        if (planId.contains(AppKeys.iap.androidMonthlyPlanId) ||
            planId.contains(AppKeys.iap.monthly)) {
          return 0;
        }
        if (planId.contains(AppKeys.iap.androidYearlyPlanId) ||
            planId.contains(AppKeys.iap.yearly)) {
          return 1;
        }
        return 2;
      }

      return getOrder(a.product.id).compareTo(getOrder(b.product.id));
    });

    SubscriptionPlan? initialSelected;
    if (loadedPlans.isNotEmpty) {
      initialSelected = loadedPlans.firstWhere(
        (p) => p.isDefault,
        orElse: () => loadedPlans.first,
      );
    }
    emit(
      state.copyWith(
        subscriptionPlans: loadedPlans,
        selectedPlanId: initialSelected?.product.id,
        status: .success,
      ),
    );
  }

  Future<void> _onPurchaseUpdate(
    List<PurchaseDetails> purchaseDetailsList,
  ) async {
    final wasRestoring = state.isRestoreLoading;

    if (purchaseDetailsList.isEmpty) {
      if (wasRestoring) {
        emit(state.copyWith(isRestoreLoading: false, isRestoreFailure: true));
      }
      return;
    }

    for (var purchaseDetails in purchaseDetailsList) {
      switch (purchaseDetails.status) {
        case .pending:
          emit(state.copyWith(isPurchaseLoading: true));
          break;

        case .error:
          emit(
            state.copyWith(
              isPurchaseLoading: false,
              isRestoreLoading: false,
              isRestoreFailure: wasRestoring,
              status: wasRestoring ? .initial : .failure,
            ),
          );
          break;

        case .purchased:
          // 2. Save purchase details locally (package, time, isPro status)
          await _settingRepository.savePurchaseDetails(
            packageId: state.selectedPlanId ?? purchaseDetails.productID,
            purchaseTime: purchaseDetails.transactionDate.toDateTime(),
            expiryTime: purchaseDetails.expiryTime,
          );

          // 2. Set purchase complete to store
          if (purchaseDetails.pendingCompletePurchase) {
            await _iapService.completePurchase(purchaseDetails);
          }

          // 3. Close loading & show success message
          emit(
            state.copyWith(
              isPurchaseLoading: false,
              isRestoreLoading: false,
              isPurchaseSuccess: true,
              status: .success,
            ),
          );
          break;

        case .restored:
          // 2. Save purchase details locally (package, time, isPro status)
          await _settingRepository.savePurchaseDetails(
            packageId: state.selectedPlanId ?? purchaseDetails.productID,
            purchaseTime: purchaseDetails.transactionDate.toDateTime(),
            expiryTime: purchaseDetails.expiryTime,
          );

          // 2. Set purchase complete to store
          if (purchaseDetails.pendingCompletePurchase) {
            await _iapService.completePurchase(purchaseDetails);
          }

          // 3. Close loading & show success message
          emit(
            state.copyWith(
              isPurchaseLoading: false,
              isRestoreLoading: false,
              isRestoreSuccess: true,
              status: .success,
            ),
          );
          break;

        case .canceled:
          // Handle user cancel payment
          emit(
            state.copyWith(isPurchaseLoading: false, isRestoreLoading: false),
          );
          break;
      }
    }
  }

  void _startCloseButtonTimer() {
    _closeButtonTimer?.cancel();
    _closeButtonTimer = Timer(const Duration(seconds: 5), () {
      emit(state.copyWith(showCloseButton: true));
    });
  }

  void selectPlan(PlanType plan) {
    if (state.subscriptionPlans.isEmpty) return;

    final selectedPlan = state.subscriptionPlans.firstWhere(
      (item) => item.type == plan,
    );

    emit(state.copyWith(selectedPlanId: selectedPlan.product.id));
  }

  void onCarouselPageChanged(int page) {
    emit(state.copyWith(currentCarouselPage: page, shouldAnimateToPage: false));
  }

  Future<void> onRestore() async {
    emit(
      state.copyWith(
        isRestoreLoading: true,
        isRestoreSuccess: false,
        isRestoreFailure: false,
        errorMessage: const Nullable(null),
      ),
    );
    try {
      // Wait a bit to show loading
      await Future.delayed(const Duration(seconds: 1));
      await _iapService.restorePurchases();

      Future.delayed(const Duration(seconds: 4), () {
        if (state.isRestoreLoading) {
          emit(state.copyWith(isRestoreLoading: false, isRestoreFailure: true));
        }
      });
    } catch (e) {
      emit(
        state.copyWith(
          isRestoreLoading: false,
          isRestoreFailure: true,
          errorMessage: Nullable(e.toString()),
        ),
      );
    }
  }

  /// Execute payment flow for the selected subscription plan
  Future<void> onProceedPayment() async {
    final selectedId = state.selectedPlanId;

    // Ensure product list is available and an item is selected
    if (selectedId == null || state.subscriptionPlans.isEmpty) {
      emit(state.copyWith(status: .failure));
      return;
    }

    SubscriptionPlan? selectedPlan;
    for (final plan in state.subscriptionPlans) {
      if (plan.product.id == selectedId) {
        selectedPlan = plan;
        break;
      }
    }

    final productDetails = selectedPlan?.storeProduct as ProductDetails?;
    if (productDetails == null) {
      emit(state.copyWith(status: .failure));
      return;
    }

    emit(state.copyWith(isPurchaseLoading: true, status: .loading));

    try {
      final isPurchaseCompleted = await _iapService.purchase(productDetails);
      if (!isPurchaseCompleted) {
        emit(state.copyWith(isPurchaseLoading: false, status: .failure));
        return;
      }
    } catch (e) {
      emit(
        state.copyWith(
          isPurchaseLoading: false,
          errorMessage: Nullable(e.toString()),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _closeButtonTimer?.cancel();
    return super.close();
  }
}
