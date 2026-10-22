import 'language_family.dart';

enum LinguaFrancaBloc {
  anglophone,
  sinophone,
  hispanophone,
  francophone,
  arabophone,
  russophone,
  indigenous,
}

extension LinguaFrancaBlocExt on LinguaFrancaBloc {
  String get label {
    switch (this) {
      case LinguaFrancaBloc.anglophone:
        return 'Kaukus Anglofon';
      case LinguaFrancaBloc.sinophone:
        return 'Kaukus Sinofon';
      case LinguaFrancaBloc.hispanophone:
        return 'Kaukus Iberofon';
      case LinguaFrancaBloc.francophone:
        return 'Kaukus Frankofon';
      case LinguaFrancaBloc.arabophone:
        return 'Liga Arabofon';
      case LinguaFrancaBloc.russophone:
        return 'Poros Eurasia-Slavia';
      case LinguaFrancaBloc.indigenous:
        return 'Kaukus Non-Blok Nasional';
    }
  }
}

enum CouncilStance {
  ally,    // Mendukung bahasa pemain di Dewan Politik
  swing,   // Suara mengambang (bisa diajak bermitra/dilobi)
  hostile, // Menentang bahasa pemain & mendukung pembatasan
}

enum RegionalCrisis {
  none,
  nationalistBoycott,
  algorithmCensorship,
  wildCreolization,
  superpowerPressure,
  undergroundRevolt,

  // 8 Krisis Spesifik Kawasan Makro
  archipelagoPidginSplit,   // Asia Tenggara & Oseania
  greatFirewallLockdown,    // Asia Timur
  bureaucraticStrike,       // Asia Selatan & Tengah
  classicalPurismFatwa,     // Timur Tengah & Afrika Utara
  decolonizationBoycott,    // Afrika Sub-Sahara
  royalAcademyQuota,        // Eropa Barat & Utara
  eurasianCorridorBlockade, // Eropa Timur & Eurasia
  siliconAiDubbingWar,      // Benua Amerika
}

extension RegionalCrisisExt on RegionalCrisis {
  String get title {
    switch (this) {
      case RegionalCrisis.none:
        return 'Kondisi Sosial Stabil';
      case RegionalCrisis.nationalistBoycott:
        return 'Boikot Lembaga Bahasa Nasional';
      case RegionalCrisis.algorithmCensorship:
        return 'Pembatasan Kuota Siaran & Algoritma';
      case RegionalCrisis.wildCreolization:
        return 'Divergensi Ragam Pijin Takbaku';
      case RegionalCrisis.superpowerPressure:
        return 'Subsidi Kursus Blok Pesaing';
      case RegionalCrisis.undergroundRevolt:
        return 'PENOLAKAN MASSAL KOMUNITAS LOKAL';
      case RegionalCrisis.archipelagoPidginSplit:
        return 'Fragmentasi Ragam Pelabuhan Kepulauan';
      case RegionalCrisis.greatFirewallLockdown:
        return 'Pembatasan Kedaulatan Siber & Aksara';
      case RegionalCrisis.bureaucraticStrike:
        return 'Mogok Serikat Birokrasi & Akademia';
      case RegionalCrisis.classicalPurismFatwa:
        return 'Maklumat Pelestarian Sastra Klasik';
      case RegionalCrisis.decolonizationBoycott:
        return 'Gerakan Kedaulatan Bahasa Ibu';
      case RegionalCrisis.royalAcademyQuota:
        return 'Dekrit Kuota Akademi Bahasa Nasional';
      case RegionalCrisis.eurasianCorridorBlockade:
        return 'Pengetatan Izin Koridor Lintas Batas';
      case RegionalCrisis.siliconAiDubbingWar:
        return 'Kampanye Sulih Suara AI Instan';
    }
  }

  String get effectDescription {
    switch (this) {
      case RegionalCrisis.none:
        return 'Interaksi antarbahasa di sekolah, pasar, dan media berjalan normal.';
      case RegionalCrisis.nationalistBoycott:
        return 'Organisasi budaya menyerukan pengutamaan bahasa nasional; minat pemelajar baru menurun setiap hari.';
      case RegionalCrisis.algorithmCensorship:
        return 'Regulator komunikasi membatasi distribusi konten berbahasa asing (-88% laju pertambahan).';
      case RegionalCrisis.wildCreolization:
        return 'Komunitas pasar menggunakan ragam campuran yang makin menjauh dari tata bahasa baku.';
      case RegionalCrisis.superpowerPressure:
        return 'Lembaga kebudayaan blok pesaing menggelontorkan beasiswa dan kursus gratis secara masif.';
      case RegionalCrisis.undergroundRevolt:
        return 'Masyarakat menolak pemaksaan bahasa tunggal! Warga kembali ke bahasa ibu masing-masing.';
      case RegionalCrisis.archipelagoPidginSplit:
        return 'Serikat pelabuhan memakai logat lokal yang saling berbeda: jalur niaga laut terhambat & divergensi naik.';
      case RegionalCrisis.greatFirewallLockdown:
        return 'Otoritas siber menutup akses lintas batas (-90% laju) & mendanai mesin penerjemah AI domestik.';
      case RegionalCrisis.bureaucraticStrike:
        return 'Serikat pegawai dan dosen menolak syarat bahasa baru: kenaikan menuju Dwibahasa Fasih terhenti.';
      case RegionalCrisis.classicalPurismFatwa:
        return 'Majelis sastra menyerukan pemurnian bahasa: laju lupa bahasa naik 3x & memengaruhi negara tetangga.';
      case RegionalCrisis.decolonizationBoycott:
        return 'Komunitas lokal menolak dominasi bahasa luar: penutur aktif menyusut & delegasi berbalik menjadi Oposisi PBB.';
      case RegionalCrisis.royalAcademyQuota:
        return 'Akademi bahasa menetapkan kuota ruang publik: batas penerimaan dipangkas 45% & mengurangi Wibawa Global.';
      case RegionalCrisis.eurasianCorridorBlockade:
        return 'Otoritas perbatasan membekukan visa pertukaran darat: jalur kereta keluar-masuk negara ini terputus.';
      case RegionalCrisis.siliconAiDubbingWar:
        return 'Konglomerat media menyediakan terjemahan AI instan gratis: minat belajar turun & otomatisasi AI global +35%.';
    }
  }
}

/// Representasi satu kelompok aktor sosial-institusional di dalam negara.
class SocietalActorStatus {
  final String name;
  final String role;
  final double support; // 0.0 (Menolak keras) s/d 1.0 (Mendukung penuh)
  final String statusNote;

  const SocietalActorStatus({
    required this.name,
    required this.role,
    required this.support,
    required this.statusNote,
  });
}

class Country {
  final String id;
  final String name;
  final String region;
  final LanguageFamily nativeFamily;
  final LinguaFrancaBloc regionalBloc;
  final int totalPopulation;
  final List<String> neighbors;
  final bool hasMajorAirport;
  final bool hasMajorSeaport;

  // Indeks Struktural Negara (0.0 - 1.0)
  final double digitalIndex;
  final double economicPower;
  final double socialCohesion;

  // Progres Penutur & Tren Harian
  final int passiveLearners;
  final int fluentSpeakers;
  final int nativeSpeakers;
  final int netDailyChange;

  // Parameter Sosiolinguistik, Koersi & Hambatan (0.0 - 1.0)
  final double linguisticPride;
  final double culturalOpenness;
  final double dialectDrift;
  final double rivalDominance;
  final bool isBorderClosed;
  final bool hasCulturalWonder;
  final int resistanceStage;

  // Mekanik Koersi (Pemaksaan) & Dewan Politik
  final bool isCoerced;
  final double undergroundResistance;
  final bool isLobbiedInCouncil;
  final int coercionCooldown;

  // Mekanik Kampanye & Krisis
  final RegionalCrisis activeCrisis;
  final int crisisDaysRemaining;
  final String? activeCampaignName;
  final int activeCampaignDays;

  final List<List<List<double>>> polygons;
  final List<double> labelCoord;

  const Country({
    required this.id,
    required this.name,
    required this.region,
    required this.nativeFamily,
    this.regionalBloc = LinguaFrancaBloc.indigenous,
    required this.totalPopulation,
    required this.neighbors,
    this.hasMajorAirport = false,
    this.hasMajorSeaport = false,
    this.digitalIndex = 0.70,
    this.economicPower = 0.60,
    this.socialCohesion = 0.75,
    this.passiveLearners = 0,
    this.fluentSpeakers = 0,
    this.nativeSpeakers = 0,
    this.netDailyChange = 0,
    required this.linguisticPride,
    required this.culturalOpenness,
    this.dialectDrift = 0.0,
    this.rivalDominance = 0.65,
    this.isBorderClosed = false,
    this.hasCulturalWonder = false,
    this.resistanceStage = 0,
    this.isCoerced = false,
    this.undergroundResistance = 0.0,
    this.isLobbiedInCouncil = false,
    this.coercionCooldown = 0,
    this.activeCrisis = RegionalCrisis.none,
    this.crisisDaysRemaining = 0,
    this.activeCampaignName,
    this.activeCampaignDays = 0,
    required this.polygons,
    required this.labelCoord,
  });

  /// Pemetaan negara ke 8 Kawasan Makro
  String get macroRegion {
    if (const {'IDN', 'MYS', 'PHL', 'THA', 'VNM', 'MMR', 'PNG', 'AUS', 'NZL'}
        .contains(id)) {
      return 'Asia Tenggara & Oseania';
    }
    if (const {'CHN', 'TWN', 'JPN', 'KOR'}.contains(id)) {
      return 'Asia Timur';
    }
    if (const {'IND', 'PAK', 'BGD', 'LKA', 'KAZ', 'AFG'}.contains(id)) {
      return 'Asia Selatan & Tengah';
    }
    if (const {'SAU', 'IRQ', 'YEM', 'IRN', 'TUR', 'EGY', 'SDN', 'DZA', 'MAR'}
        .contains(id)) {
      return 'Timur Tengah & Afrika Utara';
    }
    if (const {'NGA', 'SEN', 'ETH', 'COD', 'AGO', 'TZA', 'ZAF', 'MDG'}
        .contains(id)) {
      return 'Afrika Sub-Sahara';
    }
    if (const {
      'GBR',
      'FRA',
      'BNL',
      'DEU',
      'ESP',
      'PRT',
      'ITA',
      'NOR',
      'FIN',
      'GRL'
    }.contains(id)) {
      return 'Eropa Barat & Utara';
    }
    if (const {'RUS', 'UKR', 'POL', 'ROU', 'GRC'}.contains(id)) {
      return 'Eropa Timur & Eurasia';
    }
    return 'Benua Amerika';
  }

  /// Evaluasi sikap 4 aktor sosial-institusional di negara ini secara dinamis.
  List<SocietalActorStatus> evaluateSocietalActors(
      double globalPrestige,
      bool hasTier1Tech,
      ) {
    final prestigeNorm = (globalPrestige / 100.0).clamp(0.0, 1.0);

    // 1. Pendidikan & Akademia: peduli pada Wibawa/Standarisasi & ketertiban tata bahasa
    double academia = (0.25 +
        prestigeNorm * 0.55 +
        (hasTier1Tech ? 0.20 : 0.0) -
        dialectDrift * 0.35 -
        (isTier1Economy && !hasTier1Tech ? 0.25 : 0.0))
        .clamp(0.05, 1.0);
    String academiaNote = academia >= 0.65
        ? 'Menggunakan dalam riset & pengajaran'
        : (isTier1Economy && !hasTier1Tech
        ? 'Menuntut standar jurnal & korpus ilmiah'
        : (dialectDrift > 0.35
        ? 'Mengkritik ragam pasar yang belum baku'
        : 'Masih mengutamakan literatur bahasa pesaing'));

    // 2. Dunia Usaha & Pekerja: peduli pada keterbukaan, jangkauan praktis, dan koneksi transit
    double commerce = (0.30 +
        culturalOpenness * 0.45 +
        adoptionRatio * 0.35 -
        (isBorderClosed ? 0.40 : 0.0) -
        rivalDominance * 0.15)
        .clamp(0.05, 1.0);
    String commerceNote = isBorderClosed
        ? 'Terhambat pembatasan lintas batas'
        : (commerce >= 0.65
        ? 'Aktif dipakai dalam niaga & tempat kerja'
        : 'Masih bergantung pada bahasa blok regional');

    // 3. Komunitas Budaya Lokal: peduli pada penghormatan bahasa ibu, menolak koersi
    double cultural = (0.75 -
        linguisticPride * 0.45 -
        (isCoerced ? 0.45 : 0.0) -
        undergroundResistance * 0.35 +
        (hasCulturalWonder ? 0.25 : 0.0))
        .clamp(0.05, 1.0);
    String culturalNote = isCoerced
        ? 'Menolak keras kewajiban bahasa tunggal!'
        : (cultural >= 0.60
        ? 'Merasa dihargai dalam koeksistensi dwibahasa'
        : 'Khawatir bahasa ibu tergeser di ruang publik');

    // 4. Parlemen & Birokrasi: peduli pada lobi diplomasi, stabilitas kohesi, dan sikap Dewan
    double parliament = (0.35 +
        (isLobbiedInCouncil ? 0.35 : 0.0) +
        deepFluencyRatio * 0.40 -
        linguisticPride * 0.25 -
        undergroundResistance * 0.30)
        .clamp(0.05, 1.0);
    String parliamentNote = isLobbiedInCouncil
        ? 'Bermitra resmi mendukung di Dewan PBB'
        : (resistanceStage >= 2
        ? 'Menerapkan regulasi kuota & perlindungan bahasa'
        : (parliament >= 0.60
        ? 'Terbuka pada kebijakan administrasi dwibahasa'
        : 'Bersikap hati-hati menjaga keseimbangan politik'));

    return [
      SocietalActorStatus(
        name: 'Pendidikan & Akademia',
        role: 'Kampus, sekolah & peneliti',
        support: academia,
        statusNote: academiaNote,
      ),
      SocietalActorStatus(
        name: 'Dunia Usaha & Pekerja',
        role: 'Pelaku niaga, industri & profesi',
        support: commerce,
        statusNote: commerceNote,
      ),
      SocietalActorStatus(
        name: 'Komunitas Budaya Lokal',
        role: 'Sastrawan, media komunitas & adat',
        support: cultural,
        statusNote: culturalNote,
      ),
      SocietalActorStatus(
        name: 'Parlemen & Birokrasi',
        role: 'Pemerintah & regulator publik',
        support: parliament,
        statusNote: parliamentNote,
      ),
    ];
  }

  /// Sikap Negara di Dewan Politik Bangsa-Bangsa
  CouncilStance getCouncilStance(double globalThreat) {
    if (activeCrisis == RegionalCrisis.decolonizationBoycott) {
      return CouncilStance.hostile;
    }
    if (isLobbiedInCouncil || deepFluencyRatio >= 0.38) {
      return CouncilStance.ally;
    }
    if (isBorderClosed ||
        hasCrisis ||
        (linguisticPride > 0.75 && globalThreat > 0.40) ||
        (isCoerced && undergroundResistance > 0.50)) {
      return CouncilStance.hostile;
    }
    return CouncilStance.swing;
  }

  bool get isTier1Economy => economicPower >= 0.82;

  bool get hasDigitalFirewall =>
      const {'CHN', 'RUS', 'IRN', 'KAZ'}.contains(id);

  bool get isSuperpowerHub =>
      const {'USA', 'CHN', 'GBR', 'FRA', 'RUS'}.contains(id);

  bool get hasLandTransit => neighbors.isNotEmpty;

  bool get isLandTransitOnly =>
      !hasMajorAirport && !hasMajorSeaport && neighbors.isNotEmpty;

  String get accessGateSummary {
    final gates = <String>[];
    if (hasMajorAirport) gates.add('Bandara');
    if (hasMajorSeaport) gates.add('Pelabuhan');
    if (neighbors.isNotEmpty) gates.add('Koridor Darat');
    return gates.isEmpty ? 'Terisolasi' : gates.join(' • ');
  }

  bool get hasCrisis => activeCrisis != RegionalCrisis.none;

  bool get isCampaignRunning => activeCampaignDays > 0;

  int get totalSpeakers => passiveLearners + fluentSpeakers + nativeSpeakers;

  int get deepSpeakers => fluentSpeakers + nativeSpeakers;

  int get unawarePopulation =>
      (totalPopulation - totalSpeakers).clamp(0, totalPopulation);

  double get adoptionRatio => totalPopulation == 0
      ? 0.0
      : (totalSpeakers / totalPopulation).clamp(0.0, 1.0);

  double get deepFluencyRatio => totalPopulation == 0
      ? 0.0
      : (deepSpeakers / totalPopulation).clamp(0.0, 1.0);

  double get nativeAssimilationRatio => totalPopulation == 0
      ? 0.0
      : (nativeSpeakers / totalPopulation).clamp(0.0, 1.0);

  double get fluencyProportion => totalSpeakers == 0
      ? 0.0
      : (deepSpeakers / totalSpeakers).clamp(0.0, 1.0);

  LanguageFamily getEffectiveFamily(LanguageFamily playerFamily) {
    return deepFluencyRatio >= 0.50 ? playerFamily : nativeFamily;
  }

  String get resistanceStageLabel {
    if (isCoerced) {
      return 'Mandat Tunggal (${(undergroundResistance * 100).round()}% Ketegangan)';
    }
    switch (resistanceStage) {
      case 0:
        return 'Koeksistensi Terbuka (Tahap 0)';
      case 1:
        return 'Wacana Parlemen (Tahap 1)';
      case 2:
        return 'Regulasi Kuota Bahasa (Tahap 2)';
      case 3:
        return 'Sidang Kedaulatan Bahasa (Tahap 3)';
      default:
        return 'Stabil';
    }
  }

  bool get _hasEuropeanTier1Wonder =>
      hasCulturalWonder && macroRegion == 'Eropa Barat & Utara';

  String getStatusDiagnostic(
      double globalPrestige,
      bool hasTier1Tech, {
        String difficulty = 'Normal',
      }) {
    if (hasCrisis) return activeCrisis.title;
    if (isCoerced) {
      return 'Mandat Bahasa Tunggal Aktif (L1 Cepat, Ketegangan Sosial +)';
    }
    if (isBorderClosed) return 'Pembatasan Pertukaran Lintas Batas Aktif';
    final effectiveTier1 = hasTier1Tech || _hasEuropeanTier1Wonder;
    final ceiling = calculateAdoptionCeiling(
      globalPrestige,
      effectiveTier1,
      difficulty: difficulty,
    );
    if (adoptionRatio >= ceiling * 0.95 && ceiling < 0.95) {
      if (isTier1Economy && !effectiveTier1) {
        return 'Batas Institusi Tier-1 (Butuh Jurnal Ilmiah / Standar Korpus)';
      }
      return 'Batas Penerimaan Sosial (${(ceiling * 100).round()}% · Butuh Wibawa/Kemitraan)';
    }
    if (netDailyChange < 0) {
      return 'Penurunan Penutur Aktif (Tekanan Purisme / Pesaing)';
    }
    if (isCampaignRunning) return 'Program Aktif: $activeCampaignName';
    if (totalSpeakers == 0) {
      if (isLandTransitOnly) {
        return 'Terhubung lewat Koridor Kereta/Darat Tetangga';
      } else if (!hasMajorAirport && hasMajorSeaport) {
        return 'Terhubung lewat Jaringan Pelabuhan Laut';
      } else if (hasMajorAirport && !hasMajorSeaport && neighbors.isEmpty) {
        return 'Terhubung lewat Jaringan Bandara Internasional';
      }
      return 'Belum Ada Komunitas Penutur';
    }
    return 'Pertumbuhan Sosiokultural ($resistanceStageLabel)';
  }

  double calculateAdoptionCeiling(
      double globalPrestige,
      bool hasTier1Tech, {
        String difficulty = 'Normal',
      }) {
    final prestigeNorm = (globalPrestige / 100.0).clamp(0.0, 1.0);
    final diffBonus = difficulty == 'Santai'
        ? 0.12
        : (difficulty == 'Puris Ekstrem' ? -0.08 : 0.0);

    double baseCeiling = 0.12 +
        diffBonus +
        (culturalOpenness * 0.22) -
        (linguisticPride * 0.12) -
        (rivalDominance * 0.08) +
        (prestigeNorm * 0.84);

    if (hasCulturalWonder) {
      baseCeiling += 0.25;
    }
    if (isCoerced) {
      baseCeiling += 0.22;
    }
    final effectiveTier1 = hasTier1Tech || _hasEuropeanTier1Wonder;
    if (isTier1Economy && !effectiveTier1 && !isCoerced) {
      final tier1Cap = difficulty == 'Puris Ekstrem' ? 0.05 : 0.09;
      baseCeiling = baseCeiling.clamp(0.03, tier1Cap);
    } else if (isSuperpowerHub &&
        globalPrestige < 45.0 &&
        !isCoerced &&
        !_hasEuropeanTier1Wonder) {
      baseCeiling = baseCeiling.clamp(0.05, 0.25);
    }
    if (activeCrisis == RegionalCrisis.royalAcademyQuota) {
      baseCeiling *= 0.55;
    }
    if (isBorderClosed) {
      baseCeiling *= 0.35;
    }
    return baseCeiling.clamp(0.04, 1.0);
  }

  Country copyWith({
    int? passiveLearners,
    int? fluentSpeakers,
    int? nativeSpeakers,
    int? netDailyChange,
    double? linguisticPride,
    double? culturalOpenness,
    double? dialectDrift,
    double? rivalDominance,
    bool? isBorderClosed,
    bool? hasCulturalWonder,
    int? resistanceStage,
    bool? isCoerced,
    double? undergroundResistance,
    bool? isLobbiedInCouncil,
    int? coercionCooldown,
    RegionalCrisis? activeCrisis,
    int? crisisDaysRemaining,
    String? activeCampaignName,
    bool clearCampaignName = false,
    int? activeCampaignDays,
  }) {
    return Country(
      id: id,
      name: name,
      region: region,
      nativeFamily: nativeFamily,
      regionalBloc: regionalBloc,
      totalPopulation: totalPopulation,
      neighbors: neighbors,
      hasMajorAirport: hasMajorAirport,
      hasMajorSeaport: hasMajorSeaport,
      digitalIndex: digitalIndex,
      economicPower: economicPower,
      socialCohesion: socialCohesion,
      passiveLearners: passiveLearners ?? this.passiveLearners,
      fluentSpeakers: fluentSpeakers ?? this.fluentSpeakers,
      nativeSpeakers: nativeSpeakers ?? this.nativeSpeakers,
      netDailyChange: netDailyChange ?? this.netDailyChange,
      linguisticPride: linguisticPride ?? this.linguisticPride,
      culturalOpenness: culturalOpenness ?? this.culturalOpenness,
      dialectDrift: dialectDrift ?? this.dialectDrift,
      rivalDominance: rivalDominance ?? this.rivalDominance,
      isBorderClosed: isBorderClosed ?? this.isBorderClosed,
      hasCulturalWonder: hasCulturalWonder ?? this.hasCulturalWonder,
      resistanceStage: resistanceStage ?? this.resistanceStage,
      isCoerced: isCoerced ?? this.isCoerced,
      undergroundResistance:
      undergroundResistance ?? this.undergroundResistance,
      isLobbiedInCouncil: isLobbiedInCouncil ?? this.isLobbiedInCouncil,
      coercionCooldown: coercionCooldown ?? this.coercionCooldown,
      activeCrisis: activeCrisis ?? this.activeCrisis,
      crisisDaysRemaining: crisisDaysRemaining ?? this.crisisDaysRemaining,
      activeCampaignName: clearCampaignName
          ? null
          : (activeCampaignName ?? this.activeCampaignName),
      activeCampaignDays: activeCampaignDays ?? this.activeCampaignDays,
      polygons: polygons,
      labelCoord: labelCoord,
    );
  }
}