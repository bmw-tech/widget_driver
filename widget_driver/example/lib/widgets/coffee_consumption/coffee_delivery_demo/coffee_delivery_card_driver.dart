import 'dart:async';

import 'package:flutter/material.dart';
import 'package:widget_driver/widget_driver.dart';

import 'coffee_delivery_stream.dart';

class CoffeeDeliveryCardDriver extends WidgetDriver {
  CoffeeDeliveryCardDriver({
    required CoffeeDeliveryStream deliveryStream,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required NotifyWidgetBehavior notifyBehavior,
    this.showFlushButton = false,
  })  : _deliveryStream = deliveryStream,
        super(notifyBehavior: notifyBehavior);

  final CoffeeDeliveryStream _deliveryStream;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final bool showFlushButton;

  StreamSubscription<int>? _subscription;
  int _deliveredCount = 0;
  int _updateCount = 0;

  int get deliveredCount => _deliveredCount;
  int get updateCount => _updateCount;

  @override
  void didInitDriver() {
    addListener(() {
      if (_deliveredCount > 0) {
        _updateCount += 1;
      }
    });

    _subscription = _deliveryStream.stream.listen((order) {
      if (order == 0) {
        _deliveredCount = 0;
        _updateCount = 0;
        notifyWidget(behavior: const NotifyWidgetBehavior.immediate());
        return;
      }
      _deliveredCount = order;
      notifyWidget();
    });
  }

  /// Demonstrates overriding the driver's default [NotifyWidgetBehavior]
  /// with an immediate per-call notification.
  void flushNow() {
    notifyWidget(behavior: const NotifyWidgetBehavior.immediate());
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

class _TestCoffeeDeliveryCardDriver extends TestDriver implements CoffeeDeliveryCardDriver {
  @override
  String get title => 'Immediate';

  @override
  String get subtitle => 'Updates on every order';

  @override
  IconData get icon => Icons.bolt;

  @override
  Color get accentColor => Colors.blue;

  @override
  bool get showFlushButton => false;

  @override
  int get deliveredCount => 0;

  @override
  int get updateCount => 0;

  @override
  void flushNow() {}
}

class CoffeeDeliveryCardDriverProvider extends WidgetDriverProvider<CoffeeDeliveryCardDriver> {
  CoffeeDeliveryCardDriverProvider({
    required this.deliveryStream,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.notifyBehavior,
    this.showFlushButton = false,
  });

  final CoffeeDeliveryStream deliveryStream;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final NotifyWidgetBehavior notifyBehavior;
  final bool showFlushButton;

  @override
  CoffeeDeliveryCardDriver buildDriver() {
    return CoffeeDeliveryCardDriver(
      deliveryStream: deliveryStream,
      title: title,
      subtitle: subtitle,
      icon: icon,
      accentColor: accentColor,
      notifyBehavior: notifyBehavior,
      showFlushButton: showFlushButton,
    );
  }

  @override
  CoffeeDeliveryCardDriver buildTestDriver() {
    return _TestCoffeeDeliveryCardDriver();
  }
}
