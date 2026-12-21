import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/autopilot_controller.dart';
import 'automate_screen.dart' show showTabPreviewSheet;

class AgentScreen extends StatelessWidget {
  const AgentScreen({super.key, required this.c});
  final AutoPilotController c;

  @override
  Widget build(BuildContext context) {
    if (c.agentRunning) {
      final progress = (c.agentElapsedSeconds / c.agentTimerSeconds.clamp(1, 300)).clamp(0.0, 1.0);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Popup Agent Running', style: Theme.of(context).textTheme.titleMedium),
                      Chip(label: Text('${c.agentElapsedSeconds}s / ${c.agentTimerSeconds}s')),
                    ],
                  ),
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: Text('Links: ${c.agentTabs.length}')),
                      Expanded(
                        child: Text(
                          c.agentTargetGoalCycles > 0
                              ? 'Goal: ${c.agentCycles}/${c.agentTargetGoalCycles}'
                              : 'Cycle: ${c.agentCycles}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.25,
            ),
            itemCount: c.agentTabs.length,
            itemBuilder: (ctx, idx) {
              final t = c.agentTabs[idx];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => showTabPreviewSheet(ctx, t, c),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tab ${t.id}', style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text(Uri.tryParse(t.url)?.host ?? t.url, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const Spacer(),
                        Text(t.proxyLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
                        Text(t.uaLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
                        const Align(
                          alignment: Alignment.centerRight,
                          child: Text('Tap to open ↗', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => c.stopAgent(),
            icon: const Icon(Icons.stop),
            label: const Text('Stop Agent'),
          ),
        ],
      );
    }

    final validCount = c.targetLinks.where((l) => l.url.trim().isNotEmpty).length;
    final blocked = c.strictProxyOnly && validCount > 0 && c.unusedProxyCount < validCount;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Popup Agent', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Target Links (${c.targetLinks.length})', style: Theme.of(context).textTheme.titleSmall),
                    TextButton.icon(onPressed: c.addTargetLink, icon: const Icon(Icons.add), label: const Text('Add')),
                  ],
                ),
                ...c.targetLinks.map(
                  (l) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: l.url,
                            decoration: const InputDecoration(
                              hintText: 'https://example.com',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onChanged: (v) => l.url = v,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => c.deleteTargetLink(l.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Browser Environment', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: BrowserEnvMode.values
                      .map((m) => ChoiceChip(
                            label: Text(m.label),
                            selected: c.agentEnvMode == m,
                            onSelected: (_) {
                              c.agentEnvMode = m;
                              c.refreshUi();
                            },
                          ))
                      .toList(),
                ),
                const SizedBox(height: 10),
                Text('Cycle Timer: ${c.agentTimerSeconds}s'),
                Slider(
                  min: 15,
                  max: 300,
                  divisions: 19,
                  value: c.agentTimerSeconds.toDouble(),
                  onChanged: (v) {
                    c.agentTimerSeconds = v.round();
                    c.refreshUi();
                  },
                ),
                const Text('Target Goal Cycles (0 = Unlimited)', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [0, 3, 5, 10, 20]
                      .map((g) => ChoiceChip(
                            label: Text(g == 0 ? '∞' : '$g'),
                            selected: c.agentTargetGoalCycles == g,
                            onSelected: (_) {
                              c.agentTargetGoalCycles = g;
                              c.refreshUi();
                            },
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
        ),
        if (blocked) ...[
          const SizedBox(height: 10),
          Card(
            color: Colors.amber.shade100,
            child: ListTile(
              leading: const Icon(Icons.shield, color: Colors.deepOrange),
              title: Text(
                'Blocked to protect phone IP: need $validCount unused proxy, only ${c.unusedProxyCount} ready.',
                style: const TextStyle(fontSize: 12),
              ),
              onTap: () => c.selectTab(BottomTab.vpn),
            ),
          ),
        ],
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: c.startAgent,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Start Popup Agent'),
        ),
      ],
    );
  }
}
