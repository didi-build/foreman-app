// Seam: the sums and the wording behind the graphs (unit).
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:foreman_app/workspace/usage.dart';

ModelUse _use(String model, double usd, int requests) => ModelUse(
  day: '2026-12-22',
  model: model,
  usd: usd,
  requests: requests,
  inputTokens: 0,
  cachedTokens: 0,
  outputTokens: 0,
);

void main() {
  test('adds up each model, the one that cost most first', () {
    expect(
      modelTotals([
        _use('a/one', 1, 5),
        _use('b/two', 2, 1),
        _use('a/one', 3, 2),
      ]),
      [
        (model: 'a/one', usd: 4.0, requests: 7),
        (model: 'b/two', usd: 2.0, requests: 1),
      ],
    );
  });

  test('names a model without its maker', () {
    expect(modelName('deepseek-ai/DeepSeek-V4-Pro'), 'DeepSeek-V4-Pro');
    expect(modelName('claude-sonnet-5-5'), 'claude-sonnet-5-5');
  });

  test('knows the days of a month and of the last thirty days', () {
    expect(daysOfMonth('2026-12'), hasLength(31));
    expect(daysOfMonth('2028-02').last, '2028-02-29');
    expect(usageDaysEnding('2026-12-28').first, '2026-11-29');
    expect(shortDate('2026-12-05'), 'Dec 5');
  });

  test('writes counts so they can be read at a glance', () {
    expect(formatCount(999), '999');
    expect(formatCount(1234567), '1,234,567');
    expect([950, 12670, 2000, 999949, 999950, 292940000].map(formatCompact), [
      '950',
      '12.7K',
      '2K',
      '999.9K',
      '1M',
      '292.9M',
    ]);
  });
}
