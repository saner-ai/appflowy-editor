import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:appflowy_editor/src/editor/block_component/table_block_component/table_node.dart';
import 'package:appflowy_editor/src/plugins/markdown/encoder/parser/table_node_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() async {
  group('table_node_parser.dart', () {
    test('parser table node', () {
      final node = TableNode.fromList([
        ['a'],
        ['b'],
      ]).node;

      final result = const TableNodeParser().transform(node, null);
      expect(result, '|a|b|\n|-|-|');
    });

    test('parser table node empty cells', () {
      final node = TableNode.fromList([
        [''],
        [''],
      ]).node;

      final result = const TableNodeParser().transform(node, null);
      expect(result, '| | |\n|-|-|');
    });

    test('encodes cells with the caller\'s parsers', () {
      final node = TableNode.fromList([
        ['a', 'c'],
        ['b', 'd'],
      ]).node;
      final document = Document.blank()..insert([0], [node]);

      final result = documentToMarkdown(
        document,
        customParsers: const [_ShoutingParagraphParser()],
      );
      expect(result, '|A|B|\n|-|-|\n|C|D|');
    });

    test('drops line breaks custom parsers add at the end of a cell', () {
      final node = TableNode.fromList([
        ['a', 'c'],
        ['b', 'd'],
      ]).node;
      final document = Document.blank()..insert([0], [node]);

      final result = documentToMarkdown(
        document,
        customParsers: const [_LineParagraphParser()],
      );
      expect(result, '|a|b|\n|-|-|\n|c|d|');
    });
  });
}

/// A custom paragraph encoding, to show it applies inside table cells.
class _ShoutingParagraphParser extends NodeParser {
  const _ShoutingParagraphParser();

  @override
  String get id => ParagraphBlockKeys.type;

  @override
  String transform(Node node, DocumentMarkdownEncoder? encoder) =>
      (node.delta?.toPlainText() ?? '').toUpperCase();
}

/// A paragraph encoding that ends every block with a line break.
class _LineParagraphParser extends NodeParser {
  const _LineParagraphParser();

  @override
  String get id => ParagraphBlockKeys.type;

  @override
  String transform(Node node, DocumentMarkdownEncoder? encoder) =>
      '${node.delta?.toPlainText() ?? ''}\n';
}
