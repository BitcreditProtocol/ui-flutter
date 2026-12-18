import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

const Duration _keyboardRetryDelay = Duration(milliseconds: 400);
const int _maxKeyboardAttempts = 4;

/// Focuses [focusNode] and brings the keyboard up once the screen is in place.
///
/// With [waitForRouteAnimation] it waits until the route's entrance has
/// reached [startAtRouteProgress] (1.0: finished), so the keyboard doesn't
/// race the page transition. `TextField.autofocus` alone requests focus on the
/// first frame, mid-transition, and some Android keyboards ignore the show
/// request that comes with it.
///
/// It asks again a few times, 400ms apart, while no keyboard
/// shows up — but only once per attempt, since asking on every frame while the
/// keyboard slides in restarts its animation (wallet#1491). It gives up as
/// soon as the user focuses another field on the same route.
///
/// Leaving the screen unfocuses the node, and so does the start of a pop (see
/// [useUnfocusOnPopStart]), so the keyboard goes down with the page rather
/// than after it.
void useAutoFocusKeyboard(
  BuildContext context,
  FocusNode focusNode, {
  bool waitForRouteAnimation = true,
  double startAtRouteProgress = 1.0,
}) {
  final routeAnimation = waitForRouteAnimation
      ? ModalRoute.of(context)?.animation
      : null;

  useEffect(() {
    var canceled = false;
    var started = false;
    var attempts = 0;
    Timer? retry;

    void attempt() {
      if (canceled || !context.mounted || !focusNode.canRequestFocus) return;

      if (_focusedOtherFieldOnRoute(context, focusNode)) {
        canceled = true;
        return;
      }

      if (focusNode.hasFocus && View.of(context).viewInsets.bottom > 0) return;

      focusNode.requestFocus();
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');

      attempts++;
      if (attempts < _maxKeyboardAttempts) {
        retry = Timer(_keyboardRetryDelay, attempt);
      }
    }

    void start() {
      if (canceled || started) return;
      started = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => attempt());
    }

    bool reachedStart() =>
        routeAnimation == null ||
        routeAnimation.status == AnimationStatus.completed ||
        (routeAnimation.status == AnimationStatus.forward &&
            routeAnimation.value >= startAtRouteProgress);

    void onRouteProgress() {
      if (!reachedStart()) return;
      routeAnimation?.removeListener(onRouteProgress);
      start();
    }

    if (reachedStart()) {
      start();
    } else {
      routeAnimation!.addListener(onRouteProgress);
    }

    return () {
      canceled = true;
      retry?.cancel();
      routeAnimation?.removeListener(onRouteProgress);

      if (focusNode.hasFocus) focusNode.unfocus();
    };
  }, const []);

  useUnfocusOnPopStart(context, focusNode);
}

bool _focusedOtherFieldOnRoute(BuildContext context, FocusNode focusNode) {
  final primary = FocusManager.instance.primaryFocus;
  final primaryContext = primary?.context;
  if (primary == null || primary == focusNode || primaryContext == null) {
    return false;
  }

  return primaryContext.findAncestorWidgetOfExactType<EditableText>() != null &&
      ModalRoute.of(primaryContext) == ModalRoute.of(context);
}

/// Unfocuses [focusNode] the moment its route starts popping, so the keyboard
/// slides down alongside the page instead of once it is gone.
void useUnfocusOnPopStart(BuildContext context, FocusNode focusNode) {
  final routeAnimation = ModalRoute.of(context)?.animation;

  useEffect(() {
    if (routeAnimation == null) return null;

    void onStatus(AnimationStatus status) {
      if (status == AnimationStatus.reverse && focusNode.hasFocus) {
        focusNode.unfocus();
      }
    }

    routeAnimation.addStatusListener(onStatus);
    return () => routeAnimation.removeStatusListener(onStatus);
  }, [routeAnimation, focusNode]);
}

/// A [TextEditingController] kept in sync with a [value] held elsewhere — a
/// form in a provider, say — rather than in the widget.
///
/// A new [value] replaces the text, with the cursor at the end (or the start,
/// without [cursorAtEnd]); typing reports through [onChanged]. Setting the
/// text from [value] doesn't echo back through [onChanged]. The latest
/// [onChanged] is the one called, even if it is a new closure every build.
TextEditingController useSyncedTextController({
  required String value,
  required ValueChanged<String> onChanged,
  bool cursorAtEnd = true,
}) {
  final controller = useTextEditingController();
  final isSyncing = useRef(false);
  final latestOnChanged = useRef(onChanged)..value = onChanged;

  useEffect(() {
    if (controller.text == value) return null;

    isSyncing.value = true;
    controller.value = controller.value.copyWith(
      text: value,
      selection: TextSelection.collapsed(
        offset: cursorAtEnd ? value.length : 0,
      ),
      composing: TextRange.empty,
    );
    isSyncing.value = false;

    return null;
  }, [value]);

  useEffect(() {
    var lastText = controller.text;

    void listener() {
      // Selection and composing changes notify too; only report the text.
      if (isSyncing.value || controller.text == lastText) {
        lastText = controller.text;
        return;
      }
      lastText = controller.text;
      latestOnChanged.value(controller.text);
    }

    controller.addListener(listener);
    return () => controller.removeListener(listener);
  }, [controller]);

  return controller;
}
