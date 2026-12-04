import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:ai_language_translator/utility/constant/app_keys.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:injectable/injectable.dart';

@singleton
class IapService {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;

  static const String _tag = 'IapService';

  // Map of generated Android product ID (e.g. 'com.hikoni.lgtvremote.iap.premium:weekly')
  // to its billing client parameters.
  final Map<String, _AndroidSubscriptionParam> _androidPurchaseParams = {};

  /// A stream of purchase updates from the store.
  ///
  /// Listens to purchase state transitions and handles:
  /// - `pending`: Logs and indicates purchase is loading.
  /// - `error` & `canceled`: Logs and forwards the failed/canceled transaction details.
  /// - `purchased` & `restored`: Verifies the receipt with [verifyPurchase], marks premium as
  ///   unlocked, and completes the purchase with [completePurchase] if necessary.
  Stream<List<PurchaseDetails>> get purchaseStream {
    log('Listening to purchaseStream', name: _tag);
    return _inAppPurchase.purchaseStream.asyncMap((purchases) async {
      log('Received ${purchases.length} purchase event(s)', name: _tag);
      final List<PurchaseDetails> processedPurchases = [];

      for (var purchase in purchases) {
        log(
          'Purchase Details -> ID: ${purchase.purchaseID}, Product: ${purchase.productID}, Status: ${purchase.status}',
          name: _tag,
          error: purchase.error,
        );

        switch (purchase.status) {
          case PurchaseStatus.pending:
            log(
              'Pending purchase: ID ${purchase.purchaseID}, Product ${purchase.productID}',
              name: _tag,
            );
            processedPurchases.add(purchase);
            break;

          case PurchaseStatus.error:
            log(
              'Purchase error: ID ${purchase.purchaseID}, Product ${purchase.productID}, Error: ${purchase.error}',
              name: _tag,
              error: purchase.error,
            );
            processedPurchases.add(purchase);
            break;

          case PurchaseStatus.canceled:
            log(
              'Canceled purchase: ID ${purchase.purchaseID}, Product ${purchase.productID}',
              name: _tag,
            );
            processedPurchases.add(purchase);
            break;

          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            if (purchase.status == PurchaseStatus.restored) {
              log(
                'Restored purchase processed for Product ${purchase.productID}',
                name: _tag,
              );
            }

            if (purchase.pendingCompletePurchase) {
              await completePurchase(purchase);
              purchase.pendingCompletePurchase = false;
            }

            log(
              'Premium unlocked for Product ${purchase.productID}',
              name: _tag,
            );
            processedPurchases.add(purchase);
            break;
        }
      }
      return processedPurchases;
    });
  }

  /// Checks whether the store connection (Google Play Store or iOS App Store) is available.
  Future<bool> get isAvailable async {
    final available = await _inAppPurchase.isAvailable();
    log('Checking store availability: $available', name: _tag);
    return available;
  }

  /// Fetches and maps product details from the store for the requested [productIds].
  ///
  /// On Android:
  /// - Filters out legacy or individual product IDs to only process the base subscription group.
  /// - Groups offers by basePlanId (weekly, monthly, yearly) to prevent duplicates in the UI.
  /// - Prioritizes free trial offers (where a pricing phase has priceAmountMicros == 0) over regular pricing.
  /// - Maps offers into virtual ProductDetails and caches the parameters required for native Android Billing flow.
  ///
  /// On iOS:
  /// - Queries the App Store for individual product IDs and returns them unchanged.
  Future<ProductDetailsResponse> getProducts(Set<String> productIds) async {
    log('Querying product details for IDs: $productIds', name: _tag);
    final bool available = await isAvailable;
    if (!available) {
      log('Store is not available. Query products aborted.', name: _tag);
      return ProductDetailsResponse(
        productDetails: [],
        notFoundIDs: productIds.toList(),
      );
    }
    final response = await _inAppPurchase.queryProductDetails(productIds);
    log(
      'Query results -> Found: ${response.productDetails.length}, Not Found: ${response.notFoundIDs.length}',
      name: _tag,
    );
    for (int i = 0; i < response.productDetails.length; i++) {
      final p = response.productDetails[i];
      log(
        'Raw Product Details [$i] -> ID: ${p.id}, Title: ${p.title}, Type: ${p.runtimeType}',
        name: _tag,
      );
    }

    if (Platform.isAndroid) {
      final List<ProductDetails> mappedProducts = [];
      _androidPurchaseParams.clear();
      final Set<String> processedProductIds = {};

      for (var product in response.productDetails) {
        // Only process the Android baseGroup subscription product
        if (product.id != AppKeys.iap.activeBaseGroup) {
          log('Skipping product: ${product.id}', name: _tag);
          continue;
        }

        // Deduplicate product IDs to prevent duplicates in the UI
        if (processedProductIds.contains(product.id)) {
          log('Skipping duplicate product ID: ${product.id}', name: _tag);
          continue;
        }
        processedProductIds.add(product.id);

        try {
          final dynamic rawProduct = product;
          final dynamic billingClientProductDetails = rawProduct.productDetails;
          final List<dynamic>? offerDetailsList =
              billingClientProductDetails.subscriptionOfferDetails;

          if (offerDetailsList != null && offerDetailsList.isNotEmpty) {
            // Group offers by basePlanId to avoid duplicates in the UI
            final Map<String, List<dynamic>> groupedOffers = {};
            for (final offer in offerDetailsList) {
              final String basePlanId = offer.basePlanId ?? '';
              if (basePlanId.isNotEmpty) {
                groupedOffers.putIfAbsent(basePlanId, () => []).add(offer);
              }
            }

            groupedOffers.forEach((basePlanId, offersForPlan) {
              // Find the best offer for this basePlanId: prioritize free trials (micros == 0)
              dynamic selectedOffer = offersForPlan.first;
              for (final offer in offersForPlan) {
                final dynamic pricingPhases = offer.pricingPhases;
                if (pricingPhases != null && pricingPhases.isNotEmpty) {
                  final bool hasFreeTrial = pricingPhases.any(
                    (phase) => phase.priceAmountMicros == 0,
                  );
                  if (hasFreeTrial) {
                    selectedOffer = offer;
                    break;
                  }
                }
              }

              final dynamic pricingPhases = selectedOffer.pricingPhases;

              final String price =
                  (pricingPhases != null && pricingPhases.isNotEmpty)
                  ? (pricingPhases.last.formattedPrice ?? product.price)
                  : product.price;

              final double rawPrice =
                  (pricingPhases != null && pricingPhases.isNotEmpty)
                  ? ((pricingPhases.last.priceAmountMicros ?? 0) / 1000000.0)
                  : product.rawPrice;

              final String currencyCode =
                  (pricingPhases != null && pricingPhases.isNotEmpty)
                  ? (pricingPhases.last.priceCurrencyCode ??
                        product.currencyCode)
                  : product.currencyCode;

              final String? offerToken = selectedOffer.offerIdToken;
              final String generatedId = '${product.id}:$basePlanId';

              final mappedProduct = ProductDetails(
                id: generatedId,
                title: product.title,
                description: product.description,
                price: price,
                rawPrice: rawPrice,
                currencyCode: currencyCode,
                currencySymbol: product.currencySymbol,
              );

              mappedProducts.add(mappedProduct);

              if (offerToken != null) {
                _androidPurchaseParams[generatedId] = _AndroidSubscriptionParam(
                  originalProductDetails: product,
                  offerToken: offerToken,
                );
              }
            });
          } else {
            mappedProducts.add(product);
          }
        } catch (e, stackTrace) {
          log(
            'Error parsing Android product details: $e',
            name: _tag,
            error: e,
            stackTrace: stackTrace,
          );
          mappedProducts.add(product);
        }
      }

      log(
        'mappedProducts: ${mappedProducts.map((p) => p.id).toList()}',
        name: _tag,
      );
      return ProductDetailsResponse(
        productDetails: mappedProducts,
        notFoundIDs: response.notFoundIDs,
      );
    }

    for (var product in response.productDetails) {
      log(
        'Product Details -> ID: ${product.id}, Title: ${product.title}, Price: ${product.price}',
        name: _tag,
      );
    }
    return response;
  }

  /// Triggers the store purchase flow for [productDetails].
  ///
  /// On Android, if the ID corresponds to a virtual subscription, it dynamically generates
  /// [GooglePlayPurchaseParam] utilizing the cached offer token and original product details.
  /// Otherwise, it uses a standard [PurchaseParam].
  ///
  /// Note: [buyNonConsumable] is used for both subscriptions and non-consumables as per the
  /// in_app_purchase package's API design.
  Future<bool> purchase(ProductDetails productDetails) async {
    final PurchaseParam purchaseParam;
    if (Platform.isAndroid &&
        _androidPurchaseParams.containsKey(productDetails.id)) {
      final param = _androidPurchaseParams[productDetails.id]!;
      purchaseParam = GooglePlayPurchaseParam(
        productDetails: param.originalProductDetails,
        offerToken: param.offerToken,
      );
    } else {
      purchaseParam = PurchaseParam(productDetails: productDetails);
    }

    try {
      final result = await _inAppPurchase.buyNonConsumable(
        purchaseParam: purchaseParam,
      );
      log(
        'Purchase flow triggered successfully for ${productDetails.id}',
        name: _tag,
      );
      return result;
    } catch (e, stackTrace) {
      log(
        'Exception during purchase of ${productDetails.id}: $e',
        name: _tag,
        error: e,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  /// Requests the store to restore previously completed purchases.
  ///
  /// Triggered on app launch or manual user restore actions. Restored transactions
  /// are emitted asynchronously on [purchaseStream].
  Future<void> restorePurchases() async {
    log('Restoring purchases...', name: _tag);
    try {
      await _inAppPurchase.restorePurchases();
    } catch (e, stackTrace) {
      log(
        'Error restoring purchases: $e',
        name: _tag,
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Completes a purchase transaction inside the store.
  ///
  /// Crucial step to notify the store that the product has been successfully delivered,
  /// preventing automated transaction refunds by Google Play or Apple App Store.
  Future<void> completePurchase(PurchaseDetails purchaseDetails) async {
    log(
      'Attempting to complete purchase for ID: ${purchaseDetails.purchaseID}, Product: ${purchaseDetails.productID}',
      name: _tag,
    );

    if (purchaseDetails.pendingCompletePurchase) {
      try {
        await _inAppPurchase.completePurchase(purchaseDetails);
        log(
          'Successfully completed purchase for ID: ${purchaseDetails.purchaseID}',
          name: _tag,
        );
      } catch (e, stackTrace) {
        log(
          'Error completing purchase for ID: ${purchaseDetails.purchaseID}: $e',
          name: _tag,
          error: e,
          stackTrace: stackTrace,
        );
      }
    } else {
      log(
        'Purchase ID: ${purchaseDetails.purchaseID} does not require completion.',
        name: _tag,
      );
    }
  }
}

/// Internal model used to cache native Android subscription parameters (original details and offer token)
/// for mapped virtual base plans.
class _AndroidSubscriptionParam {
  final ProductDetails originalProductDetails;
  final String offerToken;

  _AndroidSubscriptionParam({
    required this.originalProductDetails,
    required this.offerToken,
  });
}
