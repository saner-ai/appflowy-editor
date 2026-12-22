import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:appflowy_editor/src/editor/editor_component/service/scroll/auto_scroller.dart';
import 'package:appflowy_editor/src/editor/editor_component/service/selection/mobile_selection_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<ScrollableState> pumpList(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ListView(
          children: List.generate(
            100,
            (i) => SizedBox(height: 50, child: Text('Item $i')),
          ),
        ),
      ),
    );

    return tester.state<ScrollableState>(find.byType(Scrollable));
  }

  // The bounds EditorState.updateAutoScroller uses.
  AutoScroller editorScroller(
    ScrollableState scrollable, {
    VoidCallback? onScrollViewScrolled,
  }) => AutoScroller(
    scrollable,
    velocityScalar: 0.15,
    minimumAutoScrollDelta: 0.07,
    maxAutoScrollDelta: 3.5,
    animationDuration: Duration.zero,
    onScrollViewScrolled: onScrollViewScrolled,
  );

  group('AutoScroller', () {
    testWidgets('reports each instant step until it reaches the target', (
      tester,
    ) async {
      final scrollable = await pumpList(tester);
      var reports = 0;
      final scroller = editorScroller(
        scrollable,
        onScrollViewScrolled: () => reports++,
      );

      // 200px below the 600px viewport: several small instant steps.
      scroller.startAutoScrollIfNecessary(
        const Rect.fromLTWH(0, 700, 10, 100),
        duration: Duration.zero,
      );
      await tester.pump();

      expect(scrollable.position.pixels, greaterThan(0));
      expect(scroller.scrolling, isFalse);
      expect(reports, greaterThan(1));
    });

    testWidgets('a listener can stop the scroll after one step', (
      tester,
    ) async {
      final scrollable = await pumpList(tester);
      var reports = 0;
      late final AutoScroller scroller;
      scroller = editorScroller(
        scrollable,
        onScrollViewScrolled: () {
          reports++;
          // Apps pace instant steps this way, one per frame.
          scroller.stopAutoScroll();
        },
      );

      scroller.startAutoScrollIfNecessary(
        const Rect.fromLTWH(0, 700, 10, 100),
        duration: Duration.zero,
      );
      await tester.pump();

      expect(reports, 1);
      expect(scrollable.position.pixels, lessThanOrEqualTo(3.5));
    });

    testWidgets('ignores a scroll request once its scrollable is gone', (
      tester,
    ) async {
      final scrollable = await pumpList(tester);
      var reports = 0;
      final scroller = editorScroller(
        scrollable,
        onScrollViewScrolled: () => reports++,
      );
      await tester.pumpWidget(const SizedBox.shrink());

      final printed = <String?>[];
      final previous = debugPrint;
      debugPrint = (message, {wrapWidth}) => printed.add(message);
      addTearDown(() => debugPrint = previous);

      scroller.startAutoScroll(const Offset(0, 900));
      await tester.pump();

      expect(printed, isEmpty);
      expect(reports, 0);
      expect(scroller.scrolling, isFalse);
    });
  });

  group('isDraggingMobileSelection', () {
    void setDragMode(EditorState state, Object? mode) =>
        state.updateSelectionWithReason(
          Selection.collapsed(Position(path: [0])),
          extraInfo: {selectionDragModeKey: mode},
        );

    test('reads the typed drag mode', () {
      final state = EditorState(
        document: Document.blank()..insert([0], [paragraphNode(text: 'a')]),
      );
      addTearDown(state.dispose);

      expect(isDraggingMobileSelection(state), isFalse);

      setDragMode(state, MobileSelectionDragMode.none);
      expect(isDraggingMobileSelection(state), isFalse);

      for (final mode in [
        MobileSelectionDragMode.leftSelectionHandle,
        MobileSelectionDragMode.rightSelectionHandle,
        MobileSelectionDragMode.cursor,
      ]) {
        setDragMode(state, mode);
        expect(isDraggingMobileSelection(state), isTrue, reason: '$mode');
        expect(mobileSelectionDragMode(state), mode);
      }

      // Only the enum counts, not a value that merely prints like one.
      setDragMode(state, 'MobileSelectionDragMode.cursor');
      expect(isDraggingMobileSelection(state), isFalse);
    });
  });
}
