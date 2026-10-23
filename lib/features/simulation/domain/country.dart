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

/// 4 Jenjang Status Politik & Pengakuan Resmi Bahasa di suatu Negara
enum OfficialLanguageStatus {
  unrecognized,       // 0: Bahasa Asing (Belum Ada Traktat Resmi)
  commercialAccess,   // 1: Izin Niaga, Pelabuhan & Penyiaran Media
  electiveCurriculum, // 2: Kurikulum Bahasa Pilihan di Sekolah & Kampus
  coOfficialState,    // 3: Bahasa Ko-Resmi Negara & Parlemen
}

extension OfficialLanguageStatusExt on OfficialLanguageStatus {
  String get label {
    switch (this) {
      case OfficialLanguageStatus.unrecognized:
        return 'Belum Diakui (Asing)';
      case OfficialLanguageStatus.commercialAccess:
        return 'Izin Niaga & Media';
      case OfficialLanguageStatus.electiveCurriculum:
        return 'Kurikulum Sekolah Pilihan';
      case OfficialLanguageStatus.coOfficialState:
        return 'Bahasa Ko-Resmi Negara';
    }
  }

  String get shortBadge {
    switch (this) {
      case OfficialLanguageStatus.unrecognized:
        return 'Asing';
      case OfficialLanguageStatus.commercialAccess:
        return 'Izin Niaga';
      case OfficialLanguageStatus.electiveCurriculum:
        return 'Kurikulum';
      case OfficialLanguageStatus.coOfficialState:
        return 'Ko-Resmi';
    }
  }

  String get nextTreatyTitle {
    switch (this) {
      case OfficialLanguageStatus.unrecognized:
        return 'Teken Konvensi Izin Niaga & Media';
      case OfficialLanguageStatus.commercialAccess:
        return 'Sahkan Kurikulum Sekolah Pilihan';
      case OfficialLanguageStatus.electiveCurriculum:
        return 'Ratifikasi Bahasa Ko-Resmi Negara';
      case OfficialLanguageStatus.coOfficialState:
        return 'Status Ko-Resmi Penuh Tercapai';
    }
  }

  String get nextTreatyEffect {
    switch (this) {
      case OfficialLanguageStatus.unrecognized:
        return 'Membuka batas adopsi hingga 38% & memberi dividen niaga berkala.';
      case OfficialLanguageStatus.commercialAccess:
        return 'Membuka batas adopsi 75% & melipatgandakan konversi Komunitas Fasih.';
      case OfficialLanguageStatus.electiveCurriculum:
        return 'Membuka batas adopsi 100%, generasi Penutur Asli (L1) & kursi Sekutu PBB!';
      case OfficialLanguageStatus.coOfficialState:
        return 'Bahasa Anda telah sejajar di konstitusi, sekolah, dan parlemen negara ini.';
    }
  }
}

enum CouncilStance {
  ally,    // Mendukung bahasa pemain di Dewan Politik
  swing,   // Suara mengambang (bisa dilobi)
  hostile, // Menentang bahasa pemain & mendukung sanksi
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
        return 'Kondisi Stabil';
      case RegionalCrisis.nationalistBoycott:
        return 'Krisis Boikot Nasionalis';
      case RegionalCrisis.algorithmCensorship:
        return 'Krisis Sensor Algoritma';
      case RegionalCrisis.wildCreolization:
        return 'Krisis Mutasi Pijin Liar';
      case RegionalCrisis.superpowerPressure:
        return 'Krisis Intervensi Blok Asing';
      case RegionalCrisis.undergroundRevolt:
        return 'PEMBERONTAKAN SEKOLAH BAWAH TANAH';
      case RegionalCrisis.archipelagoPidginSplit:
        return 'Fragmentasi Pijin Kepulauan';
      case RegionalCrisis.greatFirewallLockdown:
        return 'Operasi Tembok Api & AI Nasional';
      case RegionalCrisis.bureaucraticStrike:
        return 'Mogok Serikat Birokrasi & Akademia';
      case RegionalCrisis.classicalPurismFatwa:
        return 'Maklumat Kemurnian Bahasa Klasik';
      case RegionalCrisis.decolonizationBoycott:
        return 'Boikot Dekolonisasi Lidah Ibu';
      case RegionalCrisis.royalAcademyQuota:
        return 'Dekrit Kuota Akademi Kerajaan';
      case RegionalCrisis.eurasianCorridorBlockade:
        return 'Blokade Koridor Kereta Eurasia';
      case RegionalCrisis.siliconAiDubbingWar:
        return 'Perang Sulih Suara AI Silikon';
    }
  }

  String get effectDescription {
    switch (this) {
      case RegionalCrisis.none:
        return 'Dinamika sosiolinguistik berjalan normal.';
      case RegionalCrisis.nationalistBoycott:
        return 'Gerakan puris menekan komunitas fasih & simpatisan setiap hari.';
      case RegionalCrisis.algorithmCensorship:
        return 'Platform digital membatasi jangkauan siaran bahasa (-88% laju).';
      case RegionalCrisis.wildCreolization:
        return 'Struktur bahasa menyimpang cepat menuju dialek kreol terpisah.';
      case RegionalCrisis.superpowerPressure:
        return 'Blok bahasa pesaing mensubsidi kursus tandingan secara masif.';
      case RegionalCrisis.undergroundRevolt:
        return 'Rakyat menolak pemaksaan bahasa! Komunitas fasih membelot secara masif.';
      case RegionalCrisis.archipelagoPidginSplit:
        return 'Logat pelabuhan terpecah-belah: rute kapal laut lumpuh & divergensi dialek melonjak.';
      case RegionalCrisis.greatFirewallLockdown:
        return 'Sensor siber menutup perbatasan (-90% laju) & menyuntikkan dana ke riset AI lawan.';
      case RegionalCrisis.bureaucraticStrike:
        return 'Ujian layanan sipil diboikot: konversi menuju Komunitas Fasih membeku total.';
      case RegionalCrisis.classicalPurismFatwa:
        return 'Atresi/lupa bahasa meningkat 3x lipat & menularkan kenaikan purisme ke negara tetangga.';
      case RegionalCrisis.decolonizationBoycott:
        return 'Penolakan hegemoni baru: penutur fasih membelot tiap hari & negara berbalik menjadi Oposisi PBB.';
      case RegionalCrisis.royalAcademyQuota:
        return 'Denda bahasa asing di ruang publik: atap adopsi dipangkas 45% & menguras Wibawa Akademik.';
      case RegionalCrisis.eurasianCorridorBlockade:
        return 'Pemeriksaan ketat perbatasan: seluruh pertukaran kereta/darat keluar-masuk negara ini terputus.';
      case RegionalCrisis.siliconAiDubbingWar:
        return 'Kartel media meluncurkan dubbing AI gratis: menggerus simpatisan & mempercepat riset AI global +35%.';
    }
  }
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

  // 3 Lapisan Penerimaan Masyarakat & Negara
  final int passiveLearners; // Simpatisan & Konsumen Budaya (L2 Dasar)
  final int fluentSpeakers;  // Komunitas Fasih & Profesional (L2 Aktif)
  final int nativeSpeakers;  // Penutur Asli / Konstitusional (L1)
  final int netDailyChange;

  // Parameter Sosiolinguistik, Status Politik & Hambatan
  final double linguisticPride;
  final double culturalOpenness;
  final double dialectDrift;
  final double rivalDominance;
  final bool isBorderClosed;
  final bool hasCulturalWonder;
  final int resistanceStage;
  final OfficialLanguageStatus officialStatus;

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
    this.officialStatus = OfficialLanguageStatus.unrecognized,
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

  /// Sikap Negara di Dewan Politik Bangsa-Bangsa
  CouncilStance getCouncilStance(double globalThreat) {
    if (activeCrisis == RegionalCrisis.decolonizationBoycott) {
      return CouncilStance.hostile;
    }
    if (officialStatus == OfficialLanguageStatus.coOfficialState ||
        isLobbiedInCouncil ||
        deepFluencyRatio >= 0.38) {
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
    if (neighbors.isNotEmpty) gates.add('Stasiun/Darat');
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
      return 'Mandat Paksa (${(undergroundResistance * 100).round()}% Gejolak)';
    }
    switch (resistanceStage) {
      case 0:
        return 'Terbuka (Tahap 0)';
      case 1:
        return 'Debat Parlemen (Tahap 1)';
      case 2:
        return 'Proteksi & Kuota (Tahap 2)';
      case 3:
        return 'Darurat Identitas (Tahap 3)';
      default:
        return 'Stabil';
    }
  }

  bool get _hasEuropeanTier1Wonder =>
      hasCulturalWonder && macroRegion == 'Eropa Barat & Utara';

  /// Batas atas adopsi berdasarkan Status Politik Resmi Negara
  double get _statusCap {
    if (isCoerced) return 0.90;
    switch (officialStatus) {
      case OfficialLanguageStatus.unrecognized:
        return 0.16; // Tanpa traktat resmi, hanya simpatisan terbatas
      case OfficialLanguageStatus.commercialAccess:
        return 0.42; // Izin niaga & siaran media
      case OfficialLanguageStatus.electiveCurriculum:
        return 0.78; // Sudah masuk kurikulum sekolah pilihan
      case OfficialLanguageStatus.coOfficialState:
        return 1.00; // Bahasa Ko-Resmi Negara
    }
  }

  String getStatusDiagnostic(
      double globalPrestige,
      bool hasTier1Tech, {
        String difficulty = 'Normal',
      }) {
    if (hasCrisis) return activeCrisis.title;
    if (isCoerced) {
      return 'Dekrit Pemaksaan Aktif (L1 Cepat, Gejolak Bawah Tanah +)';
    }
    if (isBorderClosed) return 'Embargo Diplomatik (Perbatasan Tertutup)';
    final effectiveTier1 = hasTier1Tech || _hasEuropeanTier1Wonder;
    final ceiling = calculateAdoptionCeiling(
      globalPrestige,
      effectiveTier1,
      difficulty: difficulty,
    );
    if (adoptionRatio >= ceiling * 0.92 && ceiling < 0.95) {
      if (isTier1Economy && !effectiveTier1) {
        return 'Tertahan Standar Tier-1 (Butuh Jurnal Sains/Korpus AI)';
      }
      if (officialStatus != OfficialLanguageStatus.coOfficialState &&
          ceiling <= _statusCap + 0.02) {
        return 'Mentok Status "${officialStatus.shortBadge}" (${(ceiling * 100).round()}%) — Tingkatkan Traktat!';
      }
      return 'Mentok Atap Prestise (${(ceiling * 100).round()}%)';
    }
    if (netDailyChange < 0) {
      return 'Penurunan Minat (Tekanan Nasionalisme / Lupa Bahasa)';
    }
    if (isCampaignRunning) return 'Program Aktif: $activeCampaignName';
    if (totalSpeakers == 0) {
      if (isLandTransitOnly) {
        return 'Hanya Akses Kereta/Darat dari Tetangga';
      } else if (!hasMajorAirport && hasMajorSeaport) {
        return 'Hanya Akses Perdagangan Pelabuhan';
      } else if (hasMajorAirport && !hasMajorSeaport && neighbors.isEmpty) {
        return 'Hanya Akses Penerbangan Bandara';
      }
      return 'Belum Ada Pertukaran Budaya/Niaga';
    }
    return '${officialStatus.label} • $resistanceStageLabel';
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

    final statusBonus = switch (officialStatus) {
      OfficialLanguageStatus.unrecognized => 0.0,
      OfficialLanguageStatus.commercialAccess => 0.14,
      OfficialLanguageStatus.electiveCurriculum => 0.30,
      OfficialLanguageStatus.coOfficialState => 0.50,
    };

    double baseCeiling = 0.12 +
        diffBonus +
        statusBonus +
        (culturalOpenness * 0.20) -
        (linguisticPride * 0.12) -
        (rivalDominance * 0.08) +
        (prestigeNorm * 0.72);

    if (hasCulturalWonder) {
      baseCeiling += 0.25;
    }
    if (isCoerced) {
      baseCeiling += 0.22;
    }

    // Dibatasi oleh atap jenjang status politik negara
    final statusMax =
    hasCulturalWonder ? (_statusCap + 0.25).clamp(0.0, 1.0) : _statusCap;
    baseCeiling = baseCeiling.clamp(0.04, statusMax);

    final effectiveTier1 = hasTier1Tech || _hasEuropeanTier1Wonder;
    if (isTier1Economy && !effectiveTier1 && !isCoerced) {
      final tier1Cap = difficulty == 'Puris Ekstrem' ? 0.06 : 0.10;
      baseCeiling = baseCeiling.clamp(0.03, tier1Cap);
    } else if (isSuperpowerHub &&
        globalPrestige < 45.0 &&
        !isCoerced &&
        !_hasEuropeanTier1Wonder &&
        officialStatus == OfficialLanguageStatus.unrecognized) {
      baseCeiling = baseCeiling.clamp(0.05, 0.22);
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
    OfficialLanguageStatus? officialStatus,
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
      officialStatus: officialStatus ?? this.officialStatus,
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