import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  EditorState buildState() => EditorState(
    document: Document.blank()
      ..insert([
        0,
      ], List.generate(60, (i) => paragraphNode(text: 'Paragraph $i'))),
  );

  ScrollController primaryOf(WidgetTester tester) =>
      PrimaryScrollController.of(tester.element(find.byType(Scaffold)));

  testWidgets(
    'shrink-wrapped page scrolls with the controller the editor created',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final editorState = buildState();
      final scroll = EditorScrollController(
        editorState: editorState,
        shrinkWrap: true,
      );
      addTearDown(() {
        scroll.dispose();
        editorState.dispose();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppFlowyEditor(
              editorState: editorState,
              editorScrollController: scroll,
              shrinkWrap: true,
              editable: false,
            ),
          ),
        ),
      );

      expect(scroll.scrollController.hasClients, isTrue);
      expect(primaryOf(tester).hasClients, isFalse);

      scroll.scrollController.jumpTo(120);
      await tester.pump();
      expect(scroll.offsetNotifier.value, 120);
      debugDefaultTargetPlatformOverride = null;
    },
  );

  testWidgets(
    'shrink-wrapped page leaves the primary controller to the outer view',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final editorState = buildState();
      final outer = ScrollController();
      final scroll = EditorScrollController(
        editorState: editorState,
        shrinkWrap: true,
        scrollController: outer,
      );
      addTearDown(() {
        scroll.dispose();
        outer.dispose();
        editorState.dispose();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Scrollbar(
              controller: outer,
              child: SingleChildScrollView(
                controller: outer,
                // The editor's overlay needs finite bounds.
                child: IntrinsicHeight(
                  child: AppFlowyEditor(
                    editorState: editorState,
                    editorScrollController: scroll,
                    shrinkWrap: true,
                    editable: false,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // Only the caller's scroll view uses its controller, and the inner
      // view does not take the route's primary controller.
      expect(outer.positions, hasLength(1));
      expect(primaryOf(tester).hasClients, isFalse);
      expect(tester.takeException(), isNull);

      outer.jumpTo(80);
      await tester.pump();
      expect(scroll.offsetNotifier.value, 80);
      debugDefaultTargetPlatformOverride = null;
    },
  );
}
