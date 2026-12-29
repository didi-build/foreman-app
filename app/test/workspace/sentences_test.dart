// Seam: what the team says at the top of each card in Insights (unit).
import 'package:flutter_test/flutter_test.dart';
import 'package:foreman_app/workspace/sentences.dart';
import 'package:foreman_app/workspace/types.dart';

Usage _costs({double models = 0, double servers = 0, double other = 0}) =>
    Usage(
      models: [
        ModelUse(
          day: '2026-12-22',
          model: 'maker/model',
          usd: models,
          requests: 1,
          inputTokens: 0,
          cachedTokens: 0,
          outputTokens: 0,
        ),
      ],
      bills: [
        if (servers > 0)
          FixedBill(
            id: digitalOcean,
            name: 'DigitalOcean',
            detail: '',
            usdPerMonth: servers,
          ),
        if (other > 0)
          FixedBill(id: 'other', name: 'Other', detail: '', usdPerMonth: other),
      ],
      hostingBill: HostingBill(
        month: '2026-12',
        usd: servers,
        taxUsd: 0,
        billedThrough: DateTime.utc(2026, 12, 22),
      ),
    );

Usage _servers(List<double?> idle) => Usage(
  models: const [],
  servers: [
    for (var index = 0; index < idle.length; index++)
      Server(
        id: '$index',
        name: 'Server $index',
        detail: '',
        cpus: 2,
        memoryGb: 4,
        diskGb: 80,
        region: 'Toronto',
        usdPerMonth: 24,
        runs: const [],
      ),
  ],
  serverUse: {
    for (final (index, share) in idle.indexed)
      if (share != null)
        '$index': [
          ServerStep(at: DateTime.utc(2026, 12, 22), memoryGb: 1, idle: share),
        ],
  },
);

void main() {
  test('says where the largest part of the money goes', () {
    expect(
      costSentence(_costs(models: 40, servers: 50, other: 10)),
      r'You spent $100.00 in 30 days, half of it on servers.',
    );
    expect(
      costSentence(_costs(models: 80, servers: 20)),
      r'You spent $100.00 in 30 days, most of it on models.',
    );
  });

  test('names no part when none stands out', () {
    expect(
      costSentence(_costs(models: 35, servers: 35, other: 30)),
      r'You spent $100.00 in 30 days.',
    );
  });

  test('says so when nothing was spent', () {
    expect(costSentence(_costs()), 'You spent nothing in 30 days.');
  });

  test('says how much the servers have to do', () {
    expect(
      serversSentence(_servers([0.95, 0.85])),
      'The servers are idle 9 hours out of 10.',
    );
    expect(
      serversSentence(_servers([0.1, null])),
      'The server is idle 1 hour out of 10.',
    );
    expect(
      serversSentence(_servers([0.99])),
      'The server is idle almost all the time.',
    );
    expect(
      serversSentence(_servers([0.01])),
      'The server is busy almost all the time.',
    );
  });

  test('counts the servers when none was measured', () {
    expect(serversSentence(_servers([null, null])), '2 servers run Foreman.');
    expect(serversSentence(_servers([null])), '1 server runs Foreman.');
  });

  test('says how much waits for Didi', () {
    expect(waitingSentence(0), 'Nothing waits for you.');
    expect(waitingSentence(1), '1 thing waits for you.');
    expect(waitingSentence(3), '3 things wait for you.');
  });
}
