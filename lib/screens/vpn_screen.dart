import 'package:flutter/material.dart';
import '../data/country_catalog.dart';
import '../models/models.dart';
import '../state/autopilot_controller.dart';

class VpnScreen extends StatelessWidget {
  const VpnScreen({super.key, required this.c});
  final AutoPilotController c;

  @override
  Widget build(BuildContext context) {
    final filtered = c.proxies.where((p) => p.category == c.selectedCategory.key).toList()
      ..sort((a, b) {
        if (a.isUsed != b.isUsed) return a.isUsed ? 1 : -1;
        return a.createdAt.compareTo(b.createdAt);
      });

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('VPN & Proxy Pool', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(child: _CountTile(label: 'Ready (Unused)', value: '${c.unusedProxyCount}', color: Colors.green)),
                Expanded(child: _CountTile(label: 'Used (Locked)', value: '${c.usedProxyCount}', color: Colors.orange)),
                Expanded(child: _CountTile(label: 'Total', value: '${c.proxies.length}', color: Theme.of(context).colorScheme.primary)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.shield),
                title: const Text('Block Phone IP (Proxy-Only)'),
                subtitle: Text(
                  c.strictProxyOnly
                      ? 'ON — Start/Add-Tab blocked without unused proxies'
                      : 'OFF — warning: phone direct IP may be used',
                ),
                value: c.strictProxyOnly,
                onChanged: c.setStrictProxyOnly,
              ),
              SwitchListTile(
                secondary: const Icon(Icons.swap_horiz),
                title: const Text('One-Time Proxy per Tab'),
                subtitle: Text('${c.unusedProxyCount} unused ready · never reused'),
                value: c.oneTimeProxyEnabled,
                onChanged: c.setOneTimeProxyEnabled,
              ),
              SwitchListTile(
                secondary: const Icon(Icons.visibility_off),
                title: const Text('Direct / BD IP Check'),
                subtitle: Text(
                  c.strictProxyOnly
                      ? 'Locked OFF while Block Phone IP is ON'
                      : (c.directIpLookupEnabled ? (c.directPublicIp ?? c.directStatus) : 'OFF'),
                ),
                value: c.directIpLookupEnabled,
                onChanged: c.setDirectIpLookupEnabled,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SegmentedButton<NetworkCategory>(
          segments: NetworkCategory.values
              .map((cat) => ButtonSegment(value: cat, label: Text(cat.label)))
              .toList(),
          selected: {c.selectedCategory},
          onSelectionChanged: (s) => c.setCategory(s.first),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _openAddDialog(context, bulk: false),
                icon: const Icon(Icons.add),
                label: const Text('Add Proxy'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => _openAddDialog(context, bulk: true),
                icon: const Icon(Icons.playlist_add),
                label: const Text('Bulk Add'),
              ),
            ),
          ],
        ),
        if (c.usedProxyCount > 0) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _confirmReset(context),
            icon: const Icon(Icons.restart_alt),
            label: Text('Reset Used (${c.usedProxyCount})'),
          ),
        ],
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No proxies in this category yet.'),
            ),
          )
        else
          ...filtered.map((p) {
            final loc = CountryCatalog.localeFor(p.countryCode);
            return Card(
              child: ListTile(
                leading: Checkbox(value: p.inPool, onChanged: (_) => c.toggleProxyInPool(p)),
                title: Text('${loc.flag} ${p.name}'),
                subtitle: Text(
                  '${p.protocol} · ${p.host}:${p.port}'
                  '${p.isUsed ? ' · Used (${p.assignedTabLabel})' : ' · Ready'}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => c.deleteProxy(p.id),
                ),
              ),
            );
          }),
      ],
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Used Proxies?'),
        content: Text('Mark all ${c.usedProxyCount} used proxies as Ready again?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              c.resetUsedProxies();
            },
            child: const Text('Reset All'),
          ),
        ],
      ),
    );
  }

  void _openAddDialog(BuildContext context, {required bool bulk}) {
    final nameCtrl = TextEditingController();
    final hostCtrl = TextEditingController();
    final portCtrl = TextEditingController(text: '1080');
    final userCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final bulkCtrl = TextEditingController();
    String protocol = 'SOCKS5';
    String countryCode = 'US';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(bulk ? 'Bulk Add Proxies' : 'Add Proxy Profile',
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                if (bulk)
                  TextField(
                    controller: bulkCtrl,
                    minLines: 4,
                    maxLines: 7,
                    decoration: const InputDecoration(
                      labelText: 'One proxy per line (host:port or user:pass@host:port)',
                      border: OutlineInputBorder(),
                    ),
                  )
                else ...[
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Name (optional)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: hostCtrl,
                          decoration: const InputDecoration(labelText: 'Host', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: portCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Port', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: userCtrl,
                          decoration: const InputDecoration(labelText: 'Username', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: passCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: protocol,
                        decoration: const InputDecoration(labelText: 'Protocol', border: OutlineInputBorder()),
                        items: const ['SOCKS5', 'HTTP', 'HTTPS']
                            .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                            .toList(),
                        onChanged: (v) => setModalState(() => protocol = v ?? 'SOCKS5'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: countryCode,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Country', border: OutlineInputBorder()),
                        items: CountryCatalog.countries
                            .map((x) => DropdownMenuItem(value: x.code, child: Text('${x.flag} ${x.code}')))
                            .toList(),
                        onChanged: (v) => setModalState(() => countryCode = v ?? 'US'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    if (bulk) {
                      c.bulkAddProxies(rawLines: bulkCtrl.text, protocol: protocol, countryCode: countryCode);
                    } else {
                      c.addSingleProxy(
                        name: nameCtrl.text,
                        host: hostCtrl.text,
                        port: int.tryParse(portCtrl.text) ?? 0,
                        username: userCtrl.text,
                        password: passCtrl.text,
                        protocol: protocol,
                        countryCode: countryCode,
                      );
                    }
                    Navigator.pop(ctx);
                  },
                  child: const Text('Save to Pool'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      );
}
