import 'package:flutter_test/flutter_test.dart';
import 'package:lovestory/format.dart';

void main() {
  test('formats Uzbek dates and day counts', () {
    expect(formatUzDate('2026-12-07'), '7 dekabr 2026');
    expect(daysTogether('2026-12-07', now: DateTime(2026, 12, 25)), 19);
    expect(firstName('Laylo Karimova'), 'Laylo');
    expect(initials('Laylo Karimova'), 'LK');
    expect(youtubeId('https://youtu.be/abc123'), 'abc123');
    expect(isUsername('laylo_test'), isTrue);
    expect(isEmail('laylo@example.com'), isTrue);
  });
}
