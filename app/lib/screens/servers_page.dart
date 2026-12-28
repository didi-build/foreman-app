import 'package:foreman_app/design/amount_card.dart';
import 'package:foreman_app/design/quiet_note.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:foreman_app/screens/page_frame.dart';
import 'package:foreman_app/screens/paths.dart';
import 'package:foreman_app/workspace/costs.dart';
import 'package:foreman_app/workspace/types.dart';
import 'package:material_ui/material_ui.dart';

/// What DigitalOcean's bill pays for: each server, its size and what runs on it (Foreman's
/// ADR 0132, D-625).
class ServersPage extends StatelessWidget {
  const ServersPage(this.servers, {super.key});

  final List<Server> servers;

  @override
  Widget build(BuildContext context) => PageFrame.within(
    title: 'DigitalOcean',
    otherwise: Paths.insights,
    body: ListView(
      padding: pagePadding,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.s3,
          children: [
            for (final server in servers) _ServerCard(server),
            const QuietNote(
              'Prices are list prices. The real bill, memory in use and idle '
              'time are not read yet.',
            ),
          ],
        ),
      ],
    ),
  );
}

class _ServerCard extends StatelessWidget {
  const _ServerCard(this.server);

  final Server server;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.textMuted;
    final Server(
      :name,
      :detail,
      :cpus,
      :memoryGb,
      :diskGb,
      :region,
      :usdPerMonth,
      :runs,
    ) = server;
    return AmountCard(
      title: name,
      headline: formatUsd(usdPerMonth),
      detail: 'a month',
      children: [
        Text(detail),
        Wrap(
          spacing: Space.s6,
          runSpacing: Space.s2,
          children: [
            _Spec('$cpus', cpus == 1 ? 'core' : 'cores'),
            _Spec('$memoryGb GB', 'memory'),
            _Spec('$diskGb GB', 'disk'),
            _Spec(region, 'region'),
          ],
        ),
        Text(
          'What runs on it',
          style: context.text.labelLarge!.copyWith(color: muted),
        ),
        for (final ServerPart(:name, :detail) in runs)
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(name),
                Text(
                  detail,
                  style: context.text.bodySmall!.copyWith(color: muted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One part of a server's size, such as "4 GB" of memory.
class _Spec extends StatelessWidget {
  const _Spec(this.amount, this.of);

  final String amount;
  final String of;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(amount, style: context.text.labelLarge),
        Text(
          of,
          style: context.text.bodySmall!.copyWith(
            color: context.colors.textMuted,
          ),
        ),
      ],
    ),
  );
}
