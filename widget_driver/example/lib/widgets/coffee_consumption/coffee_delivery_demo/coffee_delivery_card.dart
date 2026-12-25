import 'package:flutter/material.dart';
import 'package:widget_driver/widget_driver.dart';

import 'coffee_delivery_card_driver.dart';
import 'coffee_delivery_stream.dart';

class CoffeeDeliveryCard extends DrivableWidget<CoffeeDeliveryCardDriver> {
  CoffeeDeliveryCard({
    Key? key,
    required CoffeeDeliveryStream deliveryStream,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required NotifyWidgetBehavior notifyBehavior,
    bool showFlushButton = false,
  })  : _driverProvider = CoffeeDeliveryCardDriverProvider(
          deliveryStream: deliveryStream,
          title: title,
          subtitle: subtitle,
          icon: icon,
          accentColor: accentColor,
          notifyBehavior: notifyBehavior,
          showFlushButton: showFlushButton,
        ),
        super(key: key);

  final CoffeeDeliveryCardDriverProvider _driverProvider;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(driver.icon, color: driver.accentColor),
                const SizedBox(width: 8),
                Text(
                  driver.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              driver.subtitle,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _MetricTile(
                  label: 'Delivered',
                  value: '${driver.deliveredCount}',
                  color: driver.accentColor,
                ),
                _MetricTile(
                  label: 'Widget Updates',
                  value: '${driver.updateCount}',
                  color: driver.accentColor,
                ),
                if (driver.showFlushButton)
                  OutlinedButton(
                    onPressed: driver.flushNow,
                    child: const Text('Flush Now'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  WidgetDriverProvider<CoffeeDeliveryCardDriver> get driverProvider => _driverProvider;
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}
