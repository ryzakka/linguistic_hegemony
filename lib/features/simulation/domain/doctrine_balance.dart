import 'language_family.dart';

/// Angka penyeimbang tiap doktrin. 1.0 = netral (tanpa efek).
/// Menyetel rasa doktrin cukup dengan mengubah berkas ini.
class DoctrineBalance {
  // --- Penyebaran & ancaman ---
  final double seaSpreadMult; // peluang penyebaran lewat pelabuhan
  final double threatRiseMult; // laju kenaikan ancaman dunia
  final double tier1GateBonus; // tambahan syarat prestise negara maju Tier-1
  final double aiSpeedMult; // laju riset AI penerjemah

  // --- Pertumbuhan ---
  final double earlyGrowthMult; // pengali tumbuh saat adopsi masih rendah
  final double earlyGrowthBelow; // batas "awal" (rasio adopsi)
  final double lowDigitalGrowthMult; // pengali tumbuh di negara kurang digital
  final double lowDigitalBelow; // batas indeks digital

  // --- Peluruhan & perlindungan ---
  final double passiveDecayMult; // pengali peluruhan pemula
  final double lowFluencyBelow; // berlaku bila proporsi fasih di bawah ini
  final bool protectsFluent; // penutur fasih kebal atresi/pengikisan/serangan

  // --- Gelembung ---
  final double bubbleChanceMult;

  // --- Biaya & efek teknologi ---
  final int coerceCost; // dekrit pemaksaan
  final int lobbyCost; // diplomasi parlemen
  final double techThreatMult; // pengali ancaman dari efek teknologi

  const DoctrineBalance({
    this.seaSpreadMult = 1.0,
    this.threatRiseMult = 1.0,
    this.tier1GateBonus = 0.0,
    this.aiSpeedMult = 1.0,
    this.earlyGrowthMult = 1.0,
    this.earlyGrowthBelow = 0.15,
    this.lowDigitalGrowthMult = 1.0,
    this.lowDigitalBelow = 0.65,
    this.passiveDecayMult = 1.0,
    this.lowFluencyBelow = 0.35,
    this.protectsFluent = false,
    this.bubbleChanceMult = 1.0,
    this.coerceCost = 9,
    this.lobbyCost = 10,
    this.techThreatMult = 1.0,
  });

  /// Pidgin Niaga: cepat lewat pelabuhan & minim ancaman, tetapi sulit
  /// menembus negara maju (butuh prestise lebih tinggi).
  static const DoctrineBalance tradePidgin = DoctrineBalance(
    seaSpreadMult: 1.4,
    threatRiseMult: 0.85,
    tier1GateBonus: 8.0,
  );

  /// Bahasa Kitab: penutur fasih kebal, tetapi awal penyebaran lambat.
  static const DoctrineBalance sacredLiturgical = DoctrineBalance(
    protectsFluent: true,
    earlyGrowthMult: 0.75,
  );

  /// Gelombang Pop: banyak gelembung, tetapi pemula cepat lupa bila
  /// tidak dibakukan.
  static const DoctrineBalance popSlang = DoctrineBalance(
    bubbleChanceMult: 1.5,
    passiveDecayMult: 1.5,
  );

  /// Teknokrat: riset AI lebih lambat, tetapi sulit tumbuh di negara
  /// kurang digital.
  static const DoctrineBalance technocratic = DoctrineBalance(
    aiSpeedMult: 0.85,
    lowDigitalGrowthMult: 0.8,
  );

  /// Dekrit Imperial: dekrit & lobi lebih murah, tetapi efek teknologi
  /// menaikkan ancaman lebih besar.
  static const DoctrineBalance imperialDecree = DoctrineBalance(
    coerceCost: 5,
    lobbyCost: 7,
    techThreatMult: 1.35,
  );

  static DoctrineBalance of(LanguageDoctrine d) {
    switch (d) {
      case LanguageDoctrine.tradePidgin:
        return tradePidgin;
      case LanguageDoctrine.sacredLiturgical:
        return sacredLiturgical;
      case LanguageDoctrine.popSlang:
        return popSlang;
      case LanguageDoctrine.technocratic:
        return technocratic;
      case LanguageDoctrine.imperialDecree:
        return imperialDecree;
    }
  }
}