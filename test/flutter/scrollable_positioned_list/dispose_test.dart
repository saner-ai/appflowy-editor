import 'dart:async';

import 'package:appflowy_editor/src/flutter/scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget list({
    ItemScrollController? itemScrollController,
    ItemPositionsListener? itemPositionsListener,
    ScrollOffsetController? scrollOffsetController,
  }) => MaterialApp(
    home: ScrollablePositionedList.builder(
      itemCount: 200,
      itemScrollController: itemScrollController,
      itemPositionsListener: itemPositionsListener,
      scrollOffsetController: scrollOffsetController,
      itemBuilder: (_, i) => SizedBox(height: 60, child: Text('Item $i')),
    ),
  );

  testWidgets('a position update queued before dispose is dropped', (
    tester,
  ) async {
    final offsets = ScrollOffsetController();
    await tester.pumpWidget(
      list(
        itemPositionsListener: ItemPositionsListener.create(),
        scrollOffsetController: offsets,
      ),
    );

    // Scrolling queues a post-frame position update; the list is disposed in
    // that same frame, before the callback runs.
    offsets.jumpTo(offset: 120);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a scroll queued behind a transition is dropped on dispose', (
    tester,
  ) async {
    final items = ItemScrollController();
    await tester.pumpWidget(list(itemScrollController: items));

    const duration = Duration(milliseconds: 300);
    final first = items.scrollTo(index: 150, duration: duration);
    await tester.pump(const Duration(milliseconds: 50));
    // A second scroll during the transition waits for the next frame.
    final second = items.scrollTo(index: 30, duration: duration);
    var settled = false;
    unawaited(Future.wait([first, second]).whenComplete(() => settled = true));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(tester.takeException(), isNull);
    // Neither caller is left waiting on a disposed list.
    expect(settled, isTrue);
  });
}
