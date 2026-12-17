import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Turns [child] upside down while the phone is held upside down, so a QR
/// code faces the person across the table. Thresholds keep it from flickering
/// near level, and without a motion sensor (desktop, web, a failing sensor)
/// it never turns.
class MotionUpsideDown extends StatefulWidget {
  const MotionUpsideDown({
    super.key,
    required this.child,
    this.isEnabled = true,
    this.initiallyFlipped = false,
  });

  final Widget child;
  final bool isEnabled;
  final bool initiallyFlipped;

  /// The motion source; tests replace it to tilt the device.
  @visibleForTesting
  static Stream<AccelerometerEvent> Function() accelerometer = () =>
      accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval);

  /// Whether the nearest [MotionUpsideDown] above [context] is turned.
  static bool isFlipped(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FlipState>()?.isFlipped ??
      false;

  @override
  State<MotionUpsideDown> createState() => _MotionUpsideDownState();
}

class _FlipState extends InheritedWidget {
  const _FlipState({required this.isFlipped, required super.child});

  final bool isFlipped;

  @override
  bool updateShouldNotify(_FlipState old) => isFlipped != old.isFlipped;
}

class _MotionUpsideDownState extends State<MotionUpsideDown> {
  static const _enterThreshold = 3.0;
  static const _exitThreshold = 2.0;

  StreamSubscription<AccelerometerEvent>? _subscription;
  late var _isFlipped = widget.initiallyFlipped;
  var _isUnavailable = false;

  static bool get _hasSensor =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(MotionUpsideDown oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isEnabled != widget.isEnabled) _listen();
  }

  void _listen() {
    _subscription?.cancel();
    _subscription = null;

    if (!widget.isEnabled || !_hasSensor || _isUnavailable) {
      if (_isFlipped && !widget.isEnabled) _isFlipped = false;

      return;
    }

    runZonedGuarded(
      () => _subscription = MotionUpsideDown.accelerometer().listen(
        _read,
        onError: _fail,
      ),
      (error, _) => _fail(error),
    );
  }

  void _read(AccelerometerEvent event) {
    if (!mounted) return;

    final isUpright = event.y.abs() > event.x.abs();
    final shouldFlip = isUpright && event.y < -_enterThreshold;
    final shouldUnflip = !isUpright || event.y > -_exitThreshold;

    if (!_isFlipped && shouldFlip) {
      setState(() => _isFlipped = true);
    } else if (_isFlipped && shouldUnflip) {
      setState(() => _isFlipped = false);
    }
  }

  void _fail(Object error) {
    if (_isUnavailable || !mounted) return;

    debugPrint('QR flip disabled, no motion sensor: $error');
    setState(() {
      _isUnavailable = true;
      _isFlipped = false;
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    EdgeInsets turned(EdgeInsets insets) => _isFlipped
        ? EdgeInsets.fromLTRB(
            insets.right,
            insets.bottom,
            insets.left,
            insets.top,
          )
        : insets;

    return MediaQuery(
      data: media.copyWith(
        padding: turned(media.padding),
        viewPadding: turned(media.viewPadding),
        viewInsets: turned(media.viewInsets),
        systemGestureInsets: turned(media.systemGestureInsets),
      ),
      child: RotatedBox(
        quarterTurns: _isFlipped ? 2 : 0,
        child: _FlipState(isFlipped: _isFlipped, child: widget.child),
      ),
    );
  }
}
