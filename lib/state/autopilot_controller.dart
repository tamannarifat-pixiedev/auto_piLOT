import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../data/country_catalog.dart';
import '../models/models.dart';

class AutoPilotController extends ChangeNotifier {
  static const _prefsKey = 'autopilot_flutter_state_v1';

  BottomTab currentTab = BottomTab.home;
  bool darkMode = false;

  // Network protection toggles
  bool strictProxyOnly = true; // ON by default (blocks phone IP usage)
  bool oneTimeProxyEnabled = true; // FIFO: 1 proxy per tab, never reused
  bool directIpLookupEnabled = false; // OFF by default
  String? directPublicIp;
  String? directCountryName;
  String? directCountryCode;
  String directStatus = 'Phone IP blocked · Direct IP OFF';

  NetworkCategory selectedCategory = NetworkCategory.residential;
  int _nextId = 100;

  List<ProxyProfile> proxies = [];
  List<UaPoolItem> uaPool = [];
  List<TargetLinkItem> targetLinks = [TargetLinkItem(id: 1, url: 'https://example.com')];
  List<WorkflowStepItem> workflowSteps = _defaultSteps();
  List<SessionLogItem> sessionLogs = [];
  List<ActivityEventItem> events = [];

  // Automate state
  bool autoRunning = false;
  bool autoPaused = false;
  String targetUrl = 'https://example.com';
  QuickPreset quickPreset = QuickPreset.balanced;
  AutomationMode automationMode = AutomationMode.workflow;
  FlowPreset flowPreset = FlowPreset.fullAuto;
  String customJsSnippet = 'document.title;';
  int tabCount = 3;
  int targetGoalCount = 0; // 0 = Unlimited
  int refreshIntervalSeconds = 60;
  int scrollIntervalSeconds = 20;
  bool smartAutoClick = true;
  bool humanTiming = true;
  bool vpnTunnelEnabled = true;
  bool deviceSpoofing = true;
  SafePacingLimit safePacingLimit = SafePacingLimit.unlimited;
  bool lowMemoryPause = true;

  int runtimeSeconds = 0;
  int totalRefreshes = 0;
  int totalScrolls = 0;
  int totalClicks = 0;
  String latestHeadline = 'Ready to launch';
  List<ActiveTabState> autoTabs = [];

  // Popup Agent state
  bool agentRunning = false;
  BrowserEnvMode agentEnvMode = BrowserEnvMode.mixed;
  int agentTimerSeconds = 60;
  int agentTargetGoalCycles = 0; // 0 = Unlimited
  bool agentScrollAndRefresh = true;
  bool agentRouteViaProxy = true;
  int agentCycles = 0;
  int agentElapsedSeconds = 0;
  int agentPopupsBlocked = 0;
  List<ActiveTabState> agentTabs = [];

  Timer? _autoTimer;
  Timer? _agentTimer;
  int _stepCursor = 0;
  String? lastMessage;

  static List<WorkflowStepItem> _defaultSteps() => [
        WorkflowStepItem(id: 1, presetKey: 'FULL_AUTO', title: 'Dismiss cookie banners & popups', actionType: 'DISMISS_POPUP'),
        WorkflowStepItem(id: 2, presetKey: 'FULL_AUTO', title: 'Progressive scroll & read', actionType: 'SCROLL_READ'),
        WorkflowStepItem(id: 3, presetKey: 'FULL_AUTO', title: 'Smart CTA interaction', actionType: 'SMART_CLICK'),
        WorkflowStepItem(id: 4, presetKey: 'AUTO_CLICK', title: 'Dismiss overlay & click CTA', actionType: 'SMART_CLICK'),
        WorkflowStepItem(id: 5, presetKey: 'DEEP_READ', title: 'Slow paced scroll read', actionType: 'SCROLL_READ'),
        WorkflowStepItem(id: 6, presetKey: 'SEARCH_EXPLORE', title: 'Inspect internal links', actionType: 'VERIFY'),
        WorkflowStepItem(id: 7, presetKey: 'MONITOR_EXTRACT', title: 'Timed DOM refresh', actionType: 'REFRESH'),
      ];

  int get unusedProxyCount => proxies.where((p) => p.inPool && !p.isUsed).length;
  int get usedProxyCount => proxies.where((p) => p.isUsed).length;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      darkMode = m['darkMode'] as bool? ?? false;
      strictProxyOnly = m['strictProxyOnly'] as bool? ?? true;
      oneTimeProxyEnabled = m['oneTimeProxyEnabled'] as bool? ?? true;
      directIpLookupEnabled = strictProxyOnly ? false : (m['directIpLookupEnabled'] as bool? ?? false);
      targetUrl = m['targetUrl'] as String? ?? 'https://example.com';
      tabCount = (m['tabCount'] as int? ?? 3).clamp(1, 8);
      targetGoalCount = (m['targetGoalCount'] as int? ?? 0).clamp(0, 99999);
      agentTargetGoalCycles = (m['agentTargetGoalCycles'] as int? ?? 0).clamp(0, 9999);
      _nextId = m['nextId'] as int? ?? 100;

      if (m['proxies'] is List) {
        proxies = (m['proxies'] as List)
            .map((e) => ProxyProfile.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (m['uaPool'] is List) {
        uaPool = (m['uaPool'] as List)
            .map((e) => UaPoolItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (m['targetLinks'] is List) {
        targetLinks = (m['targetLinks'] as List)
            .map((e) => TargetLinkItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (m['workflowSteps'] is List) {
        workflowSteps = (m['workflowSteps'] as List)
            .map((e) => WorkflowStepItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (m['sessionLogs'] is List) {
        sessionLogs = (m['sessionLogs'] as List)
            .map((e) => SessionLogItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      notifyListeners();
    } catch (_) {
      // Ignore corrupt cache safely
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode({
      'darkMode': darkMode,
      'strictProxyOnly': strictProxyOnly,
      'oneTimeProxyEnabled': oneTimeProxyEnabled,
      'directIpLookupEnabled': directIpLookupEnabled,
      'targetUrl': targetUrl,
      'tabCount': tabCount,
      'targetGoalCount': targetGoalCount,
      'agentTargetGoalCycles': agentTargetGoalCycles,
      'nextId': _nextId,
      'proxies': proxies.map((e) => e.toJson()).toList(),
      'uaPool': uaPool.map((e) => e.toJson()).toList(),
      'targetLinks': targetLinks.map((e) => e.toJson()).toList(),
      'workflowSteps': workflowSteps.map((e) => e.toJson()).toList(),
      'sessionLogs': sessionLogs.map((e) => e.toJson()).toList(),
    });
    await prefs.setString(_prefsKey, data);
  }

  void _emit(String tag, String message, {String severity = 'INFO'}) {
    final now = TimeOfDayHelper.now();
    events.insert(
      0,
      ActivityEventItem(tag: tag, message: message, severity: severity, timeLabel: now),
    );
    if (events.length > 60) events.removeLast();
  }

  String _toast(String msg) {
    lastMessage = msg;
    notifyListeners();
    return msg;
  }

  void selectTab(BottomTab tab) {
    currentTab = tab;
    notifyListeners();
  }

  void setCategory(NetworkCategory category) {
    selectedCategory = category;
    notifyListeners();
  }

  void refreshUi() => notifyListeners();

  void toggleDarkMode() {
    darkMode = !darkMode;
    _save();
    notifyListeners();
  }

  // --- Network & Proxy Protection ---
  void setStrictProxyOnly(bool enabled) {
    strictProxyOnly = enabled;
    if (enabled) {
      directIpLookupEnabled = false;
      directPublicIp = null;
      directCountryName = null;
      directCountryCode = null;
      directStatus = 'Phone IP blocked · Direct IP OFF';
      oneTimeProxyEnabled = true;
      vpnTunnelEnabled = true;
      agentRouteViaProxy = true;
      _emit('SHIELD', 'Block Phone IP (Proxy-Only) enabled', severity: 'SUCCESS');
      _toast('Block Phone IP turned ON');
    } else {
      _emit('SHIELD', 'Block Phone IP turned OFF by user', severity: 'WARN');
      _toast('Warning: direct phone IP may be used');
    }
    _save();
    notifyListeners();
  }

  void setOneTimeProxyEnabled(bool enabled) {
    if (strictProxyOnly && !enabled) {
      _toast('Turn OFF Block Phone IP first');
      return;
    }
    oneTimeProxyEnabled = enabled;
    _save();
    notifyListeners();
  }

  Future<void> setDirectIpLookupEnabled(bool enabled) async {
    if (strictProxyOnly && enabled) {
      _toast('Locked OFF while Block Phone IP is ON');
      return;
    }
    directIpLookupEnabled = enabled;
    if (!enabled) {
      directPublicIp = null;
      directCountryName = null;
      directCountryCode = null;
      directStatus = 'Direct IP check is OFF';
      _save();
      notifyListeners();
      return;
    }
    await checkDirectIp();
  }

  Future<void> checkDirectIp() async {
    if (strictProxyOnly || !directIpLookupEnabled) {
      _toast('Direct / BD IP check is blocked');
      return;
    }
    directStatus = 'Checking IP...';
    notifyListeners();
    try {
      final res = await http.get(Uri.parse('https://ipwho.is/')).timeout(const Duration(seconds: 7));
      if (res.statusCode == 200) {
        final j = jsonDecode(res.body) as Map<String, dynamic>;
        directPublicIp = j['ip'] as String?;
        directCountryName = j['country'] as String?;
        directCountryCode = j['country_code'] as String?;
        directStatus = 'Direct · ${directCountryName ?? 'Connected'}';
      } else {
        directStatus = 'HTTP ${res.statusCode}';
      }
    } catch (_) {
      directStatus = 'Direct lookup failed';
    }
    notifyListeners();
  }

  void addSingleProxy({
    required String name,
    required String host,
    required int port,
    String username = '',
    String password = '',
    String protocol = 'SOCKS5',
    String countryCode = 'US',
  }) {
    final cleanHost = host.trim();
    if (cleanHost.isEmpty || port < 1 || port > 65535) {
      _toast('Enter a valid host and port (1–65535)');
      return;
    }
    final cc = countryCode.toUpperCase();
    proxies.add(ProxyProfile(
      id: _nextId++,
      name: name.trim().isEmpty ? '$cc $protocol Proxy' : name.trim(),
      host: cleanHost,
      port: port,
      username: username.trim(),
      password: password,
      protocol: protocol,
      countryCode: cc,
      category: selectedCategory.key,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    ));
    _emit('VPN', 'Added proxy $cleanHost:$port ($cc)', severity: 'SUCCESS');
    _save();
    _toast('Proxy added to pool');
  }

  void bulkAddProxies({
    required String rawLines,
    required String protocol,
    required String countryCode,
  }) {
    final cc = countryCode.toUpperCase();
    var added = 0;
    for (final line in rawLines.split(RegExp(r'\r?\n'))) {
      final t = line.trim();
      if (t.isEmpty) continue;
      String user = '';
      String pass = '';
      String hostPort = t.replaceFirst(RegExp(r'^(socks5|https?)://', caseSensitive: false), '');
      if (hostPort.contains('@')) {
        final parts = hostPort.split('@');
        final creds = parts.first.split(':');
        user = creds.first;
        pass = creds.length > 1 ? creds.sublist(1).join(':') : '';
        hostPort = parts.last;
      }
      final hp = hostPort.split(':');
      if (hp.length < 2) continue;
      final port = int.tryParse(hp[1]);
      if (port == null || port < 1 || port > 65535) continue;
      proxies.add(ProxyProfile(
        id: _nextId++,
        name: '$cc $protocol #${proxies.length + 1}',
        host: hp[0].trim(),
        port: port,
        username: user,
        password: pass,
        protocol: protocol,
        countryCode: cc,
        category: selectedCategory.key,
        createdAt: DateTime.now().millisecondsSinceEpoch + added,
      ));
      added++;
    }
    if (added == 0) {
      _toast('No valid proxies found');
      return;
    }
    _emit('VPN', 'Bulk imported $added proxies ($cc)', severity: 'SUCCESS');
    _save();
    _toast('Imported $added proxies into pool');
  }

  void toggleProxyInPool(ProxyProfile p) {
    p.inPool = !p.inPool;
    _save();
    notifyListeners();
  }

  void deleteProxy(int id) {
    proxies.removeWhere((p) => p.id == id);
    _save();
    notifyListeners();
  }

  void resetUsedProxies() {
    for (final p in proxies) {
      p.isUsed = false;
      p.usedAt = null;
      p.assignedTabLabel = '';
    }
    _emit('VPN', 'Reset all used proxies to Ready', severity: 'INFO');
    _save();
    _toast('All used proxies reset to Ready');
  }

  ProxyProfile? _claimNextUnusedProxy(String tabLabel) {
    final sorted = proxies.where((p) => p.inPool && !p.isUsed).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (sorted.isEmpty) return null;
    final p = sorted.first;
    p.isUsed = true;
    p.usedAt = DateTime.now().millisecondsSinceEpoch;
    p.assignedTabLabel = tabLabel;
    _emit('VPN', 'Assigned ${p.name} → $tabLabel (marked used)');
    return p;
  }

  ActiveTabState _createTab(int id, String url, int idx, BrowserEnvMode mode, bool useProxy) {
    final claimed = (useProxy && oneTimeProxyEnabled) ? _claimNextUnusedProxy('Tab $id') : null;
    final cc = claimed?.countryCode ?? '';
    final locale = claimed != null ? CountryCatalog.localeFor(cc) : null;
    final ua = CountryCatalog.pickProfile(
      envMode: mode,
      index: idx,
      spoofingEnabled: deviceSpoofing,
      pool: uaPool,
      preferredCountryCode: cc.isNotEmpty ? cc : null,
    );
    return ActiveTabState(
      id: id,
      url: url,
      uaLabel: ua.label,
      userAgent: ua.userAgent,
      acceptLanguage: ua.acceptLanguage,
      proxyId: claimed?.id,
      proxyCountryCode: cc,
      proxyLabel: claimed != null && locale != null
          ? '${locale.flag} ${locale.name} · ${claimed.host}:${claimed.port}'
          : (strictProxyOnly ? 'Blocked (No Proxy)' : 'No proxy assigned'),
    );
  }

  // --- UA Pool ---
  void generateUaBatch(String countryCode, String category, int count) {
    final batch = CountryCatalog.generateBatch(
      nextIdStart: _nextId,
      countryCode: countryCode,
      category: category,
      count: count.clamp(1, 50),
    );
    _nextId += batch.length;
    uaPool.insertAll(0, batch);
    _emit('UA', 'Generated ${batch.length} UA(s) for $countryCode', severity: 'SUCCESS');
    _save();
    _toast('Added ${batch.length} UA profiles ($countryCode)');
  }

  void toggleUaRotation(UaPoolItem item) {
    item.inRotation = !item.inRotation;
    _save();
    notifyListeners();
  }

  void deleteUa(int id) {
    uaPool.removeWhere((u) => u.id == id);
    _save();
    notifyListeners();
  }

  void clearUaPool() {
    uaPool.clear();
    _save();
    _toast('UA pool cleared');
  }

  // --- Automation ---
  void applyPreset(QuickPreset preset) {
    quickPreset = preset;
    tabCount = preset.tabs;
    refreshIntervalSeconds = preset.refreshSeconds;
    scrollIntervalSeconds = preset.scrollSeconds;
    smartAutoClick = preset.smartClick;
    humanTiming = preset.humanTiming;
    deviceSpoofing = preset.spoofing;
    notifyListeners();
  }

  String _normalizeUrl(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return '';
    return RegExp(r'^https?://', caseSensitive: false).hasMatch(s) ? s : 'https://$s';
  }

  void startAutomation() {
    final url = _normalizeUrl(targetUrl);
    if (url.isEmpty) {
      _toast('Enter a valid target URL');
      return;
    }
    if (strictProxyOnly && unusedProxyCount < tabCount) {
      _emit('BLOCK', 'Automate blocked — need $tabCount unused proxy ($unusedProxyCount ready)', severity: 'WARN');
      _toast('Blocked to protect phone IP: need $tabCount unused proxy, only $unusedProxyCount ready.');
      return;
    }
    targetUrl = url;
    runtimeSeconds = 0;
    totalRefreshes = 0;
    totalScrolls = 0;
    totalClicks = 0;
    _stepCursor = 0;
    autoPaused = false;
    autoTabs = List.generate(
      tabCount,
      (i) => _createTab(i + 1, url, i, BrowserEnvMode.mixed, strictProxyOnly || vpnTunnelEnabled),
    );
    autoRunning = true;
    latestHeadline = 'Running ${autoTabs.length} tab(s)...';
    _emit('AUTO', 'Started ${automationMode.label} (${autoTabs.length} tabs)');
    _save();
    notifyListeners();

    _autoTimer?.cancel();
    _autoTimer = Timer.periodic(const Duration(seconds: 1), (_) => _tickAuto());
  }

  void _tickAuto() {
    if (!autoRunning || autoPaused) return;
    runtimeSeconds++;

    final limit = safePacingLimit.maxSeconds;
    if (limit != null && runtimeSeconds >= limit) {
      stopAutomation(status: 'Completed');
      return;
    }

    final shouldScroll = runtimeSeconds % scrollIntervalSeconds.clamp(5, 300) == 0;
    final refreshGap = refreshIntervalSeconds.clamp(15, 300);
    final shouldRefresh = runtimeSeconds % refreshGap == 0;
    final steps = workflowSteps.where((s) => s.presetKey == flowPreset.key && s.isEnabled).toList();
    final shouldStep = automationMode == AutomationMode.workflow && steps.isNotEmpty && runtimeSeconds % 6 == 0;

    for (var i = 0; i < autoTabs.length; i++) {
      final t = autoTabs[i];
      if (shouldScroll) {
        t.scrolls++;
        totalScrolls++;
        t.statusLine = 'Reading (${runtimeSeconds}s)';
      }
      if (shouldRefresh && i == (runtimeSeconds ~/ refreshGap) % autoTabs.length) {
        t.refreshes++;
        totalRefreshes++;
        t.statusLine = 'Reloaded tab';
      }
      if (shouldStep && i == _stepCursor % autoTabs.length) {
        final step = steps[(_stepCursor ~/ autoTabs.length) % steps.length];
        latestHeadline = 'Tab ${t.id}: ${step.title}';
        t.statusLine = step.title;
        if (step.actionType == 'SMART_CLICK' && smartAutoClick) {
          t.clicks++;
          totalClicks++;
        } else if (step.actionType == 'SCROLL_READ') {
          t.scrolls++;
          totalScrolls++;
        } else if (step.actionType == 'REFRESH') {
          t.refreshes++;
          totalRefreshes++;
        }
      }
    }
    if (shouldStep) _stepCursor++;

    if (targetGoalCount > 0 && totalRefreshes >= targetGoalCount) {
      _emit('GOAL', 'Reached target goal ($totalRefreshes/$targetGoalCount)', severity: 'SUCCESS');
      _toast('Target goal reached ($targetGoalCount/$targetGoalCount)!');
      stopAutomation(status: 'Goal Reached');
      return;
    }
    notifyListeners();
  }

  void addAutoTab() {
    if (autoTabs.length >= 8) {
      _toast('Maximum 8 concurrent tabs');
      return;
    }
    if (strictProxyOnly && unusedProxyCount <= 0) {
      _emit('BLOCK', 'Blocked adding tab — no unused proxy left', severity: 'WARN');
      _toast('Blocked to protect phone IP: no unused proxy left');
      return;
    }
    final nextTabId = autoTabs.isEmpty ? 1 : (autoTabs.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1);
    autoTabs.add(_createTab(nextTabId, targetUrl, autoTabs.length, BrowserEnvMode.mixed, strictProxyOnly || vpnTunnelEnabled));
    tabCount = autoTabs.length;
    _save();
    notifyListeners();
  }

  void removeAutoTab(int id) {
    if (autoTabs.length <= 1) {
      _toast('At least 1 active tab required');
      return;
    }
    autoTabs.removeWhere((t) => t.id == id);
    tabCount = autoTabs.length;
    notifyListeners();
  }

  void togglePauseAuto() {
    autoPaused = !autoPaused;
    latestHeadline = autoPaused ? 'Paused by user' : 'Resumed automation';
    notifyListeners();
  }

  void stopAutomation({String status = 'Stopped'}) {
    _autoTimer?.cancel();
    if (!autoRunning) return;
    sessionLogs.insert(
      0,
      SessionLogItem(
        target: Uri.tryParse(targetUrl)?.host ?? targetUrl,
        mode: automationMode.label,
        durationSeconds: runtimeSeconds,
        status: status,
        note: '$totalRefreshes reload(s)${targetGoalCount > 0 ? ' / goal $targetGoalCount' : ''}',
      ),
    );
    autoRunning = false;
    autoPaused = false;
    autoTabs = [];
    _save();
    notifyListeners();
  }

  // --- Popup Agent ---
  void addTargetLink() {
    targetLinks.add(TargetLinkItem(id: _nextId++, url: ''));
    _save();
    notifyListeners();
  }

  void deleteTargetLink(int id) {
    targetLinks.removeWhere((l) => l.id == id);
    _save();
    notifyListeners();
  }

  void startAgent() {
    final urls = targetLinks.map((l) => _normalizeUrl(l.url)).where((u) => u.isNotEmpty).toList();
    if (urls.isEmpty) {
      _toast('Enter at least one valid URL');
      return;
    }
    if (strictProxyOnly && unusedProxyCount < urls.length) {
      _emit('BLOCK', 'Agent blocked — need ${urls.length} unused proxy ($unusedProxyCount ready)', severity: 'WARN');
      _toast('Blocked to protect phone IP: need ${urls.length} unused proxy, only $unusedProxyCount ready.');
      return;
    }
    agentCycles = 1;
    agentElapsedSeconds = 0;
    agentPopupsBlocked = 0;
    agentTabs = [
      for (var i = 0; i < urls.length; i++)
        _createTab(i + 1, urls[i], i, agentEnvMode, strictProxyOnly || agentRouteViaProxy),
    ];
    agentRunning = true;
    _emit('AGENT', 'Started Popup Agent (${agentTabs.length} tabs)');
    _save();
    notifyListeners();

    _agentTimer?.cancel();
    _agentTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!agentRunning) return;
      agentElapsedSeconds++;
      if (agentElapsedSeconds >= agentTimerSeconds) {
        if (agentTargetGoalCycles > 0 && agentCycles >= agentTargetGoalCycles) {
          _emit('GOAL', 'Agent reached goal ($agentCycles/$agentTargetGoalCycles cycles)', severity: 'SUCCESS');
          _toast('Agent goal reached ($agentCycles/$agentTargetGoalCycles)!');
          stopAgent(status: 'Goal Reached');
          return;
        }
        agentCycles++;
        agentElapsedSeconds = 0;
      }
      notifyListeners();
    });
  }

  void stopAgent({String status = 'Stopped'}) {
    _agentTimer?.cancel();
    if (!agentRunning) return;
    sessionLogs.insert(
      0,
      SessionLogItem(
        target: agentTabs.isEmpty ? 'Targets' : (Uri.tryParse(agentTabs.first.url)?.host ?? 'Targets'),
        mode: 'Agent · ${agentEnvMode.label}',
        durationSeconds: agentCycles * agentTimerSeconds,
        status: status,
        note: '$agentCycles cycle(s)${agentTargetGoalCycles > 0 ? ' / goal $agentTargetGoalCycles' : ''}',
      ),
    );
    agentRunning = false;
    agentTabs = [];
    _save();
    notifyListeners();
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _agentTimer?.cancel();
    super.dispose();
  }
}

class TimeOfDayHelper {
  static String now() {
    final dt = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.hour)}:${two(dt.minute)}:${two(dt.second)}';
  }
}
