import 'dart:convert';

enum BottomTab { home, agent, automate, uaPool, vpn }

enum BrowserEnvMode {
  mixed('Mixed'),
  mobile('Mobile'),
  desktop('Desktop'),
  facebook('Facebook'),
  instagram('Instagram');

  const BrowserEnvMode(this.label);
  final String label;
}

enum AutomationMode {
  scrollRefresh('Scroll + Refresh'),
  deepReader('Deep Reader'),
  tabSwitch('Tab Switch'),
  smartBrowse('Smart Browse'),
  workflow('Workflow'),
  customJs('Custom JS');

  const AutomationMode(this.label);
  final String label;
}

enum FlowPreset {
  fullAuto('FULL_AUTO', 'Full Auto Agent'),
  autoClick('AUTO_CLICK', 'Auto-Click Flow'),
  deepRead('DEEP_READ', 'Deep Read Flow'),
  searchExplore('SEARCH_EXPLORE', 'Search & Explore'),
  monitorExtract('MONITOR_EXTRACT', 'Monitor & Extract');

  const FlowPreset(this.key, this.label);
  final String key;
  final String label;
}

enum QuickPreset {
  light('Light', 2, 60, 20, false, true, false),
  balanced('Balanced', 4, 45, 15, true, true, true),
  stealthMax('Stealth Max', 5, 60, 20, true, true, true);

  const QuickPreset(
    this.label,
    this.tabs,
    this.refreshSeconds,
    this.scrollSeconds,
    this.smartClick,
    this.humanTiming,
    this.spoofing,
  );
  final String label;
  final int tabs;
  final int refreshSeconds;
  final int scrollSeconds;
  final bool smartClick;
  final bool humanTiming;
  final bool spoofing;
}

enum SafePacingLimit {
  unlimited('Unlimited', null),
  min30('30m', 1800),
  hour1('1h', 3600),
  hour2('2h', 7200),
  hour4('4h', 14400);

  const SafePacingLimit(this.label, this.maxSeconds);
  final String label;
  final int? maxSeconds;
}

enum NetworkCategory {
  vpn('VPN', 'VPN'),
  residential('RESIDENTIAL', 'Residential'),
  proxies('PROXIES', 'Proxies');

  const NetworkCategory(this.key, this.label);
  final String key;
  final String label;
}

class CountryLocaleSpec {
  const CountryLocaleSpec({
    required this.code,
    required this.name,
    required this.flag,
    required this.acceptLanguage,
  });

  final String code;
  final String name;
  final String flag;
  final String acceptLanguage;
}

class ProxyProfile {
  ProxyProfile({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    this.username = '',
    this.password = '',
    this.protocol = 'SOCKS5',
    this.countryCode = 'US',
    this.category = 'RESIDENTIAL',
    this.inPool = true,
    this.isUsed = false,
    this.usedAt,
    this.assignedTabLabel = '',
    required this.createdAt,
  });

  final int id;
  final String name;
  final String host;
  final int port;
  final String username;
  final String password;
  final String protocol;
  final String countryCode;
  final String category;
  bool inPool;
  bool isUsed;
  int? usedAt;
  String assignedTabLabel;
  final int createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'host': host,
        'port': port,
        'username': username,
        'password': password,
        'protocol': protocol,
        'countryCode': countryCode,
        'category': category,
        'inPool': inPool,
        'isUsed': isUsed,
        'usedAt': usedAt,
        'assignedTabLabel': assignedTabLabel,
        'createdAt': createdAt,
      };

  factory ProxyProfile.fromJson(Map<String, dynamic> j) => ProxyProfile(
        id: j['id'] as int,
        name: j['name'] as String? ?? 'Proxy',
        host: j['host'] as String? ?? '',
        port: j['port'] as int? ?? 1080,
        username: j['username'] as String? ?? '',
        password: j['password'] as String? ?? '',
        protocol: j['protocol'] as String? ?? 'SOCKS5',
        countryCode: j['countryCode'] as String? ?? 'US',
        category: j['category'] as String? ?? 'RESIDENTIAL',
        inPool: j['inPool'] as bool? ?? true,
        isUsed: j['isUsed'] as bool? ?? false,
        usedAt: j['usedAt'] as int?,
        assignedTabLabel: j['assignedTabLabel'] as String? ?? '',
        createdAt: j['createdAt'] as int? ?? 0,
      );
}

class UaPoolItem {
  UaPoolItem({
    required this.id,
    required this.label,
    required this.deviceType,
    required this.appType,
    required this.countryCode,
    required this.acceptLanguage,
    required this.userAgent,
    this.inRotation = true,
  });

  final int id;
  final String label;
  final String deviceType;
  final String appType;
  final String countryCode;
  final String acceptLanguage;
  final String userAgent;
  bool inRotation;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'deviceType': deviceType,
        'appType': appType,
        'countryCode': countryCode,
        'acceptLanguage': acceptLanguage,
        'userAgent': userAgent,
        'inRotation': inRotation,
      };

  factory UaPoolItem.fromJson(Map<String, dynamic> j) => UaPoolItem(
        id: j['id'] as int,
        label: j['label'] as String? ?? 'Profile',
        deviceType: j['deviceType'] as String? ?? 'Mobile',
        appType: j['appType'] as String? ?? 'Browser',
        countryCode: j['countryCode'] as String? ?? 'US',
        acceptLanguage: j['acceptLanguage'] as String? ?? 'en-US,en;q=0.9',
        userAgent: j['userAgent'] as String? ?? '',
        inRotation: j['inRotation'] as bool? ?? true,
      );
}

class TargetLinkItem {
  TargetLinkItem({required this.id, required this.url});
  final int id;
  String url;

  Map<String, dynamic> toJson() => {'id': id, 'url': url};
  factory TargetLinkItem.fromJson(Map<String, dynamic> j) =>
      TargetLinkItem(id: j['id'] as int, url: j['url'] as String? ?? '');
}

class WorkflowStepItem {
  WorkflowStepItem({
    required this.id,
    required this.presetKey,
    required this.title,
    required this.actionType,
    this.isEnabled = true,
  });

  final int id;
  final String presetKey;
  final String title;
  final String actionType;
  bool isEnabled;

  Map<String, dynamic> toJson() => {
        'id': id,
        'presetKey': presetKey,
        'title': title,
        'actionType': actionType,
        'isEnabled': isEnabled,
      };

  factory WorkflowStepItem.fromJson(Map<String, dynamic> j) => WorkflowStepItem(
        id: j['id'] as int,
        presetKey: j['presetKey'] as String? ?? 'FULL_AUTO',
        title: j['title'] as String? ?? '',
        actionType: j['actionType'] as String? ?? 'WAIT_DOM',
        isEnabled: j['isEnabled'] as bool? ?? true,
      );
}

class ActiveTabState {
  ActiveTabState({
    required this.id,
    required this.url,
    required this.uaLabel,
    required this.userAgent,
    required this.acceptLanguage,
    required this.proxyId,
    required this.proxyCountryCode,
    required this.proxyLabel,
    this.statusLine = 'Waiting for DOM...',
    this.clicks = 0,
    this.scrolls = 0,
    this.refreshes = 0,
  });

  final int id;
  final String url;
  String uaLabel;
  String userAgent;
  String acceptLanguage;
  final int? proxyId;
  final String proxyCountryCode;
  final String proxyLabel;
  String statusLine;
  int clicks;
  int scrolls;
  int refreshes;
}

class SessionLogItem {
  const SessionLogItem({
    required this.target,
    required this.mode,
    required this.durationSeconds,
    required this.status,
    required this.note,
  });

  final String target;
  final String mode;
  final int durationSeconds;
  final String status;
  final String note;

  Map<String, dynamic> toJson() => {
        'target': target,
        'mode': mode,
        'durationSeconds': durationSeconds,
        'status': status,
        'note': note,
      };

  factory SessionLogItem.fromJson(Map<String, dynamic> j) => SessionLogItem(
        target: j['target'] as String? ?? '',
        mode: j['mode'] as String? ?? '',
        durationSeconds: j['durationSeconds'] as int? ?? 0,
        status: j['status'] as String? ?? 'Completed',
        note: j['note'] as String? ?? '',
      );
}

class ActivityEventItem {
  const ActivityEventItem({
    required this.tag,
    required this.message,
    required this.severity,
    required this.timeLabel,
  });

  final String tag;
  final String message;
  final String severity;
  final String timeLabel;
}

String encodeJsonList<T>(List<T> items, Map<String, dynamic> Function(T) toJson) =>
    jsonEncode(items.map(toJson).toList());
