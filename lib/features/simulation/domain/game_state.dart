import 'package:flutter/material.dart';
import '../../map/domain/map_event.dart';
import 'bases.dart';
import 'country.dart';
import 'language_family.dart';
import 'rival_language.dart';

enum GameStatus {
  selectingOrigin,
  playing,
  victory,
  defeat,
}

enum MapColorMode {
  hegemony,
  languageFamily,
  regionalBloc,
  resistance,
}

/// Model progres tiap jalur keberhasilan yang ditampilkan di HUD dan layar akhir.
class VictoryPathStatus {
  final String id;
  final String title;
  final String subtitle;
  final String requirementText;
  final double progress; // 0.0 s/d 1.0
  final bool isAchieved;

  const VictoryPathStatus({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.requirementText,
    required this.progress,
    required this.isAchieved,
  });
}

/// 4 Fase Perkembangan Ekosistem & Jaringan Bahasa Dunia
enum GlobalizationPhase {
  regional, // Fase I  : Komunitas Awal & Koridor Lintas Batas
  maritime, // Fase II : Jaringan Niaga Maritim & Forum Diplomasi
  globalization, // Fase III: Pertukaran Udara & Lembaga Internasional
  siliconAi, // Fase IV : Ekosistem Hiper-Digital & Otomatisasi AI
}

extension GlobalizationPhaseExt on GlobalizationPhase {
  String get shortLabel {
    switch (this) {
      case GlobalizationPhase.regional:
        return 'FASE KOMUNITAS';
      case GlobalizationPhase.maritime:
        return 'FASE MARITIM';
      case GlobalizationPhase.globalization:
        return 'FASE INSTITUSI';
      case GlobalizationPhase.siliconAi:
        return 'FASE DIGITAL & AI';
    }
  }

  String get title {
    switch (this) {
      case GlobalizationPhase.regional:
        return 'Fase I: Komunitas Akar Rumput & Lintas Batas';
      case GlobalizationPhase.maritime:
        return 'Fase II: Jaringan Niaga Maritim & Diplomasi';
      case GlobalizationPhase.globalization:
        return 'Fase III: Pertukaran Lintas Benua & Lembaga Global';
      case GlobalizationPhase.siliconAi:
        return 'Fase IV: Ekosistem Hiper-Digital & Tantangan AI';
    }
  }

  String get summary {
    switch (this) {
      case GlobalizationPhase.regional:
        return 'Bahasa tumbuh di komunitas perintis dan menyebar melalui interaksi antartetangga darat. Konsorsium penerjemah AI belum menilai bahasa Anda sebagai pesaing global.';
      case GlobalizationPhase.maritime:
        return 'Jalur pelabuhan niaga mulai mengadopsi istilah bersama. Forum Dewan Bahasa PBB mulai memantau perkembangan bahasa pengantar baru.';
      case GlobalizationPhase.globalization:
        return 'Jaringan penerbangan dan pusat studi lintas benua aktif penuh. Blok bahasa besar mulai mendirikan cabang kebudayaan untuk mempertahankan pengaruhnya.';
      case GlobalizationPhase.siliconAi:
        return 'Perusahaan teknologi mempercepat otomatisasi penerjemah instan (AI), sementara ruang siber dan regulasi media nasional menjadi arena persaingan utama.';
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

const List<MacroRegionalWonder> initialMacroWonders = [
  MacroRegionalWonder(
    macroRegion: 'Asia Tenggara & Oseania',
    title: 'Balai Pelabuhan & Pustaka Bahari Nusantara',
    effectSummary:
    '+25% Batas Penerimaan Sosial, +Keterbukaan Budaya & menjaga retensi penutur di seluruh Asia Tenggara–Oseania.',
    cipCost: 16,
  ),
  MacroRegionalWonder(
    macroRegion: 'Asia Timur',
    title: 'Pusat Korpus Komputasi & Akademi Aksara',
    effectSummary:
    'Membuka akses kerja sama ruang siber & menurunkan ketergantungan pada penerjemah AI global -8%.',
    cipCost: 20,
  ),
  MacroRegionalWonder(
    macroRegion: 'Asia Selatan & Tengah',
    title: 'Jaringan Universitas & Pustaka Jalur Sutra',
    effectSummary:
    'Mempercepat kemahiran dwibahasa (Fasih) & meredakan ketegangan identitas di Asia Selatan–Tengah.',
    cipCost: 16,
  ),
  MacroRegionalWonder(
    macroRegion: 'Timur Tengah & Afrika Utara',
    title: 'Baitul Hikmah & Balai Terjemahan Klasik',
    effectSummary:
    'Meredakan penolakan purisme -25% & mencegah boikot budaya di Timur Tengah–Afrika Utara.',
    cipCost: 18,
  ),
  MacroRegionalWonder(
    macroRegion: 'Afrika Sub-Sahara',
    title: 'Jaringan Radio Komunitas & Kurikulum Pan-Afrika',
    effectSummary:
    'Menggandakan partisipasi pemelajar & menjaga keterpahaman lintas dialek di Afrika Sub-Sahara.',
    cipCost: 15,
  ),
  MacroRegionalWonder(
    macroRegion: 'Eropa Barat & Utara',
    title: 'Konsorsium Riset & Ensiklopedia Kontinental',
    effectSummary:
    'Membuka pengakuan penuh institusi pendidikan dan ekonomi maju (Tier-1) di Eropa Barat & Utara.',
    cipCost: 20,
  ),
  MacroRegionalWonder(
    macroRegion: 'Eropa Timur & Eurasia',
    title: 'Jaringan Pertukaran Kereta & Balai Sastra Eurasia',
    effectSummary:
    'Memperkuat pertukaran lintas perbatasan darat & membangun dukungan delegasi kawasan Eurasia.',
    cipCost: 17,
  ),
  MacroRegionalWonder(
    macroRegion: 'Benua Amerika',
    title: 'Jaringan Penyiaran & Forum Bahasa Pan-Amerika',
    effectSummary:
    '+10 Wibawa Global & mempercepat penggunaan bahasa di lingkungan keluarga (L1) se-Benua Amerika.',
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
  final DateTime currentDate;
  final bool isPaused;
  final int gameSpeed;
  final double aiTranslationProgress;
  final double globalThreat;

  // 4 Poros Kekuatan Bahasa (0.0 - 100.0)
  final double globalVirality;
  final double globalPrestige;
  final double globalDominance;
  final double globalDriftRisk;

  // Mekanik Dewan Politik Bangsa-Bangsa & Landmark Kawasan Makro
  final bool isCouncilUnlocked;
  final CouncilResolution? activeResolution;
  final List<MacroRegionalWonder> macroWonders;

  // Kronik Sejarah & Statistik Gaya Bermain
  final List<String> chronicleLog;
  final int totalCoercionsUsed;
  final int rivalCounterAttacksFaced;

  // Bahasa-bahasa pesaing yang "hidup" (berkembang & menyebar sendiri)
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

  // Auto-collect gelembung kuning (tren). Bisa di-on/off pemain.
  final bool autoCollectYellow;

  // Pangkalan pemain: pusat (negara asal) + maksimal 3 cabang ekspansi.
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
    required this.currentDate,
    this.isPaused = true,
    this.gameSpeed = 1,
    this.aiTranslationProgress = 0.0,
    this.globalThreat = 0.05,
    this.globalVirality = 10.0,
    this.globalPrestige = 6.0,
    this.globalDominance = 2.0,
    this.globalDriftRisk = 8.0,
    this.isCouncilUnlocked = false,
    this.activeResolution,
    this.macroWonders = initialMacroWonders,
    this.chronicleLog = const [],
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
    this.colorMode = MapColorMode.hegemony,
    this.selectedCountryId,
    this.autoCollectYellow = false,
    this.playerHubId,
    this.playerWings = const [],
    this.baseDisruptDays = 0,
    this.wingRegionCooldown = const {},
    this.techApplied = const {},
  });

  /// Fase Perkembangan Ekosistem Bahasa berdasarkan jangkauan global & durasi kampanye.
  /// Kompatibel baik dengan simpanan lama (tahun 1900+) maupun kampanye baru (2026+).
  GlobalizationPhase get globalizationPhase {
    final y = currentDate.year;
    if (y < 2000) {
      if (y < 1945) return GlobalizationPhase.regional;
      if (y < 1985) return GlobalizationPhase.maritime;
      return GlobalizationPhase.globalization;
    }
    final monthsSince2026 = (y - 2026) * 12 + (currentDate.month - 1);
    final exposure = globalExposureProgress;

    if (monthsSince2026 >= 10 ||
        exposure >= 0.35 ||
        aiTranslationProgress >= 0.25) {
      return GlobalizationPhase.siliconAi;
    }
    if (monthsSince2026 >= 5 || exposure >= 0.16 || isCouncilUnlocked) {
      return GlobalizationPhase.globalization;
    }
    if (monthsSince2026 >= 2 ||
        exposure >= 0.05 ||
        infectedCountriesCount >= 4) {
      return GlobalizationPhase.maritime;
    }
    return GlobalizationPhase.regional;
  }

  /// Warna identitas bahasa pemain.
  Color get playerColor => Color(playerColorValue);

  /// Lencana ringkas Aksara + Fonologi untuk ditampilkan di HUD dan peta.
  String get identityBadge =>
      '${writingScript.badgeGlyph}·${phonologyStyle.waveBadge}';

  /// Biaya Kampanye Media & Budaya (Alfabet Fonemis mendapat diskon menjadi 6 CIP).
  int get mediaExpeditionCost =>
      writingScript == WritingScript.phonemicAlphabet ? 6 : 8;

  /// Biaya Kodifikasi & Kurikulum Baku (Aksara Logografis mendapat diskon menjadi 5 CIP).
  int get standardizeDialectCost =>
      writingScript == WritingScript.logographic ? 5 : 7;

  Set<String> get playerBaseIds => {
    if (playerHubId != null) playerHubId!,
    ...playerWings.map((w) => w.countryId),
  };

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

  int get tier1FluentCountriesCount => countries
      .where((c) => c.isTier1Economy && c.deepFluencyRatio >= 0.40)
      .length;

  /// Evaluasi 4 jalur keberhasilan yang dapat ditempuh pemain.
  List<VictoryPathStatus> evaluateVictoryPaths() {
    final exp = globalExposureProgress;
    final deep = globalHegemonyProgress;
    final infCount = infectedCountriesCount;
    final allies = councilAllyVotes;
    final wonders = builtWondersCount;
    final coerced = coercedCountriesCount;
    final tier1Count = tier1FluentCountriesCount;
    final p5Count = capturedSuperpowersCount;

    // 1. Jalur Lingua Franca Bersama
    final lfProg = ((exp / 0.70).clamp(0.0, 1.0) * 0.45 +
        (deep / 0.42).clamp(0.0, 1.0) * 0.35 +
        (infCount / 38.0).clamp(0.0, 1.0) * 0.20)
        .clamp(0.0, 1.0);
    final lfWon = exp >= 0.70 && deep >= 0.42 && infCount >= 38;

    // 2. Jalur Konsensus Multilingual PBB
    final multiPenalty = coerced > 0 ? 0.25 : 0.0;
    final multiProg = (((allies / 30.0).clamp(0.0, 1.0) * 0.40 +
        (wonders / 4.0).clamp(0.0, 1.0) * 0.30 +
        (deep / 0.35).clamp(0.0, 1.0) * 0.30) -
        multiPenalty)
        .clamp(0.0, 1.0);
    final multiWon =
        allies >= 30 && wonders >= 4 && deep >= 0.35 && coerced == 0;

    // 3. Jalur Standar Keilmuan & Digital
    final sciProg = ((globalPrestige / 85.0).clamp(0.0, 1.0) * 0.35 +
        (tier1Count / 10.0).clamp(0.0, 1.0) * 0.40 +
        (deep / 0.38).clamp(0.0, 1.0) * 0.25)
        .clamp(0.0, 1.0);
    final sciWon = globalPrestige >= 85.0 && tier1Count >= 10 && deep >= 0.38;

    // 4. Jalur Hegemoni Mandat & Adidaya
    final hegByDeep = (deep / 0.65).clamp(0.0, 1.0);
    final hegByP5 = ((p5Count / 4.0).clamp(0.0, 1.0) * 0.6 +
        (deep / 0.40).clamp(0.0, 1.0) * 0.4)
        .clamp(0.0, 1.0);
    final hegProg = hegByDeep > hegByP5 ? hegByDeep : hegByP5;
    final hegWon = deep >= 0.65 || (p5Count >= 4 && deep >= 0.40);

    return [
      VictoryPathStatus(
        id: 'lingua_franca',
        title: 'Jembatan Lingua Franca Bersama',
        subtitle:
        'Menjadi sarana komunikasi lintas negara di pelabuhan, pasar, dan perjalanan dunia.',
        requirementText:
        'Jangkauan ${(exp * 100).toStringAsFixed(0)}%/70% • Kemahiran ${(deep * 100).toStringAsFixed(0)}%/42% • Negara $infCount/38',
        progress: lfProg,
        isAchieved: lfWon,
      ),
      VictoryPathStatus(
        id: 'multilingual_consensus',
        title: 'Kesepakatan Multilingual PBB',
        subtitle:
        'Berkembang lewat diplomasi parlemen dan lembaga budaya tanpa memaksakan penghapusan bahasa lokal.',
        requirementText:
        'Sekutu PBB $allies/30 • Lembaga $wonders/4 • Kemahiran ${(deep * 100).toStringAsFixed(0)}%/35% • Tanpa Koersi ($coerced)',
        progress: multiProg,
        isAchieved: multiWon,
      ),
      VictoryPathStatus(
        id: 'scientific_standard',
        title: 'Pilar Keilmuan & Standar Digital',
        subtitle:
        'Menjadi bahasa rujukan universitas, publikasi ilmiah, dan kode perangkat lunak di negara-negara maju.',
        requirementText:
        'Wibawa ${globalPrestige.round()}/85 • Negara Maju Tier-1 $tier1Count/10 • Kemahiran ${(deep * 100).toStringAsFixed(0)}%/38%',
        progress: sciProg,
        isAchieved: sciWon,
      ),
      VictoryPathStatus(
        id: 'hegemony',
        title: 'Hegemoni Institusional & Adidaya',
        subtitle:
        'Menguasai pusat-pusat kekuatan geopolitik (P5) atau mencapai mayoritas kemahiran dunia.',
        requirementText:
        'Kursi P5 $p5Count/4 (dgn Kemahiran 40%) ATAU Kemahiran Dunia ${(deep * 100).toStringAsFixed(0)}%/65%',
        progress: hegProg,
        isAchieved: hegWon,
      ),
    ];
  }

  bool get isAnyVictoryAchieved =>
      evaluateVictoryPaths().any((p) => p.isAchieved);

  (String title, String subtitle) evaluateLeadershipEpitaph() {
    if (status == GameStatus.defeat) {
      if (aiTranslationProgress >= 1.0) {
        return (
        'Tergantikan Mesin Penerjemah',
        'Masyarakat dunia memilih bergantung pada terjemahan instan AI ketimbang mempelajari bahasa pengantar bersama.',
        );
      }
      return (
      'Komunitas yang Meredup',
      'Bahasa kehilangan ruang hidup di sekolah, pasar, dan media sebelum sempat berakar lintas generasi.',
      );
    }

    final paths = evaluateVictoryPaths();
    final achieved = paths.where((p) => p.isAchieved).toList();
    if (achieved.isNotEmpty) {
      return (achieved.first.title, achieved.first.subtitle);
    }

    if (totalCoercionsUsed >= 3 ||
        doctrine == LanguageDoctrine.imperialDecree) {
      return (
      'Kanselir Mandat Tunggal',
      'Menetapkan bahasa resmi dunia melalui dekrit hukum dan kewajiban birokrasi, meski menyisakan ketegangan identitas lokal.',
      );
    }
    return (
    'Jembatan Lingua Franca Dunia',
    'Menghubungkan pelabuhan, pasar, dan komunitas lintas benua sebagai bahasa komunikasi bersama umat manusia.',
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
      basePhrase = '$basePhrase [ragam-pasar: akrab/luwes]';
    }
    if (unlockedTechIds.contains('inst_school_mandate') ||
        coercedCountriesCount > 0) {
      basePhrase = '[KURIKULUM-WAJIB] $basePhrase!';
    }
    if (unlockedTechIds.contains('inst_code_llm_corpus')) {
      basePhrase = 'std::lang("$languageName") => { $basePhrase }';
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
    DateTime? currentDate,
    bool? isPaused,
    int? gameSpeed,
    double? aiTranslationProgress,
    double? globalThreat,
    double? globalVirality,
    double? globalPrestige,
    double? globalDominance,
    double? globalDriftRisk,
    bool? isCouncilUnlocked,
    CouncilResolution? activeResolution,
    bool clearResolution = false,
    List<MacroRegionalWonder>? macroWonders,
    List<String>? chronicleLog,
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
      currentDate: currentDate ?? this.currentDate,
      isPaused: isPaused ?? this.isPaused,
      gameSpeed: gameSpeed ?? this.gameSpeed,
      aiTranslationProgress:
      aiTranslationProgress ?? this.aiTranslationProgress,
      globalThreat: globalThreat ?? this.globalThreat,
      globalVirality: globalVirality ?? this.globalVirality,
      globalPrestige: globalPrestige ?? this.globalPrestige,
      globalDominance: globalDominance ?? this.globalDominance,
      globalDriftRisk: globalDriftRisk ?? this.globalDriftRisk,
      isCouncilUnlocked: isCouncilUnlocked ?? this.isCouncilUnlocked,
      activeResolution: clearResolution
          ? null
          : (activeResolution ?? this.activeResolution),
      macroWonders: macroWonders ?? this.macroWonders,
      chronicleLog: chronicleLog ?? this.chronicleLog,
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