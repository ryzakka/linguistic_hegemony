enum TechCategory {
  linguistics,   // Pilar 1: Standarisasi & Pedagogi
  vectors,       // Pilar 2: Jaringan Niaga & Ekspor Media
  institutional, // Pilar 3: Ekonomi, Sains & Regulasi Global
  sociocultural, // Pilar 4: Diplomasi & Koeksistensi Budaya
}

class TechNode {
  final String id;
  final String title;
  final String description;
  final int cost;

  // Syarat Lintas-Pilar (Cross-Pillar Prerequisites)
  final double requiredPrestige; // Wibawa Akademik minimum
  final double minCommercial;    // Utilitas Niaga minimum
  final double minPedagogy;      // Kapasitas Pedagogis minimum
  final double minDiplomacy;     // Pengaruh Diplomatik minimum

  final int requiredYear;
  final String? unlockTag;

  final TechCategory category;
  final List<String> prerequisites;
  final bool isUnlocked;
  final bool canRevert;

  // 5 Pilar Kekuatan Bahasa (Skala -50 s/d +50)
  final double viralityPoints;   // 1. Daya Tarik Budaya (Cultural Appeal)
  final double prestigeBoost;    // 2. Wibawa Akademik & Sains (Academic Prestige)
  final double commercialPoints; // 3. Utilitas Ekonomi & Niaga (Commercial Utility)
  final double pedagogyPoints;   // 4. Kapasitas Pedagogis & Literasi (Pedagogical Capacity)
  final double dominancePoints;  // 5. Pengaruh Diplomatik & Hukum (Diplomatic Clout)

  // 3 Indeks Keseimbangan & Gesekan
  final double driftDelta;       // 6. Fragmentasi Dialek (+ buruk, - baik/kohesif)
  final double threatDelta;      // 7. Gesekan Hegemoni (+ buruk, - baik/damai)
  final double aiSlowdownRate;   // 8. Ketahanan Komputasi Anti-AI (+ baik)

  // Modifier Simulasi Tambahan
  final double opennessBoost;
  final double prideReduction;
  final double crossBorderBoost;
  final double fluencyBoost;
  final double retentionBoost;

  const TechNode({
    required this.id,
    required this.title,
    required this.description,
    required this.cost,
    this.requiredPrestige = 0.0,
    this.minCommercial = 0.0,
    this.minPedagogy = 0.0,
    this.minDiplomacy = 0.0,
    this.requiredYear = 1900,
    this.unlockTag,
    required this.category,
    this.prerequisites = const [],
    this.isUnlocked = false,
    this.canRevert = true,
    this.viralityPoints = 0.0,
    this.prestigeBoost = 0.0,
    this.commercialPoints = 0.0,
    this.pedagogyPoints = 0.0,
    this.dominancePoints = 0.0,
    this.driftDelta = 0.0,
    this.opennessBoost = 0.0,
    this.prideReduction = 0.0,
    this.crossBorderBoost = 0.0,
    this.fluencyBoost = 0.0,
    this.retentionBoost = 0.0,
    this.threatDelta = 0.0,
    this.aiSlowdownRate = 0.0,
  });

  String get eraRoman {
    if (requiredYear < 1945) return 'ERA I (1900+)';
    if (requiredYear < 1985) return 'ERA II (1945+)';
    if (requiredYear < 2015) return 'ERA III (1985+)';
    return 'ERA IV (2015+)';
  }

  TechNode copyWith({bool? isUnlocked}) {
    return TechNode(
      id: id,
      title: title,
      description: description,
      cost: cost,
      requiredPrestige: requiredPrestige,
      minCommercial: minCommercial,
      minPedagogy: minPedagogy,
      minDiplomacy: minDiplomacy,
      requiredYear: requiredYear,
      unlockTag: unlockTag,
      category: category,
      prerequisites: prerequisites,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      canRevert: canRevert,
      viralityPoints: viralityPoints,
      prestigeBoost: prestigeBoost,
      commercialPoints: commercialPoints,
      pedagogyPoints: pedagogyPoints,
      dominancePoints: dominancePoints,
      driftDelta: driftDelta,
      opennessBoost: opennessBoost,
      prideReduction: prideReduction,
      crossBorderBoost: crossBorderBoost,
      fluencyBoost: fluencyBoost,
      retentionBoost: retentionBoost,
      threatDelta: threatDelta,
      aiSlowdownRate: aiSlowdownRate,
    );
  }
}