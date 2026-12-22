// Uses only the package's public libraries: anything here that needed a
// `package:appflowy_editor/src/...` import would not compile.
import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:appflowy_editor/scrollable_positioned_list.dart' as list;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Positions implements list.ItemPositionsListener {
  @override
  final ValueNotifier<Iterable<list.ItemPosition>> itemPositions =
      ValueNotifier(const []);
}

/// An app-owned controller can replace the editor's list controllers.
class _AppScrollController extends EditorScrollController {
  _AppScrollController({required super.editorState});

  final positions = _Positions();

  @override
  list.ItemPositionsListener get itemPositionsListener => positions;

  @override
  list.ItemScrollController get itemScrollController =>
      list.ItemScrollController();

  @override
  list.ScrollOffsetController get scrollOffsetController =>
      list.ScrollOffsetController();

  @override
  void dispose() {
    positions.itemPositions.dispose();
    super.dispose();
  }
}

/// Apps can wrap the editor's auto-scroller.
class _AppAutoScroller extends AutoScroller {
  _AppAutoScroller(super.scrollable);
}

void main() {
  test('public API exposes scroll, drag-mode and platform helpers', () {
    final state = EditorState.blank();
    addTearDown(state.dispose);
    final controller = _AppScrollController(editorState: state);
    addTearDown(controller.dispose);

    expect(controller.itemPositionsListener, isA<_Positions>());
    expect(isDraggingMobileSelection(state), isFalse);
    expect(mobileSelectionDragMode(state), isNull);
    expect(selectionDragModeKey, 'selection_drag_mode');
    expect(
      MobileSelectionDragMode.values,
      contains(MobileSelectionDragMode.none),
    );
    expect(PlatformExtension.isMobile, isFalse);
    expect(_AppAutoScroller.new, isA<Function>());
  });
}
