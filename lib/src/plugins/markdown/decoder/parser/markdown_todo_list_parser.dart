import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:markdown/markdown.dart' as md;

class MarkdownTodoListParserV2 extends CustomMarkdownParser {
  const MarkdownTodoListParserV2();

  @override
  List<Node> transform(
    md.Node element,
    List<CustomMarkdownParser> parsers, {
    MarkdownListType listType = MarkdownListType.unknown,
    int? startNumber,
  }) {
    if (element is! md.Element) {
      return [];
    }

    if (element.tag != 'li' ||
        element.attributes['class'] != 'task-list-item') {
      return [];
    }

    final ec = element.children;
    if (ec == null || ec.isEmpty) {
      return [];
    }

    // A tight item is `<li><input>label[<ul|ol>]</li>`. A loose item (blank
    // lines between items) wraps the label in a paragraph:
    // `<li><p><input>label</p>[<p>more</p>...][<ul|ol>]</li>`.
    final first = ec.first;
    if (first is! md.Element) {
      return [];
    }
    final bool loose = first.tag == 'p';
    final checkbox = loose ? first.children?.firstOrNull : first;
    if (checkbox is! md.Element || checkbox.tag != 'input') {
      return [];
    }
    final checked = checkbox.attributes['checked'] == 'true';

    md.Element? last;
    // if the last child is not a list or paragraph, ignore it
    if (ec.last is md.Element) {
      final lastElement = ec.last as md.Element;
      if (lastElement.tag == 'ul' || lastElement.tag == 'ol') {
        last = lastElement;
      }
    }

    final label = loose
        ? first.children!.sublist(1)
        : ec.sublist(1, ec.length - (last != null ? 1 : 0));
    // A loose item's further paragraphs become nested blocks.
    final nested = [
      if (loose) ...ec.sublist(1, ec.length - (last != null ? 1 : 0)),
      if (last != null) last,
    ];

    final deltaDecoder = DeltaMarkdownDecoder();

    return [
      todoListNode(
        checked: checked,
        delta: deltaDecoder.convertNodes(label),
        children: nested.isEmpty
            ? null
            : parseElementChildren(
                nested,
                parsers,
              ),
      ),
    ];
  }
}
