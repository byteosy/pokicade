import 'package:flutter_test/flutter_test.dart';
import 'package:webarkade/widgets/prose.dart';

void main() {
  test('feed descriptions split into paragraphs, headings and lists', () {
    final blocks = proseBlocks('Intro line.\n\nControls:\n• Tap to jump\n• Swipe to turn\nQ: Is there a story?\nA: Yes, a short one.');
    expect(blocks.map((b) => b.runtimeType.toString()), ['Para', 'Heading', 'Bullets', 'Heading', 'Para']);
    expect((blocks[2] as Bullets).items, ['Tap to jump', 'Swipe to turn']);
    expect((blocks[3] as Heading).text, 'Is there a story?');
    expect((blocks[4] as Para).text, 'Yes, a short one.');
  });
}
