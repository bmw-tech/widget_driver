import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widget_driver/widget_driver.dart';
import 'package:widget_driver_test/widget_driver_test.dart';

void main() {
  group('WidgetDriver:', () {
    group('Updating:', () {
      testWidgets('Never calling notifyWidget never triggers listener to emit', (WidgetTester tester) async {
        int numberOfDriverListenersEmits = 0;

        final driverTester = await tester.getDriverTester(
          driverBuilder: () => _ConcreteWidgetDriver(),
        );
        final driver = driverTester.driver;
        driver.addListener(() {
          numberOfDriverListenersEmits += 1;
        });

        await driverTester.verifyNoMoreCallsToNotifyWidget();

        expect(numberOfDriverListenersEmits, equals(0));
      });

      testWidgets('Calling notifyWidget once triggers listener to emit once', (WidgetTester tester) async {
        int numberOfDriverListenersEmits = 0;

        final driverTester = await tester.getDriverTester(
          driverBuilder: () => _ConcreteWidgetDriver(),
        );
        final driver = driverTester.driver;
        driver.addListener(() {
          numberOfDriverListenersEmits += 1;
        });

        driver.notifyWidget();
        await driverTester.waitForNotifyWidget();
        await driverTester.verifyNoMoreCallsToNotifyWidget();

        expect(numberOfDriverListenersEmits, equals(1));
      });

      testWidgets('Calling notifyWidget three times triggers listener to emit three times',
          (WidgetTester tester) async {
        int numberOfDriverListenersEmits = 0;

        final driverTester = await tester.getDriverTester(
          driverBuilder: () => _ConcreteWidgetDriver(),
        );
        final driver = driverTester.driver;
        driver.addListener(() {
          numberOfDriverListenersEmits += 1;
        });

        driver.notifyWidget();
        driver.notifyWidget();
        driver.notifyWidget();

        await driverTester.waitForNotifyWidget(numberOfCalls: 3);
        await driverTester.verifyNoMoreCallsToNotifyWidget();

        expect(numberOfDriverListenersEmits, equals(3));
      });
    });

    group('NotifyWidgetBehavior:', () {
      testWidgets('Debounce collapses rapid notifyWidget calls into a single notification',
          (WidgetTester tester) async {
        int emits = 0;

        final driverTester = await tester.getDriverTester(
          driverBuilder: () => _ConcreteWidgetDriver(
            notifyBehavior: const NotifyWidgetBehavior.debounce(Duration(milliseconds: 100)),
          ),
        );
        final driver = driverTester.driver;
        driver.addListener(() => emits += 1);

        driver.notifyWidget();
        driver.notifyWidget();
        driver.notifyWidget();

        expect(emits, equals(0));

        await tester.pump(const Duration(milliseconds: 50));
        expect(emits, equals(0));

        // Another call resets the debounce window.
        driver.notifyWidget();
        await tester.pump(const Duration(milliseconds: 60));
        expect(emits, equals(0));

        await tester.pump(const Duration(milliseconds: 50));
        expect(emits, equals(1));
      });

      testWidgets('Throttle with trailing: true emits immediately and once after cooldown',
          (WidgetTester tester) async {
        int emits = 0;

        final driverTester = await tester.getDriverTester(
          driverBuilder: () => _ConcreteWidgetDriver(
            notifyBehavior: const NotifyWidgetBehavior.throttle(Duration(milliseconds: 100)),
          ),
        );
        final driver = driverTester.driver;
        driver.addListener(() => emits += 1);

        driver.notifyWidget();
        expect(emits, equals(1));

        // Calls during cooldown are collapsed into a single trailing notification.
        driver.notifyWidget();
        driver.notifyWidget();
        expect(emits, equals(1));

        await tester.pump(const Duration(milliseconds: 100));
        expect(emits, equals(2));

        // No further calls during the second cooldown window -> no more emits.
        await tester.pump(const Duration(milliseconds: 100));
        expect(emits, equals(2));
      });

      testWidgets('Throttle with trailing: false drops calls during cooldown', (WidgetTester tester) async {
        int emits = 0;

        final driverTester = await tester.getDriverTester(
          driverBuilder: () => _ConcreteWidgetDriver(
            notifyBehavior: const NotifyWidgetBehavior.throttle(
              Duration(milliseconds: 100),
              trailing: false,
            ),
          ),
        );
        final driver = driverTester.driver;
        driver.addListener(() => emits += 1);

        driver.notifyWidget();
        driver.notifyWidget();
        driver.notifyWidget();
        expect(emits, equals(1));

        await tester.pump(const Duration(milliseconds: 100));
        expect(emits, equals(1));

        // Next call after cooldown emits immediately again.
        driver.notifyWidget();
        expect(emits, equals(2));

        await tester.pump(const Duration(milliseconds: 100));
      });

      testWidgets('Per-call behavior overrides driver default', (WidgetTester tester) async {
        int emits = 0;

        final driverTester = await tester.getDriverTester(
          driverBuilder: () => _ConcreteWidgetDriver(
            notifyBehavior: const NotifyWidgetBehavior.debounce(Duration(milliseconds: 100)),
          ),
        );
        final driver = driverTester.driver;
        driver.addListener(() => emits += 1);

        // Schedule debounced call, then override with immediate.
        driver.notifyWidget();
        expect(emits, equals(0));

        driver.notifyWidget(behavior: const NotifyWidgetBehavior.immediate());
        expect(emits, equals(1));

        // Pending debounce timer was cancelled, so no extra emit fires later.
        await tester.pump(const Duration(milliseconds: 150));
        expect(emits, equals(1));
      });

      testWidgets('Per-call debounce overrides default immediate behavior', (WidgetTester tester) async {
        int emits = 0;

        final driverTester = await tester.getDriverTester(
          driverBuilder: () => _ConcreteWidgetDriver(),
        );
        final driver = driverTester.driver;
        driver.addListener(() => emits += 1);

        const debounce = NotifyWidgetBehavior.debounce(Duration(milliseconds: 100));
        driver.notifyWidget(behavior: debounce);
        driver.notifyWidget(behavior: debounce);
        expect(emits, equals(0));

        await tester.pump(const Duration(milliseconds: 100));
        expect(emits, equals(1));
      });

      testWidgets('Zero or negative duration notifies immediately', (WidgetTester tester) async {
        int emits = 0;

        final driverTester = await tester.getDriverTester(
          driverBuilder: () => _ConcreteWidgetDriver(),
        );
        final driver = driverTester.driver;
        driver.addListener(() => emits += 1);

        driver.notifyWidget(behavior: const NotifyWidgetBehavior.debounce(Duration.zero));
        driver.notifyWidget(behavior: const NotifyWidgetBehavior.throttle(Duration(milliseconds: -10)));
        expect(emits, equals(2));
      });

      testWidgets('Disposing driver cancels pending debounce and throttle timers', (WidgetTester tester) async {
        int emits = 0;

        final driverTester = await tester.getDriverTester(
          driverBuilder: () => _ConcreteWidgetDriver(
            notifyBehavior: const NotifyWidgetBehavior.debounce(Duration(milliseconds: 100)),
          ),
        );
        final driver = driverTester.driver;
        driver.addListener(() => emits += 1);

        driver.notifyWidget();
        driver.notifyWidget(behavior: const NotifyWidgetBehavior.throttle(Duration(milliseconds: 100)));
        driver.notifyWidget(behavior: const NotifyWidgetBehavior.throttle(Duration(milliseconds: 100)));
        expect(emits, equals(1));

        // Remove widget to trigger driver.dispose() while timers are active.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 200));

        expect(emits, equals(1));
      });
    });

    group('Lifecycle:', () {
      testWidgets('Calls dispose when driver gets deallocated', (WidgetTester tester) async {
        bool disposeWasCalled = false;

        final driverTester = await tester.getDriverTester(
          driverBuilder: () => _ConcreteWidgetDriver(),
        );
        final driver = driverTester.driver;
        driver.disposedCallback = () {
          disposeWasCalled = true;
        };

        // Here we put a new widget in the test-screen.
        // This will remove the widget which contains our
        await tester.pumpWidget(const SizedBox.shrink());

        expect(disposeWasCalled, true);
      });

      testWidgets('Does not call dispose when the driver never gets deallocated', (WidgetTester tester) async {
        bool disposeWasCalled = false;

        final driverTester = await tester.getDriverTester(
          driverBuilder: () => _ConcreteWidgetDriver(),
        );
        final driver = driverTester.driver;
        driver.disposedCallback = () {
          disposeWasCalled = true;
        };

        await tester.pumpAndSettle(const Duration(milliseconds: 200));

        expect(disposeWasCalled, false);
      });

      testWidgets('Calls didInitDriver one time after constructor and didUpdateBuildContext was called',
          (WidgetTester tester) async {
        late bool _didCallConstructor;
        late int _didUpdateBuildContextCallCount;

        await tester.getDriverTester(
          driverBuilder: () => _ConcreteWidgetDriver(
            didInitCallback: (didCallConstructor, didUpdateBuildContextCallCount) {
              _didCallConstructor = didCallConstructor;
              _didUpdateBuildContextCallCount = didUpdateBuildContextCallCount;
            },
          ),
        );

        await tester.pumpAndSettle(const Duration(milliseconds: 200));

        expect(_didCallConstructor, true);
        expect(_didUpdateBuildContextCallCount, 1);
      });
    });
  });

  group('TestDriver Base Class:', () {
    test('Adding listener and calling `notifyWidget` does nothing', () async {
      final testDriver = _ConcreteTestDriver();
      bool addListenerWasCalled = false;
      testDriver.addListener(() {
        addListenerWasCalled = true;
      });
      testDriver.notifyWidget();
      await Future.delayed(const Duration(milliseconds: 200));
      expect(addListenerWasCalled, false);
    });

    testWidgets('Does not call dispose when driver gets deallocated', (WidgetTester tester) async {
      bool disposeWasCalled = false;

      final driverTester = await tester.getDriverTester(
        driverBuilder: () => _ConcreteTestDriver(),
      );
      final driver = driverTester.driver;
      driver.disposedCallback = () {
        disposeWasCalled = true;
      };

      // Here we put a new widget in the test-screen.
      // This will remove the widget which contains our
      await tester.pumpWidget(const SizedBox.shrink());

      expect(disposeWasCalled, false);
    });

    testWidgets('Calling function with no placeholder implementation throws', (WidgetTester tester) async {
      bool didThrowNoSuchMethodError = false;
      final driverTester = await tester.getDriverTester(
        driverBuilder: () => _ConcreteTestDriver(),
      );
      final driver = driverTester.driver;
      try {
        driver.someEmptyFunction();
      } on NoSuchMethodError {
        didThrowNoSuchMethodError = true;
      }
      expect(didThrowNoSuchMethodError, true);
    });
  });
}

/// A concrete implementation of the abstract `WidgetDriver`.
/// Since the `WidgetDriver` is abstract, we cannot create an instance of it.
/// To be able to create an instance of the driver which we can use for testing,
/// we create a `ConcreteWidgetDriver` which is only used in these tests.
class _ConcreteWidgetDriver extends WidgetDriver {
  bool _didCallConstructor = false;
  int _didUpdateBuildContextCallCount = 0;

  void Function(bool didCallConstructor, int didUpdateBuildContextCallCount)? didInitCallback;
  VoidCallback? disposedCallback;

  _ConcreteWidgetDriver({
    this.didInitCallback,
    super.notifyBehavior,
  }) {
    _didCallConstructor = true;
  }

  void someEmptyFunction() {}

  @override
  void dispose() {
    if (disposedCallback != null) {
      disposedCallback!();
    }
    super.dispose();
  }

  @override
  void didInitDriver() {
    if (didInitCallback != null) {
      didInitCallback!(_didCallConstructor, _didUpdateBuildContextCallCount);
    }
  }

  @override
  void didUpdateBuildContext(BuildContext context) {
    _didUpdateBuildContextCallCount += 1;
  }
}

class _ConcreteTestDriver extends TestDriver implements _ConcreteWidgetDriver {
  @override
  VoidCallback? disposedCallback;
}
