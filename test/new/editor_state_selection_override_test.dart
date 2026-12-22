import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps offsets inside their block, as an app subclass might.
class _BoundedEditorState extends EditorState {
  _BoundedEditorState({required super.document});

  final assigned = <Selection?>[];

  @override
  set selection(Selection? value) {
    assigned.add(value);
    if (value == null || !value.isCollapsed) {
      super.selection = value;
      return;
    }
    final length = document.nodeAtPath(value.start.path)?.delta?.length;
    super.selection = length == null || value.start.offset <= length
        ? value
        : Selection.collapsed(value.start.copyWith(offset: length));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('transaction selections go through an overridden setter', () async {
    final state = _BoundedEditorState(
      document: Document(
        root: pageNode(
          children: [
            paragraphNode(text: 'ab'),
            paragraphNode(),
          ],
        ),
      ),
    );
    addTearDown(state.dispose);
    final line = state.document.root.children.last;

    await state.apply(
      state.transaction
        ..insertText(line, 0, 'xin')
        ..afterSelection = Selection.single(path: line.path, startOffset: 6),
    );

    expect(state.assigned, isNotEmpty);
    expect(
      state.selection,
      Selection.collapsed(Position(path: [1], offset: 3)),
    );

    // The bounded selection lets the next line split succeed.
    await state.insertNewLine();
    expect(state.document.root.children.map((n) => n.delta?.toPlainText()), [
      'ab',
      'xin',
      '',
    ]);
  });
}
