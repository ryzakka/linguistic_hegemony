import 'dart:math';
import '../../map/domain/atlas.dart';

import 'bases.dart';
import 'country.dart';
import 'difficulty_profile.dart';
import 'game_state.dart';

class RivalLanguage {
  final LinguaFrancaBloc bloc;
  final String name;
  final double prestige; // 0..100
  final double virality; // 0..100
  final int surgeDays; // >0 = sedang lonjakan viral

  const RivalLanguage({
    required this.bloc,
    required this.name,
    required this.prestige,
    required this.virality,
    this.surgeDays = 0,
  });

  bool get expands => bloc != LinguaFrancaBloc.indigenous;

  RivalLanguage copyWith({double? prestige, double? virality, int? surgeDays}) {
    return RivalLanguage(
      bloc: bloc,
      name: name,
      prestige: prestige ?? this.prestige,
      virality: virality ?? this.virality,
      surgeDays: surgeDays ?? this.surgeDays,
    );
  }

  Map<String, dynamic> toJson() => {
    'bloc': bloc.name,
    'name': name,
    'prestige': prestige,
    'virality': virality,
    'surgeDays': surgeDays,
  };

  factory RivalLanguage.fromJson(Map<String, dynamic> j) {
    final bloc = LinguaFrancaBloc.values.firstWhere(
          (e) => e.name == j['bloc'],
      orElse: () => LinguaFrancaBloc.indigenous,
    );
    final d = RivalLanguage.defaultFor(bloc);
    return RivalLanguage(
      bloc: bloc,
      name: j['name'] as String? ?? d.name,
      prestige: (j['prestige'] as num?)?.toDouble() ?? d.prestige,
      virality: (j['virality'] as num?)?.toDouble() ?? d.virality,
      surgeDays: (j['surgeDays'] as num?)?.toInt() ?? 0,
    );
  }

  static RivalLanguage defaultFor(LinguaFrancaBloc bloc) {
    switch (bloc) {
      case LinguaFrancaBloc.anglophone:
        return const RivalLanguage(
            bloc: LinguaFrancaBloc.anglophone,
            name: 'Bahasa Inggris',
            prestige: 78,
            virality: 80);
      case LinguaFrancaBloc.sinophone:
        return const RivalLanguage(
            bloc: LinguaFrancaBloc.sinophone,
            name: 'Bahasa Mandarin',
            prestige: 66,
            virality: 60);
      case LinguaFrancaBloc.hispanophone:
        return const RivalLanguage(
            bloc: LinguaFrancaBloc.hispanophone,
            name: 'Bahasa Spanyol-Portugis',
            prestige: 52,
            virality: 62);
      case LinguaFrancaBloc.francophone:
        return const RivalLanguage(
            bloc: LinguaFrancaBloc.francophone,
            name: 'Bahasa Prancis',
            prestige: 58,
            virality: 48);
      case LinguaFrancaBloc.arabophone:
        return const RivalLanguage(
            bloc: LinguaFrancaBloc.arabophone,
            name: 'Bahasa Arab',
            prestige: 48,
            virality: 50);
      case LinguaFrancaBloc.russophone:
        return const RivalLanguage(
            bloc: LinguaFrancaBloc.russophone,
            name: 'Bahasa Rusia',
            prestige: 46,
            virality: 42);
      case LinguaFrancaBloc.indigenous:
        return const RivalLanguage(
            bloc: LinguaFrancaBloc.indigenous,
            name: 'Bahasa Lokal Non-Blok',
            prestige: 40,
            virality: 20);
    }
  }
}

class BlocTemperament {
  final double spread;
  final double aggression;
  final double resilience;
  const BlocTemperament(this.spread, this.aggression, this.resilience);

  static BlocTemperament of(LinguaFrancaBloc bloc) {
    switch (bloc) {
      case LinguaFrancaBloc.anglophone:
        return const BlocTemperament(1.15, 1.0, 1.0);
      case LinguaFrancaBloc.sinophone:
        return const BlocTemperament(0.85, 1.1, 1.25);
      case LinguaFrancaBloc.hispanophone:
        return const BlocTemperament(1.1, 0.8, 0.9);
      case LinguaFrancaBloc.francophone:
        return const BlocTemperament(0.95, 0.9, 1.0);
      case LinguaFrancaBloc.arabophone:
        return const BlocTemperament(0.8, 1.0, 1.15);
      case LinguaFrancaBloc.russophone:
        return const BlocTemperament(0.85, 1.25, 1.1);
      case LinguaFrancaBloc.indigenous:
        return const BlocTemperament(1.0, 1.0, 1.0);
    }
  }
}

class RivalNews {
  final String text;
  final String countryName;
  final LinguaFrancaBloc bloc;
  const RivalNews(this.text, this.countryName, this.bloc);
}

class RivalOperation {
  final LinguaFrancaBloc bloc;
  final String fromCountryId;
  final String toCountryId;
  final int damage;
  const RivalOperation({
    required this.bloc,
    required this.fromCountryId,
    required this.toCountryId,
    required this.damage,
  });
}

enum RivalRoute { land, sea, air }

class RivalExpansion {
  final LinguaFrancaBloc bloc;
  final String fromCountryId;
  final String toCountryId;
  final RivalRoute route;
  const RivalExpansion({
    required this.bloc,
    required this.fromCountryId,
    required this.toCountryId,
    required this.route,
  });
}

class RivalStepResult {
  final RivalWorld world;
  final List<RivalOperation> operations;
  final List<RivalNews> news;
  final List<RivalExpansion> expansions;
  const RivalStepResult(
      this.world,
      this.operations,
      this.news,
      this.expansions,
      );
}

class RivalWorld {
  final Map<LinguaFrancaBloc, RivalLanguage> languages;
  final Map<String, Map<LinguaFrancaBloc, double>> influence;
  final Map<LinguaFrancaBloc, RivalNetwork> networks;

  const RivalWorld({
    required this.languages,
    required this.influence,
    this.networks = const {},
  });

  /// Negara tanah kelahiran (homeland) tiap blok bahasa pada tahun 1900.
  /// Negara lain memulai Era Regional dengan dominasi Bahasa Lokal (indigenous),
  /// lalu baru direbut tahap demi tahap saat Era Maritim & Globalisasi dimulai.
  static const Map<LinguaFrancaBloc, Set<String>> _homelandCountries = {
    LinguaFrancaBloc.anglophone: {'GBR', 'USA'},
    LinguaFrancaBloc.sinophone: {'CHN'},
    LinguaFrancaBloc.hispanophone: {'ESP', 'PRT'},
    LinguaFrancaBloc.francophone: {'FRA'},
    LinguaFrancaBloc.arabophone: {'SAU', 'EGY'},
    LinguaFrancaBloc.russophone: {'RUS'},
  };

  static bool _isHomeland(LinguaFrancaBloc bloc, String countryId) =>
      _homelandCountries[bloc]?.contains(countryId) ?? false;

  static Map<LinguaFrancaBloc, RivalNetwork> _defaultNetworks(
      List<Country> countries) {
    final ids = countries.map((c) => c.id).toSet();
    final out = <LinguaFrancaBloc, RivalNetwork>{};
    defaultRivalHubs.forEach((b, id) {
      if (ids.contains(id)) out[b] = RivalNetwork(hubId: id);
    });
    return out;
  }

  factory RivalWorld.initial(List<Country> countries,
      {DifficultyProfile? diff}) {
    final d = diff ?? DifficultyProfile.normal;
    final langs = {
      for (final b in LinguaFrancaBloc.values)
        b: _tuned(RivalLanguage.defaultFor(b), d),
    };
    final inf = <String, Map<LinguaFrancaBloc, double>>{};
    for (final c in countries) {
      final home = c.regionalBloc;
      if (home == LinguaFrancaBloc.indigenous) {
        inf[c.id] = {LinguaFrancaBloc.indigenous: 0.80};
      } else if (_isHomeland(home, c.id)) {
        // Tanah induk blok: sudah kuat sejak awal (1900)
        final base = (0.55 + c.rivalDominance * 0.25) * d.rivalStartMult;
        inf[c.id] = {home: base.clamp(0.35, 0.92)};
      } else {
        // Wilayah luar tanah induk pada 1900: masih berbahasa lokal, dengan
        // benih kecil bahasa blok yang akan tumbuh saat Globalisasi dimulai.
        final seed = (0.06 * d.rivalStartMult).clamp(0.02, 0.14);
        inf[c.id] = {
          LinguaFrancaBloc.indigenous: 0.68,
          home: seed,
        };
      }
    }
    return RivalWorld(
      languages: langs,
      influence: inf,
      networks: _defaultNetworks(countries),
    );
  }

  static RivalLanguage _tuned(RivalLanguage l, DifficultyProfile d) {
    if (!l.expands) return l;
    return l.copyWith(
      prestige: (l.prestige + d.rivalPrestigeBias).clamp(10.0, 95.0),
    );
  }

  double influenceOf(String countryId, LinguaFrancaBloc bloc) =>
      influence[countryId]?[bloc] ?? 0.0;

  LinguaFrancaBloc? dominantBloc(String countryId) {
    final m = influence[countryId];
    if (m == null || m.isEmpty) return null;
    LinguaFrancaBloc? best;
    double bestV = 0.0;
    m.forEach((b, v) {
      if (v > bestV) {
        bestV = v;
        best = b;
      }
    });
    return best;
  }

  double dominantInfluence(String countryId) {
    final b = dominantBloc(countryId);
    return b == null ? 0.0 : influenceOf(countryId, b);
  }

  double pressureOn(String countryId) {
    final m = influence[countryId];
    if (m == null) return 0.0;
    double p = 0.0;
    m.forEach((bloc, v) {
      final l = languages[bloc];
      if (l != null && l.expands) p += v * (0.6 + l.prestige / 100.0);
    });
    return p;
  }

  int speakers(LinguaFrancaBloc bloc, List<Country> countries) {
    double sum = 0;
    for (final c in countries) {
      sum += c.totalPopulation * influenceOf(c.id, bloc);
    }
    return sum.round();
  }

  List<Country> syncRivalDominance(List<Country> countries) {
    return countries.map((c) {
      var raw = dominantInfluence(c.id) * 1.3;
      if (c.isCoerced) raw -= 0.25;
      final target = raw.clamp(0.10, 1.0).toDouble();
      if ((target - c.rivalDominance).abs() < 0.005) return c;
      return c.copyWith(rivalDominance: target);
    }).toList();
  }

  RivalStepResult step({
    required List<Country> countries,
    required DifficultyProfile diff,
    required double globalThreat,
    required int day,
    required Random rng,
    GlobalizationPhase phase = GlobalizationPhase.globalization,
    double playerHegemony = 0.0,
    Set<String> playerBaseIds = const {},
  }) {
    final langs = Map<LinguaFrancaBloc, RivalLanguage>.from(languages);
    final inf = <String, Map<LinguaFrancaBloc, double>>{
      for (final e in influence.entries)
        e.key: Map<LinguaFrancaBloc, double>.from(e.value),
    };
    final news = <RivalNews>[];
    final ops = <RivalOperation>[];
    final expansions = <RivalExpansion>[];
    final expanding =
    LinguaFrancaBloc.values.where((b) => langs[b]!.expands).toList();

    // Pengali kecepatan ekspansi & pertumbuhan berdasarkan Fase Globalisasi
    final double phaseSpreadMult = switch (phase) {
      GlobalizationPhase.regional => 0.32,
      GlobalizationPhase.maritime => 0.72,
      GlobalizationPhase.globalization => 1.05,
      GlobalizationPhase.siliconAi => 1.25,
    };
    final double phaseGrowthMult = switch (phase) {
      GlobalizationPhase.regional => 0.40,
      GlobalizationPhase.maritime => 0.80,
      GlobalizationPhase.globalization => 1.05,
      GlobalizationPhase.siliconAi => 1.20,
    };
    final bool allowSeaExpansion = phase != GlobalizationPhase.regional;
    final bool allowAirExpansion =
        phase == GlobalizationPhase.globalization ||
            phase == GlobalizationPhase.siliconAi;
    final bool allowWingsAndCounter = allowAirExpansion;

    final byId = {for (final c in countries) c.id: c};
    final nets = Map<LinguaFrancaBloc, RivalNetwork>.from(networks);
    final weakHubs = <LinguaFrancaBloc>{};
    for (final e in networks.entries) {
      final hub = byId[e.value.hubId];
      final weak = hub != null && hub.deepFluencyRatio >= 0.45;
      if (weak) weakHubs.add(e.key);
      if (hub != null && weak != e.value.hubWeakened) {
        nets[e.key] = e.value.copyWith(hubWeakened: weak);
        final ln = langs[e.key]!.name;
        news.add(RivalNews(
          weak
              ? 'PUSAT DIREBUT: pangkalan $ln di ${hub.name} melemah - '
              'prestise & penyebarannya terpukul!'
              : 'PUSAT PULIH: pangkalan $ln di ${hub.name} kembali kuat.',
          hub.name,
          e.key,
        ));
      }
    }

    double baseBoost(LinguaFrancaBloc b, String id) {
      final n = nets[b];
      if (n == null) return 1.0;
      if (n.hubId == id) return weakHubs.contains(b) ? 1.0 : 1.4;
      if (n.wings.any((w) => w.countryId == id)) return 1.25;
      return 1.0;
    }

    double viralOf(LinguaFrancaBloc b) {
      final l = langs[b]!;
      return ((l.virality + (l.surgeDays > 0 ? 20 : 0)) / 100.0)
          .clamp(0.0, 1.2);
    }

    // 1) Evolusi prestise & daya tular bahasa pesaing
    for (final bloc in expanding) {
      var l = langs[bloc]!;
      double w = 0, econ = 0, digi = 0;
      for (final c in countries) {
        final i = inf[c.id]?[bloc] ?? 0.0;
        w += i;
        econ += i * c.economicPower;
        digi += i * c.digitalIndex;
      }
      final avgEcon = w > 0 ? econ / w : 0.4;
      final avgDigi = w > 0 ? digi / w : 0.4;
      final weakNow = weakHubs.contains(bloc);
      final targetPrestige = (30 +
          70 * avgEcon +
          diff.rivalPrestigeBias -
          (weakNow ? 15 : 0))
          .clamp(10.0, 95.0);
      final targetViral = 25 + 60 * avgDigi - (weakNow ? 10 : 0);

      var prestige = l.prestige +
          (targetPrestige - l.prestige) * 0.01 * diff.rivalEvolveMult +
          (rng.nextDouble() - 0.5) * 0.6;
      var virality = l.virality +
          (targetViral - l.virality) * 0.01 * diff.rivalEvolveMult +
          (rng.nextDouble() - 0.5) * 0.6;
      var surge = l.surgeDays;
      if (surge > 0) {
        surge--;
      } else if (allowAirExpansion && rng.nextDouble() < diff.rivalSurgeChance) {
        surge = 25;
        news.add(RivalNews(
          'GELOMBANG BUDAYA: ${l.name} sedang viral di seluruh dunia!',
          l.name,
          bloc,
        ));
      }
      langs[bloc] = l.copyWith(
        prestige: prestige.clamp(10.0, 95.0),
        virality: virality.clamp(10.0, 95.0),
        surgeDays: surge,
      );
    }

    // 2) Difusi bertahap sesuai Fase Globalisasi:
    //    - Fase I (Regional)    : Hanya merembes lewat darat (neighbors)
    //    - Fase II (Maritim)    : Pelabuhan laut terbuka
    //    - Fase III+ (Global)   : Bandara & penerbangan lintas benua terbuka
    final seaports = countries.where((c) => c.hasMajorSeaport).toList();
    final airports = countries.where((c) => c.hasMajorAirport).toList();
    final seeds = <String, Map<LinguaFrancaBloc, double>>{};
    void seed(String id, LinguaFrancaBloc b, double v) {
      final m = seeds.putIfAbsent(id, () => {});
      m[b] = (m[b] ?? 0.0) + v;
    }

    void expand(String fromId, String toId, LinguaFrancaBloc b, double v,
        RivalRoute route) {
      seed(toId, b, v);
      if (expansions.length < 3 &&
          (inf[toId]?[b] ?? 0.0) < 0.06 &&
          !expansions.any((e) => e.toCountryId == toId && e.bloc == b)) {
        expansions.add(RivalExpansion(
          bloc: b,
          fromCountryId: fromId,
          toCountryId: toId,
          route: route,
        ));
      }
    }

    for (final src in countries) {
      final m = inf[src.id];
      if (m == null) continue;
      for (final bloc in expanding) {
        final si = m[bloc] ?? 0.0;
        if (si < 0.14) continue;
        final viral = viralOf(bloc);
        final tp = BlocTemperament.of(bloc);
        final chance = (0.004 + viral * 0.02) *
            (0.5 + si) *
            diff.rivalSpreadMult *
            phaseSpreadMult *
            tp.spread *
            baseBoost(bloc, src.id) *
            (weakHubs.contains(bloc) ? 0.6 : 1.0);
        for (final nid in src.neighbors) {
          if (rng.nextDouble() < chance) {
            expand(src.id, nid, bloc, 0.012 + 0.02 * viral, RivalRoute.land);
          }
        }
        if (allowSeaExpansion &&
            src.hasMajorSeaport &&
            seaports.isNotEmpty &&
            rng.nextDouble() < chance * 0.55) {
          final d = seaports[rng.nextInt(seaports.length)];
          if (d.id != src.id) {
            // Prioritaskan negara yang punya afiliasi historis blok tersebut
            final affinity = d.regionalBloc == bloc ? 1.8 : 1.0;
            expand(
                src.id, d.id, bloc, 0.015 * affinity, RivalRoute.sea);
          }
        }
        if (allowAirExpansion &&
            src.hasMajorAirport &&
            airports.isNotEmpty &&
            langs[bloc]!.prestige >= 40 &&
            rng.nextDouble() < chance * 0.45) {
          final d = airports[rng.nextInt(airports.length)];
          if (d.id != src.id) {
            expand(src.id, d.id, bloc, 0.018, RivalRoute.air);
          }
        }
      }
    }

    // 3) Pertumbuhan, tekanan dari pemain, dan persaingan antar bahasa
    for (final c in countries) {
      final m = inf.putIfAbsent(c.id, () => {});
      final sd = seeds[c.id];
      final playerDeep = c.deepFluencyRatio;
      final cap = (0.95 - playerDeep).clamp(0.05, 0.95);

      for (final bloc in LinguaFrancaBloc.values) {
        final l = langs[bloc]!;
        var v = m[bloc] ?? 0.0;
        final before = v;

        if (l.expands) {
          v += sd?[bloc] ?? 0.0;
          final total = m.values.fold(0.0, (a, b) => a + b);
          final room = (1.0 - total / cap).clamp(0.0, 1.0);
          final openness = 0.6 + c.culturalOpenness * 0.6;
          // Di Era Maritim & Globalisasi, blok tumbuh lebih cepat di wilayah
          // afiliasi historisnya sambil menggeser bahasa lokal.
          final blocAffinity =
          (allowSeaExpansion && c.regionalBloc == bloc) ? 1.65 : 1.0;
          if (v > 0.005) {
            v += v *
                0.0025 *
                (0.5 + l.prestige / 100.0) *
                (0.5 + viralOf(bloc)) *
                openness *
                (room + 0.15) *
                blocAffinity *
                phaseGrowthMult *
                diff.rivalGrowthMult;
          }
        } else if (allowSeaExpansion && c.regionalBloc != LinguaFrancaBloc.indigenous) {
          // Bahasa lokal perlahan terdesak oleh lingua franca blok saat globalisasi
          final blocPresence = m[c.regionalBloc] ?? 0.0;
          if (blocPresence > 0.08 && v > 0.25) {
            v -= 0.0012 * phaseGrowthMult;
          }
        }

        if (v > 0) {
          var pressure = playerDeep *
              0.02 *
              diff.rivalPlayerErosionMult /
              BlocTemperament.of(bloc).resilience;
          if (c.isCoerced) pressure *= 2.0;
          v -= v * pressure;
        }

        final netHere = nets[bloc];
        if (l.expands && netHere != null) {
          if (netHere.hubId == c.id && !weakHubs.contains(bloc)) {
            v = max(v, min(0.35, cap));
          } else if (netHere.wings.any((w) => w.countryId == c.id)) {
            v = max(v, min(0.20, cap));
          }
        }

        m[bloc] = v.clamp(0.0, 1.0);

        if (l.expands &&
            before < 0.25 &&
            m[bloc]! >= 0.25 &&
            !_isHomeland(bloc, c.id) &&
            news.length < 4) {
          news.add(RivalNews(
            '${l.name} kini mengakar di ${c.name} (>25% warga) seiring arus ${phase.shortLabel.toLowerCase()}!',
            c.name,
            bloc,
          ));
        }
      }

      final total = m.values.fold(0.0, (a, b) => a + b);
      if (total > cap) {
        final excess = total - cap;
        double weightSum = 0;
        final weights = <LinguaFrancaBloc, double>{};
        m.forEach((b, v) {
          final wgt = v * (1.5 - langs[b]!.prestige / 100.0);
          weights[b] = wgt;
          weightSum += wgt;
        });
        if (weightSum > 0) {
          for (final b in m.keys.toList()) {
            final cut = excess * (weights[b]! / weightSum);
            m[b] = max(0.0, m[b]! - cut);
          }
        }
      }
      m.removeWhere((_, v) => v < 0.002);
    }

    // 3b) Sayap pesaing (hanya mulai tumbuh saat Era Globalisasi ke atas)
    final claimedIds = <String>{
      ...playerBaseIds,
      for (final n in nets.values) n.hubId,
      for (final n in nets.values) ...n.wings.map((w) => w.countryId),
    };
    for (final bloc in expanding) {
      final n0 = nets[bloc];
      if (n0 == null) continue;
      final l = langs[bloc]!;
      final tp = BlocTemperament.of(bloc);
      final weak = weakHubs.contains(bloc);

      final keep = <RivalWing>[];
      var collapsed = false;
      for (final w in n0.wings) {
        final c = byId[w.countryId];
        final holding =
            c != null && c.deepFluencyRatio >= diff.rivalWingCollapseThreshold;
        final strain = holding ? w.strain + 1 : max(0, w.strain - 1);
        if (strain >= diff.rivalWingHoldDays) {
          collapsed = true;
          claimedIds.remove(w.countryId);
          news.add(RivalNews(
            'SAYAP RUNTUH: pangkalan sayap ${l.name} di '
                '${c?.name ?? w.countryId} jatuh akibat tekanan bahasa Anda!',
            c?.name ?? w.countryId,
            bloc,
          ));
        } else {
          keep.add(w.copyWith(strain: strain));
        }
      }
      final cd = collapsed ? diff.rivalWingCooldown : max(0, n0.cooldown - 1);

      var meter = n0.meter;
      if (allowWingsAndCounter &&
          keep.length < maxRivalWingsPerBloc &&
          cd == 0 &&
          !weak) {
        final hubMacro = byId[n0.hubId]?.macroRegion;
        final usedMacros =
        keep.map((w) => byId[w.countryId]?.macroRegion).toSet();
        Country? bestC;
        double bestV = 0.0;
        for (final c in countries) {
          if (claimedIds.contains(c.id)) continue;
          final v = inf[c.id]?[bloc] ?? 0.0;
          if (v < 0.35 || v <= bestV) continue;
          if (c.macroRegion == hubMacro ||
              usedMacros.contains(c.macroRegion)) {
            continue;
          }
          if (c.deepFluencyRatio >= 0.40 || c.isBorderClosed) continue;
          final reachable = c.hasMajorAirport ||
              c.hasMajorSeaport ||
              c.neighbors.any((nid) => (inf[nid]?[bloc] ?? 0.0) >= 0.30);
          if (!reachable) continue;
          bestC = c;
          bestV = v;
        }
        if (bestC != null) {
          meter += 0.014 *
              (0.5 + l.prestige / 100.0) *
              diff.rivalWingGrowthMult *
              tp.spread;
          if (meter >= 1.0) {
            keep.add(RivalWing(countryId: bestC.id));
            claimedIds.add(bestC.id);
            meter = 0.0;
            news.add(RivalNews(
              'SAYAP BARU: ${l.name} mendirikan pangkalan sayap di ${bestC.name}!',
              bestC.name,
              bloc,
            ));
            if (expansions.length < 3) {
              expansions.add(RivalExpansion(
                bloc: bloc,
                fromCountryId: n0.hubId,
                toCountryId: bestC.id,
                route: RivalRoute.air,
              ));
            }
          }
        } else {
          meter = max(0.0, meter - 0.01);
        }
      } else if (keep.length >= maxRivalWingsPerBloc) {
        meter = 0.0;
      }
      nets[bloc] = n0.copyWith(
        wings: keep,
        meter: meter,
        cooldown: cd,
        hubWeakened: weak,
      );
    }

    // 4) Operasi balasan: aktif mulai Fase II (Maritim) ke atas
    if (allowSeaExpansion &&
        day >= diff.graceDays &&
        globalThreat >= diff.rivalThreat) {
      final strongholds = countries
          .where((c) => c.adoptionRatio >= diff.rivalTargetAdoption)
          .toList();
      if (strongholds.isNotEmpty) {
        final order = [...expanding]..shuffle(rng);
        for (final bloc in order) {
          if (ops.length >= diff.rivalMaxOpsPerDay) break;
          final l = langs[bloc]!;
          final tp = BlocTemperament.of(bloc);
          final aggression = ((0.3 +
              l.prestige / 200.0 +
              globalThreat * 0.5 +
              playerHegemony * diff.rivalReactivity) *
              tp.aggression *
              phaseSpreadMult)
              .clamp(0.0, 1.3);
          if (rng.nextDouble() >= diff.rivalChance * aggression * 0.35) {
            continue;
          }

          final net = nets[bloc];
          String? fromId;
          double best = 0.0;
          if (net != null) {
            final origins = <String>[
              if (!weakHubs.contains(bloc)) net.hubId,
              ...net.wings.map((w) => w.countryId),
            ];
            for (final id in origins) {
              final v = inf[id]?[bloc] ?? 0.0;
              if (v > best) {
                best = v;
                fromId = id;
              }
            }
          } else {
            inf.forEach((id, m) {
              final v = m[bloc] ?? 0.0;
              if (v > best) {
                best = v;
                fromId = id;
              }
            });
          }
          if (fromId == null || best < 0.2) continue;

          final List<Country> sorted;
          if (diff.rivalTargetsStrongest) {
            sorted = [...strongholds]
              ..sort((a, b) => b.deepSpeakers.compareTo(a.deepSpeakers));
          } else {
            sorted = [...strongholds]..sort((a, b) =>
                (inf[b.id]?[bloc] ?? 0.0).compareTo(inf[a.id]?[bloc] ?? 0.0));
          }
          final pool = sorted.where((c) => c.id != fromId).toList();
          if (pool.isEmpty) continue;
          final baseTargets =
          pool.where((c) => playerBaseIds.contains(c.id)).toList();
          final Country victim;
          if (diff.rivalTargetsStrongest &&
              baseTargets.isNotEmpty &&
              rng.nextDouble() < 0.5) {
            victim = baseTargets[rng.nextInt(baseTargets.length)];
          } else {
            victim = diff.rivalTargetsStrongest
                ? pool[rng.nextInt(min(2, pool.length))]
                : pool[rng.nextInt(min(3, pool.length))];
          }

          ops.add(RivalOperation(
            bloc: bloc,
            fromCountryId: fromId!,
            toCountryId: victim.id,
            damage: (diff.rivalPassiveDamage * (0.6 + aggression)).round(),
          ));
          final m = inf.putIfAbsent(victim.id, () => {});
          m[bloc] = ((m[bloc] ?? 0.0) + 0.03).clamp(0.0, 1.0);

          final fromName = countries.firstWhere((c) => c.id == fromId).name;
          news.add(RivalNews(
            'OPERASI BALASAN: ${l.name} melancarkan kampanye dari '
                '$fromName ke ${victim.name}!',
            fromName,
            bloc,
          ));
        }
      }
    }

    return RivalStepResult(
      RivalWorld(languages: langs, influence: inf, networks: nets),
      ops,
      news,
      expansions,
    );
  }

  Map<String, dynamic> toJson() => {
    'languages': languages.values.map((l) => l.toJson()).toList(),
    'networks': {
      for (final e in networks.entries) e.key.name: e.value.toJson(),
    },
    'influence': {
      for (final e in influence.entries)
        e.key: {
          for (final b in e.value.entries)
            if (b.value > 0.001) b.key.name: b.value,
        },
    },
  };

  factory RivalWorld.fromJson(
      Map<String, dynamic>? json,
      List<Country> fallbackCountries,
      ) {
    if (json == null) return RivalWorld.initial(fallbackCountries);
    final langs = {
      for (final b in LinguaFrancaBloc.values) b: RivalLanguage.defaultFor(b),
    };
    for (final item in (json['languages'] as List<dynamic>? ?? [])) {
      final l = RivalLanguage.fromJson(item as Map<String, dynamic>);
      langs[l.bloc] = l;
    }
    final inf = <String, Map<LinguaFrancaBloc, double>>{};
    final raw = json['influence'] as Map<String, dynamic>? ?? {};
    raw.forEach((id, value) {
      final m = <LinguaFrancaBloc, double>{};
      (value as Map<String, dynamic>).forEach((blocName, v) {
        final b = LinguaFrancaBloc.values.where((e) => e.name == blocName);
        if (b.isNotEmpty) m[b.first] = (v as num).toDouble();
      });
      inf[id] = m;
    });
    if (inf.isEmpty) return RivalWorld.initial(fallbackCountries);
    for (final c in fallbackCountries) {
      final inherited = inf[atlas1900[c.id]?.profile];
      if (inherited != null) inf.putIfAbsent(c.id, () => {...inherited});
    }
    final nets = _defaultNetworks(fallbackCountries);
    final rawNets = json['networks'] as Map<String, dynamic>? ?? {};
    rawNets.forEach((blocName, value) {
      final b = LinguaFrancaBloc.values.where((e) => e.name == blocName);
      if (b.isNotEmpty) {
        final n = RivalNetwork.fromJson(value as Map<String, dynamic>);
        if (n.hubId.isNotEmpty) nets[b.first] = n;
      }
    });
    return RivalWorld(languages: langs, influence: inf, networks: nets);
  }
}