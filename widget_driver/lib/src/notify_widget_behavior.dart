import 'package:meta/meta.dart';

/// Controls how calls to `WidgetDriver.notifyWidget` are scheduled.
@immutable
sealed class NotifyWidgetBehavior {
  const NotifyWidgetBehavior();

  /// Triggers a widget update synchronously on every call (default).
  const factory NotifyWidgetBehavior.immediate() = ImmediateNotifyBehavior;

  /// Delays the widget update until [duration] has elapsed since the last call.
  const factory NotifyWidgetBehavior.debounce(Duration duration) = DebounceNotifyBehavior;

  /// Triggers a widget update immediately, then suppresses further updates for
  /// [duration]. If [trailing] is `true` and additional calls occur during the
  /// cooldown window, one final update is emitted when the window ends.
  const factory NotifyWidgetBehavior.throttle(
    Duration duration, {
    bool trailing,
  }) = ThrottleNotifyBehavior;
}

/// Immediately notifies the widget on every call.
final class ImmediateNotifyBehavior extends NotifyWidgetBehavior {
  const ImmediateNotifyBehavior();

  @override
  bool operator ==(Object other) => other is ImmediateNotifyBehavior;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'NotifyWidgetBehavior.immediate()';
}

/// Debounces notifications by [duration].
final class DebounceNotifyBehavior extends NotifyWidgetBehavior {
  const DebounceNotifyBehavior(this.duration);

  final Duration duration;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is DebounceNotifyBehavior && other.duration == duration);

  @override
  int get hashCode => Object.hash(runtimeType, duration);

  @override
  String toString() => 'NotifyWidgetBehavior.debounce($duration)';
}

/// Throttles notifications to at most one per [duration] window.
final class ThrottleNotifyBehavior extends NotifyWidgetBehavior {
  const ThrottleNotifyBehavior(
    this.duration, {
    this.trailing = true,
  });

  final Duration duration;
  final bool trailing;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ThrottleNotifyBehavior && other.duration == duration && other.trailing == trailing);

  @override
  int get hashCode => Object.hash(runtimeType, duration, trailing);

  @override
  String toString() => 'NotifyWidgetBehavior.throttle($duration, trailing: $trailing)';
}
