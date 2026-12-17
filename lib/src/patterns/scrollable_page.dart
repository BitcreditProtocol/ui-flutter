import 'dart:math' as math;

import 'package:bitcr_ui/src/core/pull_to_refresh.dart';
import 'package:bitcr_ui/src/core/scroll_hint.dart';
import 'package:bitcr_ui/src/patterns/empty_state.dart';
import 'package:material_ui/material_ui.dart';

/// The scrolling body of a screen: [children] in a column that scrolls when it
/// doesn't fit, under a [ScrollHint] that fades the edges and offers the
/// scroll-to-end arrow.
///
/// The bottom of the content clears the home indicator, or keeps at least
/// [minBottomInset] from the edge where there is none, so the last item never
/// ends flush against the screen. Turn that off with [addSafeAreaBottomInset]
/// where something below the page — a pinned button, a bottom navigation —
/// already does. The arrow sits above the same inset.
///
/// Options:
///
/// - [onRefresh] adds pull to refresh (see [PullToRefresh]); the page accepts
///   the pull even when its content fits.
/// - [emptyState] replaces [children] with a placeholder sized to the
///   viewport, so an [EmptyState] has the bounded height it needs to anchor
///   its illustration. Under an [EmptyStateAnchor] placed higher up — above a
///   screen's header — the illustration hangs [EmptyState.illustrationTop]
///   below the top of that body; without one, below the top of the page. It
///   stays pullable when [onRefresh] is set.
/// - [hideScrollHintWithKeyboard] drops the hint while the keyboard is up,
///   where its arrow would float above the keyboard.
///
/// Screen chrome — the top bar, background art, the bottom navigation — stays
/// with the app: put this in the body below it.
class ScrollablePage extends StatelessWidget {
  const ScrollablePage({
    super.key,
    this.children = const [],
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.padding = EdgeInsets.zero,
    this.spacing = 0,
    this.backgroundColor,
    this.addSafeAreaBottomInset = true,
    this.minBottomInset = defaultMinBottomInset,
    this.onRefresh,
    this.refreshSemanticsLabel,
    this.emptyState,
    this.showScrollHint = true,
    this.hideScrollHintWithKeyboard = false,
    this.scrollHintSemanticLabel,
    this.controller,
    this.physics,
  });

  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  final EdgeInsetsGeometry padding;
  final double spacing;

  /// The colour the [ScrollHint] fades into; match it to the screen's.
  final Color? backgroundColor;

  final bool addSafeAreaBottomInset;
  final double minBottomInset;

  final Future<void> Function()? onRefresh;
  final String? refreshSemanticsLabel;

  final Widget? emptyState;

  final bool showScrollHint;
  final bool hideScrollHintWithKeyboard;
  final String? scrollHintSemanticLabel;

  final ScrollController? controller;
  final ScrollPhysics? physics;

  static const double defaultMinBottomInset = 20;

  @override
  Widget build(BuildContext context) {
    final safeBottom = addSafeAreaBottomInset
        ? math.max(MediaQuery.paddingOf(context).bottom, minBottomInset)
        : 0.0;

    final resolvedPadding = padding.resolve(Directionality.of(context));
    final contentPadding = resolvedPadding.copyWith(
      bottom: resolvedPadding.bottom + safeBottom,
    );

    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    final hasHint =
        showScrollHint && !(hideScrollHintWithKeyboard && keyboardUp);
    final placeholder = emptyState;
    final outerAnchor = EmptyStateAnchor.maybeOf(context);

    Widget page(double viewportHeight) {
      final Widget content = placeholder == null
          ? Column(
              crossAxisAlignment: crossAxisAlignment,
              spacing: spacing,
              children: children,
            )
          : SizedBox(
              height: viewportHeight.isFinite
                  ? math.max(0, viewportHeight - contentPadding.vertical)
                  : null,
              // An EmptyState scrolls on its own when space is short, which
              // would take the drag from the page and so from pull to
              // refresh; sized to the viewport here, it has nothing to scroll.
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(physics: const NeverScrollableScrollPhysics()),
                child: placeholder,
              ),
            );

      Widget body = SingleChildScrollView(
        controller: controller,
        physics: physics,
        padding: contentPadding,
        child: content,
      );

      if (onRefresh case final onRefresh?) {
        body = PullToRefresh(
          onRefresh: onRefresh,
          semanticsLabel: refreshSemanticsLabel,
          child: body,
        );
      }

      if (hasHint) {
        body = ScrollHint(
          bottom: safeBottom,
          backgroundColor: backgroundColor,
          semanticLabel: scrollHintSemanticLabel,
          child: body,
        );
      }

      if (placeholder != null && viewportHeight.isFinite) {
        // The placeholder ends above the bottom inset, so the body it hangs
        // from is measured to there too: without that the illustration would
        // sit an inset higher than in a screen body that has none.
        body = EmptyStateAnchor(
          bodyHeight: (outerAnchor ?? viewportHeight) - contentPadding.bottom,
          child: body,
        );
      }

      return body;
    }

    if (placeholder == null) return page(0);

    return LayoutBuilder(
      builder: (context, constraints) => page(constraints.maxHeight),
    );
  }
}
