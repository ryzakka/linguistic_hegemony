enum TechCategory {
  linguistics,   // Tab 1: Kodifikasi & Rekayasa Bahasa
  vectors,       // Tab 2: Transit & Media Massa (Stasiun, Pelabuhan, Bandara, Media)
  institutional, // Tab 3: Supremasi Institusi Global
  sociocultural, // Tab 4: Diplomasi & Harmoni Sosial
}

class TechNode {
  final String id;
  final String title;
  final String description;
  final int cost;
  final double requiredPrestige;

  /// Tahun sejarah saat teknologi ini menjadi standar zaman.
  /// Sebelum tahun ini tercapai, pemain tetap bisa membukanya sebagai
  /// "Riset Pelopor" dengan biaya +40% CIP.
  final int requiredYear;

  /// Label singkat kemampuan khusus yang dibuka (mis. "MEMBUKA STASIUN & DARAT").
  final String? unlockTag;

  final TechCategory category;
  final List<String> prerequisites;
  final bool isUnlocked;
  final bool canRevert;

  // 4 Poros Kekuatan Bahasa (Skala -50 s/d +50)
  final double viralityPoints;
  final double prestigeBoost;
  final double dominancePoints;
  final double driftDelta;

  // Modifier Simulasi Tambahan
  final double opennessBoost;
  final double prideReduction;
  final double crossBorderBoost;
  final double fluencyBoost;
  final double retentionBoost;
  final double threatDelta;
  final double aiSlowdownRate;

  const TechNode({
    required this.id,
    required this.title,
    required this.description,
    required this.cost,
    this.requiredPrestige = 0.0,
    this.requiredYear = 1900,
    this.unlockTag,
    required this.category,
    this.prerequisites = const [],
    this.isUnlocked = false,
    this.canRevert = true,
    this.viralityPoints = 0.0,
    this.prestigeBoost = 0.0,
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
      requiredYear: requiredYear,
      unlockTag: unlockTag,
      category: category,
      prerequisites: prerequisites,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      canRevert: canRevert,
      viralityPoints: viralityPoints,
      prestigeBoost: prestigeBoost,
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