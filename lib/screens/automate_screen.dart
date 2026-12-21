import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/models.dart';
import '../services/proxy_bridge_service.dart';
import '../state/autopilot_controller.dart';

class AutomateScreen extends StatelessWidget {
  const AutomateScreen({super.key, required this.c});
  final AutoPilotController c;

  @override
  Widget build(BuildContext context) {
    if (c.autoRunning) {
      final goalPct = c.targetGoalCount > 0
          ? (c.totalRefreshes / c.targetGoalCount).clamp(0.0, 1.0)
          : 0.0;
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
                      Expanded(child: Text(c.latestHeadline, style: Theme.of(context).textTheme.titleSmall)),
                      Chip(label: Text(c.autoPaused ? 'Paused' : 'Running')),
                    ],
                  ),
                  if (c.targetGoalCount > 0) ...[
                    const SizedBox(height: 6),
                    Text('Goal Progress: ${c.totalRefreshes} / ${c.targetGoalCount}'),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(value: goalPct),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _Metric(label: 'Tabs', value: '${c.autoTabs.length}'),
                      _Metric(label: 'Clicks', value: '${c.totalClicks}'),
                      _Metric(label: 'Scrolls', value: '${c.totalScrolls}'),
                      _Metric(label: c.targetGoalCount > 0 ? 'Goal' : 'Reload', value: c.targetGoalCount > 0 ? '${c.totalRefreshes}/${c.targetGoalCount}' : '${c.totalRefreshes}'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Browser Tabs (${c.autoTabs.length})', style: Theme.of(context).textTheme.titleMedium),
              FilledButton.tonalIcon(
                onPressed: c.addAutoTab,
                icon: const Icon(Icons.add),
                label: const Text('Add Tab'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.15,
            ),
            itemCount: c.autoTabs.length,
            itemBuilder: (ctx, idx) {
              final t = c.autoTabs[idx];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => showTabPreviewSheet(ctx, t, c),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Tab ${t.id}', style: const TextStyle(fontWeight: FontWeight.w800)),
                            InkWell(
                              onTap: () => c.removeAutoTab(t.id),
                              child: const Icon(Icons.close, size: 18),
                            ),
                          ],
                        ),
                        Text(Uri.tryParse(t.url)?.host ?? t.url, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text(t.proxyLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
                        Text(t.uaLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${t.clicks}c·${t.scrolls}s·${t.refreshes}r', style: const TextStyle(fontSize: 10)),
                            const Text('Open ↗', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: c.togglePauseAuto,
                  icon: Icon(c.autoPaused ? Icons.play_arrow : Icons.pause),
                  label: Text(c.autoPaused ? 'Resume' : 'Pause'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
                  onPressed: () => c.stopAutomation(),
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop'),
                ),
              ),
            ],
          ),
        ],
      );
    }

    final blocked = c.strictProxyOnly && c.unusedProxyCount < c.tabCount;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Automate', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 10),
        TextFormField(
          initialValue: c.targetUrl,
          decoration: const InputDecoration(labelText: 'Target URL', border: OutlineInputBorder()),
          onChanged: (v) => c.targetUrl = v,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          children: QuickPreset.values
              .map((p) => ChoiceChip(
                    label: Text(p.label),
                    selected: c.quickPreset == p,
                    onSelected: (_) => c.applyPreset(p),
                  ))
              .toList(),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tabs: ${c.tabCount} (1 unused proxy per tab)', style: const TextStyle(fontWeight: FontWeight.w700)),
                Slider(
                  min: 1,
                  max: 8,
                  divisions: 7,
                  value: c.tabCount.toDouble(),
                  onChanged: (v) {
                    c.tabCount = v.round();
                    c.refreshUi();
                  },
                ),
                const Text('Target Goal Reloads (0 = Unlimited)', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [0, 5, 10, 25, 50, 100]
                      .map((g) => ChoiceChip(
                            label: Text(g == 0 ? '∞' : '$g'),
                            selected: c.targetGoalCount == g,
                            onSelected: (_) {
                              c.targetGoalCount = g;
                              c.refreshUi();
                            },
                          ))
                      .toList(),
                ),
                const SizedBox(height: 10),
                Text('Refresh Interval: ${c.refreshIntervalSeconds}s · Scroll: ${c.scrollIntervalSeconds}s'),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Smart Auto-Click'),
                  value: c.smartAutoClick,
                  onChanged: (v) {
                    c.smartAutoClick = v;
                    c.refreshUi();
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Human Timing'),
                  value: c.humanTiming,
                  onChanged: (v) {
                    c.humanTiming = v;
                    c.refreshUi();
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Device & Locale Spoofing'),
                  value: c.deviceSpoofing,
                  onChanged: (v) {
                    c.deviceSpoofing = v;
                    c.refreshUi();
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Low-Memory Auto Pause'),
                  value: c.lowMemoryPause,
                  onChanged: (v) {
                    c.lowMemoryPause = v;
                    c.refreshUi();
                  },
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
                'Start blocked to protect phone IP: need ${c.tabCount} unused proxy, only ${c.unusedProxyCount} ready.',
                style: const TextStyle(fontSize: 12),
              ),
              onTap: () => c.selectTab(BottomTab.vpn),
            ),
          ),
        ],
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: c.startAutomation,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Start Automation'),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      );
}

void showTabPreviewSheet(BuildContext context, ActiveTabState tab, AutoPilotController c) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _TabPreviewSheet(tab: tab, c: c),
  );
}

class _TabPreviewSheet extends StatefulWidget {
  const _TabPreviewSheet({required this.tab, required this.c});
  final ActiveTabState tab;
  final AutoPilotController c;

  @override
  State<_TabPreviewSheet> createState() => _TabPreviewSheetState();
}

class _TabPreviewSheetState extends State<_TabPreviewSheet> {
  bool _loadingBridge = true;
  bool _allowed = false;
  String _status = 'Checking proxy bridge...';
  WebViewController? _webController;

  static const _blockWebRtcJs = '''
(function() {
  try {
    var b = function() { throw new Error('WebRTC blocked by AutoPilot'); };
    Object.defineProperty(window, 'RTCPeerConnection', { get: function() { return b; }, configurable: false });
    Object.defineProperty(window, 'webkitRTCPeerConnection', { get: function() { return b; }, configurable: false });
    Object.defineProperty(window, 'RTCDataChannel', { get: function() { return undefined; }, configurable: false });
  } catch (_) {}
})();
''';

  @override
  void initState() {
    super.initState();
    _prepareAndLoad();
  }

  Future<void> _prepareAndLoad() async {
    final tab = widget.tab;
    final c = widget.c;
    if (!c.strictProxyOnly) {
      await ProxyBridgeService.clearOverride();
      _mountWebView(tab);
      return;
    }

    ProxyProfile? proxy;
    if (tab.proxyId != null) {
      for (final p in c.proxies) {
        if (p.id == tab.proxyId) {
          proxy = p;
          break;
        }
      }
    }
    if (proxy == null) {
      setState(() {
        _loadingBridge = false;
        _allowed = false;
        _status = 'Blocked: no unused proxy assigned to this tab.';
      });
      return;
    }

    final res = await ProxyBridgeService.applyProxy(proxy);
    if (!mounted) return;
    if (res.active) {
      _mountWebView(tab);
    } else {
      setState(() {
        _loadingBridge = false;
        _allowed = false;
        _status = res.message;
      });
    }
  }

  void _mountWebView(ActiveTabState tab) {
    final ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => _webController?.runJavaScript(_blockWebRtcJs),
          onPageFinished: (_) => _webController?.runJavaScript(_blockWebRtcJs),
        ),
      );
    if (tab.userAgent.isNotEmpty) {
      ctrl.setUserAgent(tab.userAgent);
    }
    ctrl.loadRequest(
      Uri.parse(tab.url),
      headers: {'Accept-Language': tab.acceptLanguage},
    );
    setState(() {
      _webController = ctrl;
      _loadingBridge = false;
      _allowed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tab = widget.tab;
    final height = MediaQuery.of(context).size.height * 0.86;
    return SizedBox(
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tab ${tab.id} · ${Uri.tryParse(tab.url)?.host ?? tab.url}',
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      Text('${tab.proxyLabel} · ${tab.acceptLanguage}',
                          style: const TextStyle(fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Reload',
                  icon: const Icon(Icons.refresh),
                  onPressed: _webController == null ? null : () => _webController!.reload(),
                ),
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loadingBridge
                ? const Center(child: CircularProgressIndicator())
                : (_allowed && _webController != null)
                    ? WebViewWidget(controller: _webController!)
                    : Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.shield, size: 48, color: Colors.redAccent),
                            const SizedBox(height: 12),
                            const Text(
                              'Blocked to protect your phone IP',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(_status, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
