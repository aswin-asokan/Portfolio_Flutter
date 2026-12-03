import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/features/pinterest/screens/pinterest_section.dart';

void main() {
  group('PinterestPin & URL validation', () {
    test('PinterestPin.fromJson handles complete and missing fields', () {
      final full = PinterestPin.fromJson({
        'title': 'Sketch',
        'link': 'https://www.pinterest.com/pin/123/',
        'imageUrl': 'https://i.pinimg.com/564x/abc.jpg',
        'pubDate': '2026-01-01',
      });
      expect(full.title, 'Sketch');
      expect(full.link, 'https://www.pinterest.com/pin/123/');
      expect(full.imageUrl, 'https://i.pinimg.com/564x/abc.jpg');
      expect(full.pubDate, '2026-01-01');

      final empty = PinterestPin.fromJson(const {});
      expect(empty.title, '');
      expect(empty.link, '');
      expect(empty.imageUrl, '');
      expect(empty.pubDate, '');
    });

    test('parseHttpUriForTest allows http/https with host and rejects unsafe schemes', () {
      expect(
        PinterestSection.parseHttpUriForTest('https://www.pinterest.com/pin/1'),
        isNotNull,
      );
      expect(
        PinterestSection.parseHttpUriForTest('  http://example.com/a.jpg  '),
        isNotNull,
      );

      expect(PinterestSection.parseHttpUriForTest(''), isNull);
      expect(
        PinterestSection.parseHttpUriForTest('javascript:alert(1)'),
        isNull,
      );
      expect(
        PinterestSection.parseHttpUriForTest('data:text/html,<svg/>'),
        isNull,
      );
      expect(
        PinterestSection.parseHttpUriForTest('file:///etc/passwd'),
        isNull,
      );
      expect(PinterestSection.parseHttpUriForTest('https://'), isNull);
      expect(PinterestSection.parseHttpUriForTest('/relative/path'), isNull);
    });
  });
}
