import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../map/domain/map_event.dart';
import '../../tech_tree/presentation/tech_tree_controller.dart';
import '../data/campaign_save_storage.dart';
import '../data/initial_countries.dart';
import '../domain/bases.dart';
import '../domain/commonwealth.dart';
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
  final Set<String> triggeredRegionalEvents = {};
  DateTime? _lastTickAt;

  GameController(this._ref)
      : super(
    GameState(
      languageName: 'Neo-Nusantara',
      playerFamily: LanguageFamily.austronesian,
      currentDate: DateTime(1900, 1, 1),
      countries: initialCountries,
      rivals: RivalWorld.initial(initialCountries),
    ),
  );

  void prepareNewGroup({
    required Commonwealth commonwealth,
    required String languageName,
    required LanguageFamily family,
    required LanguageDoctrine doctrine,
    required WritingScript script,
    required PhonologyStyle phonology,
    required String difficulty,
    int playerColorValue = 0xFF00ADB5,
  }) {
    _ticker?.cancel();
    daysElapsed = 0;
    infectedMilestones.clear();
    fluencyMilestones.clear();
    triggeredRegionalEvents.clear();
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
        officialStatus: OfficialLanguageStatus.unrecognized,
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

    int startCIP = diffProfile.startCIP + commonwealth.capital;
    double startThreat = diffProfile.startThreat;
    double startVirality = 10.0 + commonwealth.outreach;
    double startPrestige = 6.0;
    double startCommercial = 8.0;
    double startPedagogy = 8.0 + commonwealth.tuitionBonus;
    double startDominance = 4.0;
    double startDrift = 10.0;

    switch (script) {
      case WritingScript.phonemicAlphabet:
        startVirality += 6.0;
        startCommercial += 4.0;
        startDrift += 4.0;
        break;
      case WritingScript.abugidaSyllabary:
        startVirality += 3.0;
        startPrestige += 4.0;
        startPedagogy += 4.0;
        break;
      case WritingScript.logographic:
        startPrestige += 8.0;
        startPedagogy += 5.0;
        startDrift -= 8.0;
        startVirality -= 2.0;
        break;
    }

    switch (phonology) {
      case PhonologyStyle.analyticIsolating:
        startVirality += 5.0;
        startCommercial += 4.0;
        break;
      case PhonologyStyle.harmonicAgglutinative:
        startPrestige += 5.0;
        startPedagogy += 5.0;
        startDrift -= 5.0;
        break;
      case PhonologyStyle.tonalMelodic:
        startDominance += 6.0;
        startPrestige += 3.0;
        startPedagogy += 3.0;
        break;
    }

    switch (doctrine) {
      case LanguageDoctrine.tradePidgin:
        startVirality += 6.0;
        startCommercial += 12.0;
        startDrift += 10.0;
        break;
      case LanguageDoctrine.sacredLiturgical:
        startPrestige += 8.0;
        startPedagogy += 8.0;
        startDominance += 4.0;
        break;
      case LanguageDoctrine.popSlang:
        startVirality += 14.0;
        startDrift += 14.0;
        break;
      case LanguageDoctrine.technocratic:
        startPrestige += 10.0;
        startCommercial += 6.0;
        startPedagogy += 6.0;
        break;
      case LanguageDoctrine.imperialDecree:
        startCIP += 10;
        startDominance += 16.0;
        startThreat += 0.16;
        break;
    }

    final freshRivals =
    RivalWorld.initial(freshCountries, diff: diffProfile);

    state = GameState(
      commonwealth: commonwealth,
      languageName: languageName,
      playerFamily: family,
      doctrine: doctrine,
      writingScript: script,
      phonologyStyle: phonology,
      playerColorValue: playerColorValue,
      difficulty: difficulty,
      culturalPoints: startCIP,
      globalThreat: startThreat.clamp(0.0, 1.0),
      globalVirality: startVirality.clamp(2.0, 100.0),
      globalPrestige: startPrestige.clamp(1.0, 100.0),
      globalCommercial: startCommercial.clamp(1.0, 100.0),
      globalPedagogy: startPedagogy.clamp(1.0, 100.0),
      globalDominance: startDominance.clamp(0.0, 100.0),
      globalDriftRisk: startDrift.clamp(0.0, 100.0),
      isCouncilUnlocked: false,
      activeResolution: null,
      macroWonders: initialMacroWonders,
      chronicleLog: [
        '1900-01-01: Konsorsium awal $languageName didirikan pada Era Regional (${script.title} • ${phonology.title}).'
      ],
      completedMandates: const [],
      culturalArtifacts: [
        '1900 • Piagam Pendirian & Risalah Fonologi $languageName [${script.badgeGlyph}·${phonology.waveBadge}]',
      ],
      currentDate: DateTime(1900, 1, 1),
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
          title:
          'Pilih wilayah asal. Buka Politik untuk membangun jaringan dan mengejar mandat sesuai konstitusi wilayah.',
          countryName: 'Dewan Strategi',
          timestamp: DateTime(1900, 1, 1),
          headlineColor: Color(playerColorValue),
        ),
      ],
    );
  }

  void loadRestoredGame(
      GameState restoredState,
      List<String> techIds,
      int loadedDays,
      List<String> infM,
      List<String> fluM, [
        List<String> regEvents = const [],
      ]) {
    _ticker?.cancel();
    daysElapsed = loadedDays;
    infectedMilestones
      ..clear()
      ..addAll(infM);
    fluencyMilestones
      ..clear()
      ..addAll(fluM);
    triggeredRegionalEvents
      ..clear()
      ..addAll(regEvents);
    _ref.read(techTreeProvider.notifier).restoreTechTree(techIds);
    _lastTickAt = null;
    state = restoredState;
    if (state.status == GameStatus.playing) {
      _startSimulation();
    }
  }

  void selectOriginCountry(String countryId) {
    if (state.status != GameStatus.selectingOrigin) return;
    _lastTickAt = null;
    infectedMilestones.add(countryId);

    const startPassive = 120;
    const startNative = 0;

    final updatedCountries = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          passiveLearners: startPassive,
          fluentSpeakers: 5,
          nativeSpeakers: startNative,
          netDailyChange: startPassive + 5 + startNative,
          officialStatus: OfficialLanguageStatus.electiveCurriculum,
        );
      }
      return c;
    }).toList();

    final origin = updatedCountries.firstWhere((c) => c.id == countryId);
    final logUpdate = List<String>.from(state.chronicleLog)
      ..add(
          '${state.currentDate.toString().split(' ')[0]}: Markas utama diresmikan di ${origin.name}.');
    final artUpdate = List<String>.from(state.culturalArtifacts)
      ..add(
          '${state.currentDate.year} • Akademi Induk & Kamus Perdana ${origin.name}');

    state = state.copyWith(
      countries: updatedCountries,
      status: GameStatus.playing,
      isPaused: true,
      selectedCountryId: countryId,
      playerHubId: countryId,
      activeBubbles: const [],
      culturalPoints: state.culturalPoints + 4,
      chronicleLog: logUpdate,
      culturalArtifacts: artUpdate,
    );

    _pushNews(
      'Markas utama ${state.languageName} berdiri di ${origin.name}. Kongres perdana menyumbang 4 CIP.',
      origin.name,
      state.playerColor,
    );
    saveNow();
    _startSimulation();
  }

  void applyTechNode(TechNode node) => state = withTechnology(state, node);
  void revertTechNode(TechNode node) => state = withoutTechnology(state, node);

  // The technology dossier previews the same transitions that the simulation commits.
  static GameState withTechnology(GameState state, TechNode node) {
    final mult = DoctrineBalance.of(state.doctrine).techThreatMult;

    final nv = (state.globalVirality + node.viralityPoints)
        .clamp(2.0, 100.0)
        .toDouble();
    final np = (state.globalPrestige + node.prestigeBoost)
        .clamp(1.0, 100.0)
        .toDouble();
    final nc = (state.globalCommercial + node.commercialPoints)
        .clamp(1.0, 100.0)
        .toDouble();
    final nped = (state.globalPedagogy + node.pedagogyPoints)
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
      nc - state.globalCommercial,
      nped - state.globalPedagogy,
      nd - state.globalDominance,
      ndr - state.globalDriftRisk,
      nt - state.globalThreat,
    ];

    return state.copyWith(
      globalVirality: nv,
      globalPrestige: np,
      globalCommercial: nc,
      globalPedagogy: nped,
      globalDominance: nd,
      globalDriftRisk: ndr,
      globalThreat: nt,
      techApplied: {...state.techApplied, node.id: applied},
    );
  }

  static GameState withoutTechnology(GameState state, TechNode node) {
    final applied = state.techApplied[node.id];
    final rest = Map<String, List<double>>.from(state.techApplied)
      ..remove(node.id);

    if (applied != null && applied.length >= 7) {
      return state.copyWith(
        globalVirality:
        (state.globalVirality - applied[0]).clamp(2.0, 100.0).toDouble(),
        globalPrestige:
        (state.globalPrestige - applied[1]).clamp(1.0, 100.0).toDouble(),
        globalCommercial:
        (state.globalCommercial - applied[2]).clamp(1.0, 100.0).toDouble(),
        globalPedagogy:
        (state.globalPedagogy - applied[3]).clamp(1.0, 100.0).toDouble(),
        globalDominance:
        (state.globalDominance - applied[4]).clamp(0.0, 100.0).toDouble(),
        globalDriftRisk:
        (state.globalDriftRisk - applied[5]).clamp(0.0, 100.0).toDouble(),
        globalThreat:
        (state.globalThreat - applied[6]).clamp(0.0, 1.0).toDouble(),
        techApplied: rest,
      );
    }

    final leg = applied ??
        <double>[
          node.viralityPoints,
          node.prestigeBoost,
          node.dominancePoints,
          node.driftDelta,
          node.threatDelta,
        ];
    return state.copyWith(
      globalVirality:
      (state.globalVirality - leg[0]).clamp(2.0, 100.0).toDouble(),
      globalPrestige:
      (state.globalPrestige - leg[1]).clamp(1.0, 100.0).toDouble(),
      globalCommercial: (state.globalCommercial - node.commercialPoints)
          .clamp(1.0, 100.0)
          .toDouble(),
      globalPedagogy: (state.globalPedagogy - node.pedagogyPoints)
          .clamp(1.0, 100.0)
          .toDouble(),
      globalDominance:
      (state.globalDominance - leg[2]).clamp(0.0, 100.0).toDouble(),
      globalDriftRisk:
      (state.globalDriftRisk - leg[3]).clamp(0.0, 100.0).toDouble(),
      globalThreat:
      (state.globalThreat - leg[4]).clamp(0.0, 1.0).toDouble(),
      techApplied: rest,
    );
  }

  void refundPoints(int amount) {
    state = state.copyWith(culturalPoints: state.culturalPoints + amount);
  }

  // ── JANGKAUAN DIPLOMATIK & SISTEM PENINGKATAN TRAKTAT RESMI NEGARA ──────

  /// Memeriksa apakah konsorsium pemain sudah memiliki jalur fisik/diplomatik
  /// (Kereta Darat, Pelabuhan Laut, atau Bandara Udara) untuk menjangkau negara `c`.
  /// Mengembalikan `null` jika terjangkau, atau pesan syarat jika belum terjangkau.
  String? _diplomaticReachIssue(Country c) {
    if (c.totalSpeakers > 0 ||
        c.officialStatus != OfficialLanguageStatus.unrecognized) {
      return null;
    }

    final unlocked = _unlockedTechIds();
    final hasLand = unlocked.contains('vec_rail_telegraph');
    final hasSea = unlocked.contains('vec_maritime_shipping');
    final hasAir = unlocked.contains('vec_commercial_aviation');

    final activeSources = state.countries
        .where((s) =>
    (s.officialStatus != OfficialLanguageStatus.unrecognized ||
        s.totalSpeakers >= 2000) &&
        !s.isBorderClosed)
        .toList();

    final bordersActive = activeSources.any((s) => s.neighbors.contains(c.id));
    if (bordersActive && hasLand) return null;

    final anyActiveSeaport = activeSources.any((s) => s.hasMajorSeaport);
    if (c.hasMajorSeaport && anyActiveSeaport && hasSea) return null;

    final anyActiveAirport = activeSources.any((s) => s.hasMajorAirport);
    if (c.hasMajorAirport && anyActiveAirport && hasAir) return null;

    if (bordersActive && !hasLand) {
      return 'Buka kebijakan "Traktat Kereta Lintas Batas" di Tab Jaringan & Media';
    }
    if (c.hasMajorSeaport && !hasSea) {
      return 'Buka kebijakan "Konsorsium Pelabuhan & Armada Niaga" untuk lintas laut';
    }
    if (c.hasMajorAirport && !hasAir) {
      return 'Buka kebijakan "Perjanjian Koridor Bandara" untuk lintas udara';
    }
    return 'Negara daratan pedalaman: jalin traktat di negara tetangganya dahulu';
  }

  /// Mencari negara sumber terdekat untuk mengirim delegasi saat traktat baru diteken.
  (Country, RouteType)? _findDispatchSourceFor(Country target) {
    final activeSources = state.countries
        .where((s) =>
    s.id != target.id &&
        (s.officialStatus != OfficialLanguageStatus.unrecognized ||
            s.totalSpeakers >= 2000) &&
        !s.isBorderClosed)
        .toList();
    if (activeSources.isEmpty) return null;

    for (final s in activeSources) {
      if (s.neighbors.contains(target.id)) {
        return (s, RouteType.land);
      }
    }
    if (target.hasMajorSeaport) {
      for (final s in activeSources) {
        if (s.hasMajorSeaport) return (s, RouteType.sea);
      }
    }
    if (target.hasMajorAirport) {
      for (final s in activeSources) {
        if (s.hasMajorAirport) return (s, RouteType.air);
      }
    }
    return (activeSources.first, RouteType.air);
  }

  BlocLeader treatyEnvoy(Country partner) {
    final government = state.world.government(partner.id);
    final office = switch (partner.officialStatus) {
      OfficialLanguageStatus.unrecognized => Bloc.industry,
      OfficialLanguageStatus.commercialAccess => Bloc.reform,
      _ => government.sovereign == null ? Bloc.order : Bloc.court,
    };
    return BlocLeader.at(office, government, state.currentDate.year);
  }

  ({bool ok, int cost, String reason}) checkTreatyUpgrade(
    String countryId, {
    bool concede = false,
  }) {
    final idx = state.countries.indexWhere((c) => c.id == countryId);
    if (idx == -1) {
      return (ok: false, cost: 0, reason: 'Negara tidak ditemukan');
    }
    final c = state.countries[idx];
    if (concede) {
      final group = state.commonwealth;
      if (group == null || state.status != GameStatus.playing ||
          state.activeDilemma != null ||
          state.world.polity(countryId) == state.district.government?.id) {
        return (ok: false, cost: 0, reason: 'Konsesi tidak tersedia.');
      }
      final price = treatyEnvoy(c).concessionCost;
      if (group.life.reputation < price) {
        return (ok: false, cost: 0, reason: 'Perlu reputasi $price.');
      }
    }
    final saving = concede ? 2 : 0;
    final hasDiscount =
    _unlockedTechIds().contains('soc_heritage_coexistence');
    final disc = (hasDiscount ? 2 : 0) + (state.commonwealth?.discount ?? 0);

    if (c.isBorderClosed || c.hasCrisis) {
      return (
      ok: false,
      cost: 0,
      reason: 'Selesaikan krisis / blokade perbatasan terlebih dahulu'
      );
    }

    switch (c.officialStatus) {
      case OfficialLanguageStatus.unrecognized:
        final cost = max(3, 6 - disc) - saving;
        if (c.hasDigitalFirewall && !_canPenetrateFirewall()) {
          return (
          ok: false,
          cost: cost,
          reason:
          'Tertahan Firewall Digital (butuh Komunitas Siber/VPN atau landmark Asia Timur)'
          );
        }
        final reachIssue = _diplomaticReachIssue(c);
        if (reachIssue != null) {
          return (ok: false, cost: cost, reason: reachIssue);
        }
        if (state.globalCommercial < 10.0 && state.globalVirality < 12.0) {
          return (
          ok: false,
          cost: cost,
          reason: 'Butuh Pilar Niaga >= 10 atau Daya Tarik >= 12'
          );
        }
        if (state.culturalPoints < cost) {
          return (ok: false, cost: cost, reason: 'CIP kurang (butuh $cost CIP)');
        }
        return (
        ok: true,
        cost: cost,
        reason:
        'Kirim delegasi atase, buka izin siaran & niaga (atap 42%)'
        );

      case OfficialLanguageStatus.commercialAccess:
        final cost = max(5, 10 - disc) - saving;
        if (c.adoptionRatio < 0.08) {
          return (
          ok: false,
          cost: cost,
          reason:
          'Simpatisan warga ${(c.adoptionRatio * 100).toStringAsFixed(1)}% (butuh >= 8%)'
          );
        }
        if (state.globalPedagogy < 20.0 || state.globalPrestige < 16.0) {
          return (
          ok: false,
          cost: cost,
          reason:
          'Butuh Kapasitas Pedagogis >= 20 & Wibawa Akademik >= 16'
          );
        }
        if (state.culturalPoints < cost) {
          return (ok: false, cost: cost, reason: 'CIP kurang (butuh $cost CIP)');
        }
        return (
        ok: true,
        cost: cost,
        reason:
        'Buka pengajaran di sekolah/kampus (atap 78%) & cetak Komunitas Fasih'
        );

      case OfficialLanguageStatus.electiveCurriculum:
        final cost = max(8, 15 - disc) - saving;
        if (c.deepFluencyRatio < 0.18) {
          return (
          ok: false,
          cost: cost,
          reason:
          'Kefasihan ${(c.deepFluencyRatio * 100).toStringAsFixed(1)}% (butuh >= 18%)'
          );
        }
        if (state.globalDominance < 26.0 || state.globalPrestige < 30.0) {
          return (
          ok: false,
          cost: cost,
          reason: 'Butuh Pengaruh Diplomasi >= 26 & Akademik >= 30'
          );
        }
        if (state.culturalPoints < cost) {
          return (ok: false, cost: cost, reason: 'CIP kurang (butuh $cost CIP)');
        }
        return (
        ok: true,
        cost: cost,
        reason:
        'Buka atap 100%, generasi Penutur Konstitusional (L1) & Sekutu PBB!'
        );

      case OfficialLanguageStatus.coOfficialState:
        return (
        ok: false,
        cost: 0,
        reason: 'Telah mencapai status tertinggi (Bahasa Ko-Resmi Negara)'
        );
    }
  }

  String _generateArtifactText(Country c, OfficialLanguageStatus status) {
    final yr = state.currentDate.year;
    if (status == OfficialLanguageStatus.coOfficialState) {
      return '$yr • Piagam Konstitusi Dwibahasa & Parlemen ${c.name}';
    }
    if (status == OfficialLanguageStatus.electiveCurriculum) {
      return '$yr • Kurikulum Nasional & Antologi Sastra ${state.languageName}–${c.name}';
    }
    return '$yr • Konvensi Kamar Dagang & Penyiaran ${c.name}';
  }

  bool advanceOfficialStatus(String countryId, {bool concede = false}) {
    final check = checkTreatyUpgrade(countryId, concede: concede);
    if (!check.ok) return false;

    final target = state.countries.firstWhere((c) => c.id == countryId);
    final group = concede
        ? state.commonwealth!.concedeCredit(treatyEnvoy(target), target.name)
        : state.commonwealth;
    final nextStatus = switch (target.officialStatus) {
      OfficialLanguageStatus.unrecognized =>
      OfficialLanguageStatus.commercialAccess,
      OfficialLanguageStatus.commercialAccess =>
      OfficialLanguageStatus.electiveCurriculum,
      OfficialLanguageStatus.electiveCurriculum =>
      OfficialLanguageStatus.coOfficialState,
      OfficialLanguageStatus.coOfficialState =>
      OfficialLanguageStatus.coOfficialState,
    };

    // Luncurkan kendaraan delegasi di peta jika baru pertama kali membuka Perwakilan Niaga
    final List<TransmissionArc> nextArcs = List.from(state.activeArcs);
    if (target.officialStatus == OfficialLanguageStatus.unrecognized) {
      final dispatch = _findDispatchSourceFor(target);
      if (dispatch != null) {
        final (src, route) = dispatch;
        nextArcs.add(
          TransmissionArc(
            fromCountryId: src.id,
            toCountryId: target.id,
            fromLat: src.labelCoord[0],
            fromLon: src.labelCoord[1],
            toLat: target.labelCoord[0],
            toLon: target.labelCoord[1],
            routeType: route,
            createdAt: DateTime.now(),
          ),
        );
      }
    }

    final updated = state.countries.map((c) {
      if (c.id != countryId) return c;
      final initialDelegation =
      nextStatus == OfficialLanguageStatus.commercialAccess &&
          c.passiveLearners < 3500
          ? min(4500, c.unawarePopulation)
          : 0;
      final promotedFluent =
      nextStatus == OfficialLanguageStatus.electiveCurriculum
          ? (c.passiveLearners * 0.15).round()
          : 0;
      final promotedNative =
      nextStatus == OfficialLanguageStatus.coOfficialState
          ? (c.fluentSpeakers * 0.18).round()
          : 0;
      return c.copyWith(
        officialStatus: nextStatus,
        passiveLearners:
        max(0, c.passiveLearners + initialDelegation - promotedFluent),
        fluentSpeakers:
        max(0, c.fluentSpeakers + promotedFluent - promotedNative),
        nativeSpeakers: c.nativeSpeakers + promotedNative,
        culturalOpenness: (c.culturalOpenness + 0.08).clamp(0.05, 1.0),
        linguisticPride: (c.linguisticPride - 0.08).clamp(0.05, 1.0),
        isLobbiedInCouncil:
        nextStatus == OfficialLanguageStatus.coOfficialState
            ? true
            : c.isLobbiedInCouncil,
      );
    }).toList();

    final prestigeGain =
    nextStatus == OfficialLanguageStatus.coOfficialState ? 3.5 : 1.5;
    final log = List<String>.from(state.chronicleLog)
      ..add(
          '${state.currentDate.toString().split(' ')[0]}: ${target.name} mengesahkan status "${nextStatus.label}".');
    final artifacts = List<String>.from(state.culturalArtifacts);
    if (nextStatus == OfficialLanguageStatus.electiveCurriculum ||
        nextStatus == OfficialLanguageStatus.coOfficialState) {
      artifacts.insert(0, _generateArtifactText(target, nextStatus));
      if (artifacts.length > 25) artifacts.removeLast();
    }

    state = state.copyWith(
      countries: updated,
      commonwealth: group,
      culturalPoints: state.culturalPoints - check.cost,
      activeArcs: nextArcs,
      globalPrestige: (state.globalPrestige + prestigeGain).clamp(1.0, 100.0),
      chronicleLog: log,
      culturalArtifacts: artifacts,
    );

    _pushNews(
      'TRAKTAT NEGARA: Pemerintah ${target.name} meratifikasi status "${nextStatus.label}" bagi ${state.languageName}!',
      target.name,
      state.playerColor,
    );
    _checkAndRewardEraMandate();
    saveNow();
    return true;
  }

  void _checkAndRewardEraMandate() {
    final m = state.currentEraMandate;
    if (m.isCompleted || m.progress < 0.999) return;

    final nextCompleted = [...state.completedMandates, m.id];
    final nextLog = List<String>.from(state.chronicleLog)
      ..add(
          '${state.currentDate.year}: ${m.title} berhasil dituntaskan (+${m.rewardCIP} CIP).');
    final nextArtifacts = [
      '${state.currentDate.year} • Deklarasi Keberhasilan ${m.title}',
      ...state.culturalArtifacts,
    ];

    state = state.copyWith(
      completedMandates: nextCompleted,
      culturalPoints: state.culturalPoints + m.rewardCIP,
      globalPrestige:
      (state.globalPrestige + m.rewardPrestige).clamp(1.0, 100.0),
      chronicleLog: nextLog,
      culturalArtifacts: nextArtifacts,
    );

    _pushNews(
      'MANDAT ERA TUNTAS! "${m.title}" tercapai — Konsorsium menerima +${m.rewardCIP} CIP & +${m.rewardPrestige.round()} Akademik!',
      'Konsorsium Global',
      Colors.amberAccent,
    );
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
              (c.activeCrisis == RegionalCrisis.nationalistBoycott ||
                  c.activeCrisis == RegionalCrisis.classicalPurismFatwa))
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
      ..add(
          '${state.currentDate.toString().split(' ')[0]}: Landmark "${wonder.title}" diresmikan.');
    final artUpdate = [
      '${state.currentDate.year} • Mahakarya Regional: ${wonder.title} ($macroRegionName)',
      ...state.culturalArtifacts,
    ];

    state = state.copyWith(
      macroWonders: updatedWonders,
      countries: updatedCountries,
      aiTranslationProgress: nextAi,
      globalPrestige: (state.globalPrestige + prestigeGain).clamp(0.0, 100.0),
      chronicleLog: logUpdate,
      culturalArtifacts: artUpdate,
    );

    _pushNews(
        'LANDMARK REGIONAL DIRESMIKAN: "${wonder.title}" berdiri megah di $macroRegionName!',
        macroRegionName,
        Colors.amberAccent);
    return true;
  }

  bool lobbyCouncilMember(String countryId) {
    if (!state.isCouncilUnlocked || !spendPoints(5)) return false;
    final target = state.countries.firstWhere((c) => c.id == countryId);
    final prideDrop =
    state.writingScript == WritingScript.abugidaSyllabary ? 0.12 : 0.08;
    final updated = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          isLobbiedInCouncil: true,
          isBorderClosed: false,
          linguisticPride: (c.linguisticPride - prideDrop).clamp(0.05, 1.0),
        );
      }
      return c;
    }).toList();

    state = state.copyWith(countries: updated);
    _pushNews(
        'Delegasi ${target.name} resmi beralih mendukung kaukus ${state.languageName} di Dewan Politik!',
        target.name,
        Colors.greenAccent);
    _checkAndRewardEraMandate();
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
      state.playerColor,
    );
    _checkAndRewardEraMandate();
    return true;
  }

  bool toggleCoerciveDecree(String countryId) {
    final target = state.countries.firstWhere((c) => c.id == countryId);
    final cost = DoctrineBalance.of(state.doctrine).coerceCost;

    if (target.isCoerced) {
      final updated = state.countries.map((c) {
        if (c.id == countryId) {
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

  int get effectiveResolveCrisisCost =>
      _unlockedTechIds().contains('soc_heritage_coexistence') ? 4 : 6;

  int get effectiveLobbyCost {
    final base = DoctrineBalance.of(state.doctrine).lobbyCost;
    return _unlockedTechIds().contains('soc_heritage_coexistence')
        ? max(3, base - 2)
        : base;
  }

  bool resolveCountryCrisis(String countryId) {
    final target = state.countries.firstWhere((c) => c.id == countryId);
    final cost = effectiveResolveCrisisCost;
    if (!target.hasCrisis || !spendPoints(cost)) return false;

    final updated = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          activeCrisis: RegionalCrisis.none,
          crisisDaysRemaining: 0,
          isBorderClosed: c.activeCrisis == RegionalCrisis.greatFirewallLockdown
              ? false
              : c.isBorderClosed,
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
    _pushNews(
        'Satuan tugas meredam ${target.activeCrisis.title} di ${target.name}!',
        target.name,
        Colors.greenAccent);
    return true;
  }

  Set<String> _unlockedTechIds() => _ref
      .read(techTreeProvider)
      .where((n) => n.isUnlocked)
      .map((n) => n.id)
      .toSet();

  bool _canPenetrateFirewall() =>
      !state.digitalEra ||
      _unlockedTechIds().contains('vec_fansub_network') ||
          state.macroWonders.any((w) => w.macroRegion == 'Asia Timur' && w.isBuilt);

  bool _hasTier1Access() {
    final ids = _unlockedTechIds();
    return ids.contains('inst_academic_journals') ||
        ids.contains('inst_code_llm_corpus') ||
        state.doctrine == LanguageDoctrine.technocratic ||
        (state.writingScript == WritingScript.logographic &&
            state.globalPrestige >= 36.0);
  }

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

  String? mediaBlockReason(String countryId) {
    final idx = state.countries.indexWhere((c) => c.id == countryId);
    if (idx == -1) return 'Negara tidak ditemukan';
    final c = state.countries[idx];
    if (c.isBorderClosed) return 'Perbatasan tertutup (embargo)';
    if (c.hasDigitalFirewall && !_canPenetrateFirewall()) {
      return 'Firewall digital: butuh Komunitas Siber/VPN atau landmark Asia Timur';
    }
    final reachIssue = _diplomaticReachIssue(c);
    if (reachIssue != null) return reachIssue;

    // Bila masih berstatus Asing, Ekspedisi Media otomatis membuka Izin Niaga
    final probe = c.officialStatus == OfficialLanguageStatus.unrecognized
        ? c.copyWith(officialStatus: OfficialLanguageStatus.commercialAccess)
        : c;
    if (_adoptionRoom(probe) <= 0) {
      return c.officialStatus != OfficialLanguageStatus.coOfficialState
          ? 'Mentok batas status "${c.officialStatus.shortBadge}": tingkatkan Traktat Negara!'
          : 'Sudah mencapai batas adopsi penuh';
    }
    return null;
  }

  bool boostCountryMedia(String countryId) {
    final target = state.countries.firstWhere((c) => c.id == countryId);
    if (target.isCampaignRunning) return false;
    if (mediaBlockReason(countryId) != null) return false;

    final promotedTarget =
    target.officialStatus == OfficialLanguageStatus.unrecognized
        ? target.copyWith(
      officialStatus: OfficialLanguageStatus.commercialAccess,
    )
        : target;

    final baseSeed =
    state.phonologyStyle == PhonologyStyle.analyticIsolating ? 15000 : 10000;
    final seed = min(
      baseSeed,
      min(promotedTarget.unawarePopulation, _adoptionRoom(promotedTarget)),
    );
    if (seed <= 0) return false;
    if (!spendPoints(state.mediaExpeditionCost)) return false;

    final List<TransmissionArc> nextArcs = List.from(state.activeArcs);
    if (target.officialStatus == OfficialLanguageStatus.unrecognized) {
      final dispatch = _findDispatchSourceFor(target);
      if (dispatch != null) {
        final (src, route) = dispatch;
        nextArcs.add(
          TransmissionArc(
            fromCountryId: src.id,
            toCountryId: target.id,
            fromLat: src.labelCoord[0],
            fromLon: src.labelCoord[1],
            toLat: target.labelCoord[0],
            toLon: target.labelCoord[1],
            routeType: route,
            createdAt: DateTime.now(),
          ),
        );
      }
    }

    final updated = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          passiveLearners: c.passiveLearners + seed,
          officialStatus: c.officialStatus == OfficialLanguageStatus.unrecognized
              ? OfficialLanguageStatus.commercialAccess
              : c.officialStatus,
          activeCampaignName: 'Ekspedisi Media',
          activeCampaignDays: 25,
        );
      }
      return c;
    }).toList();

    state = state.copyWith(
      countries: updated,
      activeArcs: nextArcs,
      globalThreat: (state.globalThreat + 0.025).clamp(0.0, 1.0),
    );
    _pushNews(
        'Ekspedisi Budaya & Media membuka akses siaran resmi di ${target.name}!',
        target.name,
        state.playerColor);
    _checkAndRewardEraMandate();
    return true;
  }

  bool lobbyCountryGovernment(String countryId) {
    final target = state.countries.firstWhere((c) => c.id == countryId);
    final cost = effectiveLobbyCost;
    if (target.isCampaignRunning || !spendPoints(cost)) return false;

    final prideDrop =
    state.writingScript == WritingScript.abugidaSyllabary ? 0.21 : 0.14;

    final updated = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          linguisticPride: (c.linguisticPride - prideDrop).clamp(0.05, 1.0),
          undergroundResistance:
          (c.undergroundResistance - 0.20).clamp(0.0, 1.0),
          isBorderClosed: false,
          activeCrisis: (c.activeCrisis == RegionalCrisis.nationalistBoycott ||
              c.activeCrisis == RegionalCrisis.classicalPurismFatwa ||
              c.activeCrisis == RegionalCrisis.royalAcademyQuota)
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
    _pushNews('Diplomasi Parlemen membuka blokade di ${target.name}!',
        target.name, Colors.greenAccent);
    return true;
  }

  bool standardizeLocalDialect(String countryId) {
    final target = state.countries.firstWhere((c) => c.id == countryId);
    final cost = state.standardizeDialectCost;
    if (target.isCampaignRunning || !spendPoints(cost)) return false;

    final updated = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          dialectDrift: (c.dialectDrift - 0.30).clamp(0.0, 1.0),
          activeCrisis: (c.activeCrisis == RegionalCrisis.wildCreolization ||
              c.activeCrisis == RegionalCrisis.archipelagoPidginSplit)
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
    _pushNews(
        'Sertifikasi Baku aktif mendidik komunitas fasih di ${target.name}!',
        target.name,
        Colors.amberAccent);
    return true;
  }

  bool sabotageAiResearch(String countryId) {
    if (!state.digitalEra || state.aiTranslationProgress <= 0) return false;
    final target = state.countries.firstWhere((c) => c.id == countryId);
    if (target.isCampaignRunning || !spendPoints(15)) return false;

    final nextAi = (state.aiTranslationProgress - 0.07).clamp(0.0, 1.0);
    final updated = state.countries.map((c) {
      if (c.id == countryId) {
        return c.copyWith(
          activeCampaignName: 'Audit Lisensi Korpus AI',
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
    _pushNews(
        'Gugatan hak cipta korpus menghambat pelatihan AI Translator di ${target.name}!',
        target.name,
        Colors.orangeAccent);
    return true;
  }

  void resolveDilemma(DilemmaOption option) {
    if (state.culturalPoints < option.cipCost) return;
    final targetId = state.activeDilemma?.targetCountryId ?? 'GLOBAL';

    RegionalCrisis? forcedCrisis;
    if (option.triggeredCrisisId != null) {
      for (final rc in RegionalCrisis.values) {
        if (rc.name == option.triggeredCrisisId) {
          forcedCrisis = rc;
          break;
        }
      }
    }

    Country? victimCountry;
    final updatedCountries = state.countries.map((c) {
      if (targetId == 'GLOBAL' || c.id == targetId) {
        final bonusFluent = (targetId == c.id && option.opennessDelta > 0.10)
            ? (c.passiveLearners * 0.20).round()
            : 0;

        RegionalCrisis nextCrisis = c.activeCrisis;
        int nextCrisisDays = c.crisisDaysRemaining;
        bool nextBorderClosed =
        option.prideDelta < 0 ? false : c.isBorderClosed;

        if (targetId == c.id) {
          victimCountry = c;
          if (forcedCrisis != null && forcedCrisis != RegionalCrisis.none) {
            nextCrisis = forcedCrisis;
            nextCrisisDays = option.triggeredCrisisDays;
            if (forcedCrisis == RegionalCrisis.greatFirewallLockdown) {
              nextBorderClosed = true;
            }
          } else if (option.prideDelta > 0.10 &&
              c.activeCrisis == RegionalCrisis.none) {
            nextCrisis = RegionalCrisis.nationalistBoycott;
            nextCrisisDays = 30;
          }
        }

        return c.copyWith(
          passiveLearners: max(0, c.passiveLearners - bonusFluent),
          fluentSpeakers: c.fluentSpeakers + bonusFluent,
          culturalOpenness:
          (c.culturalOpenness + option.opennessDelta).clamp(0.05, 1.0),
          linguisticPride:
          (c.linguisticPride + option.prideDelta).clamp(0.05, 1.0),
          dialectDrift: (c.dialectDrift + option.driftDelta).clamp(0.0, 1.0),
          isBorderClosed: nextBorderClosed,
          activeCrisis: nextCrisis,
          crisisDaysRemaining: nextCrisisDays,
        );
      }
      return c;
    }).toList();

    final logUpdate = List<String>.from(state.chronicleLog);
    if (forcedCrisis != null && victimCountry != null) {
      logUpdate.add(
        '${state.currentDate.toString().split(' ')[0]}: ${forcedCrisis.title} meletus di ${victimCountry!.name}.',
      );
    }

    state = state.copyWith(
      countries: updatedCountries,
      culturalPoints: state.culturalPoints - option.cipCost,
      aiTranslationProgress:
      (state.aiTranslationProgress + option.aiDelta).clamp(0.0, 1.0),
      globalThreat:
      (state.globalThreat + option.threatDelta).clamp(0.0, 1.0),
      globalPrestige:
      (state.globalPrestige + option.prestigeDelta).clamp(1.0, 100.0),
      chronicleLog: logUpdate,
      clearDilemma: true,
      isPaused: false,
    );

    if (forcedCrisis != null && victimCountry != null) {
      _pushNews(
        'KRISIS REGIONAL MELETUS: ${forcedCrisis.title} di ${victimCountry!.name}!',
        victimCountry!.name,
        Colors.redAccent,
      );
    } else {
      _pushNews(
        'Keputusan Strategis: ${option.label}',
        targetId == 'GLOBAL'
            ? 'Dewan Global'
            : (victimCountry?.name ?? targetId),
        option.isTraitOption ? Colors.amberAccent : state.playerColor,
      );
    }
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

  bool politicalAction(Move move, {int? target}) {
    final c = state.commonwealth;
    final hub = state.playerHubId;
    if (c == null ||
        hub == null ||
        state.status != GameStatus.playing ||
        state.activeDilemma != null) {
      return false;
    }
    final district = state.district;
    if (c.blocked(move, district, target: target) != null) return false;
    final next = c.pursue(move, district, target: target);
    final world = move.order != null
        ? state.world.legislate(hub, move.order!, c.year)
        : switch (move) {
      Move.schools => state.world.enact(hub, schools: true),
      Move.labor => state.world.enact(hub, tension: -15),
      Move.autonomy => state.world.enact(hub, autonomy: 15, tension: 8),
      Move.takeover => state.world.enact(hub, tension: 25),
      _ => state.world,
    };
    final confidential = move.confidential;
    state = state.copyWith(
      commonwealth: next,
      world: world,
      culturalPoints: state.culturalPoints + (move == Move.festival ? 3 : 0),
      globalPrestige: min(
        100.0,
        state.globalPrestige + (move == Move.festival ? 2 : 0),
      ),
      globalPedagogy: min(
        100.0,
        state.globalPedagogy +
            (move == Move.schools
                ? 4
                : move == Move.teach
                ? 2
                : 0),
      ),
      globalVirality: min(
        100.0,
        state.globalVirality + (move == Move.print ? 2 : 0),
      ),
      chronicleLog: confidential
          ? state.chronicleLog
          : [...state.chronicleLog, next.archive.first],
    );
    if (!confidential) {
      _pushNews(next.archive.first, next.player.name, state.playerColor);
    }
    saveNow();
    return true;
  }

  bool councilAction(CouncilAction action, int id) {
    final c = state.commonwealth;
    if (c == null || state.status != GameStatus.playing) return false;
    final hub = state.countries.firstWhere((h) => h.id == state.playerHubId);
    final crisis =
        hub.hasCrisis ||
        hub.isBorderClosed ||
        hub.isCoerced ||
        state.world.of(hub.id).conflict(c.year);
    if (action == CouncilAction.budget && !c.life.governs) return false;
    final cost = c.cost(
      action,
      id,
      fluency: hub.deepFluencyRatio,
      crisis: crisis,
    );
    if (cost == null || state.culturalPoints < cost) return false;
    final next = c.act(
      action,
      id,
      fluency: hub.deepFluencyRatio,
      crisis: crisis,
    );
    final recognized =
        c.stage != CivicStage.republic &&
        next.stage == CivicStage.republic &&
        state.world.administered(hub.id);
    final world = recognized
        ? state.world.enact(hub.id, recognize: c.year)
        : state.world;
    state = state.copyWith(
      world: world,
      countries: recognized
          ? state.countries.map(world.named).toList()
          : state.countries,
      commonwealth: recognized ? next.underCharter(world.government(hub.id)) : next,
      culturalPoints: state.culturalPoints - cost,
      globalPrestige: action == CouncilAction.budget
          ? min(100.0, state.globalPrestige + 1)
          : state.globalPrestige,
      chronicleLog: [...state.chronicleLog, next.archive.first],
    );
    _pushNews(next.archive.first, next.title, state.playerColor);
    saveNow();
    return true;
  }

  bool _saveWarningShown = false;

  void saveNow() {
    if (state.status != GameStatus.playing) return;
    final unlockedIds = _ref
        .read(techTreeProvider)
        .where((n) => n.isUnlocked)
        .map((n) => n.id)
        .toList();
    final campaign = state.commonwealth?.seed;
    CampaignSaveStorage.saveCampaign(
      state: state,
      unlockedTechIds: unlockedIds,
      daysElapsed: daysElapsed,
      infectedMilestones: infectedMilestones,
      fluencyMilestones: fluencyMilestones,
      triggeredRegionalEvents: triggeredRegionalEvents.toList(),
    ).then((ok) {
      if (!mounted || state.commonwealth?.seed != campaign) return;
      if (!ok && !_saveWarningShown) {
        _pushNews('Simpanan gagal. Periksa izin dan ruang penyimpanan perangkat.',
            'Arsip', Colors.redAccent);
      }
      _saveWarningShown = !ok;
    });
  }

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
    final intervalMs = (800 / state.gameSpeed).round();
    _ticker = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (!state.isPaused &&
          state.status == GameStatus.playing &&
          state.activeDilemma == null) {
        _tick();
      }
    });
  }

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
    final program = state.commonwealth?.program;
    final prevPhase = state.globalizationPhase;
    final nextDate = state.currentDate.add(const Duration(days: 15));

    final unlockedTechs =
    _ref.read(techTreeProvider).where((n) => n.isUnlocked).toList();
    final unlockedIds = unlockedTechs.map((t) => t.id).toSet();

    final hasLandTransitTech = unlockedIds.contains('vec_rail_telegraph');
    final hasSeaTransitTech = unlockedIds.contains('vec_maritime_shipping');
    final hasAirTransitTech = unlockedIds.contains('vec_commercial_aviation');
    final hasLoanwordMatrix = unlockedIds.contains('ling_loanword_matrix');
    final hasMaritimeLaw = unlockedIds.contains('inst_maritime_law');
    final hasCentralBank = unlockedIds.contains('inst_central_bank');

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

    final canPenetrateFirewall = !state.digitalEra ||
        unlockedIds.contains('vec_fansub_network') || hasEastAsiaWonder;
    final hasTier1Tech = unlockedIds.contains('inst_academic_journals') ||
        unlockedIds.contains('inst_code_llm_corpus') ||
        state.doctrine == LanguageDoctrine.technocratic ||
        (state.writingScript == WritingScript.logographic &&
            state.globalPrestige >= 36.0);

    final viralityNorm = (state.globalVirality / 100.0).clamp(0.05, 1.0);
    final prestigeNorm = (state.globalPrestige / 100.0).clamp(0.02, 1.0);
    final commercialNorm = (state.globalCommercial / 100.0).clamp(0.02, 1.0);
    final pedagogyNorm = (state.globalPedagogy / 100.0).clamp(0.02, 1.0);
    final dominanceNorm = (state.globalDominance / 100.0).clamp(0.0, 1.0);
    final driftNorm = (state.globalDriftRisk / 100.0).clamp(0.0, 1.0);

    final doc = DoctrineBalance.of(state.doctrine);
    final hasUnTreaty = unlockedIds.contains('inst_un_treaty');

    final Map<String, int> incomingLearners = {};
    final List<TransmissionArc> newArcs = [];
    final now = DateTime.now();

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
    int counterAttacksToday = state.rivalCounterAttacksFaced;
    final RivalWorld rivalWorld0 =
        state.rivals ?? RivalWorld.initial(state.countries);
    final RivalStepResult rivalRes = rivalWorld0.step(
      countries: state.countries,
      diff: diff,
      globalThreat: state.globalThreat,
      day: daysElapsed,
      rng: _rng,
      phase: prevPhase,
      playerHegemony: state.globalHegemonyProgress,
      playerBaseIds: state.playerBaseIds,
    );

    final Map<String, int> rivalDamageByCountry = {};
    bool baseHit = false;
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
      if (to.totalSpeakers > 0) {
        final rivalName =
            rivalRes.world.languages[ex.bloc]?.name ?? ex.bloc.label;
        _pushNews(
          '$rivalName memperluas jaringan ke ${to.name}!',
          to.name,
          _blocNewsColor(ex.bloc),
        );
      }
    }

    for (final n in rivalRes.news) {
      _pushNews(n.text, n.countryName, _blocNewsColor(n.bloc));
    }

    // ── JARINGAN PERTUKARAN ANTAR-NEGARA BERTRAKTAT & DIASPORA PERBATASAN ──
    // Tidak ada lagi kapal/pesawat acak yang "menginfeksi" negara asing tanpa traktat!
    final treatyNetwork = state.countries
        .where((c) =>
    c.officialStatus != OfficialLanguageStatus.unrecognized &&
        !c.isBorderClosed &&
        c.activeCrisis != RegionalCrisis.algorithmCensorship &&
        c.activeCrisis != RegionalCrisis.greatFirewallLockdown)
        .toList();

    for (final source in treatyNetwork) {
      // A. Rembesan Diaspora Perbatasan Darat ke tetangga langsung (maksimal 1.5% populasi)
      if (hasLandTransitTech &&
          source.adoptionRatio >= 0.05 &&
          source.activeCrisis != RegionalCrisis.eurasianCorridorBlockade) {
        for (final neighborId in source.neighbors) {
          final target = state.countries.firstWhere(
                (c) => c.id == neighborId,
            orElse: () => source,
          );
          if (target.id == source.id ||
              target.isBorderClosed ||
              target.activeCrisis == RegionalCrisis.eurasianCorridorBlockade) {
            continue;
          }
          if (target.hasDigitalFirewall && !canPenetrateFirewall) continue;

          // Jika tetangga belum bertraktat, hanya membentuk diaspora kecil perbatasan (maks 1.5%)
          if (target.officialStatus == OfficialLanguageStatus.unrecognized &&
              target.adoptionRatio >= 0.014) {
            continue;
          }

          final borderChance = (0.015 +
              commercialNorm * 0.025 +
              crossBorderBuff * 0.02) *
              _playerBaseSpreadMult(source.id);

          if (_rng.nextDouble() < borderChance) {
            final transfer = max(90, (source.totalSpeakers * 0.0003).round());
            incomingLearners[target.id] =
                (incomingLearners[target.id] ?? 0) + transfer;

            if (target.totalSpeakers == 0) {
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
                'Komunitas pedagang perbatasan memperkenalkan ${state.languageName} di ${target.name}. Buka Izin Niaga untuk memperluas!',
                target.name,
                state.playerColor,
              );
            }
          }
        }
      }

      // B. Pertukaran Maritim & Penerbangan HANYA di antara negara yang SUDAH Bertraktat!
      if (treatyNetwork.length >= 2 && newArcs.length < 4) {
        if (hasSeaTransitTech &&
            source.hasMajorSeaport &&
            source.activeCrisis != RegionalCrisis.archipelagoPidginSplit &&
            _rng.nextDouble() < 0.04 * (0.5 + commercialNorm)) {
          final partnerPorts = treatyNetwork
              .where((c) => c.id != source.id && c.hasMajorSeaport)
              .toList();
          if (partnerPorts.isNotEmpty) {
            final partner = partnerPorts[_rng.nextInt(partnerPorts.length)];
            incomingLearners[partner.id] =
                (incomingLearners[partner.id] ?? 0) + 350;
            newArcs.add(
              TransmissionArc(
                fromCountryId: source.id,
                toCountryId: partner.id,
                fromLat: source.labelCoord[0],
                fromLon: source.labelCoord[1],
                toLat: partner.labelCoord[0],
                toLon: partner.labelCoord[1],
                routeType: RouteType.sea,
                createdAt: now,
              ),
            );
          }
        }

        if (hasAirTransitTech &&
            source.hasMajorAirport &&
            _rng.nextDouble() < 0.04 * (0.5 + prestigeNorm)) {
          final partnerAirports = treatyNetwork
              .where((c) => c.id != source.id && c.hasMajorAirport)
              .toList();
          if (partnerAirports.isNotEmpty) {
            final partner =
            partnerAirports[_rng.nextInt(partnerAirports.length)];
            incomingLearners[partner.id] =
                (incomingLearners[partner.id] ?? 0) + 450;
            newArcs.add(
              TransmissionArc(
                fromCountryId: source.id,
                toCountryId: partner.id,
                fromLat: source.labelCoord[0],
                fromLon: source.labelCoord[1],
                toLat: partner.labelCoord[0],
                toLon: partner.labelCoord[1],
                routeType: RouteType.air,
                createdAt: now,
              ),
            );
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

    final isPhonemic = state.writingScript == WritingScript.phonemicAlphabet;
    final phonoPassiveMult =
    state.phonologyStyle == PhonologyStyle.analyticIsolating ? 1.20 : 1.0;
    final phonoDecayMult =
    state.phonologyStyle == PhonologyStyle.tonalMelodic ? 0.75 : 1.0;
    final phonoFluentMult =
    state.phonologyStyle == PhonologyStyle.harmonicAgglutinative
        ? 1.20
        : 1.0;
    final scriptFluentMult =
    state.writingScript == WritingScript.abugidaSyllabary ? 1.15 : 1.0;
    final phonoNativeMult =
    state.phonologyStyle == PhonologyStyle.tonalMelodic ? 1.35 : 1.0;
    final scriptDriftMult =
    state.writingScript == WritingScript.phonemicAlphabet
        ? 1.20
        : (state.writingScript == WritingScript.logographic ? 0.55 : 1.0);

    final pedagDeficit = max(
      0.0,
      ((viralityNorm + commercialNorm) * 0.55) - pedagogyNorm,
    );
    final crossPillarDriftMult = 1.0 + pedagDeficit * 1.4;

    final Set<String> fatwaSpilloverIds = {};
    for (final c in state.countries) {
      if (c.activeCrisis == RegionalCrisis.classicalPurismFatwa) {
        fatwaSpilloverIds.addAll(c.neighbors);
      }
    }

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
      OfficialLanguageStatus officialStatus = country.officialStatus;
      RegionalCrisis crisis = country.activeCrisis;
      int crisisDays = country.crisisDaysRemaining;
      int campaignDays = country.activeCampaignDays;
      String? campaignName = country.activeCampaignName;
      int coerceCd = max(0, country.coercionCooldown - 1);

      // Bila Piagam Tunggal PBB (`inst_un_treaty`) sudah diratifikasi, semua negara
      // yang tidak tertutup otomatis mengakui minimal status Kurikulum Sekolah
      if (hasUnTreaty &&
          !borderClosed &&
          officialStatus == OfficialLanguageStatus.unrecognized) {
        officialStatus = OfficialLanguageStatus.electiveCurriculum;
      }

      if (fatwaSpilloverIds.contains(country.id) &&
          country.macroRegion == 'Timur Tengah & Afrika Utara') {
        currentPride = (currentPride + 0.0025).clamp(0.05, 0.98);
      }

      final rivalHit = rivalDamageByCountry[country.id];
      if (rivalHit != null) {
        currentPassive = max(0, currentPassive - rivalHit);
        if (diff.rivalFluentLoss > 0 && !doc.protectsFluent) {
          currentFluent =
              (currentFluent * (1.0 - diff.rivalFluentLoss)).round();
        }
      }

      final rivalPressure = rivalRes.world.pressureOn(country.id) *
          _playerBaseDefenseMult(country.id);
      if (rivalPressure > 0.0 && (currentPassive > 0 || currentFluent > 0)) {
        final erodedPassive = (currentPassive *
            0.0035 *
            rivalPressure *
            diff.decayMult *
            phonoDecayMult)
            .round();
        currentPassive = max(0, currentPassive - erodedPassive);

        if (!doc.protectsFluent &&
            rivalPressure > country.deepFluencyRatio * 1.5) {
          final erodedFluent = (currentFluent *
              0.0006 *
              rivalPressure *
              diff.decayMult *
              phonoDecayMult)
              .round();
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
          crisis = _regionalRevoltCrisisFor(country.macroRegion);
          crisisDays = 45;
          borderClosed = true;
          coerceCd = 40;
          prestigeDeltaToday -= 4.0;
          _pushNews(
            'PEMBERONTAKAN MELETUS: ${crisis.title} melumpuhkan ${country.name}!',
            country.name,
            Colors.redAccent,
          );
        }
      } else if (currentUnderground > 0) {
        currentUnderground = (currentUnderground - 0.003).clamp(0.0, 1.0);
      }

      if ((currentPassive + currentFluent) >= 25000 &&
          !infectedMilestones.contains(country.id)) {
        infectedMilestones.add(country.id);
        milestoneCIP += 1;
        if (state.doctrine == LanguageDoctrine.tradePidgin &&
            country.hasMajorSeaport) {
          milestoneCIP += 1;
        }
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
              crisis = state.digitalEra && country.hasDigitalFirewall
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
                DilemmaOption(
                  label: 'Paksakan Dominasi Tunggal Tanpa Kompromi',
                  effectSummary:
                  'Gratis, namun memicu ${_regionalRevoltCrisisFor(country.macroRegion).title} & +12% Ancaman',
                  cipCost: 0,
                  prideDelta: 0.15,
                  threatDelta: 0.12,
                  triggeredCrisisId:
                  _regionalRevoltCrisisFor(country.macroRegion).name,
                  triggeredCrisisDays: 35,
                ),
              ],
            );
          }
        }

        final rawDistance = LinguisticMatrix.calculateDistance(
          state.playerFamily,
          country.nativeFamily,
        );
        final distance = hasLoanwordMatrix && rawDistance > 1.0
            ? max(1.0, rawDistance * 0.80)
            : rawDistance;

        final effOpenness =
        (country.culturalOpenness + opennessBuff).clamp(0.05, 2.0);
        final effPride =
        (currentPride - prideReductionBuff).clamp(0.08, 0.98);

        final updatedForCap = country.copyWith(officialStatus: officialStatus);
        final rawCeiling = updatedForCap.calculateAdoptionCeiling(
          state.globalPrestige,
          hasTier1Tech,
          difficulty: state.difficulty,
        );
        final ceiling =
        (hasUnTreaty && !borderClosed) ? 1.0 : rawCeiling;

        final ceilingRoom =
        ((ceiling - country.adoptionRatio) / ceiling).clamp(0.0, 1.0);

        double crisisGrowthPenalty = 1.0;
        if (crisis == RegionalCrisis.algorithmCensorship ||
            crisis == RegionalCrisis.undergroundRevolt ||
            crisis == RegionalCrisis.greatFirewallLockdown) {
          crisisGrowthPenalty = 0.10;
        } else if (crisis == RegionalCrisis.nationalistBoycott ||
            crisis == RegionalCrisis.classicalPurismFatwa ||
            crisis == RegionalCrisis.decolonizationBoycott) {
          crisisGrowthPenalty = 0.25;
        } else if (crisis == RegionalCrisis.royalAcademyQuota ||
            crisis == RegionalCrisis.siliconAiDubbingWar) {
          crisisGrowthPenalty = 0.45;
        }

        final embargoPenalty = borderClosed ? 0.12 : 1.0;
        final subSaharaWonderBoost = (country.hasCulturalWonder &&
            country.macroRegion == 'Afrika Sub-Sahara')
            ? 2.0
            : 1.0;

        // PERTUMBUHAN BERBASIS TRAKTAT & INFRASTRUKTUR (Bukan "Penutur Menulari Penutur")
        // Jika negara masih berstatus `unrecognized` dan tidak dikoersi, TIDAK ADA
        // pertumbuhan masif sendiri — pemain wajib meneken Izin Niaga & Media!
        int rawNewPassive = 0;
        if (officialStatus != OfficialLanguageStatus.unrecognized || isCoerced) {
          final statusReachWeight = switch (officialStatus) {
            OfficialLanguageStatus.unrecognized => 0.10,
            OfficialLanguageStatus.commercialAccess => 0.65,
            OfficialLanguageStatus.electiveCurriculum => 1.15,
            OfficialLanguageStatus.coOfficialState => 1.65,
          };

          final appealAndTradeFactor = 0.45 +
              (viralityNorm * 1.30) +
              (commercialNorm * country.economicPower * 0.75);

          double doctrineGrowth = phonoPassiveMult;
          if (country.adoptionRatio < doc.earlyGrowthBelow) {
            doctrineGrowth *= doc.earlyGrowthMult;
          }
          if (state.digitalEra && country.digitalIndex < doc.lowDigitalBelow) {
            doctrineGrowth *= doc.lowDigitalGrowthMult;
          }
          if (state.digitalEra && isPhonemic && country.digitalIndex >= 0.75) {
            doctrineGrowth *= 1.15;
          }

          final growthRate =
              state.world.of(country.id).reach(nextDate.year) *
              (program == Discipline.culture ? 1.2 : 1.0) *
              ((effOpenness *
                  0.0072 *
                  appealAndTradeFactor *
                  growthDifficultyMult *
                  subSaharaWonderBoost *
                  doctrineGrowth) /
                  (distance * (1.0 + effPride * 1.45))) *
                  ceilingRoom *
                  crisisGrowthPenalty *
                  embargoPenalty;

          // Kapasitas siaran & institusi negara mendorong warga belajar
          final institutionalReachBase =
              country.totalPopulation * 0.0035 * statusReachWeight;
          final communityTeachingBase =
              (currentFluent * 1.6) + (currentNative * 2.4) + (currentPassive * 0.18);

          rawNewPassive =
              ((institutionalReachBase + communityTeachingBase) * growthRate)
                  .round();
        }

        double decayRate = 0.008 * (program == Discipline.administration ? 0.7 : 1.0) *
            decayDifficultyMult *
            phonoDecayMult *
            effPride *
            (1.0 -
                (prestigeNorm * 0.35) -
                (pedagogyNorm * 0.20) -
                (retentionBuff * 0.40))
                .clamp(0.10, 1.0);
        if (country.hasCulturalWonder &&
            country.macroRegion == 'Asia Tenggara & Oseania') {
          decayRate *= 0.15;
        }
        if (country.hasCulturalWonder &&
            country.macroRegion == 'Timur Tengah & Afrika Utara' &&
            (crisis == RegionalCrisis.nationalistBoycott ||
                crisis == RegionalCrisis.classicalPurismFatwa)) {
          crisis = RegionalCrisis.none;
          crisisDays = 0;
        }
        if (crisis == RegionalCrisis.classicalPurismFatwa) {
          decayRate *= 3.0;
        } else if (crisis == RegionalCrisis.nationalistBoycott ||
            crisis == RegionalCrisis.superpowerPressure ||
            crisis == RegionalCrisis.undergroundRevolt ||
            crisis == RegionalCrisis.decolonizationBoycott ||
            crisis == RegionalCrisis.siliconAiDubbingWar) {
          decayRate *= 2.6;
        }

        if (country.fluencyProportion < doc.lowFluencyBelow) {
          decayRate *= doc.passiveDecayMult;
        }
        final decayedPassive = (currentPassive * decayRate).round();
        final decayedFluent = (!doc.protectsFluent &&
            (crisis == RegionalCrisis.nationalistBoycott ||
                crisis == RegionalCrisis.undergroundRevolt ||
                crisis == RegionalCrisis.decolonizationBoycott ||
                crisis == RegionalCrisis.bureaucraticStrike))
            ? (currentFluent * diff.crisisFluentDecay * phonoDecayMult).round()
            : 0;

        final southAsiaFluencyBoost = (country.hasCulturalWonder &&
            country.macroRegion == 'Asia Selatan & Tengah')
            ? 1.75
            : 1.0;

        // Konversi Fasih membutuhkan Status Izin Niaga / Kurikulum Sekolah
        final statusFluencyMult = switch (officialStatus) {
          OfficialLanguageStatus.unrecognized => 0.0,
          OfficialLanguageStatus.commercialAccess => 0.85,
          OfficialLanguageStatus.electiveCurriculum => 2.10,
          OfficialLanguageStatus.coOfficialState => 2.80,
        };

        final strikeFreeze =
        crisis == RegionalCrisis.bureaucraticStrike ? 0.0 : 1.0;
        final coercionBoost = isCoerced ? 2.4 : 1.0;
        final toFluentRate = (program == Discipline.language ? 1.25 : 1.0) * ((0.0008 + fluencyBuff * 0.003) *
            effOpenness *
            coercionBoost *
            (isCoerced ? 1.5 : statusFluencyMult) *
            southAsiaFluencyBoost *
            phonoFluentMult *
            scriptFluentMult *
            strikeFreeze *
            (0.3 + prestigeNorm * 0.8 + pedagogyNorm * 1.0)) /
            (distance * (0.9 + effPride));
        final promotedFluent = min(
          currentPassive,
          (currentPassive * toFluentRate).round(),
        );

        final americasNativeBoost = (country.hasCulturalWonder &&
            country.macroRegion == 'Benua Amerika')
            ? 1.85
            : 1.0;

        // Kelahiran Penutur Konstitusional (L1) HANYA terjadi di negara Kurikulum/Ko-Resmi atau Koersi!
        final statusNativeMult = switch (officialStatus) {
          OfficialLanguageStatus.unrecognized => 0.0,
          OfficialLanguageStatus.commercialAccess => 0.0,
          OfficialLanguageStatus.electiveCurriculum => 0.90,
          OfficialLanguageStatus.coOfficialState => 2.80,
        };

        final toNativeRate = (0.00012 + (dominanceNorm * 0.0038)) *
            (isCoerced ? 4.2 : statusNativeMult) *
            americasNativeBoost *
            phonoNativeMult *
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

        final isCreoleCrisis = crisis == RegionalCrisis.wildCreolization ||
            crisis == RegionalCrisis.archipelagoPidginSplit;
        if (state.doctrine != LanguageDoctrine.sacredLiturgical &&
            country.adoptionRatio > 0.04 &&
            (country.fluencyProportion < 0.35 || isCreoleCrisis)) {
          final subSaharaDriftDamp = (country.hasCulturalWonder &&
              country.macroRegion == 'Afrika Sub-Sahara')
              ? 0.35
              : 1.0;
          final driftStep = 0.0008 * (program == Discipline.politics ? 0.65 : 1.0) *
              subSaharaDriftDamp *
              scriptDriftMult *
              crossPillarDriftMult *
              (distance / 2.0) *
              (0.4 + driftNorm * 2.0) *
              (2.0 - country.socialCohesion) *
              (isCreoleCrisis ? 3.2 : 1.0);
          currentDrift = (currentDrift + driftStep).clamp(0.0, 1.0);

          if (currentDrift >= 1.0) {
            currentPassive = (currentPassive * 0.50).round();
            currentFluent = (currentFluent * 0.75).round();
            currentDrift = 0.35;
            prestigeDeltaToday -= 2.0;
            _pushNews(
              'FRAGMENTASI DIALEK: Bahasa di ${country.name} pecah menjadi dialek lokal terpisah!',
              country.name,
              Colors.purpleAccent,
            );
          }
        } else {
          currentDrift =
              (currentDrift - 0.0008 * (1.0 + pedagogyNorm)).clamp(0.0, 1.0);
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
          officialStatus: officialStatus,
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

    final syncedCountries =
    rivalRes.world.syncRivalDominance(updatedCountries);
    updatedCountries
      ..clear()
      ..addAll(syncedCountries);

    // Dividen Ekonomi & Royalti Traktat setiap 16 tick
    if (daysElapsed % 16 == 0) {
      final treatyCount = updatedCountries
          .where((c) => c.officialStatus != OfficialLanguageStatus.unrecognized)
          .length;
      final coOfficialCount = updatedCountries
          .where((c) =>
      c.officialStatus == OfficialLanguageStatus.coOfficialState)
          .length;
      final tier1TreatyCount = updatedCountries
          .where((c) =>
      c.isTier1Economy &&
          c.officialStatus != OfficialLanguageStatus.unrecognized)
          .length;
      int tradeDividend = (treatyCount ~/ 2) + coOfficialCount;
      if (hasMaritimeLaw && treatyCount >= 2) tradeDividend += 1;
      if (hasCentralBank && tier1TreatyCount >= 2) tradeDividend += 2;
      if (tradeDividend > 0) {
        milestoneCIP += min(8, tradeDividend);
      }
    }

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

    if (!councilUnlocked &&
        (nextDate.year >= 1945 ||
            expRatio >= 0.12 ||
            highFluencyCountries >= 3)) {
      councilUnlocked = true;
      _pushNews(
        'Kursi Dewan Politik Bangsa-Bangsa (PBB) resmi dibuka!',
        'Majelis PBB',
        Colors.amberAccent,
      );
    }

    CouncilResolution? currentResolution = state.activeResolution;
    int bonusCIPFromCouncil = 0;
    double aiDeltaFromCouncil = 0.0;

    if (councilUnlocked) {
      if (currentResolution == null &&
          daysElapsed % diff.councilInterval == 0) {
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
                  passiveLearners:
                  (c.passiveLearners * (1.0 - diff.sanctionLoss)).round(),
                );
              }
            }
            _pushNews(
              'KEKALAHAN SUARA DEWAN ($allyVotes vs $hostileVotes): Blok lawan menjatuhkan sanksi atas ${state.languageName}!',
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
          final picked = _regionalRevoltCrisisFor(victim.macroRegion);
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
    final academyQuotaCount = updatedCountries
        .where((c) => c.activeCrisis == RegionalCrisis.royalAcademyQuota)
        .length;
    if (academyQuotaCount > 0 && daysElapsed % 5 == 0) {
      prestigeDeltaToday -= academyQuotaCount * 0.35;
    }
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

    final phonoAiMult =
    state.phonologyStyle == PhonologyStyle.harmonicAgglutinative
        ? 0.88
        : 1.0;
    final hasSiliconWar = updatedCountries
        .any((c) => c.activeCrisis == RegionalCrisis.siliconAiDubbingWar);
    final hasFirewallAiBoost = updatedCountries
        .any((c) => c.activeCrisis == RegionalCrisis.greatFirewallLockdown);
    final crisisAiMult =
        (hasSiliconWar ? 1.35 : 1.0) * (hasFirewallAiBoost ? 1.20 : 1.0);

    final double eraAiFactor = nextDate.year < 1985
        ? 0.0
        : (nextDate.year < 2015 ? 0.35 : 1.35);

    final diffMult = diff.aiSpeedMult;
    final aiStep = 0.00024 *
        eraAiFactor *
        diffMult *
        phonoAiMult *
        crisisAiMult *
        (1.0 + updatedThreat * 0.75) *
        (1.0 - (aiSlowdownBuff * 0.65)).clamp(0.18, 1.0) *
        doc.aiSpeedMult;
    final nextAiProgress = eraAiFactor == 0.0
        ? state.aiTranslationProgress
        : (state.aiTranslationProgress + aiStep + aiDeltaFromCouncil)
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
    if (triggeredDilemma == null && state.activeDilemma == null) {
      triggeredDilemma = _checkRegionalDilemma(updatedCountries);
    }
    if (triggeredDilemma == null &&
        state.activeDilemma == null &&
        daysElapsed % diff.dilemmaInterval == 0 &&
        _rng.nextDouble() < diff.dilemmaChance) {
      triggeredDilemma = _generateRandomDilemma();
    }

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

    final logAfter = List<String>.from(state.chronicleLog);

    state = state.copyWith(
      countries: updatedCountries,
      rivals: rivalRes.world,
      culturalPoints: state.culturalPoints +
          milestoneCIP +
          bonusCIPFromCouncil +
          ((diff.grantEveryDays > 0 && daysElapsed % diff.grantEveryDays == 0)
              ? 1
              : 0),
      currentDate: nextDate,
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
      chronicleLog: logAfter,
    );

    final previous = state.commonwealth;
    if (previous != null && nextDate.year > previous.year) {
      final currentWorldEvent = state.world.events.firstOrNull;
      final politics = state.world.advance(
        nextDate.year,
        previous.seed,
        updatedCountries,
        managed: previous.life.executive ? state.playerHubId : null,
        home: state.playerHubId,
        contacts: previous.life.network,
        schoolMovement: previous.supportsAutonomy(state.district),
      );
      final current = state.copyWith(
        world: politics,
        countries: state.countries.map(politics.named).toList(),
      );
      final next = previous.advance(nextDate.year, district: current.district);
      final major =
          next.life.actor != previous.life.actor ||
          next.party.report != previous.party.report ||
          next.party.lastCongress != previous.party.lastCongress ||
          next.party.lastMotion != previous.party.lastMotion ||
          next.life.network.invitation != null ||
          next.life.network.deadline == next.year ||
          (previous.life.network.patron != null && next.life.network.patron == null) ||
          current.district.due(next.year) ||
          current.district.government?.generation != state.district.government?.generation ||
          current.district.regime != state.district.regime ||
          (next.sponsor != null && !next.life.pledged) ||
          next.life.office != previous.life.office ||
          next.life.achieved(next.life.ambition) !=
              previous.life.achieved(previous.life.ambition);
      state = current.copyWith(
        commonwealth: next,
        isPaused: current.isPaused || major,
        culturalPoints: current.culturalPoints + previous.annualIncome,
      );
      if (politics.events.isNotEmpty &&
          politics.events.first != currentWorldEvent) {
        _pushNews(politics.events.first, 'Dunia', state.playerColor);
      }
      if (next.archive.length > previous.archive.length) {
        _pushNews(next.archive.first, next.title, state.playerColor);
      }
      if (major) saveNow();
    }
    _checkAndRewardEraMandate();

    final newPhase = state.globalizationPhase;
    if (newPhase != prevPhase) {
      final yearStr = nextDate.year.toString();
      final nextLog = List<String>.from(state.chronicleLog)
        ..add('$yearStr: Memasuki ${newPhase.title}.');
      state = state.copyWith(chronicleLog: nextLog);
      _pushNews(
        '${newPhase.shortLabel} ($yearStr): ${newPhase.summary}',
        'Sejarah Dunia',
        newPhase.badgeColor,
      );
    }

    if (nextAiProgress >= 1 &&
        !state.chronicleLog.contains('Era penerjemahan otomatis')) {
      state = state.copyWith(
        chronicleLog: [...state.chronicleLog, 'Era penerjemahan otomatis'],
      );
      _pushNews(
        'Penerjemahan otomatis tersedia. Pengaruh budaya turun 2 poin setiap tahun selama riset mencapai 100%.',
        'Teknologi',
        state.playerColor,
      );
    }

    _tickPlayerBases(diff, baseHit);

    if (state.autoCollectYellow && state.status == GameStatus.playing) {
      _autoCollectYellowBubbles(diff);
    }

    if (daysElapsed % 5 == 0) saveNow();
  }

  RegionalCrisis _regionalRevoltCrisisFor(String macroRegion) {
    switch (macroRegion) {
      case 'Asia Tenggara & Oseania':
        return RegionalCrisis.archipelagoPidginSplit;
      case 'Asia Timur':
        return state.digitalEra ? RegionalCrisis.greatFirewallLockdown : RegionalCrisis.nationalistBoycott;
      case 'Asia Selatan & Tengah':
        return RegionalCrisis.bureaucraticStrike;
      case 'Timur Tengah & Afrika Utara':
        return RegionalCrisis.classicalPurismFatwa;
      case 'Afrika Sub-Sahara':
        return RegionalCrisis.decolonizationBoycott;
      case 'Eropa Barat & Utara':
        return RegionalCrisis.royalAcademyQuota;
      case 'Eropa Timur & Eurasia':
        return RegionalCrisis.eurasianCorridorBlockade;
      case 'Benua Amerika':
      default:
        return state.digitalEra ? RegionalCrisis.siliconAiDubbingWar : RegionalCrisis.nationalistBoycott;
    }
  }

  DilemmaEvent? _checkRegionalDilemma(List<Country> countries) {
    if (daysElapsed < 18 || daysElapsed % 4 != 0) return null;

    for (final c in countries) {
      if (c.totalSpeakers == 0 || c.hasCrisis) continue;
      final region = c.macroRegion;
      if (triggeredRegionalEvents.contains(region)) continue;

      switch (region) {
        case 'Asia Tenggara & Oseania':
          final aggravated = state.doctrine == LanguageDoctrine.popSlang;
          final threshold = aggravated ? 0.16 : 0.24;
          if (c.adoptionRatio >= threshold &&
              (c.dialectDrift >= 0.22 || aggravated)) {
            triggeredRegionalEvents.add(region);
            final hasPacifier =
                state.playerFamily == LanguageFamily.austronesian ||
                    state.doctrine == LanguageDoctrine.tradePidgin;
            return DilemmaEvent(
              id: 'reg_sea_${c.id}',
              macroRegion: region,
              targetCountryId: c.id,
              title: 'KONGRES LOGAT PELABUHAN NUSANTARA & OSEANIA',
              description:
              'Para pelaut dan pedagang antarpulau di ${c.name} mencampur ${state.languageName} dengan ratusan kosakata pasar setempat. Tanpa kesepakatan ejaan maritim, bahasa Anda terancam pecah menjadi pijin kepulauan yang memutus jalur kapal!',
              options: [
                if (hasPacifier)
                  DilemmaOption(
                    label:
                    'Gunakan Jaringan Maritim Serumpun (Kunci Setup Awal)',
                    effectSummary:
                    'GRATIS • +18% Keterbukaan, -25% Dialek Liar & +3 Akademik di ${c.name}',
                    cipCost: 0,
                    opennessDelta: 0.18,
                    driftDelta: -0.25,
                    prestigeDelta: 3.0,
                    isTraitOption: true,
                    traitBadge:
                    state.playerFamily == LanguageFamily.austronesian
                        ? 'Kunci Rumpun Austronesia'
                        : 'Kunci Doktrin Pidgin Niaga',
                  ),
                DilemmaOption(
                  label: 'Biayai Kamus Pelabuhan & Navigasi Baku (7 CIP)',
                  effectSummary:
                  'Meredam perpecahan logat di ${c.name} (-20% Dialek Liar, +20% Konversi Fasih)',
                  cipCost: 7,
                  opennessDelta: 0.12,
                  driftDelta: -0.20,
                ),
                DilemmaOption(
                  label: 'Biarkan Pijin Pasar Tumbuh Liar Tanpa Aturan',
                  effectSummary:
                  'Gratis, tetapi meletuskan Krisis Fragmentasi Pijin Kepulauan di ${c.name}!',
                  cipCost: 0,
                  driftDelta: 0.20,
                  triggeredCrisisId: RegionalCrisis.archipelagoPidginSplit.name,
                  triggeredCrisisDays: 35,
                ),
              ],
            );
          }
          break;

        case 'Asia Timur':
          if (!state.digitalEra) continue;
          final aggravated =
              state.writingScript == WritingScript.phonemicAlphabet;
          final threshold = aggravated ? 0.14 : 0.20;
          if ((c.adoptionRatio >= threshold && c.digitalIndex >= 0.85) ||
              c.isCoerced) {
            triggeredRegionalEvents.add(region);
            final hasPacifier =
                state.writingScript == WritingScript.logographic ||
                    state.playerFamily == LanguageFamily.sinoTibetan ||
                    state.playerFamily == LanguageFamily.japonicKoreanic;
            return DilemmaEvent(
              id: 'reg_east_asia_${c.id}',
              macroRegion: region,
              targetCountryId: c.id,
              title: 'AUDIT KEDAULATAN SIBER & AKSARA ASIA TIMUR',
              description:
              'Kementerian telekomunikasi dan dewan aksara di ${c.name} menilai lonjakan ${state.languageName} mengancam arsitektur siber serta tradisi literasi klasik mereka. Mereka bersiap menyalakan Tembok Api Nasional!',
              options: [
                if (hasPacifier)
                  DilemmaOption(
                    label:
                    'Harmoni Kaligrafi & Korpus Klasik (Kunci Setup Awal)',
                    effectSummary:
                    'GRATIS • Menembus sensor dengan damai (-18% Purisme, -4% AI Lawan)',
                    cipCost: 0,
                    opennessDelta: 0.15,
                    prideDelta: -0.18,
                    aiDelta: -0.04,
                    prestigeDelta: 4.0,
                    isTraitOption: true,
                    traitBadge: state.writingScript == WritingScript.logographic
                        ? 'Kunci Aksara Logografis [字]'
                        : 'Kunci Rumpun Asia Timur',
                  ),
                DilemmaOption(
                  label: 'Sepakati Protokol Server & Lisensi Lokal (8 CIP)',
                  effectSummary:
                  'Mencegah penutupan perbatasan di ${c.name} (+12% Keterbukaan, -10% Purisme)',
                  cipCost: 8,
                  opennessDelta: 0.12,
                  prideDelta: -0.10,
                ),
                DilemmaOption(
                  label: 'Tantang Sensor & Terobos Jaringan Secara Paksa',
                  effectSummary:
                  'Gratis, tetapi meletuskan Operasi Tembok Api & +5% Riset AI Lawan!',
                  cipCost: 0,
                  aiDelta: 0.05,
                  threatDelta: 0.10,
                  triggeredCrisisId: RegionalCrisis.greatFirewallLockdown.name,
                  triggeredCrisisDays: 40,
                ),
              ],
            );
          }
          break;

        case 'Asia Selatan & Tengah':
          final aggravated =
              state.doctrine == LanguageDoctrine.imperialDecree;
          final threshold = aggravated ? 0.12 : 0.18;
          if (c.deepFluencyRatio >= threshold && state.globalPrestige < 52.0) {
            triggeredRegionalEvents.add(region);
            final hasPacifier =
                state.writingScript == WritingScript.abugidaSyllabary ||
                    state.playerFamily == LanguageFamily.indoEuroIranian ||
                    state.playerFamily == LanguageFamily.dravidianConlang;
            return DilemmaEvent(
              id: 'reg_south_asia_${c.id}',
              macroRegion: region,
              targetCountryId: c.id,
              title:
              'PETISI SERIKAT BIROKRASI & UJIAN NEGARA DI ${c.name.toUpperCase()}',
              description:
              'Jutaan pelamar pegawai negeri dan akademisi daerah di ${c.name} memprotes penggunaan ${state.languageName} sebagai syarat karier kerah putih. Serikat birokrasi mengancam mogok nasional!',
              options: [
                if (hasPacifier)
                  DilemmaOption(
                    label:
                    'Integrasi Aksara Silabis & Sastra Daerah (Kunci Setup Awal)',
                    effectSummary:
                    'GRATIS • Serikat mendukung penuh (+20% Konversi Fasih, -15% Purisme)',
                    cipCost: 0,
                    opennessDelta: 0.16,
                    prideDelta: -0.15,
                    prestigeDelta: 3.0,
                    isTraitOption: true,
                    traitBadge:
                    state.writingScript == WritingScript.abugidaSyllabary
                        ? 'Kunci Aksara Abugida [☸]'
                        : 'Kunci Rumpun Serumpun',
                  ),
                DilemmaOption(
                  label: 'Sediakan Kuota Terjemahan & Beasiswa Daerah (7 CIP)',
                  effectSummary:
                  'Meredam mogok birokrasi di ${c.name} (-14% Purisme, +10% Keterbukaan)',
                  cipCost: 7,
                  opennessDelta: 0.10,
                  prideDelta: -0.14,
                ),
                DilemmaOption(
                  label: 'Wajibkan Ujian Tunggal Tanpa Kompromi',
                  effectSummary:
                  'Gratis, tetapi meletuskan Mogok Serikat Birokrasi (Konversi Fasih membeku)!',
                  cipCost: 0,
                  prideDelta: 0.12,
                  triggeredCrisisId: RegionalCrisis.bureaucraticStrike.name,
                  triggeredCrisisDays: 35,
                ),
              ],
            );
          }
          break;

        case 'Timur Tengah & Afrika Utara':
          final aggravated = state.doctrine == LanguageDoctrine.popSlang;
          final threshold = aggravated ? 0.14 : 0.22;
          if (c.adoptionRatio >= threshold && c.linguisticPride >= 0.62) {
            triggeredRegionalEvents.add(region);
            final hasPacifier =
                state.doctrine == LanguageDoctrine.sacredLiturgical ||
                    state.playerFamily == LanguageFamily.afroasiatic;
            return DilemmaEvent(
              id: 'reg_mena_${c.id}',
              macroRegion: region,
              targetCountryId: c.id,
              title:
              'SIDANG MAJELIS SASTRA & KEMURNIAN KLASIK DI ${c.name.toUpperCase()}',
              description:
              'Para penjaga sastra dan cendekiawan di ${c.name} menilai penyebaran ${state.languageName} merusak kefasihan bahasa klasik yang sakral. Mereka menyiapkan maklumat boikot lintas perbatasan!',
              options: [
                if (hasPacifier)
                  DilemmaOption(
                    label:
                    'Tunjukkan Kanon Sastra & Tata Bahasa Luhur (Kunci Setup Awal)',
                    effectSummary:
                    'GRATIS • Dihormati majelis klasik (-22% Purisme, +4 Akademik)',
                    cipCost: 0,
                    opennessDelta: 0.14,
                    prideDelta: -0.22,
                    prestigeDelta: 4.0,
                    isTraitOption: true,
                    traitBadge:
                    state.doctrine == LanguageDoctrine.sacredLiturgical
                        ? 'Kunci Doktrin Bahasa Kitab'
                        : 'Kunci Rumpun Afroasiatik',
                  ),
                DilemmaOption(
                  label:
                  'Danai Proyek Terjemahan Hikayat & Sains Klasik (8 CIP)',
                  effectSummary:
                  'Mencegah maklumat boikot di ${c.name} (-16% Purisme, -5% Gesekan)',
                  cipCost: 8,
                  opennessDelta: 0.10,
                  prideDelta: -0.16,
                  threatDelta: -0.05,
                ),
                DilemmaOption(
                  label: 'Abaikan Kritik Kaum Puris & Teruskan Kampanye',
                  effectSummary:
                  'Gratis, tetapi meletuskan Maklumat Kemurnian Klasik (menular ke tetangga)!',
                  cipCost: 0,
                  prideDelta: 0.15,
                  triggeredCrisisId: RegionalCrisis.classicalPurismFatwa.name,
                  triggeredCrisisDays: 40,
                ),
              ],
            );
          }
          break;

        case 'Afrika Sub-Sahara':
          final aggravated =
              state.doctrine == LanguageDoctrine.imperialDecree || c.isCoerced;
          final threshold = aggravated ? 0.15 : 0.25;
          if (c.adoptionRatio >= threshold) {
            triggeredRegionalEvents.add(region);
            final hasPacifier =
                state.phonologyStyle == PhonologyStyle.tonalMelodic ||
                    state.playerFamily == LanguageFamily.nigerCongo;
            return DilemmaEvent(
              id: 'reg_africa_${c.id}',
              macroRegion: region,
              targetCountryId: c.id,
              title: 'GERAKAN DEKOLONISASI LIDAH IBU DI ${c.name.toUpperCase()}',
              description:
              'Aktivis pemuda dan penyiar komunitas di ${c.name} mencurigai ${state.languageName} sebagai bentuk hegemoni baru yang hendak menghapus tradisi lisan lokal mereka.',
              options: [
                if (hasPacifier)
                  DilemmaOption(
                    label:
                    'Selaraskan Irama Tonal & Tradisi Lisan (Kunci Setup Awal)',
                    effectSummary:
                    'GRATIS • Disambut hangat generasi muda (+20% Keterbukaan, -18% Purisme)',
                    cipCost: 0,
                    opennessDelta: 0.20,
                    prideDelta: -0.18,
                    prestigeDelta: 3.0,
                    isTraitOption: true,
                    traitBadge:
                    state.phonologyStyle == PhonologyStyle.tonalMelodic
                        ? 'Kunci Fonologi Tonal [♪]'
                        : 'Kunci Rumpun Niger-Kongo',
                  ),
                DilemmaOption(
                  label: 'Bentuk Piagam Radio Komunitas Dwibahasa (6 CIP)',
                  effectSummary:
                  'Menjamin koeksistensi bahasa daerah di ${c.name} (-15% Purisme)',
                  cipCost: 6,
                  opennessDelta: 0.14,
                  prideDelta: -0.15,
                ),
                DilemmaOption(
                  label: 'Gusur Bahasa Lokal demi Efisiensi Tunggal',
                  effectSummary:
                  'Gratis, tetapi meletuskan Boikot Dekolonisasi & Oposisi di Dewan PBB!',
                  cipCost: 0,
                  prideDelta: 0.16,
                  threatDelta: 0.08,
                  triggeredCrisisId: RegionalCrisis.decolonizationBoycott.name,
                  triggeredCrisisDays: 35,
                ),
              ],
            );
          }
          break;

        case 'Eropa Barat & Utara':
          final aggravated = state.doctrine == LanguageDoctrine.tradePidgin ||
              state.phonologyStyle == PhonologyStyle.analyticIsolating;
          final threshold = aggravated ? 0.14 : 0.22;
          if (c.isTier1Economy &&
              c.adoptionRatio >= threshold &&
              state.globalPrestige < 55.0) {
            triggeredRegionalEvents.add(region);
            final hasPacifier =
                state.doctrine == LanguageDoctrine.technocratic ||
                    state.phonologyStyle ==
                        PhonologyStyle.harmonicAgglutinative ||
                    state.playerFamily == LanguageFamily.indoEuroWest;
            return DilemmaEvent(
              id: 'reg_west_eu_${c.id}',
              macroRegion: region,
              targetCountryId: c.id,
              title:
              'SIDANG AKADEMI KERAJAAN & PROTEKSI BAHASA DI ${c.name.toUpperCase()}',
              description:
              'Lembaga bahasa resmi di ${c.name} mencap ${state.languageName} sebagai jargon populer yang belum memenuhi standar akademik tinggi. Mereka mengusulkan kuota ketat dan denda penyiaran!',
              options: [
                if (hasPacifier)
                  DilemmaOption(
                    label:
                    'Paparkan Presisi Morfologi & Sains (Kunci Setup Awal)',
                    effectSummary:
                    'GRATIS • Diakui akademisi Eropa (+5 Akademik, +15% Keterbukaan)',
                    cipCost: 0,
                    opennessDelta: 0.15,
                    prideDelta: -0.15,
                    prestigeDelta: 5.0,
                    isTraitOption: true,
                    traitBadge: state.doctrine == LanguageDoctrine.technocratic
                        ? 'Kunci Doktrin Teknokrat'
                        : 'Kunci Struktur Akademik',
                  ),
                DilemmaOption(
                  label:
                  'Sponsori Konsorsium Riset & Kamus Universitas (8 CIP)',
                  effectSummary:
                  'Membatalkan kuota di ${c.name} (+3 Akademik, -12% Purisme)',
                  cipCost: 8,
                  opennessDelta: 0.12,
                  prideDelta: -0.12,
                  prestigeDelta: 3.0,
                ),
                DilemmaOption(
                  label: 'Cemooh Elitisme Akademi & Banjiri Pasar Media',
                  effectSummary:
                  'Gratis, tetapi meletuskan Dekrit Kuota Akademi (-45% Atap Adopsi)!',
                  cipCost: 0,
                  prestigeDelta: -3.0,
                  triggeredCrisisId: RegionalCrisis.royalAcademyQuota.name,
                  triggeredCrisisDays: 35,
                ),
              ],
            );
          }
          break;

        case 'Eropa Timur & Eurasia':
          final aggravated = state.playerFamily == LanguageFamily.indoEuroWest;
          final threshold = aggravated ? 0.15 : 0.22;
          if (c.neighbors.length >= 3 && c.adoptionRatio >= threshold) {
            triggeredRegionalEvents.add(region);
            final hasPacifier =
                state.playerFamily == LanguageFamily.indoEuroSlavic ||
                    state.playerFamily == LanguageFamily.turkicUralic ||
                    state.phonologyStyle ==
                        PhonologyStyle.harmonicAgglutinative;
            return DilemmaEvent(
              id: 'reg_eurasia_${c.id}',
              macroRegion: region,
              targetCountryId: c.id,
              title:
              'SENGKETA KORIDOR KERETA & PERBATASAN DI ${c.name.toUpperCase()}',
              description:
              'Otoritas keamanan lintas batas di ${c.name} mencurigai jaringan komunitas ${state.languageName} di sepanjang stasiun kereta Eurasia sebagai instrumen infiltrasi geopolitik asing.',
              options: [
                if (hasPacifier)
                  const DilemmaOption(
                    label:
                    'Rekatkan Kekerabatan Koridor Stepa-Slavia (Kunci Setup Awal)',
                    effectSummary:
                    'GRATIS • Jalur kereta terbuka lebar (+18% Keterbukaan, -16% Purisme)',
                    cipCost: 0,
                    opennessDelta: 0.18,
                    prideDelta: -0.16,
                    isTraitOption: true,
                    traitBadge: 'Kunci Kekerabatan Eurasia',
                  ),
                DilemmaOption(
                  label: 'Teken Traktat Logistik Dwibahasa Perbatasan (7 CIP)',
                  effectSummary:
                  'Menjaga koridor darat tetap aman di ${c.name} (-12% Purisme)',
                  cipCost: 7,
                  opennessDelta: 0.10,
                  prideDelta: -0.12,
                ),
                DilemmaOption(
                  label: 'Paksakan Sirkulasi Logistik Tanpa Izin Parlemen',
                  effectSummary:
                  'Gratis, tetapi meletuskan Blokade Koridor Kereta Eurasia (Jalur darat putus)!',
                  cipCost: 0,
                  threatDelta: 0.08,
                  triggeredCrisisId:
                  RegionalCrisis.eurasianCorridorBlockade.name,
                  triggeredCrisisDays: 35,
                ),
              ],
            );
          }
          break;

        case 'Benua Amerika':
          if (!state.digitalEra) continue;
          final aggravated =
              state.writingScript == WritingScript.logographic;
          final threshold = aggravated ? 0.16 : 0.24;
          if (c.adoptionRatio >= threshold) {
            triggeredRegionalEvents.add(region);
            final hasPacifier =
                state.writingScript == WritingScript.phonemicAlphabet ||
                    state.doctrine == LanguageDoctrine.popSlang;
            return DilemmaEvent(
              id: 'reg_americas_${c.id}',
              macroRegion: region,
              targetCountryId: c.id,
              title:
              'SERANGAN BALIK KARTEL STREAMING & SILIKON DI ${c.name.toUpperCase()}',
              description:
              'Konglomerat hiburan dan raksasa teknologi di ${c.name} khawatir dominasi ${state.languageName} meruntuhkan monopoli sindikasi global mereka. Mereka siap merilis mesin sulih suara AI gratis untuk membuat penonton tak perlu lagi belajar bahasa Anda!',
              options: [
                if (hasPacifier)
                  DilemmaOption(
                    label:
                    'Banjiri Algoritma Pop & Papan Ketik Fonemis (Kunci Setup Awal)',
                    effectSummary:
                    'GRATIS • Kartel media justru ikut mengadopsi (+16% Keterbukaan, -5% AI Lawan)',
                    cipCost: 0,
                    opennessDelta: 0.16,
                    aiDelta: -0.05,
                    prestigeDelta: 3.0,
                    isTraitOption: true,
                    traitBadge:
                    state.writingScript == WritingScript.phonemicAlphabet
                        ? 'Kunci Alfabet Fonemis [Aa]'
                        : 'Kunci Doktrin Gelombang Pop',
                  ),
                DilemmaOption(
                  label: 'Beli Hak Sindikasi Eksklusif & Studio Lokal (8 CIP)',
                  effectSummary:
                  'Menghentikan proyek dubbing AI di ${c.name} (-4% AI, +12% Keterbukaan)',
                  cipCost: 8,
                  opennessDelta: 0.12,
                  aiDelta: -0.04,
                ),
                DilemmaOption(
                  label: 'Boikot Balik Platform Mereka Tanpa Kompromi',
                  effectSummary:
                  'Gratis, tetapi meletuskan Perang Sulih Suara AI Silikon (Riset AI +35% lebih cepat)!',
                  cipCost: 0,
                  aiDelta: 0.04,
                  threatDelta: 0.08,
                  triggeredCrisisId: RegionalCrisis.siliconAiDubbingWar.name,
                  triggeredCrisisDays: 40,
                ),
              ],
            );
          }
          break;
      }
    }
    return null;
  }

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

    void add(
        Country c,
        BubbleType type,
        int reward, {
          required String headline,
          required String detail,
        }) {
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
          headline: headline,
          detail: detail,
        ),
      );
    }

    bool crossed(double a, double b, double t) => a < t && b >= t;

    for (final arc in newArcs) {
      if (!arc.isRivalCounter) continue;
      final idx = after.indexWhere((c) => c.id == arc.toCountryId);
      if (idx != -1) {
        add(
          after[idx],
          BubbleType.rivalBacklash,
          4,
          headline: 'Tangkis Rival',
          detail:
          'Bentengi komunitas ${after[idx].name} dari kampanye blok lawan',
        );
      }
    }

    final n = min(before.length, after.length);
    for (int i = 0; i < n; i++) {
      final p = before[i];
      final c = after[i];
      if (p.id != c.id) continue;

      if ((c.activeCrisis == RegionalCrisis.superpowerPressure ||
          c.activeCrisis == RegionalCrisis.algorithmCensorship ||
          c.activeCrisis == RegionalCrisis.greatFirewallLockdown ||
          c.activeCrisis == RegionalCrisis.siliconAiDubbingWar) &&
          c.activeCrisis != p.activeCrisis) {
        add(
          c,
          BubbleType.rivalBacklash,
          4,
          headline: 'Pertahanan Siber',
          detail: 'Lindungi jaringan ${state.languageName} di ${c.name}',
        );
      }

      final newBoycott = (c.activeCrisis == RegionalCrisis.nationalistBoycott ||
          c.activeCrisis == RegionalCrisis.classicalPurismFatwa ||
          c.activeCrisis == RegionalCrisis.decolonizationBoycott ||
          c.activeCrisis == RegionalCrisis.royalAcademyQuota) &&
          c.activeCrisis != p.activeCrisis;
      final newRevolt = c.activeCrisis == RegionalCrisis.undergroundRevolt &&
          p.activeCrisis != RegionalCrisis.undergroundRevolt;
      if (newBoycott || newRevolt) {
        add(
          c,
          BubbleType.purism,
          4,
          headline: 'Dialog Darurat',
          detail: 'Redakan ketegangan kelompok nasionalis di ${c.name}',
        );
      } else if (c.resistanceStage > p.resistanceStage) {
        add(
          c,
          BubbleType.purism,
          3,
          headline: 'Lobi Parlemen',
          detail: 'Jawab kritik politisi lokal di parlemen ${c.name}',
        );
      } else if (c.isCoerced &&
          crossed(p.undergroundResistance, c.undergroundResistance, 0.6)) {
        add(
          c,
          BubbleType.purism,
          4,
          headline: 'Redam Gejolak',
          detail: 'Tenangkan penolakan sekolah bawah tanah di ${c.name}',
        );
      }

      if (c.totalSpeakers > 0) {
        final bandBefore = (p.dialectDrift * 4).floor();
        final bandAfter = (c.dialectDrift * 4).floor();
        final newCreole = (c.activeCrisis == RegionalCrisis.wildCreolization ||
            c.activeCrisis == RegionalCrisis.archipelagoPidginSplit) &&
            c.activeCrisis != p.activeCrisis;
        if (newCreole || (bandAfter > bandBefore && bandAfter >= 1)) {
          add(
            c,
            BubbleType.dialectWarning,
            3,
            headline: 'Kamus Baku',
            detail: 'Selaraskan ejaan & kosakata daerah di ${c.name}',
          );
        }
      }

      if (p.totalSpeakers == 0 && c.totalSpeakers > 0) {
        add(
          c,
          BubbleType.trend,
          4,
          headline: 'Pos Perbatasan',
          detail: 'Dukung komunitas perbatasan di ${c.name}',
        );
      } else if (crossed(p.deepFluencyRatio, c.deepFluencyRatio, 0.15) ||
          crossed(p.deepFluencyRatio, c.deepFluencyRatio, 0.45)) {
        add(
          c,
          BubbleType.trend,
          5,
          headline: 'Forum Akademia',
          detail: 'Kukuhkan asosiasi profesional fasih di ${c.name}',
        );
      } else if (crossed(p.adoptionRatio, c.adoptionRatio, 0.10) ||
          crossed(p.adoptionRatio, c.adoptionRatio, 0.25) ||
          crossed(p.adoptionRatio, c.adoptionRatio, 0.50)) {
        add(
          c,
          BubbleType.trend,
          3,
          headline: c.hasMajorSeaport ? 'Kontrak Dermaga' : 'Pameran Sastra',
          detail: 'Perluas jaringan niaga & literasi di ${c.name}',
        );
      } else if (p.activeCampaignDays > 0 && c.activeCampaignDays == 0) {
        add(
          c,
          BubbleType.trend,
          4,
          headline: 'Panen Program',
          detail: 'Evaluasi keberhasilan operasi budaya di ${c.name}',
        );
      }
    }

    if (_rng.nextDouble() < 0.12 * chanceMult) {
      final growing = after
          .where((c) =>
      c.officialStatus != OfficialLanguageStatus.unrecognized &&
          c.netDailyChange > 0)
          .toList();
      if (growing.isNotEmpty) {
        final pick = growing[_rng.nextInt(growing.length)];
        final titles = [
          ('Bursa Niaga', 'Kamar dagang ${pick.name} mengadopsi kontrak kita'),
          ('Festival Buku', 'Pameran terjemahan sastra di ${pick.name}'),
          ('Pertukaran Guru', 'Delegasi pengajar disambut hangat di ${pick.name}'),
        ];
        final t = titles[_rng.nextInt(titles.length)];
        add(
          pick,
          BubbleType.trend,
          3,
          headline: t.$1,
          detail: t.$2,
        );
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
        final pick = purist[_rng.nextInt(purist.length)];
        add(
          pick,
          BubbleType.purism,
          3,
          headline: 'Dialog Budaya',
          detail: 'Rangkul budayawan konservatif di ${pick.name}',
        );
      }
    }
    if (_rng.nextDouble() < 0.05 * diff.bubbleChanceMult) {
      final drifting = after
          .where((c) => c.totalSpeakers > 0 && c.dialectDrift > 0.35)
          .toList();
      if (drifting.isNotEmpty) {
        final pick = drifting[_rng.nextInt(drifting.length)];
        add(
          pick,
          BubbleType.dialectWarning,
          3,
          headline: 'Komisi Ejaan',
          detail: 'Tertibkan penyimpangan dialek pasar di ${pick.name}',
        );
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
        '+${dp.councilRewardCIP} CIP, +6 Akademik${state.digitalEra ? ' & Riset AI Lawan -6%' : ''}',
        failEffectText:
        '-${dp.councilFailPrestige.round()} Akademik, -$lossPct% Simpatisan di negara Oposisi${state.digitalEra ? ' & Riset AI Lawan +6%' : ''}',
        daysUntilVote: 35,
      ),
      if (state.digitalEra) CouncilResolution(
        id: 'res_digital_charter',
        title: 'TRAKTAT KEDAULATAN ALGORITMA & RUANG SIBER',
        description:
        'Kaukus adidaya mengajukan audit terhadap penyebaran konten ${state.languageName} di jaringan global.',
        passEffectText:
        '+${dp.councilRewardCIP} CIP, +6 Akademik & Membuka Blokade Perbatasan',
        failEffectText:
        '-${dp.councilFailPrestige.round()} Akademik, Riset AI +6% & -$lossPct% Simpatisan di negara Oposisi',
        daysUntilVote: 35,
      ),
    ];
    return resolutions[_rng.nextInt(resolutions.length)];
  }

  DilemmaEvent _generateRandomDilemma() {
    if (!state.digitalEra) {
      final school = _rng.nextBool();
      return DilemmaEvent(
        id: school ? 'school_language' : 'local_press',
        targetCountryId: 'GLOBAL',
        title: school ? 'Bahasa di ruang kelas' : 'Hak cetak kamus',
        description: school
            ? 'Para guru ingin mengajar ${state.languageName} berdampingan dengan bahasa ibu murid. Dewan penguji meminta satu buku baku untuk semua sekolah.'
            : 'Percetakan daerah ingin menerbitkan kamus ${state.languageName} dengan ejaan setempat. Siapa yang berhak menentukan ejaan?',
        options: [
          DilemmaOption(
            label: school ? 'Susun buku dwibahasa' : 'Biayai penyunting daerah',
            effectSummary: '4 CIP • Keterbukaan +8%, gesekan −6%',
            cipCost: 4, opennessDelta: 0.08, threatDelta: -0.06,
          ),
          DilemmaOption(
            label: school ? 'Gunakan buku baku' : 'Pusat menentukan ejaan',
            effectSummary: 'Gratis • Fragmentasi −10%, gesekan +4%',
            cipCost: 0, driftDelta: -0.10, threatDelta: 0.04,
          ),
        ],
      );
    }
    final hasUnicodeTech =
    _unlockedTechIds().contains('ling_typewriter_unicode');
    final dilemmas = [
      DilemmaEvent(
        id: 'dilemma_script_reform',
        title: 'SIDANG ISO: TUNTUTAN STANDARISASI AKSARA DIGITAL',
        description:
        'Konsorsium telekomunikasi dunia menolak mendukung karakter khusus ${state.languageName} kecuali Anda menyederhanakan ortografi.',
        targetCountryId: 'GLOBAL',
        options: [
          if (state.writingScript == WritingScript.phonemicAlphabet ||
              hasUnicodeTech)
            DilemmaOption(
              label: hasUnicodeTech
                  ? 'Gunakan Standar Unicode Terdaftar (Kunci Kebijakan)'
                  : 'Kompatibilitas ASCII/UTF-8 Bawaan (Kunci Setup Awal)',
              effectSummary:
              'GRATIS • Standar aksara Anda langsung disahkan (+8% Keterbukaan, +3 Akademik)',
              cipCost: 0,
              opennessDelta: 0.08,
              prestigeDelta: 3.0,
              isTraitOption: true,
              traitBadge: hasUnicodeTech
                  ? 'Kunci Standar Unicode'
                  : 'Kunci Alfabet Fonemis [Aa]',
            ),
          const DilemmaOption(
            label: 'Sederhanakan Ortografi (Biaya 6 CIP)',
            effectSummary: '+Keterbukaan Global, -Gesekan Dunia',
            cipCost: 6,
            opennessDelta: 0.08,
            threatDelta: -0.08,
          ),
          const DilemmaOption(
            label: 'Pertahankan Kemurnian Aksara Klasik',
            effectSummary: '-Fragmentasi Dialek secara drastis, namun +Gesekan',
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
        options: [
          if (state.phonologyStyle == PhonologyStyle.harmonicAgglutinative ||
              state.doctrine == LanguageDoctrine.technocratic)
            const DilemmaOption(
              label: 'Umpankan Morfologi Polimorfik Rumit (Kunci Setup Awal)',
              effectSummary:
              'GRATIS • Merusak akurasi model AI lawan (-8% Riset AI Translator)',
              cipCost: 0,
              aiDelta: -0.08,
              prestigeDelta: 2.0,
              isTraitOption: true,
              traitBadge: 'Kunci Struktur Kompleks [≋]',
            ),
          const DilemmaOption(
            label: 'Enkripsi & Tolak Akses Korpus (5 CIP)',
            effectSummary: 'Memundurkan riset AI Translator (-6% AI)',
            cipCost: 5,
            aiDelta: -0.06,
          ),
          const DilemmaOption(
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

    final purismDrop =
    state.writingScript == WritingScript.abugidaSyllabary ? 0.08 : 0.05;
    final driftDrop =
    state.writingScript == WritingScript.logographic ? 0.28 : 0.20;

    String countryName = bubble.countryId;
    final updatedCountries = state.countries.map((c) {
      if (c.id == bubble.countryId) {
        countryName = c.name;
        if (bubble.type == BubbleType.purism) {
          return c.copyWith(
            linguisticPride: (c.linguisticPride - purismDrop).clamp(0.05, 1.0),
          );
        } else if (bubble.type == BubbleType.dialectWarning) {
          return c.copyWith(
            dialectDrift: (c.dialectDrift - driftDrop).clamp(0.0, 1.0),
          );
        } else if (bubble.type == BubbleType.trend &&
            c.officialStatus != OfficialLanguageStatus.unrecognized) {
          final boost = min(2500, c.unawarePopulation);
          return c.copyWith(passiveLearners: c.passiveLearners + boost);
        }
      }
      return c;
    }).toList();

    state = state.copyWith(
      countries: updatedCountries,
      culturalPoints: state.culturalPoints + bubble.rewardCIP,
      activeBubbles: remaining,
    );

    _pushNews(
      '${bubble.headline} (+${bubble.rewardCIP} CIP): ${bubble.detail}.',
      countryName,
      state.playerColor,
    );
  }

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
    final docMult =
    state.doctrine == LanguageDoctrine.imperialDecree ? 0.8 : 1.0;
    return (playerWingBaseCosts[n] * diff.techCostMult * docMult).round();
  }

  String wingButtonHint() {
    final n = state.playerWings.length;
    if (n >= maxPlayerWings) {
      return 'Ketiga slot sayap sudah terpakai. Pertahankan adopsi di atas '
          '${(wingCollapseAdoption * 100).round()}% agar sayap tidak runtuh.';
    }
    return 'TAHAN tombol lalu SERET ke negara sasaran. Biaya sayap ke-${n + 1}: '
        '${_nextWingCost()} CIP. Syarat: adopsi >= '
        '${(wingMinAdoption * 100).round()}%, fasih+asli >= '
        '${(wingMinDeepFluency * 100).round()}%, Akademik >= '
        '${wingMinPrestige.round()}.';
  }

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
          false, 'Butuh Wibawa Akademik >= ${wingMinPrestige.round()}', cost);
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
      return WingCheck(
          false, 'Kawasan ini baru kehilangan sayap ($cd hari)', cost);
    }
    if (c.isBorderClosed || c.hasCrisis) {
      return WingCheck(
          false, 'Negara sedang krisis / perbatasan tertutup', cost);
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
      return c.copyWith(
        linguisticPride: (c.linguisticPride + 0.08).clamp(0.05, 1.0),
        undergroundResistance:
        (c.undergroundResistance + 0.05).clamp(0.0, 1.0),
      );
    }).toList();

    final log = List<String>.from(state.chronicleLog)
      ..add('${state.currentDate.toString().split(' ')[0]}: Sayap ekspansi '
          'didirikan di ${country.name}.');
    final artifacts = [
      '${state.currentDate.year} • Pangkalan Sayap Regional ${country.name} (${country.macroRegion})',
      ...state.culturalArtifacts,
    ];

    state = state.copyWith(
      countries: updatedCountries,
      playerWings: [
        ...state.playerWings,
        PlayerWing(countryId: countryId, foundedDay: daysElapsed),
      ],
      globalThreat: (state.globalThreat + diff.wingThreatRise).clamp(0.0, 1.0),
      chronicleLog: log,
      culturalArtifacts: artifacts,
    );
    _pushNews(
      'SAYAP EKSPANSI ${state.languageName.toUpperCase()} berdiri di ${country.name}! '
          'Dunia mulai waspada.',
      country.name,
      state.playerColor,
    );
    _checkAndRewardEraMandate();
    return WingCheck(true, 'Sayap berdiri di ${country.name}!', check.cost);
  }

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
              'karena penutur anjlok (-4 Akademik).',
          nm,
          Colors.redAccent,
        );
        log.add(
            '${state.currentDate.toString().split(' ')[0]}: Sayap di $nm runtuh.');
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

  void toggleAutoCollectYellow() {
    state = state.copyWith(autoCollectYellow: !state.autoCollectYellow);
  }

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
    _pushNews(text, 'Global', state.playerColor);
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
    if (state.status != GameStatus.playing || state.activeDilemma != null) return;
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