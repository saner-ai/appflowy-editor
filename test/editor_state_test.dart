import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:flutter_test/flutter_test.dart';

class _LogProbe {
  int formatCount = 0;

  @override
  String toString() {
    formatCount++;
    return 'log probe';
  }
}

void main() async {
  group('editor state', () {
    test('broadcast the transaction', () async {
      final editorState = EditorState.blank(withInitialText: false);
      int count = 0;
      editorState.transactionStream.listen((event) {
        count++;
        final time = event.$1;
        switch (time) {
          case TransactionTime.before:
            expect(editorState.getNodeAtPath([0]), null);
            break;

          case TransactionTime.after:
            expect(
              editorState.getNodeAtPath([0])!.type,
              ParagraphBlockKeys.type,
            );
            break;
        }
      });
      final transaction = editorState.transaction;
      transaction.insertNode([0], paragraphNode(text: 'Hello World!'));
      await editorState.apply(transaction);
      expect(count, 2);
    });

    for (final isRemote in [false, true]) {
      final source = isRemote ? 'remote' : 'local';
      test(
        'formats $source transaction diagnostics only when enabled',
        () async {
          final logging = AppFlowyLogConfiguration();
          final originalLevel = logging.level;
          final originalHandler = logging.handler;
          addTearDown(() {
            logging
              ..level = originalLevel
              ..handler = originalHandler;
          });
          final probe = _LogProbe();
          final node = Node(
            type: ParagraphBlockKeys.type,
            attributes: {'probe': probe},
          );
          final state = EditorState(
            document: Document(root: pageNode(children: [node])),
          );
          addTearDown(state.dispose);
          final messages = <String>[];
          logging
            ..level = AppFlowyEditorLogLevel.off
            ..handler = messages.add;

          Future<void> delete() => state.apply(
            state.transaction..deleteNode(node),
            isRemote: isRemote,
            skipHistoryDebounce: true,
          );

          await delete();
          expect(state.document.root.children, isEmpty);
          expect(probe.formatCount, 0);
          expect(messages, isEmpty);

          state.document.insert([0], [node]);
          expect(probe.formatCount, 0);
          logging.level = AppFlowyEditorLogLevel.debug;
          await delete();
          expect(state.document.root.children, isEmpty);
          expect(messages, contains(contains('apply op ($source):')));
          expect(messages, contains(contains('delete Node')));
          expect(probe.formatCount, greaterThan(0));
        },
      );
    }

    test('transaction stream', () async {
      final editorState = EditorState.blank(withInitialText: false);
      var isInMemoryUpdate = false;
      editorState.transactionStream.listen((event) {
        isInMemoryUpdate = event.$3.inMemoryUpdate;
      });
      final transaction = editorState.transaction;
      transaction.insertNode([0], paragraphNode(text: 'Hello World!'));
      await editorState.apply(
        transaction,
        options: const ApplyOptions(inMemoryUpdate: true),
      );
      expect(isInMemoryUpdate, true);
    });
  });
}
