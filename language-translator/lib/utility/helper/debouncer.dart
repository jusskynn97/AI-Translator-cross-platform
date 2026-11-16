import 'dart:async';
import 'package:flutter/foundation.dart';

class Debouncer {
  Debouncer({this.duration = const Duration(milliseconds: 300)});

  final Duration duration;
  Timer? _timer;

  /// Run [action] after a time [duration].
  /// If call back before end of time, [action] will be canceled
  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(duration, action);
  }

  /// Dispose timer when pause or dispose
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  /// Check timer is active
  bool get isActive => _timer?.isActive ?? false;
}
