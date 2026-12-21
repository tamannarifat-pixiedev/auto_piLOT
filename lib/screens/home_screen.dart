import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/autopilot_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.c});
  final AutoPilotController c;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final heroTitle = c.strictProxyOnly
        ? 'Phone IP Blocked'
        : (!c.directIpLookupEnabled ? 'Proxy Pool Ready' : (c.directCountryName ?? 'Direct Connection'));
    final heroSub = c.strictProxyOnly
        ? '${c.unusedProxyCount} unused ready · Proxy required'
        : (!c.directIpLookupEnabled
            ? '${c.unusedProxyCount} unused · ${c.usedProxyCount} used · Direct IP Off'
            : (c.directPublicIp ?? c.directStatus));
    final badge = c.strictProxyOnly ? 'SHIELD' : (!c.directIpLookupEnabled ? 'POOL' : 'DIRECT');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(colors: [cs.primary, cs.secondary]),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white24,
                    child: Icon(
                      c.strictProxyOnly ? Icons.shield : Icons.public,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(heroTitle,
                            style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                        Text(heroSub,
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.white24,
                    side: BorderSide.none,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _MiniStat(label: 'Ready', value: '${c.unusedProxyCount}'),
                  _MiniStat(label: 'Used', value: '${c.usedProxyCount}'),
                  _MiniStat(label: 'UA Pool', value: '${c.uaPool.length}'),
                  _MiniStat(label: 'Countries', value: '83'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => c.selectTab(BottomTab.automate),
                icon: const Icon(Icons.bolt),
                label: const Text('Automate'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => c.selectTab(BottomTab.agent),
                icon: const Icon(Icons.layers),
                label: const Text('Popup Agent'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => c.selectTab(BottomTab.vpn),
                icon: const Icon(Icons.vpn_key_outlined),
                label: const Text('Proxy Pool'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => c.selectTab(BottomTab.uaPool),
                icon: const Icon(Icons.devices_other),
                label: const Text('UA Pool (83)'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Recent Sessions', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (c.sessionLogs.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No sessions recorded yet. Add proxies in VPN tab and start a session.'),
            ),
          )
        else
          ...c.sessionLogs.take(8).map(
                (l) => Card(
                  child: ListTile(
                    leading: Icon(
                      l.status == 'Goal Reached' ? Icons.emoji_events : Icons.history,
                      color: l.status == 'Goal Reached' ? Colors.green : cs.primary,
                    ),
                    title: Text('${l.target} · ${l.mode}'),
                    subtitle: Text(l.note),
                    trailing: Text(l.status, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
      );
}
