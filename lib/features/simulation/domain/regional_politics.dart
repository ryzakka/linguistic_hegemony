import 'dart:math';

import 'country.dart';

/// Starting jurisdictions for regions where the map has a useful match.
/// Composite map polygons are retained as geographic labels.
const jurisdictions1900 = {
  'IDN': 'Hindia Belanda dan kerajaan setempat',
  'IND': 'India Britania dan negara kepangeranan',
  'PHL': 'Filipina di bawah pendudukan Amerika Serikat',
  'VNM': 'Indochina Prancis',
  'LKA': 'Ceylon Britania',
  'MMR': 'Burma di bawah India Britania',
  'TWN': 'Taiwan di bawah Jepang',
  'MDG': 'Madagaskar di bawah Prancis',
  'FIN': 'Keharyapatihan Finlandia di bawah Rusia',
  'NZL': 'Koloni Selandia Baru',
  'AUS': 'Koloni Britania di Australia',
  'GRL': 'Greenland di bawah Denmark',
  'IRQ': 'Provinsi Utsmani di Irak dan Suriah',
};
const historicNames = {
  'CHN': 'Kekaisaran Qing',
  'RUS': 'Kekaisaran Rusia',
  'IRN': 'Persia',
  'THA': 'Siam',
  'JPN': 'Kekaisaran Jepang',
  'KOR': 'Kekaisaran Korea',
  'FRA': 'Republik Prancis',
  'GBR': 'Britania Raya dan Irlandia',
  'PRT': 'Kerajaan Portugal',
};

enum LanguagePolicy {
  neutral('Kurikulum umum', 1),
  plural('Pendidikan multibahasa', 1.15),
  protection('Kuota bahasa asing', .75);

  const LanguagePolicy(this.label, this.reach);
  final String label;
  final double reach;
}

class RegionPolitics {
  final int selfRule, tension, warUntil;
  final int? independentSince;
  final LanguagePolicy policy;
  const RegionPolitics({
    this.selfRule = 0,
    this.tension = 0,
    this.warUntil = 0,
    this.independentSince,
    this.policy = LanguagePolicy.neutral,
  });

  bool conflict(int year) => warUntil > year;
  double reach(int year) => policy.reach * (conflict(year) ? 0.55 : 1);
  String status(Country country, int year) {
    if (independentSince != null) return 'Merdeka sejak $independentSince';
    return jurisdictions1900[country.id] ??
        (year == 1900 ? historicNames[country.id] : null) ??
        country.name;
  }

  Map<String, dynamic> toJson() => {
    'rule': selfRule,
    'tension': tension,
    'until': warUntil,
    'since': independentSince,
    'policy': policy.name,
  };
  factory RegionPolitics.fromJson(Map<String, dynamic> data) => RegionPolitics(
    selfRule: data['rule'],
    tension: data['tension'],
    warUntil: data['until'],
    independentSince: data['since'],
    policy: LanguagePolicy.values.byName(data['policy']),
  );
}

class WorldPolitics {
  final Map<String, RegionPolitics> regions;
  final List<String> events;
  const WorldPolitics({this.regions = const {}, this.events = const []});
  RegionPolitics of(String id) => regions[id] ?? const RegionPolitics();

  WorldPolitics advance(int year, int seed, List<Country> countries) {
    final result = <String, RegionPolitics>{};
    final news = <String>[];
    for (final c in countries) {
      final previous = of(c.id);
      final random = Random(
        seed + year * 1009 + c.id.codeUnits.fold<int>(0, (a, b) => a * 31 + b),
      );
      final neighborConflict = c.neighbors.any(
        (id) => of(id).conflict(year - 1),
      );
      final colony =
          jurisdictions1900.containsKey(c.id) &&
          previous.independentSince == null;
      final pressure =
          (c.hasCrisis ? 12 : 0) +
          (c.isCoerced ? 14 : 0) +
          (neighborConflict ? 6 : 0) +
          (c.isBorderClosed ? 5 : 0) +
          (colony ? 2 : 0);
      final strain = previous.tension + pressure + random.nextInt(11) - 6;
      var tension = strain.clamp(0, 100);
      var until = previous.warUntil;
      var policy = previous.policy;
      if (until == year) {
        tension = 15;
        news.add('$year · Perdamaian di ${c.name}. Sekolah kembali dibuka.');
      } else if (until < year && tension >= 70) {
        until = year + 2 + random.nextInt(3);
        news.add(
          '$year · Konflik di ${c.name} mengganggu pengajaran sampai $until.',
        );
      }
      final localSchools =
          c.officialStatus.index >=
          OfficialLanguageStatus.electiveCurriculum.index;
      var rule = previous.selfRule;
      var since = previous.independentSince;
      if (colony) {
        rule = min(
          100,
          rule +
              random.nextInt(3) +
              (year >= 1945 ? 1 : 0) +
              (localSchools ? 1 : 0),
        );
        if (rule == 100 && year >= until) {
          since = year;
          news.add(
            '$year · ${c.name} merdeka. Sidang kurikulum meninjau bahasa pengantar.',
          );
        }
      }
      if (year % 5 == 0 || since == year) {
        policy = c.isCoerced || tension > 50
            ? LanguagePolicy.protection
            : localSchools && c.culturalOpenness > .45
            ? LanguagePolicy.plural
            : LanguagePolicy.values[random.nextInt(3)];
      }
      result[c.id] = RegionPolitics(
        selfRule: rule,
        tension: tension,
        warUntil: until,
        independentSince: since,
        policy: policy,
      );
    }
    return WorldPolitics(
      regions: result,
      events: [...news, ...events].take(80).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'regions': {for (final e in regions.entries) e.key: e.value.toJson()},
    'events': events,
  };
  factory WorldPolitics.fromJson(Map<String, dynamic> j) => WorldPolitics(
    regions: {
      for (final e in (j['regions'] as Map).entries)
        e.key: RegionPolitics.fromJson(e.value),
    },
    events: List<String>.from(j['events']),
  );
}
