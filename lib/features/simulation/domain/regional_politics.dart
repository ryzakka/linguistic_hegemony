import 'dart:math';

import '../../map/domain/atlas.dart';
import 'country.dart';
import 'commonwealth.dart';
import 'institutions.dart';

final jurisdictions1900 = {
  for (final t in atlas1900.values)
    if (t.controller != null) t.id: t.note,
};
final historicNames = {
  for (final t in atlas1900.values)
    if (t.controller == null) t.id: t.note,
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
        historicNames[country.id] ??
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
  // Durations are campaign parameters. After this starting situation, the
  // usual regional conflict simulation takes over.
  static const january1900 = WorldPolitics(
    regions: {
      'COL': RegionPolitics(warUntil: 1902, tension: 75),
      'TRV': RegionPolitics(warUntil: 1902, tension: 78),
      'OFS': RegionPolitics(warUntil: 1902, tension: 78),
      'NAT': RegionPolitics(warUntil: 1902, tension: 65),
      'ACE': RegionPolitics(warUntil: 1904, tension: 78),
      'PHL': RegionPolitics(warUntil: 1902, tension: 78),
    },
  );
  bool administered(String id) {
    final root = atlas1900[id]?.divisionOf ?? id;
    return sovereign(id) != root;
  }

  final Map<String, RegionPolitics> regions;
  final List<String> events;
  final Map<String, Government> governments;

  String polity(String id) => atlas1900[id]?.divisionOf ?? id;

  Government government(String id) {
    final root = polity(id);
    if (governments.containsKey(root)) return governments[root]!;
    final base = Government.start(root);
    final since = of(root).independentSince;
    return since == null ? base : base.independent(since);
  }

  WorldPolitics legislate(String id, StateOrder order, int year) {
    final next = government(id).apply(order, year);
    return WorldPolitics(
      regions: regions,
      governments: {...governments, next.id: next},
      events: order == StateOrder.constitution
          ? [
              '$year · ${atlas1900[next.id]!.name} mengesahkan piagam parlementer.',
              ...events,
            ].take(80).toList()
          : events,
    );
  }

  const WorldPolitics({
    this.governments = const {},
    this.regions = const {},
    this.events = const [],
  });
  RegionPolitics of(String id) => regions[id] ?? const RegionPolitics();

  // Overseas possessions take their controller's colour only until independence.
  String sovereign(String id) {
    final parent = atlas1900[id]?.divisionOf ?? id;
    if (of(parent).independentSince != null) return parent;
    return atlas1900[parent]?.controller ?? parent;
  }

  String jurisdiction(Country c, int year) {
    final parent = atlas1900[c.id]?.divisionOf;
    if (parent != null && of(parent).independentSince != null) {
      return 'Bagian dari ${atlas1900[parent]!.freeName} sejak ${of(parent).independentSince}';
    }
    return of(c.id).status(c, year);
  }

  Country named(Country c) {
    if (of(c.id).independentSince == null) return c;
    final name = atlas1900[c.id]?.freeName;
    return name == null || name == c.name ? c : c.copyWith(name: name);
  }

  WorldPolitics enact(
    String id, {
    int autonomy = 0,
    int tension = 0,
    bool schools = false,
    int? recognize,
  }) {
    final root = atlas1900[id]?.divisionOf ?? id;
    final target = autonomy != 0 || recognize != null ? root : id;
    final p = of(target);
    return WorldPolitics(
      governments: recognize == null
          ? governments
          : {...governments, root: government(root).independent(recognize)},
      regions: {
        ...regions,
        target: RegionPolitics(
          selfRule: recognize != null
              ? 100
              : (p.selfRule + autonomy).clamp(0, 100),
          tension: (p.tension + tension).clamp(0, 100),
          warUntil: p.warUntil,
          policy: schools ? LanguagePolicy.plural : p.policy,
          independentSince: recognize ?? p.independentSince,
        ),
      },
      events: recognize == null
          ? events
          : [
              '$recognize · ${atlas1900[root]?.freeName ?? root} memperoleh pengakuan kedaulatan.',
              ...events,
            ],
    );
  }

  WorldPolitics advance(
    int year,
    int seed,
    List<Country> countries, {
    String? managed,
    String? home,
    FactionNetwork? contacts,
    bool schoolMovement = false,
  }) {
    final result = <String, RegionPolitics>{};
    final news = <String>[];
    final groups = <String, List<Country>>{};
    for (final c in countries) {
      (groups[polity(c.id)] ??= []).add(c);
    }
    // Account for each colony only once, irrespective of its map subdivisions.
    final transfers = <String, int>{};
    for (final id in groups.keys) {
      if (!administered(id)) continue;
      final parent = sovereign(id);
      if (!groups.containsKey(parent)) continue;
      final g = government(id);
      final tribute = g.regime == Regime.autonomous || g.cash <= 0
          ? 0
          : (g.output * (100 - of(id).selfRule)) ~/ 1500;
      transfers[id] = (transfers[id] ?? 0) - tribute;
      transfers[parent] = (transfers[parent] ?? 0) + tribute;
    }
    final cabinets = {...governments};
    final unrest = <String, int>{};
    String? domestic;
    for (final entry in groups.entries) {
      final id = entry.key;
      final areas = entry.value;
      final g = government(id);
      final local = home != null && polity(home) == id;
      final tension = areas.map((c) => of(c.id).tension).reduce(max);
      final pressure = DomesticPressure.resolve(
        g,
        year,
        tension,
        contacts: local ? contacts : null,
      );
      if (pressure != null) {
        unrest[id] = pressure.tension;
        if (local) domestic = '$year · ${pressure.message}';
      }
      final next = g.advance(
        year,
        war: areas.any((c) => of(c.id).conflict(year - 1)),
        blockade: areas.any((c) => c.isBorderClosed),
        crisis: areas.any((c) => c.hasCrisis || c.isCoerced),
        tension: tension,
        productionShock: pressure?.output ?? 0,
        legitimacyShock: pressure?.legitimacy ?? 0,
        readinessShock: pressure?.readiness ?? 0,
        pressureReport: pressure?.message,
        managed: managed != null && polity(managed) == id,
        transfers: transfers[id] ?? 0,
        market:
            Random(
              seed +
                  year * 117 +
                  id.codeUnits.fold<int>(0, (a, b) => 31 * a + b),
            ).nextInt(7) -
            3,
      );
      cabinets[id] = next;
      if (g.generation != next.generation) {
        news.add(
          '$year · ${atlas1900[id]!.name} · ${next.sovereign} menggantikan ${g.sovereign}.',
        );
      }
      if (g.regime != next.regime) {
        news.add(
          '$year · ${atlas1900[id]!.name} beralih ke ${next.regime.label.toLowerCase()}.',
        );
      }
    }
    for (final c in countries) {
      final government = cabinets[polity(c.id)]!;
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
          (colony ? 2 : 0) +
          government.strain +
          (unrest[polity(c.id)] ?? 0);
      final strain = previous.tension + pressure + random.nextInt(11) - 6;
      var tension = strain.clamp(0, 100);
      var until = previous.warUntil;
      var policy = previous.policy;
      if (until > year && government.mobilized && government.strength >= 60) {
        until--;
      }
      if (until == year) {
        tension = 15;
        news.add('$year · Perdamaian di ${c.name}. Sekolah kembali dibuka.');
      } else if (until < year && tension >= 70) {
        until =
            year + 2 + random.nextInt(3) + (government.strength < 30 ? 1 : 0);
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
              (localSchools ? 1 : 0) +
              (schoolMovement &&
                      home != null &&
                      polity(home) == c.id &&
                      until <= year
                  ? 1
                  : 0),
        );
        if (rule == 100 && year >= until) {
          since = year;
          cabinets[c.id] = government.independent(year);
          news.add(
            '$year · ${atlas1900[c.id]?.freeName ?? c.name} merdeka. Sidang kurikulum meninjau bahasa pengantar.',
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
      governments: cabinets,
      regions: result,
      events: [
        if (domestic != null) domestic,
        ...news,
        ...events,
      ].take(80).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'governments': {for (final g in governments.values) g.id: g.toJson()},
    'regions': {for (final e in regions.entries) e.key: e.value.toJson()},
    'events': events,
  };
  factory WorldPolitics.fromJson(Map<String, dynamic> j) => WorldPolitics(
    governments: {
      for (final e in ((j['governments'] ?? {}) as Map).entries)
        e.key: Government.fromJson(e.key, e.value),
    },
    regions: {
      for (final e in (j['regions'] as Map).entries)
        e.key: RegionPolitics.fromJson(e.value),
    },
    events: List<String>.from(j['events']),
  );
}
