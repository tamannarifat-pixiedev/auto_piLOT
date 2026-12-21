import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/country_catalog.dart';
import '../state/autopilot_controller.dart';

class UaPoolScreen extends StatefulWidget {
  const UaPoolScreen({super.key, required this.c});
  final AutoPilotController c;

  @override
  State<UaPoolScreen> createState() => _UaPoolScreenState();
}

class _UaPoolScreenState extends State<UaPoolScreen> {
  String _search = '';
  String _countryCode = 'US';
  String _category = 'Mixed';
  int _count = 5;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final q = _search.trim().toLowerCase();
    final filtered = q.isEmpty
        ? CountryCatalog.countries
        : CountryCatalog.countries
            .where((x) => x.name.toLowerCase().contains(q) || x.code.toLowerCase().contains(q))
            .toList();
    final options = filtered.isEmpty ? CountryCatalog.countries : filtered;
    final activeCc = options.any((x) => x.code == _countryCode) ? _countryCode : options.first.code;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('UA Pool (${CountryCatalog.countries.length} countries)',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Search Country (${filtered.length}/${CountryCatalog.countries.length})',
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: activeCc,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Country', border: OutlineInputBorder()),
                  items: options
                      .map((x) => DropdownMenuItem(value: x.code, child: Text('${x.flag} ${x.name} (${x.code})')))
                      .toList(),
                  onChanged: (v) => setState(() => _countryCode = v ?? 'US'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _category,
                        decoration: const InputDecoration(labelText: 'Type', border: OutlineInputBorder()),
                        items: const ['Mixed', 'Mobile', 'Desktop', 'Facebook', 'Instagram']
                            .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                            .toList(),
                        onChanged: (v) => setState(() => _category = v ?? 'Mixed'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        initialValue: '$_count',
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Count (1–50)', border: OutlineInputBorder()),
                        onChanged: (v) => _count = (int.tryParse(v) ?? 5).clamp(1, 50),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => c.generateUaBatch(activeCc, _category, _count),
                        icon: const Icon(Icons.add),
                        label: const Text('Generate Batch'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: c.uaPool.isEmpty ? null : c.clearUaPool,
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (c.uaPool.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No custom UA profiles yet. Built-in profiles rotate automatically.'),
            ),
          )
        else
          ...c.uaPool.map((u) {
            final loc = CountryCatalog.localeFor(u.countryCode);
            return Card(
              child: ListTile(
                leading: Checkbox(value: u.inRotation, onChanged: (_) => c.toggleUaRotation(u)),
                title: Text('${loc.flag} ${u.label} (${u.appType})'),
                subtitle: Text(u.userAgent, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Copy UA',
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: u.userAgent));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Copied User-Agent')),
                        );
                      },
                    ),
                    IconButton(
                      tooltip: 'Delete UA',
                      icon: const Icon(Icons.delete_outline, size: 18),
                      onPressed: () => c.deleteUa(u.id),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
