import 'dart:convert';
import '../../map/domain/atlas.dart';

import '../domain/commonwealth.dart';
import 'save_file.dart' if (dart.library.js_interop) 'save_web.dart';
import '../../map/domain/map_event.dart';
import '../domain/bases.dart';
import '../domain/country.dart';
import '../domain/game_state.dart';
import '../domain/language_family.dart';
import '../domain/regional_politics.dart';
import '../domain/rival_language.dart';

class SavedCampaignSummary {
  final String languageName;
  final String difficulty;
  final DateTime currentDate;
  final double hegemonyPct;
  final Map<String, dynamic> rawPayload;

  const SavedCampaignSummary({
    required this.languageName,
    required this.difficulty,
    required this.currentDate,
    required this.hegemonyPct,
    required this.rawPayload,
  });
}

class CampaignSaveStorage {
  static const String _fileName = 'linguistic_hegemony_autosave.json';

  static Future<bool> saveCampaign({
    required GameState state,
    required List<String> unlockedTechIds,
    required int daysElapsed,
    required List<String> infectedMilestones,
    required List<String> fluencyMilestones,
    List<String> triggeredRegionalEvents = const [],
  }) async {
    try {
      final data = {
        'atlasVersion': 1,
        'languageName': state.languageName,
        'commonwealth': state.commonwealth?.toJson(),
        'world': state.world.toJson(),
        'playerFamily': state.playerFamily.name,
        'doctrine': state.doctrine.name,
        'writingScript': state.writingScript.name,
        'phonologyStyle': state.phonologyStyle.name,
        'playerColorValue': state.playerColorValue,
        'difficulty': state.difficulty,
        'culturalPoints': state.culturalPoints,
        'currentDate': state.currentDate.toIso8601String(),
        'aiTranslationProgress': state.aiTranslationProgress,
        'globalThreat': state.globalThreat,
        'globalVirality': state.globalVirality,
        'globalPrestige': state.globalPrestige,
        'globalCommercial': state.globalCommercial,
        'globalPedagogy': state.globalPedagogy,
        'globalDominance': state.globalDominance,
        'globalDriftRisk': state.globalDriftRisk,
        'isCouncilUnlocked': state.isCouncilUnlocked,
        'activeResolution': state.activeResolution == null
            ? null
            : {
          'id': state.activeResolution!.id,
          'title': state.activeResolution!.title,
          'description': state.activeResolution!.description,
          'passEffectText': state.activeResolution!.passEffectText,
          'failEffectText': state.activeResolution!.failEffectText,
          'daysUntilVote': state.activeResolution!.daysUntilVote,
        },
        'colorMode': state.colorMode.name,
        'techApplied': state.techApplied,
        'builtWonders': state.macroWonders
            .where((w) => w.isBuilt)
            .map((w) => w.macroRegion)
            .toList(),
        'chronicleLog': state.chronicleLog,
        'completedMandates': state.completedMandates,
        'culturalArtifacts': state.culturalArtifacts,
        'totalCoercionsUsed': state.totalCoercionsUsed,
        'rivalCounterAttacksFaced': state.rivalCounterAttacksFaced,
        'autoCollectYellow': state.autoCollectYellow,
        'autoPause': state.autoPause.name,
        'gameSpeed': state.gameSpeed,
        'playerHubId': state.playerHubId,
        'playerWings': state.playerWings.map((w) => w.toJson()).toList(),
        'baseDisruptDays': state.baseDisruptDays,
        'wingRegionCooldown': state.wingRegionCooldown,
        'hegemonyPct': (state.globalHegemonyProgress * 100),
        'daysElapsed': daysElapsed,
        'unlockedTechIds': unlockedTechIds,
        'infectedMilestones': infectedMilestones,
        'fluencyMilestones': fluencyMilestones,
        'triggeredRegionalEvents': triggeredRegionalEvents,
        'history': state.history.map((h) => h.toJson()).toList(),
        'rivals': state.rivals?.toJson(),
        'countries': state.countries
            .map((c) => {
          'id': c.id,
          'passiveLearners': c.passiveLearners,
          'fluentSpeakers': c.fluentSpeakers,
          'nativeSpeakers': c.nativeSpeakers,
          'netDailyChange': c.netDailyChange,
          'linguisticPride': c.linguisticPride,
          'culturalOpenness': c.culturalOpenness,
          'dialectDrift': c.dialectDrift,
          'rivalDominance': c.rivalDominance,
          'isBorderClosed': c.isBorderClosed,
          'hasCulturalWonder': c.hasCulturalWonder,
          'resistanceStage': c.resistanceStage,
          'officialStatus': c.officialStatus.name,
          'isCoerced': c.isCoerced,
          'undergroundResistance': c.undergroundResistance,
          'isLobbiedInCouncil': c.isLobbiedInCouncil,
          'coercionCooldown': c.coercionCooldown,
          'activeCrisis': c.activeCrisis.name,
          'crisisDaysRemaining': c.crisisDaysRemaining,
          'activeCampaignName': c.activeCampaignName,
          'activeCampaignDays': c.activeCampaignDays,
        })
            .toList(),
      };
      await writeSave(_fileName, jsonEncode(data));
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<SavedCampaignSummary?> peekSavedCampaign() async {
    try {
      final content = await readSave(_fileName);
      if (content == null) return null;
      final map = jsonDecode(content) as Map<String, dynamic>;
      return SavedCampaignSummary(
        languageName: map['languageName'] as String? ?? 'Neo-Nusantara',
        difficulty: map['difficulty'] as String? ?? 'Normal',
        currentDate: DateTime.tryParse(map['currentDate'] as String? ?? '') ??
            DateTime(1900, 1, 1),
        hegemonyPct: (map['hegemonyPct'] as num?)?.toDouble() ?? 0.0,
        rawPayload: map,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearSave() async {
    try {
      await clearSaveFile(_fileName);
    } catch (_) {}
  }

  static GameState reconstructGameState(
      Map<String, dynamic> map,
      List<Country> baseCountries,
      ) {
    final countryMap = <String, Map<String, dynamic>>{};
    for (final item in (map['countries'] as List<dynamic>? ?? [])) {
      final m = item as Map<String, dynamic>;
      countryMap[m['id'] as String] = m;
    }

    // Older saves had one record for each of 62 macro regions. Partition
    // each speaker cohort across the successor territories, preserving sums.
    if (map['atlasVersion'] == null) {
      for (final entry in countryMap.entries.toList()) {
        final group = baseCountries.where(
          (c) => atlas1900[c.id]?.profile == entry.key,
        ).toList();
        if (group.length < 2 || group.any((c) =>
            c.id != entry.key && countryMap.containsKey(c.id))) {
          continue;
        }
        // Allocate each group from its remaining capacity. Rounding a
        // cumulative fraction independently for each tier can yield -1.
        final capacity = {for (final c in group) c.id: c.totalPopulation};
        for (final c in group) {
          countryMap[c.id] = {...entry.value, 'id': c.id};
        }
        for (final field in ['nativeSpeakers','fluentSpeakers','passiveLearners','netDailyChange']) {
          final delta = field == 'netDailyChange';
          var left = (entry.value[field] as num?)?.toInt() ?? 0;
          var pool = group.fold<int>(0, (n, c) =>
              n + (delta ? c.totalPopulation : capacity[c.id]!));
          for (final c in group) {
            final available = delta ? c.totalPopulation : capacity[c.id]!;
            final part = pool == 0 ? 0 : (left * (available / pool)).round();
            countryMap[c.id]![field] = part;
            if (!delta) capacity[c.id] = available - part;
            left -= part;
            pool -= available;
          }
        }
      }
    }
    final politics = map['world'] == null ? const WorldPolitics() : WorldPolitics.fromJson(map['world']);
    final restoredCountries = baseCountries.map((original) {
      final c = politics.named(original);
      final saved = countryMap[c.id];
      if (saved == null) return c;
      final crisisName = saved['activeCrisis'] as String? ?? 'none';
      final crisis = RegionalCrisis.values.firstWhere(
            (e) => e.name == crisisName,
        orElse: () => RegionalCrisis.none,
      );
      final statusName = saved['officialStatus'] as String? ?? 'unrecognized';
      final officialStatus = OfficialLanguageStatus.values.firstWhere(
            (e) => e.name == statusName,
        orElse: () => OfficialLanguageStatus.unrecognized,
      );
      return c.copyWith(
        passiveLearners: (saved['passiveLearners'] as num?)?.toInt() ?? 0,
        fluentSpeakers: (saved['fluentSpeakers'] as num?)?.toInt() ?? 0,
        nativeSpeakers: (saved['nativeSpeakers'] as num?)?.toInt() ?? 0,
        netDailyChange: (saved['netDailyChange'] as num?)?.toInt() ?? 0,
        linguisticPride:
        (saved['linguisticPride'] as num?)?.toDouble() ?? c.linguisticPride,
        culturalOpenness: (saved['culturalOpenness'] as num?)?.toDouble() ??
            c.culturalOpenness,
        dialectDrift: (saved['dialectDrift'] as num?)?.toDouble() ?? 0.0,
        rivalDominance:
        (saved['rivalDominance'] as num?)?.toDouble() ?? c.rivalDominance,
        isBorderClosed: saved['isBorderClosed'] as bool? ?? false,
        hasCulturalWonder: saved['hasCulturalWonder'] as bool? ?? false,
        resistanceStage: (saved['resistanceStage'] as num?)?.toInt() ?? 0,
        officialStatus: officialStatus,
        isCoerced: saved['isCoerced'] as bool? ?? false,
        undergroundResistance:
        (saved['undergroundResistance'] as num?)?.toDouble() ?? 0.0,
        isLobbiedInCouncil: saved['isLobbiedInCouncil'] as bool? ?? false,
        coercionCooldown: (saved['coercionCooldown'] as num?)?.toInt() ?? 0,
        activeCrisis: crisis,
        crisisDaysRemaining:
        (saved['crisisDaysRemaining'] as num?)?.toInt() ?? 0,
        activeCampaignName: saved['activeCampaignName'] as String?,
        clearCampaignName: saved['activeCampaignName'] == null,
        activeCampaignDays:
        (saved['activeCampaignDays'] as num?)?.toInt() ?? 0,
      );
    }).toList();

    final builtSet =
    ((map['builtWonders'] as List<dynamic>?) ?? []).cast<String>().toSet();
    final restoredWonders = initialMacroWonders
        .map((w) => w.copyWith(isBuilt: builtSet.contains(w.macroRegion)))
        .toList();

    final restoredHistory = ((map['history'] as List<dynamic>?) ?? [])
        .map((h) => HistoricalSnapshot.fromJson(h as Map<String, dynamic>))
        .toList();

    final family = LanguageFamily.values.firstWhere(
          (e) => e.name == map['playerFamily'],
      orElse: () => LanguageFamily.austronesian,
    );
    final doctrine = LanguageDoctrine.values.firstWhere(
          (e) => e.name == map['doctrine'],
      orElse: () => LanguageDoctrine.tradePidgin,
    );
    final script = WritingScript.values.firstWhere(
          (e) => e.name == map['writingScript'],
      orElse: () => WritingScript.phonemicAlphabet,
    );
    final phonology = PhonologyStyle.values.firstWhere(
          (e) => e.name == map['phonologyStyle'],
      orElse: () => PhonologyStyle.analyticIsolating,
    );
    final playerColorValue =
        (map['playerColorValue'] as num?)?.toInt() ?? 0xFF00ADB5;

    final restoredRivals = RivalWorld.fromJson(
      map['rivals'] as Map<String, dynamic>?,
      restoredCountries,
    );

    String? hubId = map['playerHubId'] as String?;
    if (hubId == null) {
      int bestSpeakers = 0;
      for (final c in restoredCountries) {
        if (c.totalSpeakers > bestSpeakers) {
          bestSpeakers = c.totalSpeakers;
          hubId = c.id;
        }
      }
    }
    final restoredWings = ((map['playerWings'] as List<dynamic>?) ?? [])
        .map((w) => PlayerWing.fromJson(w as Map<String, dynamic>))
        .where((w) => w.countryId.isNotEmpty)
        .toList();
    final restoredCooldown = <String, int>{};
    (map['wingRegionCooldown'] as Map<String, dynamic>? ?? {})
        .forEach((k, v) => restoredCooldown[k] = (v as num).toInt());

    CouncilResolution? restoredResolution;
    final rawRes = map['activeResolution'];
    if (rawRes is Map<String, dynamic> &&
        ((rawRes['id'] as String?)?.isNotEmpty ?? false)) {
      restoredResolution = CouncilResolution(
        id: rawRes['id'] as String,
        title: rawRes['title'] as String? ?? '',
        description: rawRes['description'] as String? ?? '',
        passEffectText: rawRes['passEffectText'] as String? ?? '',
        failEffectText: rawRes['failEffectText'] as String? ?? '',
        daysUntilVote: (rawRes['daysUntilVote'] as num?)?.toInt() ?? 20,
      );
    }

    final restoredColorMode = MapColorMode.values.firstWhere(
          (e) => e.name == map['colorMode'],
      orElse: () => MapColorMode.political,
    );

    final restoredTechApplied = <String, List<double>>{};
    (map['techApplied'] as Map<String, dynamic>? ?? {}).forEach((k, v) {
      final list =
      (v as List<dynamic>).map((e) => (e as num).toDouble()).toList();
      if (list.length >= 5) restoredTechApplied[k] = list;
    });

    final date = DateTime.tryParse(map['currentDate'] as String? ?? '') ?? DateTime(1900);
    final campaign = map['commonwealth'] == null
        ? Commonwealth.found().advance(date.year)
        : Commonwealth.fromJson(map['commonwealth']);
    return GameState(
      world: politics,
      commonwealth: hubId != null && atlas1900.containsKey(hubId)
          ? campaign.underCharter(politics.government(hubId))
          : campaign,
      languageName: map['languageName'] as String? ?? 'Neo-Nusantara',
      playerFamily: family,
      doctrine: doctrine,
      writingScript: script,
      phonologyStyle: phonology,
      playerColorValue: playerColorValue,
      difficulty: map['difficulty'] as String? ?? 'Normal',
      culturalPoints: (map['culturalPoints'] as num?)?.toInt() ?? 15,
      currentDate: date,
      pauseReason: PauseReason.restored,
      autoPause: AutoPause.values.firstWhere(
        (value) => value.name == map['autoPause'],
        orElse: () => AutoPause.important,
      ),
      activeResolution: restoredResolution,
      colorMode: restoredColorMode,
      techApplied: restoredTechApplied,
      gameSpeed: const [1, 2, 4].firstWhere(
        (speed) => speed == map['gameSpeed'],
        orElse: () => 1,
      ),
      aiTranslationProgress:
      (map['aiTranslationProgress'] as num?)?.toDouble() ?? 0.0,
      globalThreat: (map['globalThreat'] as num?)?.toDouble() ?? 0.05,
      globalVirality: (map['globalVirality'] as num?)?.toDouble() ?? 12.0,
      globalPrestige: (map['globalPrestige'] as num?)?.toDouble() ?? 6.0,
      globalCommercial: (map['globalCommercial'] as num?)?.toDouble() ?? 8.0,
      globalPedagogy: (map['globalPedagogy'] as num?)?.toDouble() ?? 8.0,
      globalDominance: (map['globalDominance'] as num?)?.toDouble() ?? 4.0,
      globalDriftRisk: (map['globalDriftRisk'] as num?)?.toDouble() ?? 10.0,
      isCouncilUnlocked: map['isCouncilUnlocked'] as bool? ?? false,
      macroWonders: restoredWonders,
      chronicleLog:
      ((map['chronicleLog'] as List<dynamic>?) ?? []).cast<String>(),
      completedMandates:
      ((map['completedMandates'] as List<dynamic>?) ?? []).cast<String>(),
      culturalArtifacts:
      ((map['culturalArtifacts'] as List<dynamic>?) ?? []).cast<String>(),
      totalCoercionsUsed: (map['totalCoercionsUsed'] as num?)?.toInt() ?? 0,
      rivalCounterAttacksFaced:
      (map['rivalCounterAttacksFaced'] as num?)?.toInt() ?? 0,
      rivals: restoredRivals,
      autoCollectYellow: map['autoCollectYellow'] as bool? ?? false,
      playerHubId: hubId,
      playerWings: restoredWings,
      baseDisruptDays: (map['baseDisruptDays'] as num?)?.toInt() ?? 0,
      wingRegionCooldown: restoredCooldown,
      countries: restoredCountries,
      history: restoredHistory,
      status: GameStatus.playing,
      newsFeed: [
        NewsItem(
          title:
          'Kampanye dilanjutkan dari simpanan. Tekan Play untuk melanjutkan.',
          countryName: 'Dewan Strategi',
          timestamp: DateTime.now(),
        ),
      ],
    );
  }
}