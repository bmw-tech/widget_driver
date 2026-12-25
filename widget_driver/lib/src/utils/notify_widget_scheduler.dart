import 'dart:async';

import '../notify_widget_behavior.dart';

/// Internal scheduler owned by `WidgetDriver` to execute [NotifyWidgetBehavior].
class NotifyWidgetScheduler {
  Timer? _debounceTimer;
  Timer? _throttleTimer;
  bool _hasPendingTrailing = false;
  bool _isDisposed = false;

  void schedule(NotifyWidgetBehavior behavior, void Function() onNotify) {
    if (_isDisposed) {
      return;
    }

    switch (behavior) {
      case ImmediateNotifyBehavior():
        _cancelDebounce();
        _hasPendingTrailing = false;
        onNotify();

      case DebounceNotifyBehavior(:final duration):
        _cancelDebounce();
        if (duration <= Duration.zero) {
          onNotify();
          return;
        }
        _debounceTimer = Timer(duration, () {
          _debounceTimer = null;
          if (!_isDisposed) {
            onNotify();
          }
        });

      case ThrottleNotifyBehavior(:final duration, :final trailing):
        if (duration <= Duration.zero) {
          onNotify();
          return;
        }
        if (_throttleTimer == null) {
          _cancelDebounce();
          onNotify();
          _startThrottleWindow(duration, trailing: trailing, onNotify: onNotify);
        } else if (trailing) {
          _hasPendingTrailing = true;
        }
    }
  }

  void _startThrottleWindow(
    Duration duration, {
    required bool trailing,
    required void Function() onNotify,
  }) {
    _throttleTimer = Timer(duration, () {
      _throttleTimer = null;
      if (_isDisposed) {
        return;
      }
      if (trailing && _hasPendingTrailing) {
        _hasPendingTrailing = false;
        onNotify();
        _startThrottleWindow(duration, trailing: trailing, onNotify: onNotify);
      }
    });
  }

  void _cancelDebounce() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
  }

  void dispose() {
    _isDisposed = true;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _throttleTimer?.cancel();
    _throttleTimer = null;
    _hasPendingTrailing = false;
  }
}
