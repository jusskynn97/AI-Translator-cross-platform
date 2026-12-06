import 'dart:async';

import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:ai_language_translator/application/router/router_key.dart';

/// Monitors app lifecycle events and broadcasts [AppLifecycleState].
///
/// Register via [GlobalViewModel.initialize] or services, and dispose via
/// [GlobalViewModel.close] to avoid memory leaks.
@lazySingleton
class AppLifecycleObserver with WidgetsBindingObserver {
  /// Controller to broadcast app lifecycle state changes.
  final _lifecycleController = StreamController<AppLifecycleState>.broadcast();
  Stream<AppLifecycleState> get onLifecycleChange =>
      _lifecycleController.stream;

  bool _isObserving = false;
  bool _isDisposed = false;

  /// Flag use for unload admob in specific cases like (payment, ...etc)
  bool _isFlowLocked = false;

  void lockAdTrigger() => _isFlowLocked = true;
  void unlockAdTrigger() => _isFlowLocked = false;

  /// Checks if App Open Ad should be shown on resume (not locked and not in dialog).
  bool get canTriggerAdOnResume {
    if (_isFlowLocked) return false;

    bool isDialogOpen = false;
    RouterKey.rootNavigatorKey.currentState?.popUntil((route) {
      if (route is DialogRoute) {
        isDialogOpen = true;
      }
      return true;
    });
    return !isDialogOpen;
  }

  /// Start listening to lifecycle changes. Safe to call multiple times.
  void startObserving() {
    if (_isObserving) return;
    WidgetsBinding.instance.addObserver(this);
    _isObserving = true;
  }

  /// Stop listening to lifecycle changes.
  void stopObserving() {
    if (!_isObserving) return;
    WidgetsBinding.instance.removeObserver(this);
    _isObserving = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycleController.add(state);
  }

  /// Releases the lifecycle observer and closes all event streams.
  /// Safe to call multiple times.
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    stopObserving();
    _lifecycleController.close();
  }
}
