import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:appflowy_editor/src/editor/editor_component/service/selection/shared.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EditorStateSelection.getNodeInOffset', () {
    final editorState = EditorState.blank();

    test('returns null when no block is visible', () {
      // Mobile/desktop selection services pass (0, sortedNodes.length - 1),
      // which is (0, -1) for an empty visible range.
      expect(editorState.getNodeInOffset(const [], Offset.zero, 0, -1), isNull);
    });

    test('returns null for an out-of-range window', () {
      final nodes = [paragraphNode(text: 'a')];
      expect(editorState.getNodeInOffset(nodes, Offset.zero, -1, 0), isNull);
      expect(editorState.getNodeInOffset(nodes, Offset.zero, 0, 1), isNull);
      expect(editorState.getNodeInOffset(nodes, Offset.zero, 1, 0), isNull);
    });
  });
}
