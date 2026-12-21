import '../models/models.dart';

class CountryCatalog {
  static const List<CountryLocaleSpec> countries = [
    // Tier 1 & English-speaking
    CountryLocaleSpec(code: 'US', name: 'United States', flag: '🇺🇸', acceptLanguage: 'en-US,en;q=0.9'),
    CountryLocaleSpec(code: 'GB', name: 'United Kingdom', flag: '🇬🇧', acceptLanguage: 'en-GB,en;q=0.9'),
    CountryLocaleSpec(code: 'CA', name: 'Canada', flag: '🇨🇦', acceptLanguage: 'en-CA,en;q=0.9,fr-CA;q=0.6'),
    CountryLocaleSpec(code: 'AU', name: 'Australia', flag: '🇦🇺', acceptLanguage: 'en-AU,en;q=0.9'),
    CountryLocaleSpec(code: 'NZ', name: 'New Zealand', flag: '🇳🇿', acceptLanguage: 'en-NZ,en;q=0.9'),
    CountryLocaleSpec(code: 'IE', name: 'Ireland', flag: '🇮🇪', acceptLanguage: 'en-IE,en;q=0.9'),
    // Southeast & East Asia
    CountryLocaleSpec(code: 'ID', name: 'Indonesia', flag: '🇮🇩', acceptLanguage: 'id-ID,id;q=0.9,en-US;q=0.7'),
    CountryLocaleSpec(code: 'TH', name: 'Thailand', flag: '🇹🇭', acceptLanguage: 'th-TH,th;q=0.9,en-US;q=0.7'),
    CountryLocaleSpec(code: 'PH', name: 'Philippines', flag: '🇵🇭', acceptLanguage: 'en-PH,tl-PH;q=0.9,en;q=0.8'),
    CountryLocaleSpec(code: 'MY', name: 'Malaysia', flag: '🇲🇾', acceptLanguage: 'ms-MY,ms;q=0.9,en-MY;q=0.8'),
    CountryLocaleSpec(code: 'VN', name: 'Vietnam', flag: '🇻🇳', acceptLanguage: 'vi-VN,vi;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'SG', name: 'Singapore', flag: '🇸🇬', acceptLanguage: 'en-SG,en;q=0.9,zh-SG;q=0.6'),
    CountryLocaleSpec(code: 'JP', name: 'Japan', flag: '🇯🇵', acceptLanguage: 'ja-JP,ja;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'KR', name: 'South Korea', flag: '🇰🇷', acceptLanguage: 'ko-KR,ko;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'TW', name: 'Taiwan', flag: '🇹🇼', acceptLanguage: 'zh-TW,zh;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'HK', name: 'Hong Kong', flag: '🇭🇰', acceptLanguage: 'zh-HK,en-HK;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'MO', name: 'Macau', flag: '🇲🇴', acceptLanguage: 'zh-MO,pt-MO;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'KH', name: 'Cambodia', flag: '🇰🇭', acceptLanguage: 'km-KH,km;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'MM', name: 'Myanmar', flag: '🇲🇲', acceptLanguage: 'my-MM,my;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'CN', name: 'China', flag: '🇨🇳', acceptLanguage: 'zh-CN,zh;q=0.9,en;q=0.6'),
    // South & Central Asia
    CountryLocaleSpec(code: 'BD', name: 'Bangladesh', flag: '🇧🇩', acceptLanguage: 'bn-BD,bn;q=0.9,en-US;q=0.7'),
    CountryLocaleSpec(code: 'IN', name: 'India', flag: '🇮🇳', acceptLanguage: 'en-IN,hi-IN;q=0.9,en;q=0.8'),
    CountryLocaleSpec(code: 'PK', name: 'Pakistan', flag: '🇵🇰', acceptLanguage: 'en-PK,ur-PK;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'LK', name: 'Sri Lanka', flag: '🇱🇰', acceptLanguage: 'si-LK,ta-LK;q=0.9,en;q=0.8'),
    CountryLocaleSpec(code: 'NP', name: 'Nepal', flag: '🇳🇵', acceptLanguage: 'ne-NP,ne;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'KZ', name: 'Kazakhstan', flag: '🇰🇿', acceptLanguage: 'kk-KZ,ru-KZ;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'UZ', name: 'Uzbekistan', flag: '🇺🇿', acceptLanguage: 'uz-UZ,ru-UZ;q=0.9,en;q=0.7'),
    // Western & Northern Europe
    CountryLocaleSpec(code: 'DE', name: 'Germany', flag: '🇩🇪', acceptLanguage: 'de-DE,de;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'FR', name: 'France', flag: '🇫🇷', acceptLanguage: 'fr-FR,fr;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'NL', name: 'Netherlands', flag: '🇳🇱', acceptLanguage: 'nl-NL,nl;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'ES', name: 'Spain', flag: '🇪🇸', acceptLanguage: 'es-ES,es;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'IT', name: 'Italy', flag: '🇮🇹', acceptLanguage: 'it-IT,it;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'PT', name: 'Portugal', flag: '🇵🇹', acceptLanguage: 'pt-PT,pt;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'BE', name: 'Belgium', flag: '🇧🇪', acceptLanguage: 'nl-BE,fr-BE;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'CH', name: 'Switzerland', flag: '🇨🇭', acceptLanguage: 'de-CH,fr-CH;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'AT', name: 'Austria', flag: '🇦🇹', acceptLanguage: 'de-AT,de;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'LU', name: 'Luxembourg', flag: '🇱🇺', acceptLanguage: 'fr-LU,de-LU;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'SE', name: 'Sweden', flag: '🇸🇪', acceptLanguage: 'sv-SE,sv;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'NO', name: 'Norway', flag: '🇳🇴', acceptLanguage: 'nb-NO,no;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'DK', name: 'Denmark', flag: '🇩🇰', acceptLanguage: 'da-DK,da;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'FI', name: 'Finland', flag: '🇫🇮', acceptLanguage: 'fi-FI,fi;q=0.9,en;q=0.7'),
    // Central, Southern & Eastern Europe
    CountryLocaleSpec(code: 'PL', name: 'Poland', flag: '🇵🇱', acceptLanguage: 'pl-PL,pl;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'RO', name: 'Romania', flag: '🇷🇴', acceptLanguage: 'ro-RO,ro;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'CZ', name: 'Czechia', flag: '🇨🇿', acceptLanguage: 'cs-CZ,cs;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'SK', name: 'Slovakia', flag: '🇸🇰', acceptLanguage: 'sk-SK,sk;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'HU', name: 'Hungary', flag: '🇭🇺', acceptLanguage: 'hu-HU,hu;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'GR', name: 'Greece', flag: '🇬🇷', acceptLanguage: 'el-GR,el;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'BG', name: 'Bulgaria', flag: '🇧🇬', acceptLanguage: 'bg-BG,bg;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'HR', name: 'Croatia', flag: '🇭🇷', acceptLanguage: 'hr-HR,hr;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'RS', name: 'Serbia', flag: '🇷🇸', acceptLanguage: 'sr-RS,sr;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'LT', name: 'Lithuania', flag: '🇱🇹', acceptLanguage: 'lt-LT,lt;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'LV', name: 'Latvia', flag: '🇱🇻', acceptLanguage: 'lv-LV,lv;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'EE', name: 'Estonia', flag: '🇪🇪', acceptLanguage: 'et-EE,et;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'UA', name: 'Ukraine', flag: '🇺🇦', acceptLanguage: 'uk-UA,uk;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'RU', name: 'Russia', flag: '🇷🇺', acceptLanguage: 'ru-RU,ru;q=0.9,en;q=0.7'),
    // MENA
    CountryLocaleSpec(code: 'TR', name: 'Turkey', flag: '🇹🇷', acceptLanguage: 'tr-TR,tr;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'AE', name: 'UAE', flag: '🇦🇪', acceptLanguage: 'ar-AE,en-AE;q=0.9,en;q=0.8'),
    CountryLocaleSpec(code: 'SA', name: 'Saudi Arabia', flag: '🇸🇦', acceptLanguage: 'ar-SA,ar;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'QA', name: 'Qatar', flag: '🇶🇦', acceptLanguage: 'ar-QA,en-QA;q=0.9,en;q=0.8'),
    CountryLocaleSpec(code: 'KW', name: 'Kuwait', flag: '🇰🇼', acceptLanguage: 'ar-KW,en-KW;q=0.9,en;q=0.8'),
    CountryLocaleSpec(code: 'OM', name: 'Oman', flag: '🇴🇲', acceptLanguage: 'ar-OM,en-OM;q=0.9,en;q=0.8'),
    CountryLocaleSpec(code: 'BH', name: 'Bahrain', flag: '🇧🇭', acceptLanguage: 'ar-BH,en-BH;q=0.9,en;q=0.8'),
    CountryLocaleSpec(code: 'JO', name: 'Jordan', flag: '🇯🇴', acceptLanguage: 'ar-JO,en-JO;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'IL', name: 'Israel', flag: '🇮🇱', acceptLanguage: 'he-IL,en-IL;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'EG', name: 'Egypt', flag: '🇪🇬', acceptLanguage: 'ar-EG,ar;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'MA', name: 'Morocco', flag: '🇲🇦', acceptLanguage: 'fr-MA,ar-MA;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'DZ', name: 'Algeria', flag: '🇩🇿', acceptLanguage: 'ar-DZ,fr-DZ;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'TN', name: 'Tunisia', flag: '🇹🇳', acceptLanguage: 'ar-TN,fr-TN;q=0.9,en;q=0.7'),
    // Latin America & Caribbean
    CountryLocaleSpec(code: 'BR', name: 'Brazil', flag: '🇧🇷', acceptLanguage: 'pt-BR,pt;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'MX', name: 'Mexico', flag: '🇲🇽', acceptLanguage: 'es-MX,es;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'AR', name: 'Argentina', flag: '🇦🇷', acceptLanguage: 'es-AR,es;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'CO', name: 'Colombia', flag: '🇨🇴', acceptLanguage: 'es-CO,es;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'CL', name: 'Chile', flag: '🇨🇱', acceptLanguage: 'es-CL,es;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'PE', name: 'Peru', flag: '🇵🇪', acceptLanguage: 'es-PE,es;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'EC', name: 'Ecuador', flag: '🇪🇨', acceptLanguage: 'es-EC,es;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'UY', name: 'Uruguay', flag: '🇺🇾', acceptLanguage: 'es-UY,es;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'PA', name: 'Panama', flag: '🇵🇦', acceptLanguage: 'es-PA,en-PA;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'CR', name: 'Costa Rica', flag: '🇨🇷', acceptLanguage: 'es-CR,en-CR;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'DO', name: 'Dominican Republic', flag: '🇩🇴', acceptLanguage: 'es-DO,es;q=0.9,en;q=0.7'),
    // Africa
    CountryLocaleSpec(code: 'ZA', name: 'South Africa', flag: '🇿🇦', acceptLanguage: 'en-ZA,en;q=0.9'),
    CountryLocaleSpec(code: 'NG', name: 'Nigeria', flag: '🇳🇬', acceptLanguage: 'en-NG,en;q=0.9'),
    CountryLocaleSpec(code: 'KE', name: 'Kenya', flag: '🇰🇪', acceptLanguage: 'en-KE,sw-KE;q=0.9,en;q=0.7'),
    CountryLocaleSpec(code: 'GH', name: 'Ghana', flag: '🇬🇭', acceptLanguage: 'en-GH,en;q=0.9'),
  ];

  static CountryLocaleSpec localeFor(String code) {
    final upper = code.trim().toUpperCase();
    return countries.firstWhere(
      (c) => c.code == upper,
      orElse: () => countries.first,
    );
  }

  static final List<UaPoolItem> builtInProfiles = [
    UaPoolItem(
      id: -1,
      label: 'Android · Chrome 134',
      deviceType: 'Mobile',
      appType: 'Browser',
      countryCode: 'US',
      acceptLanguage: 'en-US,en;q=0.9',
      userAgent:
          'Mozilla/5.0 (Linux; Android 15; Pixel 9 Pro) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/134.0.0.0 Mobile Safari/537.36',
    ),
    UaPoolItem(
      id: -2,
      label: 'iPhone · Safari 18',
      deviceType: 'Mobile',
      appType: 'Browser',
      countryCode: 'US',
      acceptLanguage: 'en-US,en;q=0.9',
      userAgent:
          'Mozilla/5.0 (iPhone; CPU iPhone OS 18_3 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.3 Mobile/15E148 Safari/604.1',
    ),
    UaPoolItem(
      id: -3,
      label: 'Windows · Chrome 134',
      deviceType: 'Desktop',
      appType: 'Browser',
      countryCode: 'US',
      acceptLanguage: 'en-US,en;q=0.9',
      userAgent:
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/134.0.0.0 Safari/537.36',
    ),
    UaPoolItem(
      id: -4,
      label: 'Android · Facebook App',
      deviceType: 'Mobile',
      appType: 'Facebook',
      countryCode: 'US',
      acceptLanguage: 'en-US,en;q=0.9',
      userAgent:
          'Mozilla/5.0 (Linux; Android 14; SM-S928B) AppleWebKit/537.36 [FBAN/FB4A;FBAV/496.0.0.51.83;]',
    ),
    UaPoolItem(
      id: -5,
      label: 'Android · Instagram App',
      deviceType: 'Mobile',
      appType: 'Instagram',
      countryCode: 'US',
      acceptLanguage: 'en-US,en;q=0.9',
      userAgent:
          'Mozilla/5.0 (Linux; Android 14; SM-S928B) AppleWebKit/537.36 Instagram 365.0.0.40.104 Android',
    ),
  ];

  static UaPoolItem pickProfile({
    required BrowserEnvMode envMode,
    required int index,
    required bool spoofingEnabled,
    required List<UaPoolItem> pool,
    String? preferredCountryCode,
  }) {
    final targetLocale = (preferredCountryCode != null && preferredCountryCode.isNotEmpty)
        ? localeFor(preferredCountryCode)
        : null;

    if (!spoofingEnabled) {
      return UaPoolItem(
        id: 0,
        label: 'System WebView',
        deviceType: 'Mobile',
        appType: 'Browser',
        countryCode: targetLocale?.code ?? 'US',
        acceptLanguage: targetLocale?.acceptLanguage ?? 'en-US,en;q=0.9',
        userAgent: '',
      );
    }

    final activePool = pool.where((u) => u.inRotation).toList();
    final source = activePool.isNotEmpty ? activePool : builtInProfiles;

    var filtered = source.where((u) {
      switch (envMode) {
        case BrowserEnvMode.mobile:
          return u.deviceType == 'Mobile';
        case BrowserEnvMode.desktop:
          return u.deviceType == 'Desktop';
        case BrowserEnvMode.facebook:
          return u.appType == 'Facebook';
        case BrowserEnvMode.instagram:
          return u.appType == 'Instagram';
        case BrowserEnvMode.mixed:
          return true;
      }
    }).toList();
    if (filtered.isEmpty) filtered = source;

    if (targetLocale != null) {
      final byCc = filtered
          .where((u) => u.countryCode.toUpperCase() == targetLocale.code)
          .toList();
      if (byCc.isNotEmpty) {
        return byCc[index % byCc.length];
      }
    }

    final base = filtered[index % filtered.length];
    if (targetLocale == null) return base;
    return UaPoolItem(
      id: base.id,
      label: '${targetLocale.code} ${base.label}',
      deviceType: base.deviceType,
      appType: base.appType,
      countryCode: targetLocale.code,
      acceptLanguage: targetLocale.acceptLanguage,
      userAgent: base.userAgent,
      inRotation: base.inRotation,
    );
  }

  static List<UaPoolItem> generateBatch({
    required int nextIdStart,
    required String countryCode,
    required String category,
    required int count,
  }) {
    final locale = localeFor(countryCode);
    const chromeVersions = ['131.0.0.0', '132.0.0.0', '133.0.0.0', '134.0.0.0', '135.0.0.0'];
    const androidDevices = ['Pixel 9 Pro', 'Pixel 8', 'SM-S931B', 'SM-A556E', 'CPH2581'];
    const fbVersions = ['493.0.0.48.79', '495.0.0.44.82', '496.0.0.51.83'];
    const igVersions = ['361.0.0.42.81', '362.0.0.38.90', '366.0.0.29.88'];

    final out = <UaPoolItem>[];
    for (var i = 0; i < count; i++) {
      final resolved = category == 'Mixed'
          ? ['Mobile', 'Desktop', 'Facebook', 'Instagram'][i % 4]
          : category;
      final cv = chromeVersions[i % chromeVersions.length];
      final dev = androidDevices[i % androidDevices.length];
      late final String ua;
      late final String deviceType;
      late final String appType;
      late final String label;

      switch (resolved) {
        case 'Desktop':
          deviceType = 'Desktop';
          appType = 'Browser';
          label = '${locale.code} Desktop #${i + 1}';
          ua = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$cv Safari/537.36';
          break;
        case 'Facebook':
          deviceType = 'Mobile';
          appType = 'Facebook';
          label = '${locale.code} Facebook #${i + 1}';
          ua = 'Mozilla/5.0 (Linux; Android 14; $dev) AppleWebKit/537.36 [FBAN/FB4A;FBAV/${fbVersions[i % fbVersions.length]};FBLC/${locale.code};]';
          break;
        case 'Instagram':
          deviceType = 'Mobile';
          appType = 'Instagram';
          label = '${locale.code} Instagram #${i + 1}';
          ua = 'Mozilla/5.0 (Linux; Android 14; $dev) AppleWebKit/537.36 Instagram ${igVersions[i % igVersions.length]} Android';
          break;
        default:
          deviceType = 'Mobile';
          appType = 'Browser';
          label = '${locale.code} Mobile #${i + 1}';
          ua = 'Mozilla/5.0 (Linux; Android 15; $dev) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$cv Mobile Safari/537.36';
      }

      out.add(UaPoolItem(
        id: nextIdStart + i,
        label: label,
        deviceType: deviceType,
        appType: appType,
        countryCode: locale.code,
        acceptLanguage: locale.acceptLanguage,
        userAgent: ua,
      ));
    }
    return out;
  }
}
