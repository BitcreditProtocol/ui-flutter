import 'dart:async';

import 'package:bitcr_ui/bitcr_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app.dart';

Future<void> _pumpError(
  WidgetTester tester, {
  FutureOr<void> Function()? onRetry,
  void Function(Object, StackTrace)? onRetryError,
}) => pumpInApp(
  tester,
  AppErrorView(
    message: 'Could not load',
    retryLabel: 'Try again',
    onRetry: onRetry,
    onRetryError: onRetryError,
  ),
);

bool _isSpinning(WidgetTester tester) =>
    tester.widget<RefreshButton>(find.byType(RefreshButton)).isLoading;

void main() {
  testWidgets('without a retry there is no button', (tester) async {
    await _pumpError(tester);

    expect(find.text('Could not load'), findsOneWidget);
    expect(find.byType(RefreshButton), findsNothing);
  });

  testWidgets('details sit between the message and the retry', (tester) async {
    await pumpInApp(
      tester,
      AppErrorView(
        message: 'Could not load',
        details: const Text('The node is offline'),
        retryLabel: 'Try again',
        onRetry: () {},
      ),
    );

    final message = tester.getCenter(find.text('Could not load')).dy;
    final details = tester.getCenter(find.text('The node is offline')).dy;
    final retry = tester.getCenter(find.text('Try again')).dy;

    expect(message, lessThan(details));
    expect(details, lessThan(retry));
  });

  testWidgets('shows the given label', (tester) async {
    await _pumpError(tester, onRetry: () {});

    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('the icon spins until the retry settles', (tester) async {
    final retry = Completer<void>();

    await _pumpError(tester, onRetry: () => retry.future);

    expect(_isSpinning(tester), isFalse);

    await tester.tap(find.byType(RefreshButton));
    await tester.pump();

    expect(_isSpinning(tester), isTrue);

    retry.complete();
    await tester.pumpAndSettle();

    expect(_isSpinning(tester), isFalse);
  });

  testWidgets('a retry that throws ends the spin and reports the error', (
    tester,
  ) async {
    final errors = <Object>[];

    await _pumpError(
      tester,
      onRetry: () async => throw StateError('offline'),
      onRetryError: (error, _) => errors.add(error),
    );

    await tester.tap(find.byType(RefreshButton));
    await tester.pumpAndSettle();

    expect(_isSpinning(tester), isFalse);
    expect(errors.single, isA<StateError>());
  });

  testWidgets('a retry that throws is safe without an error callback', (
    tester,
  ) async {
    await _pumpError(tester, onRetry: () async => throw StateError('offline'));

    await tester.tap(find.byType(RefreshButton));
    await tester.pumpAndSettle();

    expect(_isSpinning(tester), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without an icon or selection it stays plain text', (
    tester,
  ) async {
    await _pumpError(tester);

    expect(find.byType(Icon), findsNothing);
    expect(find.byType(SelectableText), findsNothing);
  });

  testWidgets('an icon sits above the message in the error colour', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const AppErrorView(
        message: 'Could not load',
        icon: LucideIcons300.cloudOff,
      ),
    );

    final icon = tester.widget<Icon>(find.byIcon(LucideIcons300.cloudOff));

    expect(icon.size, 40);
    expect(icon.color, BitcrColors.light.signalError);
    expect(
      tester.getBottomLeft(find.byType(Icon)).dy + 16,
      tester.getTopLeft(find.text('Could not load')).dy,
    );
  });

  testWidgets('a selectable message can be selected', (tester) async {
    await pumpInApp(
      tester,
      const AppErrorView(message: 'HTTP 502 from mint', selectable: true),
    );

    expect(
      find.widgetWithText(SelectableText, 'HTTP 502 from mint'),
      findsOneWidget,
    );
  });
}
