import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../map/domain/map_event.dart';
import '../../tech_tree/presentation/tech_tree_controller.dart';
import '../data/campaign_save_storage.dart';
import '../data/initial_countries.dart';
import '../domain/bases.dart';
import '../domain/country.dart';
import '../domain/difficulty_profile.dart';
import '../domain/game_state.dart';
import '../domain/language_family.dart';
import '../domain/rival_language.dart';
import '../../tech_tree/domain/tech_node.dart';
import '../domain/doctrine_balance.dart';

final gameControllerProvider =
StateNotifierProvider<GameController, GameState>((ref) {
  return GameController(ref);
});

class GameController extends StateNotifier<GameState> {
  final Ref _ref;
  Timer? _ticker;
  final Random _rng = Random();
  int daysElapsed = 0;
  final List<String> infectedMilestones = [];
  final List<String> fluencyMilestones = [];
  DateTime? _lastTickAt;

  GameController(this._ref)
      : super(
    GameState(
      languageName: 'Neo-Nusantara',
      playerFamily: LanguageFamily.austronesian,
      currentDate: DateTime(2026, 1, 1),
      countries: initialCountries,
      rivals: RivalWorld.initial(initialCountries),
    ),
  );

  void prepareNewGroup({
    required String languageName,
    required LanguageFamily family,
    required LanguageDoctrine doctrine,
    required WritingScript script,
    required PhonologyStyle phonology,
    required String difficulty,
  }) {
    _ticker?.cancel();
    daysElapsed = 0;
    infectedMilestones.clear();
    fluencyMilestones.clear();
    _ref.read(techTreeProvider.notifier).resetTechTree();

    final diffProfile = DifficultyProfile.of(difficulty);
    final prideDiffOffset = diffProfile.prideOffset;
    final opennessDiffOffset = diffProfile.opennessOffset;

    final freshCountries = initialCountries.map((c) {
      return c.copyWith(
        passiveLearners: 0,
        fluentSpeakers: 0,
        nativeSpeakers: 0,
        netDailyChange: 0,
        linguisticPride:
        (c.linguisticPride + prideDiffOffset).clamp(0.10, 0.96),
        culturalOpenness:
        (c.culturalOpenness + opennessDiffOffset).clamp(0.15, 0.95),
        dialectDrift: 0.0,
        isBorderClosed: false,
        hasCulturalWonder: false,
        resistanceStage: 0,
        isCoerced: false,
        undergroundResistance: 0.0,
        isLobbiedInCouncil: false,
        activeCrisis: RegionalCrisis.none,
        crisisDaysRemaining: 0,
        clearCampaignName: true,
        activeCampaignDays: 0,
        coercionCooldown: 0,
      );
    }).toList();

    int startCIP = diffProfile.startCIP;
    double startThreat = diffProfile.startThreat;
    double startVirality = 12.0;
    double startPrestige = 6.0;
    double startDominance = 2.0;
    double startDrift = 10.0;

    // Modif dari WritingScript
    switch (script) {
      case WritingScript.phonemicAlphabet:
        startVirality += 6.0;
        startDrift += 4.0;
        break;
      case WritingScript.abugidaSyllabary:
        startVirality += 3.0;
        startPrestige += 4.0;
        break;
      case WritingScript.logographic:
        startPrestige += 8.0;
        startDrift -= 8.0;
        startVirality -= 3.0;
        break;
    }

    // Modif dari PhonologyStyle
    switch (phonology) {
      case PhonologyStyle.analyticIsolating:
        startVirality += 5.0;
        startDominance += 2.0;
        break;
      case PhonologyStyle.harmonicAgglutinative:
        startPrestige += 5.0;
        startDrift -= 5.0;
        break;
      case PhonologyStyle.tonalMelodic:
        startDominance += 6.0;
        startPrestige += 3.0;
        startVirality -= 2.0;
        break;
    }

    switch (doctrine) {
      case LanguageDoctrine.tradePidgin:
        startVirality += 8.0;
        startDrift += 12.0;
        break;
      case LanguageDoctrine.sacredLiturgical:
        startPrestige += 8.0;
        startDominance += 6.0;
        break;
      case LanguageDoctrine.popSlang:
        startVirality += 12.0;
        startDrift += 16.0;
        break;
      case LanguageDoctrine.technocratic:
        startPrestige += 10.0;
        startDominance += 4.0;
        break;
      case LanguageDoctrine.imperialDecree:
        startCIP += 10;
        startDominance += 16.0;
        startThreat += 0.18;
        break;
    }

    // Dunia bahasa pesaing dibangun dari kondisi awal negara-negara.
    final freshRivals =
    RivalWorld.initial(freshCountries, diff: diffProfile);

    state = GameState(
      languageName: languageName,
      playerFamily: family,
      doctrine: doctrine,
      writingScript: script,
      phonologyStyle: phonology,
      difficulty: difficulty,
      culturalPoints: startCIP,
      globalThreat: startThreat.clamp(0.0, 1.0),
      globalVirality: startVirality.clamp(2.0, 100.0),
      globalPrestige: startPrestige.clamp(1.0, 100.0),
      globalDominance: startDominance.clamp(0.0, 100.0),
      globalDriftRisk: startDrift.clamp(0.0, 100.0),
      isCouncilUnlocked: false,
      activeResolution: null,
      macroWonders: initialMacroWonders,
      chronicleLog: [
        '${DateTime(2026, 1, 1).toString().split(' ')[0]}: Komunitas awal ${languageName} dicetuskan dengan aksara ${script.name}.'
      ],
      currentDate: DateTime(2026, 1, 1),
      rivals: freshRivals,
      countries: freshRivals.syncRivalDominance(freshCountries),
      isPaused: true,
      status: GameStatus.selectingOrigin,
      activeBubbles: const [],
      activeArcs: const [],
      history: const [
        HistoricalSnapshot(
          dayIndex: 0,
          exposureRatio: 0.0,
          deepFluencyRatio: 0.0,
          aiProgress: 0.0,
        ),
      ],
      activeDilemma: null,
      newsFeed: [
        NewsItem(
          title: 'Mode $difficulty aktif. Ketuk negara di peta untuk mulai!',
          countryName: 'Dewan Strategi',
          timestamp: DateTime(2026, 1, 1),
          headlineColor: const Color(0xFF00E5FF),
        ),
      ],
    );
  }

  void loadRestoredGame(GameState restoredState, List<String> techIds, int loadedDays, List<String> infM, List<String> fluM) {
    _ticker?.cancel();
    daysElapsed = loadedDays;
    infectedMilestones.clear();
    infectedMilestones.addAll(infM);
    fluencyMilestones.clear();
    fluencyMilestones.addAll(fluM);
    _ref.read(techTreeProvider.notifier).restoreTechTree(techIds);
    state = restoredState;
    if (state.status == GameStatus.playing) {
      _startSimulation();
    }
  }

  void selectOriginCountry(String countryId) {
    if (state.status != GameStatus.selectingOrigin) return;
    infectedMilestones.add(countryId);

    final updatedCountries = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          passiveLearners: 9000,
          fluentSpeakers: 1800,
          nativeSpeakers: 450,
          netDailyChange: 11250,
        );
      }
      return c;
    }).toList();

    final origin = updatedCountries.firstWhere((c) => c.id == countryId);
    final now = DateTime.now();
    final startBubble = MapBubble(
      id: 'origin_${origin.id}',
      countryId: origin.id,
      lat: origin.labelCoord[0],
      lon: origin.labelCoord[1],
      type: BubbleType.origin,
      rewardCIP: 4,
      expiresAt: now.add(const Duration(seconds: 15)),
    );

    final logUpdate = List<String>.from(state.chronicleLog)
      ..add('${state.currentDate.toString().split(' ')[0]}: Titik mula diresmikan di ${origin.name}.');

    state = state.copyWith(
      countries: updatedCountries,
      status: GameStatus.playing,
      isPaused: false,
      selectedCountryId: countryId,
      playerHubId: countryId,
      activeBubbles: [startBubble],
      chronicleLog: logUpdate,
    );

    _pushNews('Komunitas perdana ${state.languageName} berdiri di ${origin.name}!', origin.name, const Color(0xFF00E5FF));
    _startSimulation();
  }

  /// Menerapkan efek sebuah teknologi. Perubahan yang benar-benar terpakai
  /// (setelah dibatasi clamp) dicatat, supaya pencabutan bisa membatalkannya
  /// secara persis.
  void applyTechNode(TechNode node) {
    final mult = DoctrineBalance.of(state.doctrine).techThreatMult;

    final nv = (state.globalVirality + node.viralityPoints)
        .clamp(2.0, 100.0)
        .toDouble();
    final np = (state.globalPrestige + node.prestigeBoost)
        .clamp(1.0, 100.0)
        .toDouble();
    final nd = (state.globalDominance + node.dominancePoints)
        .clamp(0.0, 100.0)
        .toDouble();
    final ndr = (state.globalDriftRisk + node.driftDelta)
        .clamp(0.0, 100.0)
        .toDouble();
    final nt = (state.globalThreat + node.threatDelta * mult)
        .clamp(0.0, 1.0)
        .toDouble();

    final applied = <double>[
      nv - state.globalVirality,
      np - state.globalPrestige,
      nd - state.globalDominance,
      ndr - state.globalDriftRisk,
      nt - state.globalThreat,
    ];

    state = state.copyWith(
      globalVirality: nv,
      globalPrestige: np,
      globalDominance: nd,
      globalDriftRisk: ndr,
      globalThreat: nt,
      techApplied: {...state.techApplied, node.id: applied},
    );
  }

  /// Membatalkan efek teknologi sebesar yang dulu benar-benar terpakai.
  /// Simpanan lama (tanpa catatan) memakai nilai penuh dari teknologi.
  void revertTechNode(TechNode node) {
    final applied = state.techApplied[node.id] ??
        <double>[
          node.viralityPoints,
          node.prestigeBoost,
          node.dominancePoints,
          node.driftDelta,
          node.threatDelta,
        ];
    final rest = Map<String, List<double>>.from(state.techApplied)
      ..remove(node.id);

    state = state.copyWith(
      globalVirality:
      (state.globalVirality - applied[0]).clamp(2.0, 100.0).toDouble(),
      globalPrestige:
      (state.globalPrestige - applied[1]).clamp(1.0, 100.0).toDouble(),
      globalDominance:
      (state.globalDominance - applied[2]).clamp(0.0, 100.0).toDouble(),
      globalDriftRisk:
      (state.globalDriftRisk - applied[3]).clamp(0.0, 100.0).toDouble(),
      globalThreat:
      (state.globalThreat - applied[4]).clamp(0.0, 1.0).toDouble(),
      techApplied: rest,
    );
  }

  void refundPoints(int amount) {
    state = state.copyWith(culturalPoints: state.culturalPoints + amount);
  }

  bool buildMacroRegionalWonder(String macroRegionName) {
    if (!state.isCouncilUnlocked) return false;
    final idx = state.macroWonders
        .indexWhere((w) => w.macroRegion == macroRegionName);
    if (idx == -1) return false;

    final wonder = state.macroWonders[idx];
    if (wonder.isBuilt) return false;

    final regionCountries = state.countries
        .where((c) => c.macroRegion == macroRegionName)
        .toList();
    if (regionCountries.isEmpty) return false;
    final avgFluency = regionCountries.fold<double>(
        0.0, (s, c) => s + c.deepFluencyRatio) /
        regionCountries.length;
    if (avgFluency < wonderMinAvgFluency) return false;

    if (!spendPoints(wonder.cipCost)) return false;

    final updatedWonders = List<MacroRegionalWonder>.from(state.macroWonders);
    updatedWonders[idx] = wonder.copyWith(isBuilt: true);

    final isMena = macroRegionName == 'Timur Tengah & Afrika Utara';
    final isEurasia = macroRegionName == 'Eropa Timur & Eurasia';

    final updatedCountries = state.countries.map((c) {
      if (c.macroRegion == macroRegionName) {
        final prideDrop = isMena ? 0.25 : 0.14;
        return c.copyWith(
          hasCulturalWonder: true,
          culturalOpenness: (c.culturalOpenness + 0.16).clamp(0.1, 1.0),
          linguisticPride: (c.linguisticPride - prideDrop).clamp(0.05, 1.0),
          undergroundResistance:
          (c.undergroundResistance - 0.25).clamp(0.0, 1.0),
          isLobbiedInCouncil: isEurasia ? true : c.isLobbiedInCouncil,
          activeCrisis: (isMena &&
              c.activeCrisis == RegionalCrisis.nationalistBoycott)
              ? RegionalCrisis.none
              : c.activeCrisis,
        );
      }
      return c;
    }).toList();

    double nextAi = state.aiTranslationProgress;
    if (macroRegionName == 'Asia Timur') {
      nextAi = (nextAi - 0.08).clamp(0.0, 1.0);
    }
    final prestigeGain = macroRegionName == 'Benua Amerika' ? 10.0 : 8.0;

    final logUpdate = List<String>.from(state.chronicleLog)
      ..add('${state.currentDate.toString().split(' ')[0]}: Landmark "${wonder.title}" diresmikan.');

    state = state.copyWith(
      macroWonders: updatedWonders,
      countries: updatedCountries,
      aiTranslationProgress: nextAi,
      globalPrestige: (state.globalPrestige + prestigeGain).clamp(0.0, 100.0),
      chronicleLog: logUpdate,
    );

    _pushNews('LANDMARK REGIONAL DIRESMIKAN: "${wonder.title}" berdiri megah di $macroRegionName!', macroRegionName, Colors.amberAccent);
    return true;
  }

  bool lobbyCouncilMember(String countryId) {
    if (!state.isCouncilUnlocked || !spendPoints(5)) return false;
    final target = state.countries.firstWhere((c) => c.id == countryId);
    final updated = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          isLobbiedInCouncil: true,
          isBorderClosed: false,
          linguisticPride: (c.linguisticPride - 0.08).clamp(0.05, 1.0),
        );
      }
      return c;
    }).toList();

    state = state.copyWith(countries: updated);
    _pushNews('Delegasi ${target.name} resmi beralih mendukung kaukus ${state.languageName} di Dewan Politik!', target.name, Colors.greenAccent);
    return true;
  }

  bool holdGlobalDiplomaticReception() {
    if (!state.isCouncilUnlocked) return false;

    final candidates = state.countries
        .where((c) =>
    !c.isLobbiedInCouncil &&
        c.getCouncilStance(state.globalThreat) != CouncilStance.ally)
        .toList();
    if (candidates.isEmpty) return false;
    if (!spendPoints(12)) return false;

    // Yang goyah lebih mudah diyakinkan daripada yang oposisi; di antara
    // sesama, pilih yang kefasihannya paling tinggi.
    int rank(Country c) =>
        c.getCouncilStance(state.globalThreat) == CouncilStance.swing ? 0 : 1;
    candidates.sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      if (r != 0) return r;
      return b.deepFluencyRatio.compareTo(a.deepFluencyRatio);
    });
    final chosen = candidates.take(3).map((c) => c.id).toSet();

    final updated = state.countries.map((c) {
      if (!chosen.contains(c.id)) return c;
      return c.copyWith(
        isLobbiedInCouncil: true,
        isBorderClosed: false,
        linguisticPride: (c.linguisticPride - 0.06).clamp(0.05, 1.0),
      );
    }).toList();

    state = state.copyWith(
      countries: updated,
      globalThreat: (state.globalThreat - 0.08).clamp(0.0, 1.0),
      globalPrestige: (state.globalPrestige + 3.0).clamp(0.0, 100.0),
    );
    _pushNews(
      'Jamuan Diplomasi PBB menarik ${chosen.length} negara baru ke blok Sekutu & meredakan ketegangan dunia!',
      'Dewan PBB',
      const Color(0xFF00E5FF),
    );
    return true;
  }

  bool toggleCoerciveDecree(String countryId) {
    final target = state.countries.firstWhere((c) => c.id == countryId);
    final cost = DoctrineBalance.of(state.doctrine).coerceCost;

    if (target.isCoerced) {
      final updated = state.countries.map((c) {
        if (c.id == countryId) {
          // Jeda 25 hari: mencabut lalu memasang ulang tidak lagi gratis.
          return c.copyWith(isCoerced: false, coercionCooldown: 25);
        }
        return c;
      }).toList();
      state = state.copyWith(countries: updated);
      _pushNews('Dekrit Pemaksaan dicabut di ${target.name}.', target.name,
          Colors.cyanAccent);
      return true;
    }

    if (target.coercionCooldown > 0) return false;
    if (target.totalSpeakers == 0) return false;
    if (!spendPoints(cost)) return false;

    final updated = state.countries.map((c) {
      if (c.id == countryId) {
        final forcedNative = (c.fluentSpeakers * 0.25).round();
        return c.copyWith(
          isCoerced: true,
          fluentSpeakers: max(0, c.fluentSpeakers - forcedNative),
          nativeSpeakers: c.nativeSpeakers + forcedNative,
          undergroundResistance:
          (c.undergroundResistance + 0.28).clamp(0.0, 1.0),
          isLobbiedInCouncil: false,
        );
      }
      return c;
    }).toList();

    state = state.copyWith(
      countries: updated,
      globalThreat: (state.globalThreat + 0.09).clamp(0.0, 1.0),
      globalDominance: (state.globalDominance + 5.0).clamp(0.0, 100.0),
      globalPrestige: (state.globalPrestige - 2.5).clamp(1.0, 100.0),
      totalCoercionsUsed: state.totalCoercionsUsed + 1,
    );

    _pushNews('DEKRIT PEMAKSAAN: Bahasa ibu dilarang di ${target.name}!',
        target.name, Colors.deepOrangeAccent);
    return true;
  }

  bool resolveCountryCrisis(String countryId) {
    final target = state.countries.firstWhere((c) => c.id == countryId);
    if (!target.hasCrisis || !spendPoints(6)) return false;

    final updated = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          activeCrisis: RegionalCrisis.none,
          crisisDaysRemaining: 0,
          undergroundResistance:
          (c.undergroundResistance - 0.35).clamp(0.0, 1.0),
          dialectDrift: (c.dialectDrift - 0.20).clamp(0.0, 1.0),
        );
      }
      return c;
    }).toList();

    state = state.copyWith(
      countries: updated,
      globalPrestige: (state.globalPrestige + 1.2).clamp(0.0, 100.0),
    );
    _pushNews('Satuan tugas meredam ${target.activeCrisis.title} di ${target.name}!', target.name, Colors.greenAccent);
    return true;
  }

  Set<String> _unlockedTechIds() => _ref
      .read(techTreeProvider)
      .where((n) => n.isUnlocked)
      .map((n) => n.id)
      .toSet();

  bool _canPenetrateFirewall() =>
      _unlockedTechIds().contains('vec_fansub_network') ||
          state.macroWonders.any((w) => w.macroRegion == 'Asia Timur' && w.isBuilt);

  bool _hasTier1Access() {
    final ids = _unlockedTechIds();
    return ids.contains('inst_academic_journals') ||
        ids.contains('inst_code_llm_corpus') ||
        state.doctrine == LanguageDoctrine.technocratic;
  }

  /// Sisa ruang penutur sebelum menabrak atap adopsi negara.
  int _adoptionRoom(Country c) {
    final raw = c.calculateAdoptionCeiling(
      state.globalPrestige,
      _hasTier1Access(),
      difficulty: state.difficulty,
    );
    final ceiling = (_unlockedTechIds().contains('inst_un_treaty') &&
        !c.isBorderClosed)
        ? 1.0
        : raw;
    return max(0, (c.totalPopulation * ceiling).round() - c.totalSpeakers);
  }

  /// Alasan Ekspedisi Media tidak bisa dijalankan (null = boleh).
  String? mediaBlockReason(String countryId) {
    final idx = state.countries.indexWhere((c) => c.id == countryId);
    if (idx == -1) return 'Negara tidak ditemukan';
    final c = state.countries[idx];
    if (c.isBorderClosed) return 'Perbatasan tertutup (embargo)';
    if (c.hasDigitalFirewall && !_canPenetrateFirewall()) {
      return 'Firewall digital: butuh Jaringan Fansub/VPN atau landmark Asia Timur';
    }
    if (_adoptionRoom(c) <= 0) return 'Sudah mentok atap adopsi';
    return null;
  }

  bool boostCountryMedia(String countryId) {
    final target = state.countries.firstWhere((c) => c.id == countryId);
    if (target.isCampaignRunning) return false;
    if (mediaBlockReason(countryId) != null) return false;

    final seed = min(10000, min(target.unawarePopulation, _adoptionRoom(target)));
    if (seed <= 0) return false;
    if (!spendPoints(8)) return false;

    final updated = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          passiveLearners: c.passiveLearners + seed,
          activeCampaignName: 'Ekspedisi Media',
          activeCampaignDays: 25,
        );
      }
      return c;
    }).toList();

    state = state.copyWith(
      countries: updated,
      globalThreat: (state.globalThreat + 0.025).clamp(0.0, 1.0),
    );
    _pushNews('Kampanye "Ekspedisi Media" dimulai di ${target.name}!',
        target.name, const Color(0xFF00E5FF));
    return true;
  }

  bool lobbyCountryGovernment(String countryId) {
    final target = state.countries.firstWhere((c) => c.id == countryId);
    final cost = DoctrineBalance.of(state.doctrine).lobbyCost;
    if (target.isCampaignRunning || !spendPoints(cost)) return false;

    final updated = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          linguisticPride: (c.linguisticPride - 0.14).clamp(0.05, 1.0),
          undergroundResistance:
          (c.undergroundResistance - 0.20).clamp(0.0, 1.0),
          isBorderClosed: false,
          activeCrisis: c.activeCrisis == RegionalCrisis.nationalistBoycott
              ? RegionalCrisis.none
              : c.activeCrisis,
          activeCampaignName: 'Diplomasi Parlemen',
          activeCampaignDays: 30,
        );
      }
      return c;
    }).toList();

    state = state.copyWith(
      countries: updated,
      globalThreat: (state.globalThreat - 0.035).clamp(0.0, 1.0),
      globalPrestige: (state.globalPrestige + 1.5).clamp(0.0, 100.0),
    );
    _pushNews('Diplomasi Parlemen membuka blokade di ${target.name}!', target.name, Colors.greenAccent);
    return true;
  }

  bool standardizeLocalDialect(String countryId) {
    final target = state.countries.firstWhere((c) => c.id == countryId);
    if (target.isCampaignRunning || !spendPoints(7)) return false;

    final updated = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          dialectDrift: (c.dialectDrift - 0.30).clamp(0.0, 1.0),
          activeCrisis: c.activeCrisis == RegionalCrisis.wildCreolization
              ? RegionalCrisis.none
              : c.activeCrisis,
          activeCampaignName: 'Sertifikasi Baku',
          activeCampaignDays: 25,
        );
      }
      return c;
    }).toList();

    state = state.copyWith(
      countries: updated,
      globalPrestige: (state.globalPrestige + 1.2).clamp(0.0, 100.0),
      globalDriftRisk: (state.globalDriftRisk - 2.0).clamp(0.0, 100.0),
    );
    _pushNews('Sertifikasi Baku aktif mendidik penutur fasih di ${target.name}!', target.name, Colors.amberAccent);
    return true;
  }

  bool sabotageAiResearch(String countryId) {
    final target = state.countries.firstWhere((c) => c.id == countryId);
    if (target.isCampaignRunning || !spendPoints(15)) return false;

    final nextAi = (state.aiTranslationProgress - 0.07).clamp(0.0, 1.0);
    final updated = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          activeCampaignName: 'Infiltrasi Server AI',
          activeCampaignDays: 35,
        );
      }
      return c;
    }).toList();

    state = state.copyWith(
      countries: updated,
      aiTranslationProgress: nextAi,
      globalThreat: (state.globalThreat + 0.05).clamp(0.0, 1.0),
    );
    _pushNews('Operasi siber menghambat jaringan AI Translator di ${target.name}!', target.name, Colors.orangeAccent);
    return true;
  }

  void resolveDilemma(DilemmaOption option) {
    if (state.culturalPoints < option.cipCost) return;
    final targetId = state.activeDilemma?.targetCountryId ?? 'GLOBAL';

    final updatedCountries = state.countries.map((c) {
      if (targetId == 'GLOBAL' || c.id == targetId) {
        final bonusFluent = (targetId == c.id && option.opennessDelta > 0.10)
            ? (c.passiveLearners * 0.20).round()
            : 0;
        return c.copyWith(
          passiveLearners: max(0, c.passiveLearners - bonusFluent),
          fluentSpeakers: c.fluentSpeakers + bonusFluent,
          culturalOpenness:
          (c.culturalOpenness + option.opennessDelta).clamp(0.05, 1.0),
          linguisticPride:
          (c.linguisticPride + option.prideDelta).clamp(0.05, 1.0),
          dialectDrift: (c.dialectDrift + option.driftDelta).clamp(0.0, 1.0),
          isBorderClosed: option.prideDelta < 0 ? false : c.isBorderClosed,
          // Opsi "paksakan dominasi" benar-benar memicu Boikot Nasionalis
          activeCrisis: (targetId == c.id &&
              option.prideDelta > 0.10 &&
              c.activeCrisis == RegionalCrisis.none)
              ? RegionalCrisis.nationalistBoycott
              : c.activeCrisis,
          crisisDaysRemaining: (targetId == c.id &&
              option.prideDelta > 0.10 &&
              c.activeCrisis == RegionalCrisis.none)
              ? 30
              : c.crisisDaysRemaining,
        );
      }
      return c;
    }).toList();

    state = state.copyWith(
      countries: updatedCountries,
      culturalPoints: state.culturalPoints - option.cipCost,
      aiTranslationProgress:
      (state.aiTranslationProgress + option.aiDelta).clamp(0.0, 1.0),
      globalThreat:
      (state.globalThreat + option.threatDelta).clamp(0.0, 1.0),
      clearDilemma: true,
      isPaused: false,
    );
    _pushNews('Keputusan Strategis: ${option.label}', targetId == 'GLOBAL' ? 'Dewan Global' : targetId, const Color(0xFF00E5FF));
  }

  void selectCountryForInspection(String? countryId) {
    if (countryId == null) {
      state = state.copyWith(clearSelectedCountry: true);
    } else {
      state = state.copyWith(selectedCountryId: countryId);
    }
  }

  void setMapColorMode(MapColorMode mode) {
    state = state.copyWith(colorMode: mode);
  }

  /// Menyimpan kampanye sekarang juga (hanya saat sedang bermain).
  /// Satu-satunya pintu autosave: dipakai tick harian, tech tree, dan menu.
  void saveNow() {
    if (state.status != GameStatus.playing) return;
    final unlockedIds = _ref
        .read(techTreeProvider)
        .where((n) => n.isUnlocked)
        .map((n) => n.id)
        .toList();
    CampaignSaveStorage.saveCampaign(
      state: state,
      unlockedTechIds: unlockedIds,
      daysElapsed: daysElapsed,
      infectedMilestones: infectedMilestones,
      fluencyMilestones: fluencyMilestones,
    );
  }

  /// Dipanggil saat pemain meninggalkan layar permainan (tombol Home).
  /// Menghentikan jam simulasi agar hari tidak berjalan di belakang menu.
  void pauseAndSave() {
    _ticker?.cancel();
    _ticker = null;
    if (state.status == GameStatus.playing) {
      state = state.copyWith(isPaused: true);
      saveNow();
    }
  }

  void _startSimulation() {
    _ticker?.cancel();
    _lastTickAt = null;
    final intervalMs = (800 / state.gameSpeed).round();
    _ticker = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (!state.isPaused &&
          state.status == GameStatus.playing &&
          state.activeDilemma == null) {
        _tick();
      }
    });
  }

  /// Warna berita sesuai blok bahasa pesaing.
  Color _blocNewsColor(LinguaFrancaBloc bloc) {
    switch (bloc) {
      case LinguaFrancaBloc.anglophone:
        return const Color(0xFF29B6F6);
      case LinguaFrancaBloc.sinophone:
        return const Color(0xFFEF5350);
      case LinguaFrancaBloc.hispanophone:
        return const Color(0xFFFFB300);
      case LinguaFrancaBloc.francophone:
        return const Color(0xFF5C6BC0);
      case LinguaFrancaBloc.arabophone:
        return const Color(0xFF26A69A);
      case LinguaFrancaBloc.russophone:
        return const Color(0xFFAB47BC);
      case LinguaFrancaBloc.indigenous:
        return const Color(0xFF66BB6A);
    }
  }

  void _tick() {
    daysElapsed++;
    final diff = DifficultyProfile.of(state.difficulty);

    final unlockedTechs =
    _ref.read(techTreeProvider).where((n) => n.isUnlocked).toList();
    final unlockedIds = unlockedTechs.map((t) => t.id).toSet();

    double opennessBuff = 0.0;
    double prideReductionBuff = 0.0;
    double crossBorderBuff = 0.0;
    double fluencyBuff = 0.0;
    double retentionBuff = 0.0;
    double aiSlowdownBuff = 0.0;

    for (final t in unlockedTechs) {
      opennessBuff += t.opennessBoost;
      prideReductionBuff += t.prideReduction;
      crossBorderBuff += t.crossBorderBoost;
      fluencyBuff += t.fluencyBoost;
      retentionBuff += t.retentionBoost;
      aiSlowdownBuff += t.aiSlowdownRate;
    }

    final hasEastAsiaWonder = state.macroWonders
        .any((w) => w.macroRegion == 'Asia Timur' && w.isBuilt);
    final hasWestEuropeWonder = state.macroWonders
        .any((w) => w.macroRegion == 'Eropa Barat & Utara' && w.isBuilt);

    final canPenetrateFirewall =
        unlockedIds.contains('vec_fansub_network') || hasEastAsiaWonder;
    final hasTier1Tech = unlockedIds.contains('inst_academic_journals') ||
        unlockedIds.contains('inst_code_llm_corpus') ||
        state.doctrine == LanguageDoctrine.technocratic;

    final viralityNorm = (state.globalVirality / 100.0).clamp(0.05, 1.0);
    final prestigeNorm = (state.globalPrestige / 100.0).clamp(0.02, 1.0);
    final doc = DoctrineBalance.of(state.doctrine);
    final tier1Gate = diff.tier1PrestigeGate + doc.tier1GateBonus;
    final hasUnTreaty = unlockedIds.contains('inst_un_treaty');
    final dominanceNorm = (state.globalDominance / 100.0).clamp(0.0, 1.0);
    final driftNorm = (state.globalDriftRisk / 100.0).clamp(0.0, 1.0);

    final Map<String, int> incomingLearners = {};
    final List<TransmissionArc> newArcs = [];
    final now = DateTime.now();

    // Deteksi jeda (manual, dilema, tech tree): celah antar-tick jauh lebih
    // panjang dari interval normal. Waktu jeda tidak boleh menghabiskan umur
    // gelembung.
    Duration pauseShift = Duration.zero;
    final last = _lastTickAt;
    if (last != null) {
      final expected =
      Duration(milliseconds: (800 / state.gameSpeed).round());
      final gap = now.difference(last);
      if (gap > expected * 2 + const Duration(milliseconds: 400)) {
        pauseShift = gap - expected;
      }
    }
    _lastTickAt = now;

    // ── BAHASA PESAING YANG HIDUP ──────────────────────────────────────────
    // Tiap blok bahasa berkembang, menyebar, dan menyerang secara mandiri.
    int counterAttacksToday = state.rivalCounterAttacksFaced;
    final RivalWorld rivalWorld0 =
        state.rivals ?? RivalWorld.initial(state.countries);
    final RivalStepResult rivalRes = rivalWorld0.step(
      countries: state.countries,
      diff: diff,
      globalThreat: state.globalThreat,
      day: daysElapsed,
      rng: _rng,
      playerHegemony: state.globalHegemonyProgress,
      playerBaseIds: state.playerBaseIds,
    );

    // Kerusakan tiap negara korban operasi balasan hari ini.
    final Map<String, int> rivalDamageByCountry = {};
    bool baseHit = false; // pusat/sayap pemain terkena serangan hari ini
    for (final op in rivalRes.operations) {
      final from = state.countries.firstWhere(
            (c) => c.id == op.fromCountryId,
        orElse: () => state.countries.first,
      );
      final to = state.countries.firstWhere(
            (c) => c.id == op.toCountryId,
        orElse: () => state.countries.first,
      );
      counterAttacksToday++;
      if (state.playerBaseIds.contains(to.id)) baseHit = true;
      rivalDamageByCountry[to.id] =
          (rivalDamageByCountry[to.id] ?? 0) + op.damage;
      newArcs.add(
        TransmissionArc(
          fromCountryId: from.id,
          toCountryId: to.id,
          fromLat: from.labelCoord[0],
          fromLon: from.labelCoord[1],
          toLat: to.labelCoord[0],
          toLon: to.labelCoord[1],
          routeType: RouteType.air,
          isRivalCounter: true,
          rivalColor: _blocNewsColor(op.bloc),
          createdAt: now,
        ),
      );
    }

    // Ekspansi biasa blok pesaing: digambar sebagai panah berwarna blok,
    // dengan kendaraan sesuai jalur (darat/laut/udara).
    for (final ex in rivalRes.expansions) {
      final from = state.countries.firstWhere(
            (c) => c.id == ex.fromCountryId,
        orElse: () => state.countries.first,
      );
      final to = state.countries.firstWhere(
            (c) => c.id == ex.toCountryId,
        orElse: () => state.countries.first,
      );
      final routeType = ex.route == RivalRoute.sea
          ? RouteType.sea
          : (ex.route == RivalRoute.air ? RouteType.air : RouteType.land);
      newArcs.add(
        TransmissionArc(
          fromCountryId: from.id,
          toCountryId: to.id,
          fromLat: from.labelCoord[0],
          fromLon: from.labelCoord[1],
          toLat: to.labelCoord[0],
          toLon: to.labelCoord[1],
          routeType: routeType,
          rivalColor: _blocNewsColor(ex.bloc),
          createdAt: now,
        ),
      );
      // Beri tahu pemain hanya bila pesaing masuk ke negara yang sudah
      // ada penutur bahasa pemain (agar berita tidak membanjir).
      if (to.totalSpeakers > 0) {
        final rivalName =
            rivalRes.world.languages[ex.bloc]?.name ?? ex.bloc.label;
        _pushNews(
          '$rivalName merambah ${to.name} - pesaing langsung ${state.languageName}!',
          to.name,
          _blocNewsColor(ex.bloc),
        );
      }
    }

    for (final n in rivalRes.news) {
      _pushNews(n.text, n.countryName, _blocNewsColor(n.bloc));
    }

    final minAdoptionToSpread = diff.minAdoptionToSpread;

    for (final source in state.countries) {
      if (source.adoptionRatio > minAdoptionToSpread &&
          !source.isBorderClosed &&
          source.activeCrisis != RegionalCrisis.algorithmCensorship) {
        final eurasiaLandBoost = (source.hasCulturalWonder &&
            source.macroRegion == 'Eropa Timur & Eurasia')
            ? 1.45
            : 1.0;

        double spreadChance =
            (0.008 + viralityNorm * 0.038 + crossBorderBuff * 0.02) *
                (0.15 + source.adoptionRatio) *
                eurasiaLandBoost *
                diff.spreadMult *
                _playerBaseSpreadMult(source.id);

        for (final neighborId in source.neighbors) {
          final target = state.countries.firstWhere(
                (c) => c.id == neighborId,
            orElse: () => source,
          );
          if (target.id == source.id || target.isBorderClosed) continue;
          if (target.hasDigitalFirewall && !canPenetrateFirewall) continue;
          final targetHasTier1Access = hasTier1Tech ||
              (hasWestEuropeWonder &&
                  target.macroRegion == 'Eropa Barat & Utara');
          if (target.isTier1Economy &&
              !targetHasTier1Access &&
              state.globalPrestige < tier1Gate) {
            continue;
          }

          if (_rng.nextDouble() < spreadChance) {
            final transfer = max(120, (source.totalSpeakers * 0.0004).round());
            incomingLearners[target.id] =
                (incomingLearners[target.id] ?? 0) + transfer;

            if (target.totalSpeakers == 0 &&
                (incomingLearners[target.id] ?? 0) >= 120) {
              newArcs.add(
                TransmissionArc(
                  fromCountryId: source.id,
                  toCountryId: target.id,
                  fromLat: source.labelCoord[0],
                  fromLon: source.labelCoord[1],
                  toLat: target.labelCoord[0],
                  toLon: target.labelCoord[1],
                  routeType: RouteType.land,
                  createdAt: now,
                ),
              );
              _pushNews(
                'Jalur kereta/darat membawa penutur ${state.languageName} masuk ke ${target.name}!',
                target.name,
                const Color(0xFF00E5FF),
              );
            }
          }
        }

        if (source.hasMajorSeaport &&
            source.adoptionRatio > 0.09 &&
            _rng.nextDouble() <
                (0.007 + viralityNorm * 0.022) *
                    _playerBaseSpreadMult(source.id) *
                    doc.seaSpreadMult) {
          final seaports = state.countries
              .where((c) =>
          c.hasMajorSeaport && c.id != source.id && !c.isBorderClosed)
              .toList();
          if (seaports.isNotEmpty) {
            final dest = seaports[_rng.nextInt(seaports.length)];
            final destTier1Access = hasTier1Tech ||
                (hasWestEuropeWonder &&
                    dest.macroRegion == 'Eropa Barat & Utara');
            if ((!dest.hasDigitalFirewall || canPenetrateFirewall) &&
                (!dest.isTier1Economy || destTier1Access)) {
              incomingLearners[dest.id] = (incomingLearners[dest.id] ?? 0) + 250;
              if (dest.totalSpeakers == 0) {
                newArcs.add(
                  TransmissionArc(
                    fromCountryId: source.id,
                    toCountryId: dest.id,
                    fromLat: source.labelCoord[0],
                    fromLon: source.labelCoord[1],
                    toLat: dest.labelCoord[0],
                    toLon: dest.labelCoord[1],
                    routeType: RouteType.sea,
                    createdAt: now,
                  ),
                );
              }
            }
          }
        }

        if (source.hasMajorAirport &&
            source.adoptionRatio > 0.14 &&
            state.globalPrestige >= 18.0 &&
            _rng.nextDouble() <
                (0.006 + viralityNorm * 0.022) *
                    _playerBaseSpreadMult(source.id)) {
          final airports = state.countries
              .where((c) =>
          c.hasMajorAirport && c.id != source.id && !c.isBorderClosed)
              .toList();
          if (airports.isNotEmpty) {
            final dest = airports[_rng.nextInt(airports.length)];
            final destTier1Access = hasTier1Tech ||
                (hasWestEuropeWonder &&
                    dest.macroRegion == 'Eropa Barat & Utara');
            if ((!dest.hasDigitalFirewall || canPenetrateFirewall) &&
                (!dest.isTier1Economy || destTier1Access)) {
              incomingLearners[dest.id] = (incomingLearners[dest.id] ?? 0) + 300;
              if (dest.totalSpeakers == 0) {
                newArcs.add(
                  TransmissionArc(
                    fromCountryId: source.id,
                    toCountryId: dest.id,
                    fromLat: source.labelCoord[0],
                    fromLon: source.labelCoord[1],
                    toLat: dest.labelCoord[0],
                    toLon: dest.labelCoord[1],
                    routeType: RouteType.air,
                    createdAt: now,
                  ),
                );
                _pushNews(
                  'Penerbangan internasional membawa penutur ${state.languageName} ke ${dest.name}!',
                  dest.name,
                  Colors.amberAccent,
                );
              }
            }
          }
        }
      }
    }

    final List<Country> updatedCountries = [];
    int milestoneCIP = 0;
    double prestigeDeltaToday = 0.0;
    DilemmaEvent? thresholdDilemma;

    final decayDifficultyMult = diff.decayMult;
    final growthDifficultyMult = diff.growthMult;

    for (final country in state.countries) {
      final previousTotalSpeakers = country.totalSpeakers;
      final externalSeed =
      country.isBorderClosed ? 0 : (incomingLearners[country.id] ?? 0);
      int currentPassive = country.passiveLearners + externalSeed;
      int currentFluent = country.fluentSpeakers;
      int currentNative = country.nativeSpeakers;
      double currentDrift = country.dialectDrift;
      double currentPride = country.linguisticPride;
      double currentUnderground = country.undergroundResistance;
      bool isCoerced = country.isCoerced;
      bool borderClosed = country.isBorderClosed;
      int stage = country.resistanceStage;
      RegionalCrisis crisis = country.activeCrisis;
      int crisisDays = country.crisisDaysRemaining;
      int campaignDays = country.activeCampaignDays;
      String? campaignName = country.activeCampaignName;
      int coerceCd = max(0, country.coercionCooldown - 1);

      // Kurangi penutur jika terkena operasi balasan blok bahasa pesaing
      final rivalHit = rivalDamageByCountry[country.id];
      if (rivalHit != null) {
        currentPassive = max(0, currentPassive - rivalHit);
        if (diff.rivalFluentLoss > 0 && !doc.protectsFluent) {
          currentFluent =
              (currentFluent * (1.0 - diff.rivalFluentLoss)).round();
        }
      }

      // PENGIKISAN HARIAN: bahasa-bahasa pesaing yang mengakar di negara ini
      // terus menggerus penutur bahasa pemain. Pemula paling rentan; penutur
      // fasih ikut terkikis hanya jika pesaing lebih kuat darinya.
      final rivalPressure = rivalRes.world.pressureOn(country.id) *
          _playerBaseDefenseMult(country.id);
      if (rivalPressure > 0.0 && (currentPassive > 0 || currentFluent > 0)) {
        final erodedPassive =
        (currentPassive * 0.0035 * rivalPressure * diff.decayMult).round();
        currentPassive = max(0, currentPassive - erodedPassive);

        if (!doc.protectsFluent &&
            rivalPressure > country.deepFluencyRatio * 1.5) {
          final erodedFluent =
          (currentFluent * 0.0006 * rivalPressure * diff.decayMult).round();
          currentFluent = max(0, currentFluent - erodedFluent);
        }
      }

      if (campaignDays > 0) {
        campaignDays--;
        if (campaignName == 'Ekspedisi Media') {
          if (!borderClosed) {
            final rawCap = country.calculateAdoptionCeiling(
              state.globalPrestige,
              hasTier1Tech,
              difficulty: state.difficulty,
            );
            final cap = hasUnTreaty ? 1.0 : rawCap;
            final room = max(
              0,
              (country.totalPopulation * cap).round() -
                  (currentPassive + currentFluent + currentNative),
            );
            currentPassive += min(
              room,
              max(1500, (country.totalPopulation * 0.0003).round()),
            );
          }
        } else if (campaignName == 'Sertifikasi Baku') {
          final promoted =
          min(currentPassive, max(800, (currentPassive * 0.03).round()));
          currentPassive -= promoted;
          currentFluent += promoted;
          currentDrift = (currentDrift - 0.015).clamp(0.0, 1.0);
        } else if (campaignName == 'Diplomasi Parlemen') {
          currentPride = (currentPride - 0.004).clamp(0.05, 1.0);
          currentUnderground = (currentUnderground - 0.008).clamp(0.0, 1.0);
        }
        if (campaignDays == 0) {
          campaignName = null;
        }
      }

      if (crisis != RegionalCrisis.none) {
        crisisDays--;
        if (crisisDays <= 0) {
          crisis = RegionalCrisis.none;
          crisisDays = 0;
        }
      }

      if (isCoerced) {
        final resistRise = 0.0065 *
            (0.6 + currentPride) *
            (0.6 + country.socialCohesion) *
            diff.coercionRiseMult;
        currentUnderground = (currentUnderground + resistRise).clamp(0.0, 1.0);

        if (currentUnderground >= 1.0) {
          isCoerced = false;
          currentUnderground = 0.45;
          currentPassive = (currentPassive * 0.45).round();
          currentFluent = (currentFluent * 0.65).round();
          crisis = RegionalCrisis.undergroundRevolt;
          crisisDays = 45;
          borderClosed = true;
          coerceCd = 40; // setelah pemberontakan, dekrit tidak bisa langsung dipasang lagi
          prestigeDeltaToday -= 4.0;
        }
      } else if (currentUnderground > 0) {
        currentUnderground = (currentUnderground - 0.003).clamp(0.0, 1.0);
      }

      if ((currentPassive + currentFluent) >= 25000 &&
          !infectedMilestones.contains(country.id)) {
        infectedMilestones.add(country.id);
        milestoneCIP += 1;
        prestigeDeltaToday += 0.35;
      }
      if (country.deepFluencyRatio >= 0.15 &&
          !fluencyMilestones.contains(country.id)) {
        fluencyMilestones.add(country.id);
        milestoneCIP += 2;
        prestigeDeltaToday += 1.0;
      }

      if (currentPassive > 0 || currentFluent > 0 || currentNative > 0) {
        final stage1Trigger = diff.stage1Trigger;
        final stage2Trigger = diff.stage2Trigger;
        final stage3Trigger = diff.stage3Trigger;

        if (stage == 0 && country.adoptionRatio >= stage1Trigger) {
          stage = 1;
          if (!diff.stage1OnlyIfProud || country.linguisticPride > 0.70) {
            currentPride =
                (currentPride + diff.stage1PrideBump).clamp(0.10, 0.98);
            _pushNews(
              'REAKSI PARLEMEN: Politisi ${country.name} menyerukan pembatasan istilah asing ${state.languageName}!',
              country.name,
              Colors.orangeAccent,
            );
          }
        } else if (stage == 1 && country.adoptionRatio >= stage2Trigger) {
          stage = 2;
          if (diff.stage2Penalty) {
            final lostLearners =
            (currentPassive * diff.stage2LostFraction).round();
            currentPassive = max(0, currentPassive - lostLearners);
            if (crisis == RegionalCrisis.none) {
              crisis = country.hasDigitalFirewall
                  ? RegionalCrisis.algorithmCensorship
                  : RegionalCrisis.superpowerPressure;
              crisisDays = diff.crisisDays;
            }
            _pushNews(
              'UU KUOTA BAHASA: Pemerintah ${country.name} memajaki media ${state.languageName} & menyubsidi bahasa nasional!',
              country.name,
              Colors.redAccent,
            );
          }
        } else if (stage == 2 && country.deepFluencyRatio >= stage3Trigger) {
          stage = 3;
          if (thresholdDilemma == null && state.activeDilemma == null) {
            thresholdDilemma = DilemmaEvent(
              id: 'last_stand_${country.id}',
              title:
              'DARURAT IDENTITAS NASIONAL DI ${country.name.toUpperCase()}',
              description:
              'Lebih dari ${(stage3Trigger * 100).round()}% warga ${country.name} kini fasih berbahasa ${state.languageName}. Kaum puris menuntut referendum nasional!',
              targetCountryId: country.id,
              options: [
                DilemmaOption(
                  label: 'Tawarkan Piagam Dwibahasa Resmi (6 CIP)',
                  effectSummary:
                  'Meredam kemarahan di ${country.name} (-20% Purisme, +20% Konversi Fasih)',
                  cipCost: 6,
                  opennessDelta: 0.15,
                  prideDelta: -0.20,
                  threatDelta: -0.05,
                ),
                const DilemmaOption(
                  label: 'Paksakan Dominasi Tunggal Tanpa Kompromi',
                  effectSummary:
                  'Gratis, namun memicu Boikot Nasionalis & +12% Ancaman Dunia',
                  cipCost: 0,
                  prideDelta: 0.15,
                  threatDelta: 0.12,
                ),
              ],
            );
          }
        }

        final distance = LinguisticMatrix.calculateDistance(
          state.playerFamily,
          country.nativeFamily,
        );

        final effOpenness =
        (country.culturalOpenness + opennessBuff).clamp(0.05, 2.0);
        final effPride =
        (currentPride - prideReductionBuff).clamp(0.08, 0.98);

        final rawCeiling = country.calculateAdoptionCeiling(
          state.globalPrestige,
          hasTier1Tech,
          difficulty: state.difficulty,
        );
        // Protokol Tunggal PBB: atap 100% (kecuali negara sedang embargo).
        final ceiling =
        (hasUnTreaty && !borderClosed) ? 1.0 : rawCeiling;

        final ceilingRoom =
        ((ceiling - country.adoptionRatio) / ceiling).clamp(0.0, 1.0);

        double crisisGrowthPenalty = 1.0;
        if (crisis == RegionalCrisis.algorithmCensorship ||
            crisis == RegionalCrisis.undergroundRevolt) {
          crisisGrowthPenalty = 0.12;
        } else if (crisis == RegionalCrisis.nationalistBoycott) {
          crisisGrowthPenalty = 0.25;
        }

        final embargoPenalty = borderClosed ? 0.12 : 1.0;
        final subSaharaWonderBoost = (country.hasCulturalWonder &&
            country.macroRegion == 'Afrika Sub-Sahara')
            ? 2.0
            : 1.0;

        final viralityFactor = 0.4 + (viralityNorm * 1.6);
        double doctrineGrowth = 1.0;
        if (country.adoptionRatio < doc.earlyGrowthBelow) {
          doctrineGrowth *= doc.earlyGrowthMult;
        }
        if (country.digitalIndex < doc.lowDigitalBelow) {
          doctrineGrowth *= doc.lowDigitalGrowthMult;
        }
        final growthRate =
            ((effOpenness * 0.0065 * viralityFactor * growthDifficultyMult * subSaharaWonderBoost * doctrineGrowth) /
                (distance * (1.0 + effPride * 1.5))) *
                ceilingRoom *
                crisisGrowthPenalty *
                embargoPenalty;

        final activePropagators = (currentPassive * 0.35) +
            (currentFluent * 1.5) +
            (currentNative * 2.2);
        final rawNewPassive = (activePropagators * growthRate).round();

        double decayRate = 0.008 *
            decayDifficultyMult *
            effPride *
            (1.0 - (prestigeNorm * 0.45) - (retentionBuff * 0.45))
                .clamp(0.12, 1.0);
        if (country.hasCulturalWonder &&
            country.macroRegion == 'Asia Tenggara & Oseania') {
          decayRate *= 0.15;
        }
        if (country.hasCulturalWonder &&
            country.macroRegion == 'Timur Tengah & Afrika Utara' &&
            crisis == RegionalCrisis.nationalistBoycott) {
          crisis = RegionalCrisis.none;
          crisisDays = 0;
        }
        if (crisis == RegionalCrisis.nationalistBoycott ||
            crisis == RegionalCrisis.superpowerPressure ||
            crisis == RegionalCrisis.undergroundRevolt) {
          decayRate *= 2.6;
        }

        final decayedPassive = (currentPassive * decayRate).round();
        if (country.fluencyProportion < doc.lowFluencyBelow) {
          decayRate *= doc.passiveDecayMult;
        }
        final decayedFluent = (!doc.protectsFluent &&
            (crisis == RegionalCrisis.nationalistBoycott ||
                crisis == RegionalCrisis.undergroundRevolt))
            ? (currentFluent * diff.crisisFluentDecay).round()
            : 0;

        final southAsiaFluencyBoost = (country.hasCulturalWonder &&
            country.macroRegion == 'Asia Selatan & Tengah')
            ? 1.75
            : 1.0;

        final coercionBoost = isCoerced ? 2.4 : 1.0;
        final toFluentRate = ((0.0007 + fluencyBuff * 0.003) *
            effOpenness *
            coercionBoost *
            southAsiaFluencyBoost *
            (0.3 + prestigeNorm * 1.2)) /
            (distance * (0.9 + effPride));
        final promotedFluent = min(
          currentPassive,
          (currentPassive * toFluentRate).round(),
        );

        final americasNativeBoost = (country.hasCulturalWonder &&
            country.macroRegion == 'Benua Amerika')
            ? 1.85
            : 1.0;

        final toNativeRate = (0.0001 + (dominanceNorm * 0.0038)) *
            (isCoerced ? 4.2 : 1.0) *
            americasNativeBoost *
            (1.05 - effPride * 0.6);
        final promotedNative = min(
          currentFluent,
          (currentFluent * toNativeRate).floor(),
        );

        final maxAllowedSpeakers = (country.totalPopulation * ceiling).round();
        final currentTotal = currentPassive + currentFluent + currentNative;
        final roomUnderCeiling = max(0, maxAllowedSpeakers - currentTotal);
        final netNewPassive = min(rawNewPassive, roomUnderCeiling);

        currentPassive =
            (currentPassive + netNewPassive - decayedPassive - promotedFluent)
                .clamp(0, country.totalPopulation);
        currentFluent =
            (currentFluent + promotedFluent - decayedFluent - promotedNative)
                .clamp(0, country.totalPopulation);
        currentNative = (currentNative + promotedNative)
            .clamp(0, country.totalPopulation);

        if (state.doctrine != LanguageDoctrine.sacredLiturgical &&
            country.adoptionRatio > 0.04 &&
            (country.fluencyProportion < 0.35 ||
                crisis == RegionalCrisis.wildCreolization)) {
          final subSaharaDriftDamp = (country.hasCulturalWonder &&
              country.macroRegion == 'Afrika Sub-Sahara')
              ? 0.35
              : 1.0;
          final driftStep = 0.0008 *
              subSaharaDriftDamp *
              (distance / 2.0) *
              (0.4 + driftNorm * 2.2) *
              (2.0 - country.socialCohesion) *
              (crisis == RegionalCrisis.wildCreolization ? 3.0 : 1.0);
          currentDrift = (currentDrift + driftStep).clamp(0.0, 1.0);

          if (currentDrift >= 1.0) {
            currentPassive = (currentPassive * 0.50).round();
            currentFluent = (currentFluent * 0.75).round();
            currentDrift = 0.35;
            prestigeDeltaToday -= 2.0;
            _pushNews(
              'MUTASI KREOL: Bahasa di ${country.name} pecah menjadi dialek kreol terpisah!',
              country.name,
              Colors.purpleAccent,
            );
          }
        } else {
          currentDrift = (currentDrift - 0.0008).clamp(0.0, 1.0);
        }
      }

      final newTotalSpeakers = currentPassive + currentFluent + currentNative;
      final deltaToday = newTotalSpeakers - previousTotalSpeakers;

      updatedCountries.add(
        country.copyWith(
          passiveLearners: currentPassive,
          fluentSpeakers: currentFluent,
          nativeSpeakers: currentNative,
          netDailyChange: deltaToday,
          linguisticPride: currentPride,
          dialectDrift: currentDrift,
          isBorderClosed: borderClosed,
          resistanceStage: stage,
          isCoerced: isCoerced,
          undergroundResistance: currentUnderground,
          activeCrisis: crisis,
          crisisDaysRemaining: crisisDays,
          activeCampaignName: campaignName,
          clearCampaignName: campaignName == null,
          activeCampaignDays: campaignDays,
          coercionCooldown: coerceCd,
        ),
      );
    }

    // Selaraskan `rivalDominance` tiap negara dengan pengaruh bahasa pesaing
    // yang sebenarnya, sehingga atap adopsi ikut bereaksi.
    final syncedCountries =
    rivalRes.world.syncRivalDominance(updatedCountries);
    updatedCountries
      ..clear()
      ..addAll(syncedCountries);

    final totalPop =
    updatedCountries.fold(0, (sum, c) => sum + c.totalPopulation);
    final totalDeep = updatedCountries.fold(
      0,
          (sum, c) => sum + c.fluentSpeakers + c.nativeSpeakers,
    );
    final totalAll =
    updatedCountries.fold(0, (sum, c) => sum + c.totalSpeakers);
    final deepRatio = totalPop == 0 ? 0.0 : totalDeep / totalPop;
    final expRatio = totalPop == 0 ? 0.0 : totalAll / totalPop;
    final currentCoercedCount =
        updatedCountries.where((c) => c.isCoerced).length;

    bool councilUnlocked = state.isCouncilUnlocked;
    final highFluencyCountries =
        updatedCountries.where((c) => c.deepFluencyRatio >= 0.25).length;

    if (!councilUnlocked && (expRatio >= 0.12 || highFluencyCountries >= 3)) {
      councilUnlocked = true;
      _pushNews('Kursi Dewan Politik terbuka di PBB!', 'Majelis PBB', Colors.amberAccent);
    }

    CouncilResolution? currentResolution = state.activeResolution;
    int bonusCIPFromCouncil = 0;
    double aiDeltaFromCouncil = 0.0;

    if (councilUnlocked) {
      if (currentResolution == null && daysElapsed % diff.councilInterval == 0) {
        currentResolution = _generateCouncilResolution();
      } else if (currentResolution != null) {
        final nextDays = currentResolution.daysUntilVote - 1;
        if (nextDays <= 0) {
          final allyVotes = updatedCountries
              .where((c) =>
          c.getCouncilStance(state.globalThreat) == CouncilStance.ally)
              .length;
          final hostileVotes = updatedCountries
              .where((c) =>
          c.getCouncilStance(state.globalThreat) ==
              CouncilStance.hostile)
              .length;

          if (allyVotes >= hostileVotes * diff.voteFactor) {
            bonusCIPFromCouncil += diff.councilRewardCIP;
            prestigeDeltaToday += 6.0;
            aiDeltaFromCouncil -= 0.06;
            if (currentResolution.id == 'res_digital_charter') {
              for (int i = 0; i < updatedCountries.length; i++) {
                if (updatedCountries[i].isBorderClosed) {
                  updatedCountries[i] =
                      updatedCountries[i].copyWith(isBorderClosed: false);
                }
              }
            }
          } else {
            prestigeDeltaToday -= diff.councilFailPrestige;
            aiDeltaFromCouncil += 0.06;
            for (int i = 0; i < updatedCountries.length; i++) {
              final c = updatedCountries[i];
              if (c.getCouncilStance(state.globalThreat) ==
                  CouncilStance.hostile) {
                updatedCountries[i] = c.copyWith(
                  passiveLearners: (c.passiveLearners * (1.0 - diff.sanctionLoss)).round(),
                );
              }
            }
            _pushNews(
              'KEKALAHAN SUARA DEWAN ($allyVotes vs $hostileVotes): Blok lawan menjatuhkan sanksi atas ${state.languageName}! (-${(diff.sanctionLoss * 100).round()}% Pemula di negara oposisi, +6% AI)',
              'Dewan PBB',
              Colors.redAccent,
            );
          }
          currentResolution = null;
        } else {
          currentResolution =
              currentResolution.copyWith(daysUntilVote: nextDays);
        }
      }
    }

    // Krisis acak: tekanan dari segala arah (frekuensi tergantung kesulitan)
    if (daysElapsed >= diff.graceDays &&
        diff.randomCrisisChance > 0 &&
        _rng.nextDouble() < diff.randomCrisisChance) {
      final concurrent = updatedCountries.where((c) => c.hasCrisis).length;
      if (concurrent < diff.maxRandomCrises) {
        final candidates = updatedCountries
            .where((c) => c.adoptionRatio >= 0.05 && !c.hasCrisis)
            .toList();
        if (candidates.isNotEmpty) {
          final victim = candidates[_rng.nextInt(candidates.length)];
          final idx = updatedCountries.indexWhere((c) => c.id == victim.id);
          final options = <RegionalCrisis>[
            RegionalCrisis.nationalistBoycott,
            RegionalCrisis.superpowerPressure,
            if (state.doctrine != LanguageDoctrine.sacredLiturgical)
              RegionalCrisis.wildCreolization,
            if (victim.digitalIndex >= 0.70) RegionalCrisis.algorithmCensorship,
          ];
          final picked = options[_rng.nextInt(options.length)];
          updatedCountries[idx] = victim.copyWith(
            activeCrisis: picked,
            crisisDaysRemaining: diff.crisisDays,
          );
          _pushNews(
            '${picked.title.toUpperCase()} meletus di ${victim.name}!',
            victim.name,
            Colors.redAccent,
          );
        }
      }
    }

    final activeCrisesCount = updatedCountries.where((c) => c.hasCrisis).length;
    if (activeCrisesCount > 2 && daysElapsed % 5 == 0) {
      prestigeDeltaToday -=
      (activeCrisesCount * 0.15 * diff.crisisPrestigeDrain);
    } else if (daysElapsed % 15 == 0 && deepRatio > 0.02) {
      prestigeDeltaToday += 0.25;
    }

    final nextPrestige =
    (state.globalPrestige + prestigeDeltaToday).clamp(1.0, 100.0);
    final threatRise = ((expRatio * 0.0003) +
        (dominanceNorm * 0.00035) +
        (currentCoercedCount * 0.0005)) *
        diff.threatMult *
        doc.threatRiseMult;
    final updatedThreat = (state.globalThreat + threatRise).clamp(0.0, 1.0);

    final diffMult = diff.aiSpeedMult;
    final aiStep = 0.00024 *
        diffMult *
        (1.0 + updatedThreat * 0.75) *
        (1.0 - (aiSlowdownBuff * 0.65)).clamp(0.18, 1.0) *
        doc.aiSpeedMult;
    final nextAiProgress =
    (state.aiTranslationProgress + aiStep + aiDeltaFromCouncil)
        .clamp(0.0, 1.0);

    final validBubbles = _spawnContextBubbles(
      current: state.activeBubbles
          .map((b) => pauseShift == Duration.zero ? b : b.shifted(pauseShift))
          .where((b) => b.expiresAt.isAfter(now))
          .toList(),
      before: state.countries,
      after: updatedCountries,
      newArcs: newArcs,
      now: now,
      diff: diff,
    );
    final validArcs = [
      ...state.activeArcs
          .where((a) => now.difference(a.createdAt).inMilliseconds < 4000),
      ...newArcs,
    ];

    DilemmaEvent? triggeredDilemma = thresholdDilemma;
    if (triggeredDilemma == null &&
        daysElapsed % diff.dilemmaInterval == 0 &&
        _rng.nextDouble() < diff.dilemmaChance) {
      triggeredDilemma = _generateRandomDilemma();
    }

    GameStatus nextStatus = state.status;
    final capturedP5 = updatedCountries
        .where((c) => c.isSuperpowerHub && c.deepFluencyRatio >= 0.45)
        .length;

    List<HistoricalSnapshot> updatedHistory = state.history;
    if (daysElapsed % 10 == 0) {
      updatedHistory = [
        ...state.history,
        HistoricalSnapshot(
          dayIndex: daysElapsed,
          exposureRatio: expRatio,
          deepFluencyRatio: deepRatio,
          aiProgress: nextAiProgress,
        ),
      ];
      if (updatedHistory.length > 60) {
        updatedHistory = updatedHistory.sublist(updatedHistory.length - 60);
      }
    }

    if (deepRatio >= 0.65 || (capturedP5 >= 4 && deepRatio >= 0.40)) {
      nextStatus = GameStatus.victory;
    } else if (nextAiProgress >= 1.0 || (daysElapsed > 30 && totalAll == 0)) {
      nextStatus = GameStatus.defeat;
    }

    state = state.copyWith(

      countries: updatedCountries,
      rivals: rivalRes.world,
      culturalPoints:
      state.culturalPoints +
          milestoneCIP +
          bonusCIPFromCouncil +
          ((diff.grantEveryDays > 0 && daysElapsed % diff.grantEveryDays == 0)
              ? 1
              : 0),
      currentDate: state.currentDate.add(const Duration(days: 1)),
      aiTranslationProgress: nextAiProgress,
      globalThreat: updatedThreat,
      globalPrestige: nextPrestige,
      isCouncilUnlocked: councilUnlocked,
      activeResolution: currentResolution,
      clearResolution: currentResolution == null,
      activeBubbles: validBubbles,
      activeArcs: validArcs,
      history: updatedHistory,
      activeDilemma: triggeredDilemma,
      isPaused: triggeredDilemma != null ? true : state.isPaused,
      rivalCounterAttacksFaced: counterAttacksToday,
      status: nextStatus,
    );

    // Kampanye berakhir (menang/kalah): hentikan jam & hapus simpanan sekali saja.
    if (nextStatus != GameStatus.playing) {
      _ticker?.cancel();
      _ticker = null;
      CampaignSaveStorage.clearSave();
      return;
    }

    // Pemeliharaan, keruntuhan sayap, dan efek serangan ke pangkalan pemain
    _tickPlayerBases(diff, baseHit);

    // Auto-collect gelembung kuning (bila diaktifkan pemain)
    if (state.autoCollectYellow && state.status == GameStatus.playing) {
      _autoCollectYellowBubbles(diff);
    }

    // Otomatis Simpan setiap 5 hari sekali
    // Otomatis simpan setiap 5 hari sekali
    if (daysElapsed % 5 == 0) saveNow();
    }

  /// Memunculkan gelembung CIP sesuai konteks kejadian di peta.
  ///  - trend         : jangkauan baru, ambang adopsi/fasih, kampanye selesai, tren naik
  ///  - purism        : tahap resistensi naik, boikot/pemberontakan, gejolak koersi, atresi
  ///  - dialectWarning: dialek bergeser (ambang drift), krisis kreolisasi liar
  ///  - rivalBacklash : operasi balasan blok lawan, krisis intervensi asing
  List<MapBubble> _spawnContextBubbles({
    required List<MapBubble> current,
    required List<Country> before,
    required List<Country> after,
    required List<TransmissionArc> newArcs,
    required DateTime now,
    required DifficultyProfile diff,
  }) {
    const maxBubbles = 8;
    final result = List<MapBubble>.from(current);
    final chanceMult = diff.bubbleChanceMult *
        DoctrineBalance.of(state.doctrine).bubbleChanceMult;
    void add(Country c, BubbleType type, int reward) {
      if (result.length >= maxBubbles) return;
      final id = '${type.name}_${c.id}';
      if (result.any((b) => b.id == id)) return;
      result.add(
        MapBubble(
          id: id,
          countryId: c.id,
          lat: c.labelCoord[0] + (_rng.nextDouble() * 4 - 2),
          lon: c.labelCoord[1] + (_rng.nextDouble() * 4 - 2),
          type: type,
          rewardCIP: max(1, (reward * diff.bubbleRewardMult).round()),
          expiresAt: now.add(Duration(seconds: diff.bubbleLifetimeSec)),
        ),
      );
    }

    bool crossed(double a, double b, double t) => a < t && b >= t;

    // 1) Operasi balasan blok lawan -> gelembung di negara korban
    for (final arc in newArcs) {
      if (!arc.isRivalCounter) continue;
      final idx = after.indexWhere((c) => c.id == arc.toCountryId);
      if (idx != -1) add(after[idx], BubbleType.rivalBacklash, 4);
    }

    // 2) Perubahan kondisi per negara (hari ini vs kemarin)
    final n = min(before.length, after.length);
    for (int i = 0; i < n; i++) {
      final p = before[i];
      final c = after[i];
      if (p.id != c.id) continue;

      // --- Rival ---
      if ((c.activeCrisis == RegionalCrisis.superpowerPressure ||
          c.activeCrisis == RegionalCrisis.algorithmCensorship) &&
          c.activeCrisis != p.activeCrisis) {
        add(c, BubbleType.rivalBacklash, 4);
      }

      // --- Purisme / resistensi ---
      final newBoycott = c.activeCrisis == RegionalCrisis.nationalistBoycott &&
          p.activeCrisis != RegionalCrisis.nationalistBoycott;
      final newRevolt = c.activeCrisis == RegionalCrisis.undergroundRevolt &&
          p.activeCrisis != RegionalCrisis.undergroundRevolt;
      if (newBoycott || newRevolt) {
        add(c, BubbleType.purism, 4);
      } else if (c.resistanceStage > p.resistanceStage) {
        add(c, BubbleType.purism, 3);
      } else if (c.isCoerced &&
          crossed(p.undergroundResistance, c.undergroundResistance, 0.6)) {
        add(c, BubbleType.purism, 4);
      }

      // --- Dialek ---
      if (c.totalSpeakers > 0) {
        final bandBefore = (p.dialectDrift * 4).floor();
        final bandAfter = (c.dialectDrift * 4).floor();
        final newCreole = c.activeCrisis == RegionalCrisis.wildCreolization &&
            p.activeCrisis != RegionalCrisis.wildCreolization;
        if (newCreole || (bandAfter > bandBefore && bandAfter >= 1)) {
          add(c, BubbleType.dialectWarning, 3);
        }
      }

      // --- Tren positif ---
      if (p.totalSpeakers == 0 && c.totalSpeakers > 0) {
        add(c, BubbleType.trend, 4); // negara baru terjangkau
      } else if (crossed(p.deepFluencyRatio, c.deepFluencyRatio, 0.15) ||
          crossed(p.deepFluencyRatio, c.deepFluencyRatio, 0.45)) {
        add(c, BubbleType.trend, 5); // ambang penutur fasih
      } else if (crossed(p.adoptionRatio, c.adoptionRatio, 0.10) ||
          crossed(p.adoptionRatio, c.adoptionRatio, 0.25) ||
          crossed(p.adoptionRatio, c.adoptionRatio, 0.50)) {
        add(c, BubbleType.trend, 3); // ambang adopsi
      } else if (p.activeCampaignDays > 0 && c.activeCampaignDays == 0) {
        add(c, BubbleType.trend, 4); // kampanye selesai
      }
    }

    // 3) Gelembung ambient (peluang kecil) agar poin tetap mengalir
    if (_rng.nextDouble() < 0.12 * chanceMult) {
      final growing = after
          .where((c) => c.totalSpeakers > 0 && c.netDailyChange > 0)
          .toList();
      if (growing.isNotEmpty) {
        add(growing[_rng.nextInt(growing.length)], BubbleType.trend, 3);
      }
    }
    if (_rng.nextDouble() < 0.05 * 0.05 * chanceMult) {
      final purist = after
          .where((c) =>
      c.linguisticPride > 0.65 &&
          c.adoptionRatio > 0.05 &&
          c.netDailyChange <= 0)
          .toList();
      if (purist.isNotEmpty) {
        add(purist[_rng.nextInt(purist.length)], BubbleType.purism, 3);
      }
    }
    if (_rng.nextDouble() < 0.05 * diff.bubbleChanceMult) {
      final drifting =
      after.where((c) => c.totalSpeakers > 0 && c.dialectDrift > 0.35).toList();
      if (drifting.isNotEmpty) {
        add(drifting[_rng.nextInt(drifting.length)], BubbleType.dialectWarning, 3);
      }
    }

    return result;
  }

  CouncilResolution _generateCouncilResolution() {
    final dp = DifficultyProfile.of(state.difficulty);
    final lossPct = (dp.sanctionLoss * 100).round();
    final resolutions = [
      CouncilResolution(
        id: 'res_global_curriculum',
        title: 'RESOLUSI STANDARISASI KURIKULUM INTERNASIONAL',
        description:
        'Majelis memungut suara apakah ${state.languageName} layak menerima subsidi pendidikan dunia atau dikenai pembatasan kuota.',
        passEffectText:
        '+${dp.councilRewardCIP} CIP, +6 Prestise & Memperlambat Riset AI Lawan (-6%)',
        failEffectText:
        '-${dp.councilFailPrestige.round()} Prestise Global, -$lossPct% Penutur Pemula di negara Oposisi & Riset AI Lawan +6%',
        daysUntilVote: 35,
      ),
      CouncilResolution(
        id: 'res_digital_charter',
        title: 'TRAKTAT KEDAULATAN ALGORITMA & RUANG SIBER',
        description:
        'Kaukus adidaya mengajukan audit terhadap penyebaran konten ${state.languageName} di jaringan global.',
        passEffectText:
        '+${dp.councilRewardCIP} CIP, +6 Prestise & Membuka Blokade Perbatasan',
        failEffectText:
        '-${dp.councilFailPrestige.round()} Prestise Global, Riset AI +6% & -$lossPct% Penutur Pemula di negara Oposisi',
        daysUntilVote: 35,
      ),
    ];
    return resolutions[_rng.nextInt(resolutions.length)];
  }

  DilemmaEvent _generateRandomDilemma() {
    final dilemmas = [
      DilemmaEvent(
        id: 'dilemma_script_reform',
        title: 'SIDANG ISO: TUNTUTAN STANDARISASI AKSARA DIGITAL',
        description:
        'Konsorsium telekomunikasi dunia menolak mendukung karakter khusus ${state.languageName} kecuali Anda menyederhanakan ortografi.',
        targetCountryId: 'GLOBAL',
        options: const [
          DilemmaOption(
            label: 'Sederhanakan Ortografi (Biaya 6 CIP)',
            effectSummary: '+Keterbukaan Global, -Ancaman Dunia',
            cipCost: 6,
            opennessDelta: 0.08,
            threatDelta: -0.08,
          ),
          DilemmaOption(
            label: 'Pertahankan Kemurnian Aksara Klasik',
            effectSummary: '-Risiko Kreol secara drastis, namun +Ancaman Dunia',
            driftDelta: -0.20,
            threatDelta: 0.08,
          ),
        ],
      ),
      DilemmaEvent(
        id: 'dilemma_ai_dataset',
        title: 'AKUISISI DATA SUARA OLEH RAKSASA SILIKON',
        description:
        'Perusahaan teknologi multinasional menawarkan dana hibah jika diizinkan melatih model AI Translator menggunakan rekaman penutur ${state.languageName}.',
        targetCountryId: 'GLOBAL',
        options: const [
          DilemmaOption(
            label: 'Enkripsi & Tolak Akses Korpus (5 CIP)',
            effectSummary: 'Memundurkan riset AI Translator (-6% AI)',
            cipCost: 5,
            aiDelta: -0.06,
          ),
          DilemmaOption(
            label: 'Terima Hibah Lisensi Komersial (+9 CIP)',
            effectSummary:
            'Dapat +9 CIP instan, tetapi AI Translator maju (+7% AI)',
            cipCost: -9,
            aiDelta: 0.07,
          ),
        ],
      ),
    ];
    return dilemmas[_rng.nextInt(dilemmas.length)];
  }

  void popBubble(String bubbleId) {
    final idx = state.activeBubbles.indexWhere((b) => b.id == bubbleId);
    if (idx == -1) return;
    final bubble = state.activeBubbles[idx];
    final remaining = List<MapBubble>.from(state.activeBubbles)..removeAt(idx);

    final updatedCountries = state.countries.map((c) {
      if (c.id == bubble.countryId) {
        if (bubble.type == BubbleType.purism) {
          return c.copyWith(
            linguisticPride: (c.linguisticPride - 0.05).clamp(0.05, 1.0),
          );
        } else if (bubble.type == BubbleType.dialectWarning) {
          return c.copyWith(
            dialectDrift: (c.dialectDrift - 0.20).clamp(0.0, 1.0),
          );
        }
      }
      return c;
    }).toList();

    state = state.copyWith(
      countries: updatedCountries,
      culturalPoints: state.culturalPoints + bubble.rewardCIP,
      activeBubbles: remaining,
    );
  }

  // ── Pangkalan pemain: pusat (negara asal) + maksimal 3 sayap ────────────

  /// Pengali laju penyebaran dari sebuah negara sumber.
  double _playerBaseSpreadMult(String countryId) {
    double m = 1.0;
    if (countryId == state.playerHubId) {
      m = 1.3;
    } else {
      for (final w in state.playerWings) {
        if (w.countryId == countryId && !w.dormant) m = 1.5;
      }
    }
    if (state.baseDisruptDays > 0) m *= 0.8;
    return m;
  }

  /// Pengali tekanan pesaing di sebuah negara (kecil = lebih terlindungi).
  double _playerBaseDefenseMult(String countryId) {
    if (countryId == state.playerHubId) return 0.4;
    for (final w in state.playerWings) {
      if (w.countryId == countryId && !w.dormant) return 0.65;
    }
    return 1.0;
  }

  int _nextWingCost() {
    final n = state.playerWings.length;
    if (n >= maxPlayerWings) return 0;
    final diff = DifficultyProfile.of(state.difficulty);
    return (playerWingBaseCosts[n] * diff.techCostMult).round();
  }

  /// Teks bantuan saat tombol Sayap diketuk (tanpa diseret).
  String wingButtonHint() {
    final n = state.playerWings.length;
    if (n >= maxPlayerWings) {
      return 'Ketiga slot sayap sudah terpakai. Pertahankan adopsi di atas '
          '${(wingCollapseAdoption * 100).round()}% agar sayap tidak runtuh.';
    }
    return 'TAHAN tombol lalu SERET ke negara sasaran. Biaya sayap ke-${n + 1}: '
        '${_nextWingCost()} CIP. Syarat: adopsi >= '
        '${(wingMinAdoption * 100).round()}%, fasih+asli >= '
        '${(wingMinDeepFluency * 100).round()}%, Prestise >= '
        '${wingMinPrestige.round()}.';
  }

  /// Memeriksa apakah sebuah negara layak jadi lokasi sayap pemain.
  WingCheck checkPlayerWingSite(String countryId) {
    if (state.status != GameStatus.playing) {
      return const WingCheck(false, 'Permainan belum dimulai', 0);
    }
    final n = state.playerWings.length;
    if (n >= maxPlayerWings) {
      return const WingCheck(false, 'Slot sayap penuh', 0);
    }
    final cost = _nextWingCost();
    final idx = state.countries.indexWhere((c) => c.id == countryId);
    if (idx == -1) return WingCheck(false, 'Negara tidak ditemukan', cost);
    final c = state.countries[idx];

    if (state.globalPrestige < wingMinPrestige) {
      return WingCheck(
          false, 'Butuh Prestise Global >= ${wingMinPrestige.round()}', cost);
    }
    if (c.id == state.playerHubId ||
        state.playerWings.any((w) => w.countryId == c.id)) {
      return WingCheck(false, 'Sudah ada pangkalan Anda di sini', cost);
    }
    final hubIdx = state.countries.indexWhere((x) => x.id == state.playerHubId);
    if (hubIdx != -1 &&
        state.countries[hubIdx].macroRegion == c.macroRegion) {
      return WingCheck(
          false, 'Kawasan ${c.macroRegion} sudah dipegang pusat Anda', cost);
    }
    for (final w in state.playerWings) {
      final wi = state.countries.indexWhere((x) => x.id == w.countryId);
      if (wi != -1 && state.countries[wi].macroRegion == c.macroRegion) {
        return WingCheck(
            false, 'Kawasan ${c.macroRegion} sudah punya sayap', cost);
      }
    }
    final cd = state.wingRegionCooldown[c.macroRegion] ?? 0;
    if (cd > 0) {
      return WingCheck(false, 'Kawasan ini baru kehilangan sayap ($cd hari)', cost);
    }
    if (c.isBorderClosed || c.hasCrisis) {
      return WingCheck(false, 'Negara sedang krisis / perbatasan tertutup', cost);
    }
    if (c.adoptionRatio < wingMinAdoption) {
      return WingCheck(
          false,
          'Adopsi ${(c.adoptionRatio * 100).round()}% '
              '(butuh >= ${(wingMinAdoption * 100).round()}%)',
          cost);
    }
    if (c.deepFluencyRatio < wingMinDeepFluency) {
      return WingCheck(
          false,
          'Fasih+asli ${(c.deepFluencyRatio * 100).round()}% '
              '(butuh >= ${(wingMinDeepFluency * 100).round()}%)',
          cost);
    }
    if (state.culturalPoints < cost) {
      return WingCheck(false, 'CIP kurang: butuh $cost', cost);
    }
    return WingCheck(true, 'Lepas untuk mendirikan sayap ($cost CIP)', cost);
  }

  /// Mendirikan sayap pemain di negara sasaran (dipanggil saat tombol dilepas).
  WingCheck foundPlayerWing(String countryId) {
    final check = checkPlayerWingSite(countryId);
    if (!check.ok) return check;
    if (!spendPoints(check.cost)) {
      return WingCheck(false, 'CIP kurang: butuh ${check.cost}', check.cost);
    }
    final diff = DifficultyProfile.of(state.difficulty);
    final country = state.countries.firstWhere((c) => c.id == countryId);

    final updatedCountries = state.countries.map((c) {
      if (c.id != countryId) return c;
      // Harga politik: warga merasa pangkalan asing menancap di tanah mereka.
      return c.copyWith(
        linguisticPride: (c.linguisticPride + 0.08).clamp(0.05, 1.0),
        undergroundResistance: (c.undergroundResistance + 0.05).clamp(0.0, 1.0),
      );
    }).toList();

    final log = List<String>.from(state.chronicleLog)
      ..add('${state.currentDate.toString().split(' ')[0]}: Sayap ekspansi '
          'didirikan di ${country.name}.');

    state = state.copyWith(
      countries: updatedCountries,
      playerWings: [
        ...state.playerWings,
        PlayerWing(countryId: countryId, foundedDay: daysElapsed),
      ],
      globalThreat: (state.globalThreat + diff.wingThreatRise).clamp(0.0, 1.0),
      chronicleLog: log,
    );
    _pushNews(
      'SAYAP EKSPANSI ${state.languageName.toUpperCase()} berdiri di ${country.name}! '
          'Dunia mulai waspada.',
      country.name,
      const Color(0xFF00ADB5),
    );
    return WingCheck(true, 'Sayap berdiri di ${country.name}!', check.cost);
  }

  /// Harian: pemeliharaan, keruntuhan sayap, jeda kawasan, dan efek serangan.
  void _tickPlayerBases(DifficultyProfile diff, bool baseHit) {
    if (state.status != GameStatus.playing) return;

    var disrupt = state.baseDisruptDays;
    if (baseHit) {
      if (disrupt == 0) {
        _pushNews(
          'PANGKALAN DISERANG: pusat/sayap ${state.languageName} jadi sasaran '
              'operasi balasan - penyebaran melemah sementara!',
          'Global',
          const Color(0xFFFF6D00),
        );
      }
      disrupt = 12;
    } else if (disrupt > 0) {
      disrupt--;
    }

    final cooldowns = <String, int>{};
    state.wingRegionCooldown.forEach((k, v) {
      if (v - 1 > 0) cooldowns[k] = v - 1;
    });

    var cip = state.culturalPoints;
    var prestige = state.globalPrestige;
    final log = List<String>.from(state.chronicleLog);
    final kept = <PlayerWing>[];

    for (final w in state.playerWings) {
      final idx = state.countries.indexWhere((c) => c.id == w.countryId);
      final c = idx == -1 ? null : state.countries[idx];
      if (c == null || c.adoptionRatio < wingCollapseAdoption) {
        prestige = (prestige - 4.0).clamp(1.0, 100.0);
        if (c != null) cooldowns[c.macroRegion] = 30;
        final nm = c?.name ?? w.countryId;
        _pushNews(
          'SAYAP RUNTUH: pangkalan ${state.languageName} di $nm hilang '
              'karena penutur anjlok (-4 Prestise).',
          nm,
          Colors.redAccent,
        );
        log.add('${state.currentDate.toString().split(' ')[0]}: Sayap di $nm runtuh.');
        continue;
      }
      var dormant = w.dormant;
      if (daysElapsed % 30 == 0) {
        if (diff.wingUpkeep == 0) {
          dormant = false;
        } else if (cip >= diff.wingUpkeep) {
          cip -= diff.wingUpkeep;
          dormant = false;
        } else {
          dormant = true;
        }
      }
      kept.add(w.copyWith(dormant: dormant));
    }

    state = state.copyWith(
      baseDisruptDays: disrupt,
      wingRegionCooldown: cooldowns,
      playerWings: kept,
      culturalPoints: cip,
      globalPrestige: prestige,
      chronicleLog: log,
    );
  }

  /// Saklar auto-collect gelembung kuning.
  void toggleAutoCollectYellow() {
    state = state.copyWith(autoCollectYellow: !state.autoCollectYellow);
  }

  /// Mengumpulkan semua gelembung kuning (BubbleType.trend) sekaligus.
  /// Hadiah dikali `autoCollectRewardMult` supaya tetap lebih baik bila
  /// pemain mengetuk sendiri. Gelembung lain (merah/ungu/oranye) dibiarkan
  /// karena butuh keputusan pemain.
  void _autoCollectYellowBubbles(DifficultyProfile diff) {
    final yellow =
    state.activeBubbles.where((b) => b.type == BubbleType.trend).toList();
    if (yellow.isEmpty) return;
    int reward = 0;
    for (final b in yellow) {
      reward += max(1, (b.rewardCIP * diff.autoCollectRewardMult).round());
    }
    state = state.copyWith(
      culturalPoints: state.culturalPoints + reward,
      activeBubbles: state.activeBubbles
          .where((b) => b.type != BubbleType.trend)
          .toList(),
    );
  }

  void addCustomNews(String text) {
    _pushNews(text, 'Global', const Color(0xFF00E5FF));
  }

  void _pushNews(String text, String country, Color color) {
    final item = NewsItem(
      title: text,
      countryName: country,
      timestamp: state.currentDate,
      headlineColor: color,
    );
    final list = [item, ...state.newsFeed];
    if (list.length > 15) list.removeLast();
    state = state.copyWith(newsFeed: list);
  }

  /// Menjeda/melanjutkan secara eksplisit (dipakai layar penuh seperti tech tree).
  void setPaused(bool paused) {
    if (state.status != GameStatus.playing) return;
    if (state.isPaused == paused) return;
    state = state.copyWith(isPaused: paused);
  }

  void togglePause() {
    if (state.status == GameStatus.selectingOrigin) return;
    state = state.copyWith(isPaused: !state.isPaused);
  }

  void setSpeed(int speed) {
    state = state.copyWith(gameSpeed: speed, isPaused: false);
    if (state.status == GameStatus.playing) {
      _startSimulation();
    }
  }

  bool spendPoints(int amount) {
    if (state.culturalPoints >= amount) {
      state = state.copyWith(culturalPoints: state.culturalPoints - amount);
      return true;
    }
    return false;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}