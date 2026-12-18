import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// How much of the Android navigation bar is actually showing, for screens that
/// pin an action button to the bottom.
///
/// Derived from [MediaQueryData.viewPadding] minus [MediaQueryData.viewInsets]
/// rather than read off [MediaQueryData.padding], which is nominally the same
/// thing. Two device reports forced that:
///
/// - Reading `padding.bottom` left the button under the navigation bar on a
///   Galaxy A53/A55, which reports a `padding` that doesn't follow from its own
///   `viewPadding`/`viewInsets`. A phone on gesture navigation never showed it,
///   its bar being short enough that the 24 below the button cleared it anyway.
/// - Reading `viewPadding.bottom` fixed those, but left a bar's worth of dead
///   space above the keyboard everywhere else, because `viewPadding` keeps
///   reporting the bar while the keyboard covers it.
///
/// Subtracting gives both: the bar's height when nothing covers it, and zero
/// once the keyboard does — at which point `Scaffold.resizeToAvoidBottomInset`
/// has already lifted the body clear.
///
/// Something that is *not* lifted by a scaffold, such as a bottom sheet, has
/// to clear the keyboard itself: it sits [MediaQueryData.viewInsets] plus this
/// above the bottom edge (see [bottomObstruction]).
double visibleBottomBarInset(BuildContext context) => math.max(
  MediaQuery.viewPaddingOf(context).bottom -
      MediaQuery.viewInsetsOf(context).bottom,
  0.0,
);

/// [visibleBottomBarInset] for a [MediaQueryData] already in hand.
double visibleBottomBarInsetOf(MediaQueryData media) =>
    math.max(media.viewPadding.bottom - media.viewInsets.bottom, 0.0);

/// Everything covering the bottom of the window: the keyboard when it is up,
/// and whatever of the navigation bar still shows.
///
/// The same as `max(viewInsets.bottom, viewPadding.bottom)`, spelled through
/// [visibleBottomBarInsetOf] so both read the bar the same way.
double bottomObstructionOf(MediaQueryData media) =>
    media.viewInsets.bottom + visibleBottomBarInsetOf(media);

/// [bottomObstructionOf] for the nearest [MediaQuery], depending only on the
/// insets so a widget using it doesn't rebuild on unrelated changes.
double bottomObstruction(BuildContext context) =>
    MediaQuery.viewInsetsOf(context).bottom + visibleBottomBarInset(context);
