enum TechCategory {
  linguistics,
  vectors,
  institutional,
  sociocultural, // Tab ke-4: Adaptasi Sosiokultural & Harmoni
}

class TechNode {
  final String id;
  final String title;
  final String description;
  final int cost;
  final double requiredPrestige;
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

  TechNode copyWith({bool? isUnlocked}) {
    return TechNode(
      id: id,
      title: title,
      description: description,
      cost: cost,
      requiredPrestige: requiredPrestige,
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