import 'package:flutter/material.dart';
import 'package:widget_driver/widget_driver.dart';

import 'coffee_delivery_card.dart';
import 'coffee_delivery_stream.dart';

class CoffeeDeliveryDemoPage extends StatefulWidget {
  const CoffeeDeliveryDemoPage({Key? key}) : super(key: key);

  @override
  State<CoffeeDeliveryDemoPage> createState() => _CoffeeDeliveryDemoPageState();
}

class _CoffeeDeliveryDemoPageState extends State<CoffeeDeliveryDemoPage> {
  final _deliveryStream = CoffeeDeliveryStream();
  int _burstCount = 10;

  @override
  void dispose() {
    _deliveryStream.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coffee Delivery Demo'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StreamBuilder<int>(
              stream: _deliveryStream.stream,
              initialData: _deliveryStream.orderCount,
              builder: (context, snapshot) {
                return Text(
                  'Total Orders Sent: ${snapshot.data ?? 0}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'Burst size: $_burstCount',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                Expanded(
                  child: Slider(
                    value: _burstCount.toDouble(),
                    min: 1,
                    max: 50,
                    divisions: 49,
                    label: '$_burstCount',
                    onChanged: (value) {
                      setState(() {
                        _burstCount = value.round();
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _deliveryStream.orderOne,
                  icon: const Icon(Icons.local_cafe),
                  label: const Text('+1 Coffee'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _deliveryStream.orderBurst(count: _burstCount),
                  icon: const Icon(Icons.fast_forward),
                  label: Text('Burst x$_burstCount'),
                ),
                OutlinedButton.icon(
                  onPressed: _deliveryStream.reset,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CoffeeDeliveryCard(
              deliveryStream: _deliveryStream,
              title: 'Immediate',
              subtitle: 'Notifies the widget on every order',
              icon: Icons.bolt,
              accentColor: Colors.blue,
              notifyBehavior: const NotifyWidgetBehavior.immediate(),
            ),
            CoffeeDeliveryCard(
              deliveryStream: _deliveryStream,
              title: 'Throttle (2s)',
              subtitle: 'Notifies immediately, then at most once per 2s (with trailing update)',
              icon: Icons.speed,
              accentColor: Colors.orange,
              notifyBehavior: const NotifyWidgetBehavior.throttle(Duration(seconds: 2)),
            ),
            CoffeeDeliveryCard(
              deliveryStream: _deliveryStream,
              title: 'Debounce (2s)',
              subtitle: 'Waits 2s after the last order before notifying',
              icon: Icons.hourglass_bottom,
              accentColor: Colors.green,
              notifyBehavior: const NotifyWidgetBehavior.debounce(Duration(seconds: 2)),
              showFlushButton: true,
            ),
          ],
        ),
      ),
    );
  }
}
