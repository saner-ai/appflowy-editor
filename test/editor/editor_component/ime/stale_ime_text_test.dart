import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:appflowy_editor/src/editor/editor_component/service/ime/delta_input_on_insert_impl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'typing after Enter uses the caret when the IME text is stale',
    () async {
      final state = EditorState(
        document: Document(
          root: pageNode(children: [paragraphNode(text: 'ab')]),
        ),
      )..selection = Selection.collapsed(Position(path: [0], offset: 2));
      addTearDown(state.dispose);

      Future<void> type(String oldText, String text) => onInsert(
        TextEditingDeltaInsertion(
          oldText: oldText,
          textInserted: text,
          insertionOffset: oldText.length,
          selection: TextSelection.collapsed(
            offset: oldText.length + text.length,
          ),
          composing: TextRange.empty,
        ),
        state,
        standardCharacterShortcutEvents,
      );

      await type('ab', '\n');
      // The IME still holds the previous line and newline, so its offsets
      // (3 to insert, 6 after) point past the new, empty paragraph.
      await type('ab\n', 'xin');
      await type('xin', '\n');
      await type('', 'chào');

      expect(
        state.document.root.children.map((node) => node.delta?.toPlainText()),
        ['ab', 'xin', 'chào'],
      );
      expect(
        state.selection,
        Selection.collapsed(Position(path: [2], offset: 4)),
      );
    },
  );

  test('an IME insertion at its own offset still applies there', () async {
    final state = EditorState(
      document: Document(
        root: pageNode(children: [paragraphNode(text: 'ac')]),
      ),
    )..selection = Selection.collapsed(Position(path: [0], offset: 2));
    addTearDown(state.dispose);

    // The editor caret sits at the end; the IME inserts in the middle.
    await onInsert(
      const TextEditingDeltaInsertion(
        oldText: 'ac',
        textInserted: 'b',
        insertionOffset: 1,
        selection: TextSelection.collapsed(offset: 2),
        composing: TextRange.empty,
      ),
      state,
      const [],
    );

    expect(state.document.first!.delta!.toPlainText(), 'abc');
    expect(
      state.selection,
      Selection.collapsed(Position(path: [0], offset: 2)),
    );
  });
}
