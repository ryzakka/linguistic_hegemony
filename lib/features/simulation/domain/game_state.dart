import 'package:flutter/material.dart';
import '../../map/domain/map_event.dart';
import 'bases.dart';
import 'commonwealth.dart';
import 'country.dart';
import 'language_family.dart';
import 'regional_politics.dart';
import 'rival_language.dart';

part 'campaign_clock.dart';

enum GameStatus {
  selectingOrigin,
  playing,
  victory,
  defeat,
}

enum MapColorMode {
  political,
  hegemony,
  languageFamily,
  regionalBloc,
  resistance,
}

/// 4 Fase Sejarah Globalisasi berdasarkan Tahun Permainan
enum GlobalizationPhase {
  regional,      // 1900 - 1944: Era Regional & Kontinental
  maritime,      // 1945 - 1984: Era Maritim & Dekolonisasi (PBB Berdiri)
  globalization, // 1985 - 2014: Era Globalisasi & Penerbangan Massal
  siliconAi,     // 2015+      : Era Hiper-Digital & Silikon (AI Aktif)
}

extension GlobalizationPhaseExt on GlobalizationPhase {
  String get shortLabel {
    switch (this) {
      case GlobalizationPhase.regional:
        return 'ERA REGIONAL';
      case GlobalizationPhase.maritime:
        return 'ERA MARITIM';
      case GlobalizationPhase.globalization:
        return 'ERA GLOBALISASI';
      case GlobalizationPhase.siliconAi:
        return 'ERA SILIKON & AI';
    }
  }

  String get title {
    switch (this) {
      case GlobalizationPhase.regional:
        return 'Fase I: Era Regional & Kontinental (1900–1944)';
      case GlobalizationPhase.maritime:
        return 'Fase II: Era Maritim & Dekolonisasi (1945–1984)';
      case GlobalizationPhase.globalization:
        return 'Fase III: Era Globalisasi & Penerbangan (1985–2014)';
      case GlobalizationPhase.siliconAi:
        return 'Fase IV: Era Hiper-Digital & Silikon (2015+)';
    }
  }

  String get summary {
    switch (this) {
      case GlobalizationPhase.regional:
        return 'Bangun jaringan sekolah dan pers. Jalur kereta menghubungkan tetangga, sedangkan armada niaga menjangkau pelabuhan lain.';
      case GlobalizationPhase.maritime:
        return 'Blok bahasa besar mulai berlayar melintasi samudra ke pelabuhan dunia. Majelis Dewan Politik PBB resmi dibuka!';
      case GlobalizationPhase.globalization:
        return 'Jaringan lintas benua berkembang. Sensor digital dan riset penerjemahan otomatis mulai memengaruhi penyebaran bahasa.';
      case GlobalizationPhase.siliconAi:
        return 'Riset penerjemah AI semakin cepat. Awasi sensor digital dan jaga komunitas penutur aktif.';
    }
  }

  Color get badgeColor {
    switch (this) {
      case GlobalizationPhase.regional:
        return const Color(0xFFD97706);
      case GlobalizationPhase.maritime:
        return const Color(0xFF0288D1);
      case GlobalizationPhase.globalization:
        return const Color(0xFF16A34A);
      case GlobalizationPhase.siliconAi:
        return const Color(0xFFEF4444);
    }
  }
}

/// Informasi Mandat / Misi Strategis Era Saat Ini
class EraMandateStatus {
  final String id;
  final String title;
  final String objectiveText;
  final String rewardText;
  final double progress;
  final bool isCompleted;
  final int rewardCIP;
  final double rewardPrestige;

  const EraMandateStatus({
    required this.id,
    required this.title,
    required this.objectiveText,
    required this.rewardText,
    required this.progress,
    required this.isCompleted,
    required this.rewardCIP,
    required this.rewardPrestige,
  });
}

const List<MacroRegionalWonder> initialMacroWonders = [
  MacroRegionalWonder(
    macroRegion: 'Asia Tenggara & Oseania',
    title: 'Menara Pelabuhan Lingua Nusantara',
    effectSummary:
    '+25% Atap Adopsi, +Keterbukaan & kebal atresi di seluruh Asia Tenggara-Oseania.',
    cipCost: 16,
  ),
  MacroRegionalWonder(
    macroRegion: 'Asia Timur',
    title: 'Superkomputer Korpus & Akademi Aksara',
    effectSummary:
    'Menembus Firewall Digital & memundurkan riset AI global -8%.',
    cipCost: 20,
  ),
  MacroRegionalWonder(
    macroRegion: 'Asia Selatan & Tengah',
    title: 'Jaringan Karavan & Pustaka Sutra Baru',
    effectSummary:
    'Mempercepat konversi Fasih & menurunkan purisme di Asia Selatan-Tengah.',
    cipCost: 16,
  ),
  MacroRegionalWonder(
    macroRegion: 'Timur Tengah & Afrika Utara',
    title: 'Baitul Hikmah & Balai Kaligrafi Modern',
    effectSummary:
    'Menurunkan purisme lokal -25% & mencegah Boikot di Timur Tengah-Afrika Utara.',
    cipCost: 18,
  ),
  MacroRegionalWonder(
    macroRegion: 'Afrika Sub-Sahara',
    title: 'Jaringan Siaran & Kurikulum Pan-Afrika',
    effectSummary:
    'Menggandakan pertumbuhan penutur & meredam kreol di seluruh Afrika Sub-Sahara.',
    cipCost: 15,
  ),
  MacroRegionalWonder(
    macroRegion: 'Eropa Barat & Utara',
    title: 'Konsorsium Sains & Ensiklopedia Kontinental',
    effectSummary:
    'Membuka penuh atap adopsi Negara Maju Tier-1 di Eropa Barat & Utara.',
    cipCost: 20,
  ),
  MacroRegionalWonder(
    macroRegion: 'Eropa Timur & Eurasia',
    title: 'Poros Kereta Trans-Eurasia & Balai Sastra',
    effectSummary:
    'Memperkuat transmisi darat & mengunci loyalitas kaukus Eurasia.',
    cipCost: 17,
  ),
  MacroRegionalWonder(
    macroRegion: 'Benua Amerika',
    title: 'Sindikasi Siaran & Bursa Bahasa Pan-Amerika',
    effectSummary:
    '+10 Prestise Global & mempercepat asimilasi L1 di Utara-Selatan Amerika.',
    cipCost: 20,
  ),
];

class GameState {
  final String languageName;
  final LanguageFamily playerFamily;
  final LanguageDoctrine doctrine;
  final WritingScript writingScript;
  final PhonologyStyle phonologyStyle;
  final int playerColorValue;
  final String difficulty;
  final int culturalPoints;
  final WorldPolitics world;
  final Commonwealth? commonwealth;
  final DateTime currentDate;
  final PauseReason? pauseReason;
  final AutoPause autoPause;
  bool get isPaused => pauseReason != null || activeDilemma != null;
  final int gameSpeed;
  final double aiTranslationProgress;
  final double globalThreat;

  // 5 Pilar Kekuatan Bahasa (0.0 - 100.0)
  final double globalVirality;
  final double globalPrestige;
  final double globalCommercial;
  final double globalPedagogy;
  final double globalDominance;

  // Indeks Fragmentasi Dialek (0.0 - 100.0)
  final double globalDriftRisk;

  // Mekanik Dewan Politik Bangsa-Bangsa & Landmark Kawasan Makro
  final bool isCouncilUnlocked;
  final CouncilResolution? activeResolution;
  final List<MacroRegionalWonder> macroWonders;

  // Kronik Sejarah, Mandat Era & Jejak Peradaban
  final List<String> chronicleLog;
  final List<String> completedMandates;
  final List<String> culturalArtifacts;
  final int totalCoercionsUsed;
  final int rivalCounterAttacksFaced;

  final RivalWorld? rivals;

  final List<Country> countries;
  final List<MapBubble> activeBubbles;
  final List<TransmissionArc> activeArcs;
  final List<NewsItem> newsFeed;
  final List<HistoricalSnapshot> history;
  final DilemmaEvent? activeDilemma;
  final GameStatus status;
  final MapColorMode colorMode;
  final String? selectedCountryId;

  final bool autoCollectYellow;

  final String? playerHubId;
  final List<PlayerWing> playerWings;
  final int baseDisruptDays;
  final Map<String, int> wingRegionCooldown;
  final Map<String, List<double>> techApplied;

  const GameState({
    required this.languageName,
    required this.playerFamily,
    this.doctrine = LanguageDoctrine.tradePidgin,
    this.writingScript = WritingScript.phonemicAlphabet,
    this.phonologyStyle = PhonologyStyle.analyticIsolating,
    this.playerColorValue = 0xFF00ADB5,
    this.difficulty = 'Normal',
    this.culturalPoints = 15,
    this.world = WorldPolitics.january1900,
    this.commonwealth,
    required this.currentDate,
    this.pauseReason = PauseReason.start,
    this.autoPause = AutoPause.important,
    this.gameSpeed = 1,
    this.aiTranslationProgress = 0.0,
    this.globalThreat = 0.05,
    this.globalVirality = 10.0,
    this.globalPrestige = 6.0,
    this.globalCommercial = 8.0,
    this.globalPedagogy = 8.0,
    this.globalDominance = 4.0,
    this.globalDriftRisk = 8.0,
    this.isCouncilUnlocked = false,
    this.activeResolution,
    this.macroWonders = initialMacroWonders,
    this.chronicleLog = const [],
    this.completedMandates = const [],
    this.culturalArtifacts = const [],
    this.totalCoercionsUsed = 0,
    this.rivalCounterAttacksFaced = 0,
    this.rivals,
    required this.countries,
    this.activeBubbles = const [],
    this.activeArcs = const [],
    this.newsFeed = const [],
    this.history = const [],
    this.activeDilemma,
    this.status = GameStatus.selectingOrigin,
    this.colorMode = MapColorMode.political,
    this.selectedCountryId,
    this.autoCollectYellow = false,
    this.playerHubId,
    this.playerWings = const [],
    this.baseDisruptDays = 0,
    this.wingRegionCooldown = const {},
    this.techApplied = const {},
  });

  GlobalizationPhase get globalizationPhase {
    final y = currentDate.year;
    if (y < 1945) return GlobalizationPhase.regional;
    if (y < 1985) return GlobalizationPhase.maritime;
    if (y < 2015) return GlobalizationPhase.globalization;
    return GlobalizationPhase.siliconAi;
  }

  Constituency get district {
    final hub = countries.where((c) => c.id == playerHubId).firstOrNull;
    if (hub == null) return const Constituency();
    final region = world.of(hub.id);
    return Constituency(
      government: world.government(hub.id),
      dependent: world.administered(hub.id),
      crisis:
          region.conflict(currentDate.year) ||
          hub.hasCrisis ||
          hub.isCoerced ||
          hub.isBorderClosed,
      tension: region.tension,
      treaties: treatyCountriesCount,
      literacy: (100 * hub.deepFluencyRatio).floor(),
      dominant:
          globalHegemonyProgress >= .65 ||
          (capturedSuperpowersCount >= 4 && globalHegemonyProgress >= .40),
      ai: aiTranslationProgress >= 1,
      digital: digitalEra,
      rail: techApplied.containsKey('vec_rail_telegraph'),
      radio: techApplied.containsKey('vec_radio_gramophone'),
      restrictedSchools: region.policy == LanguagePolicy.protection,
      multilingual: region.policy == LanguagePolicy.plural,
    );
  }

  bool get digitalEra => currentDate.year >= 1985;

  Color get playerColor => Color(playerColorValue);

  String get identityBadge =>
      '${writingScript.badgeGlyph}·${phonologyStyle.waveBadge}';

  int get mediaExpeditionCost =>
      writingScript == WritingScript.phonemicAlphabet ? 6 : 8;

  int get standardizeDialectCost =>
      writingScript == WritingScript.logographic ? 5 : 7;

  Set<String> get playerBaseIds => {
    if (playerHubId != null) playerHubId!,
    ...playerWings.map((w) => w.countryId),
  };

  int get treatyCountriesCount => countries
      .where((c) => c.officialStatus != OfficialLanguageStatus.unrecognized)
      .length;

  int get curriculumOrHigherCount => countries
      .where((c) =>
  c.officialStatus == OfficialLanguageStatus.electiveCurriculum ||
      c.officialStatus == OfficialLanguageStatus.coOfficialState)
      .length;

  int get coOfficialCountriesCount => countries
      .where((c) => c.officialStatus == OfficialLanguageStatus.coOfficialState)
      .length;

  /// Evaluasi Mandat / Misi Era yang sedang aktif agar permainan selalu terarah.
  EraMandateStatus get currentEraMandate {
    switch (globalizationPhase) {
      case GlobalizationPhase.regional:
        const id = 'mandate_regional';
        final done = completedMandates.contains(id);
        final tCount = treatyCountriesCount;
        final reachCount = infectedCountriesCount;
        final prog =
        (((tCount / 3.0).clamp(0.0, 1.0)) * 0.6 + (reachCount / 4.0).clamp(0.0, 1.0) * 0.4).clamp(0.0, 1.0);
        return EraMandateStatus(
          id: id,
          title: 'MANDAT ERA I: JARINGAN REGIONAL',
          objectiveText:
          'Jalin Traktat Resmi di 3 negara ($tCount/3) & jangkau 4 negara ($reachCount/4)',
          rewardText: '+12 CIP & +5 Wibawa Akademik',
          progress: done ? 1.0 : prog,
          isCompleted: done,
          rewardCIP: 12,
          rewardPrestige: 5.0,
        );

      case GlobalizationPhase.maritime:
        const id = 'mandate_maritime';
        final done = completedMandates.contains(id);
        final curCount = curriculumOrHigherCount;
        final allies = councilAllyVotes;
        final prog =
        ((curCount / 4.0).clamp(0.0, 1.0) * 0.5 + (allies / 6.0).clamp(0.0, 1.0) * 0.5).clamp(0.0, 1.0);
        return EraMandateStatus(
          id: id,
          title: 'MANDAT ERA II: POROS MARITIM & PBB',
          objectiveText:
          'Kurikulum Sekolah di 4 negara ($curCount/4) & 6 Sekutu PBB ($allies/6)',
          rewardText: '+18 CIP & +7 Wibawa Akademik',
          progress: done ? 1.0 : prog,
          isCompleted: done,
          rewardCIP: 18,
          rewardPrestige: 7.0,
        );

      case GlobalizationPhase.globalization:
        const id = 'mandate_globalization';
        final done = completedMandates.contains(id);
        final coCount = coOfficialCountriesCount;
        final wings = playerWings.length;
        final prog =
        ((coCount / 3.0).clamp(0.0, 1.0) * 0.6 + wings.clamp(0, 1) * 0.4).clamp(0.0, 1.0);
        return EraMandateStatus(
          id: id,
          title: 'MANDAT ERA III: ARUS GLOBALISASI',
          objectiveText:
          'Bahasa Ko-Resmi di 3 negara ($coCount/3) & dirikan 1 Sayap ($wings/1)',
          rewardText: '+24 CIP & +9 Wibawa Akademik',
          progress: done ? 1.0 : prog,
          isCompleted: done,
          rewardCIP: 24,
          rewardPrestige: 9.0,
        );

      case GlobalizationPhase.siliconAi:
        const id = 'mandate_silicon';
        final done = completedMandates.contains(id);
        final p5 = capturedSuperpowersCount;
        final heg = globalHegemonyProgress;
        final prog = ((p5 / 3.0) > (heg / 0.50) ? (p5 / 3.0) : (heg / 0.50))
            .clamp(0.0, 1.0);
        return EraMandateStatus(
          id: id,
          title: 'MANDAT ERA IV: SUPREMASI ABAD SILIKON',
          objectiveText:
          'Kuasai 3 Negara Adidaya P5 ($p5/3) atau 50% Hegemoni (${(heg * 100).toStringAsFixed(0)}%)',
          rewardText: '+30 CIP & +12 Wibawa Akademik',
          progress: done ? 1.0 : prog,
          isCompleted: done,
          rewardCIP: 30,
          rewardPrestige: 12.0,
        );
    }
  }

  int get totalGlobalPopulation =>
      countries.fold(0, (sum, c) => sum + c.totalPopulation);

  int get totalSpeakers =>
      countries.fold(0, (sum, c) => sum + c.totalSpeakers);

  int get totalFluentAndNative =>
      countries.fold(0, (sum, c) => sum + c.fluentSpeakers + c.nativeSpeakers);

  int get totalNativeSpeakers =>
      countries.fold(0, (sum, c) => sum + c.nativeSpeakers);

  int get totalNetDailyChange =>
      countries.fold(0, (sum, c) => sum + c.netDailyChange);

  int get infectedCountriesCount =>
      countries.where((c) => c.totalSpeakers > 0).length;

  int get activeCrisesCount => countries.where((c) => c.hasCrisis).length;

  int get coercedCountriesCount => countries.where((c) => c.isCoerced).length;

  int get builtWondersCount => macroWonders.where((w) => w.isBuilt).length;

  int get capturedSuperpowersCount => countries
      .where((c) => c.isSuperpowerHub && c.deepFluencyRatio >= 0.45)
      .length;

  int get councilAllyVotes => countries
      .where((c) => c.getCouncilStance(globalThreat) == CouncilStance.ally)
      .length;

  int get councilSwingVotes => countries
      .where((c) => c.getCouncilStance(globalThreat) == CouncilStance.swing)
      .length;

  int get councilHostileVotes => countries
      .where((c) => c.getCouncilStance(globalThreat) == CouncilStance.hostile)
      .length;

  double get globalExposureProgress =>
      totalGlobalPopulation == 0 ? 0.0 : totalSpeakers / totalGlobalPopulation;

  double get globalHegemonyProgress => totalGlobalPopulation == 0
      ? 0.0
      : totalFluentAndNative / totalGlobalPopulation;

  Country? get selectedCountry {
    if (selectedCountryId == null) return null;
    try {
      return countries.firstWhere((c) => c.id == selectedCountryId);
    } catch (_) {
      return null;
    }
  }

  (String title, String subtitle) evaluateLeadershipEpitaph() {
    if (status == GameStatus.defeat) {
      if (aiTranslationProgress >= 1.0) {
        return (
        'Relik Era Pra-Silikon',
        'Bahasa yang indah, namun terlambat membendung gelombang penerjemah saraf tiruan.',
        );
      }
      return (
      'Dialek yang Terlupakan',
      'Terkikis oleh benteng purisme lokal sebelum sempat berakar di panggung dunia.',
      );
    }

    if (totalCoercionsUsed >= 3 ||
        doctrine == LanguageDoctrine.imperialDecree) {
      return (
      'Kanselir Hegemoni Besi',
      'Menyatukan lidah dunia melalui dekrit tegas, supremasi hukum, dan asimilasi tanpa kompromi.',
      );
    }
    if (coOfficialCountriesCount >= 8 ||
        builtWondersCount >= 3 ||
        councilAllyVotes >= 25) {
      return (
      'Arsitek Harmoni Kosmopolit',
      'Menaklukkan hati bangsa-bangsa lewat traktat ko-resmi, kemegahan budaya, dan koeksistensi damai.',
      );
    }
    if (doctrine == LanguageDoctrine.technocratic || globalPrestige >= 80) {
      return (
      'Mahaguru Akademia & Silikon',
      'Menjadikan bahasa baru sebagai fondasi kode komputer, jurnal sains, dan peradaban masa depan.',
      );
    }
    return (
    'Nakhoda Lingua Franca Global',
    'Mengalirkan bahasa lintas samudra dan benua hingga menjadi jembatan komunikasi umat manusia.',
    );
  }

  String generateLiveSpecimen(Set<String> unlockedTechIds) {
    String basePhrase;
    switch (playerFamily) {
      case LanguageFamily.austronesian:
        basePhrase = 'Kita berlayar menyatukan cakrawala suara';
        break;
      case LanguageFamily.indoEuroWest:
        basePhrase = 'Lux verbi mundum in unum colligit';
        break;
      case LanguageFamily.indoEuroSlavic:
        basePhrase = 'Slovo mira soyedinyayet narody zemli';
        break;
      case LanguageFamily.indoEuroIranian:
        basePhrase = 'Awaz-e jahan dar yak zaban peyvandad';
        break;
      case LanguageFamily.sinoTibetan:
        basePhrase = 'Tianxia tongwen, wanzhong yixin';
        break;
      case LanguageFamily.kraDaiAustro:
        basePhrase = 'Siang phasa ruam chai phandin lok';
        break;
      case LanguageFamily.afroasiatic:
        basePhrase = 'Kalimat al-nur tajma al-alamin';
        break;
      case LanguageFamily.nigerCongo:
        basePhrase = 'Ubuntu lwa izwi lihlanganisa umhlaba';
        break;
      case LanguageFamily.japonicKoreanic:
        basePhrase = 'Kotoba no hibiki ga sekai wo musubu';
        break;
      case LanguageFamily.turkicUralic:
        basePhrase = 'Ortak dilimiz dunyani birlestirir';
        break;
      case LanguageFamily.dravidianConlang:
        basePhrase = 'La nova lingvo unuigas la tutan mondon';
        break;
    }

    if (phonologyStyle == PhonologyStyle.tonalMelodic) {
      basePhrase = '$basePhrase ♪[nada:˥˧-˧˥]';
    } else if (phonologyStyle == PhonologyStyle.harmonicAgglutinative) {
      basePhrase = basePhrase.replaceAll(' ', '-');
    }

    if (writingScript == WritingScript.logographic) {
      basePhrase = '【語・界】 $basePhrase';
    } else if (writingScript == WritingScript.abugidaSyllabary) {
      basePhrase = '☸ $basePhrase ☸';
    }

    if (unlockedTechIds.contains('ling_slang_flexibility')) {
      basePhrase = '$basePhrase [niaga-pasar]';
    }
    if (unlockedTechIds.contains('inst_school_mandate') ||
        coercedCountriesCount > 0) {
      basePhrase = '[KURIKULUM-RESMI] $basePhrase!';
    }
    if (unlockedTechIds.contains('inst_code_llm_corpus')) {
      basePhrase = 'sys.lang("$languageName") => { $basePhrase }';
    }
    return basePhrase;
  }

  GameState copyWith({
    String? languageName,
    LanguageFamily? playerFamily,
    LanguageDoctrine? doctrine,
    WritingScript? writingScript,
    PhonologyStyle? phonologyStyle,
    int? playerColorValue,
    String? difficulty,
    int? culturalPoints,
    WorldPolitics? world,
    Commonwealth? commonwealth,
    DateTime? currentDate,
    PauseReason? pauseReason,
    bool resumeClock = false,
    AutoPause? autoPause,
    int? gameSpeed,
    double? aiTranslationProgress,
    double? globalThreat,
    double? globalVirality,
    double? globalPrestige,
    double? globalCommercial,
    double? globalPedagogy,
    double? globalDominance,
    double? globalDriftRisk,
    bool? isCouncilUnlocked,
    CouncilResolution? activeResolution,
    bool clearResolution = false,
    List<MacroRegionalWonder>? macroWonders,
    List<String>? chronicleLog,
    List<String>? completedMandates,
    List<String>? culturalArtifacts,
    int? totalCoercionsUsed,
    int? rivalCounterAttacksFaced,
    RivalWorld? rivals,
    List<Country>? countries,
    List<MapBubble>? activeBubbles,
    List<TransmissionArc>? activeArcs,
    List<NewsItem>? newsFeed,
    List<HistoricalSnapshot>? history,
    DilemmaEvent? activeDilemma,
    bool clearDilemma = false,
    GameStatus? status,
    MapColorMode? colorMode,
    String? selectedCountryId,
    bool clearSelectedCountry = false,
    bool? autoCollectYellow,
    String? playerHubId,
    List<PlayerWing>? playerWings,
    int? baseDisruptDays,
    Map<String, int>? wingRegionCooldown,
    Map<String, List<double>>? techApplied,
  }) {
    return GameState(
      languageName: languageName ?? this.languageName,
      playerFamily: playerFamily ?? this.playerFamily,
      doctrine: doctrine ?? this.doctrine,
      writingScript: writingScript ?? this.writingScript,
      phonologyStyle: phonologyStyle ?? this.phonologyStyle,
      playerColorValue: playerColorValue ?? this.playerColorValue,
      difficulty: difficulty ?? this.difficulty,
      culturalPoints: culturalPoints ?? this.culturalPoints,
      world: world ?? this.world,
      commonwealth: commonwealth ?? this.commonwealth,
      currentDate: currentDate ?? this.currentDate,
      pauseReason: resumeClock ? null : (pauseReason ?? this.pauseReason),
      autoPause: autoPause ?? this.autoPause,
      gameSpeed: gameSpeed ?? this.gameSpeed,
      aiTranslationProgress:
      aiTranslationProgress ?? this.aiTranslationProgress,
      globalThreat: globalThreat ?? this.globalThreat,
      globalVirality: globalVirality ?? this.globalVirality,
      globalPrestige: globalPrestige ?? this.globalPrestige,
      globalCommercial: globalCommercial ?? this.globalCommercial,
      globalPedagogy: globalPedagogy ?? this.globalPedagogy,
      globalDominance: globalDominance ?? this.globalDominance,
      globalDriftRisk: globalDriftRisk ?? this.globalDriftRisk,
      isCouncilUnlocked: isCouncilUnlocked ?? this.isCouncilUnlocked,
      activeResolution: clearResolution
          ? null
          : (activeResolution ?? this.activeResolution),
      macroWonders: macroWonders ?? this.macroWonders,
      chronicleLog: chronicleLog ?? this.chronicleLog,
      completedMandates: completedMandates ?? this.completedMandates,
      culturalArtifacts: culturalArtifacts ?? this.culturalArtifacts,
      totalCoercionsUsed: totalCoercionsUsed ?? this.totalCoercionsUsed,
      rivalCounterAttacksFaced:
      rivalCounterAttacksFaced ?? this.rivalCounterAttacksFaced,
      rivals: rivals ?? this.rivals,
      countries: countries ?? this.countries,
      activeBubbles: activeBubbles ?? this.activeBubbles,
      activeArcs: activeArcs ?? this.activeArcs,
      newsFeed: newsFeed ?? this.newsFeed,
      history: history ?? this.history,
      activeDilemma:
      clearDilemma ? null : (activeDilemma ?? this.activeDilemma),
      status: status ?? this.status,
      colorMode: colorMode ?? this.colorMode,
      selectedCountryId: clearSelectedCountry
          ? null
          : (selectedCountryId ?? this.selectedCountryId),
      autoCollectYellow: autoCollectYellow ?? this.autoCollectYellow,
      playerHubId: playerHubId ?? this.playerHubId,
      playerWings: playerWings ?? this.playerWings,
      baseDisruptDays: baseDisruptDays ?? this.baseDisruptDays,
      wingRegionCooldown: wingRegionCooldown ?? this.wingRegionCooldown,
      techApplied: techApplied ?? this.techApplied,
    );
  }
}