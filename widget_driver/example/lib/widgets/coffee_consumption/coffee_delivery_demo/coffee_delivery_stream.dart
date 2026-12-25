import 'dart:async';

/// Emits coffee delivery orders on a broadcast stream so multiple drivers
/// can subscribe and demonstrate different [NotifyWidgetBehavior] strategies.
class CoffeeDeliveryStream {
  final _controller = StreamController<int>.broadcast();
  Timer? _burstTimer;
  int _orderCount = 0;

  int get orderCount => _orderCount;

  Stream<int> get stream => _controller.stream;

  void orderOne() {
    _orderCount += 1;
    _controller.add(_orderCount);
  }

  void orderBurst({
    int count = 10,
    Duration interval = const Duration(milliseconds: 100),
  }) {
    _burstTimer?.cancel();
    var remaining = count;
    if (remaining <= 0) return;

    orderOne();
    remaining -= 1;
    if (remaining <= 0) return;

    _burstTimer = Timer.periodic(interval, (timer) {
      if (remaining <= 0) {
        timer.cancel();
        _burstTimer = null;
        return;
      }
      orderOne();
      remaining -= 1;
      if (remaining <= 0) {
        timer.cancel();
        _burstTimer = null;
      }
    });
  }

  void reset() {
    _burstTimer?.cancel();
    _burstTimer = null;
    _orderCount = 0;
    _controller.add(0);
  }

  void dispose() {
    _burstTimer?.cancel();
    _burstTimer = null;
    _controller.close();
  }
}
