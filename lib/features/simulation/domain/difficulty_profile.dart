/// Profil kesulitan terpusat. Semua angka penyeimbang per tingkat kesulitan
/// ada di sini, jadi menyetel rasa "Santai / Normal / Puris Ekstrem" cukup
/// mengubah file ini. Normal = perilaku baku permainan.
class DifficultyProfile {
  final String id;

  // --- Modal awal & sikap dunia ---
  final int startCIP;
  final double startThreat;
  final double prideOffset;
  final double opennessOffset;

  // --- Ekonomi CIP ---
  final double bubbleRewardMult; // pengali hadiah gelembung
  final int bubbleLifetimeSec; // umur gelembung (detik nyata)
  final double bubbleChanceMult; // pengali peluang gelembung acak
  final int grantEveryDays; // hibah +1 CIP tiap N hari (0 = tidak ada)
  final double techCostMult; // pengali biaya teknologi

  // --- Penyebaran & pertumbuhan ---
  final double minAdoptionToSpread;
  final double spreadMult;
  final double tier1PrestigeGate;
  final double growthMult;
  final double decayMult;
  final double crisisFluentDecay;
  final double coercionRiseMult;

  // --- Resistensi bertahap ---
  final double stage1Trigger;
  final double stage2Trigger;
  final double stage3Trigger;
  final double stage1PrideBump;
  final bool stage1OnlyIfProud;
  final bool stage2Penalty;
  final double stage2LostFraction;
  final int crisisDays;

  // --- Tekanan dari segala arah ---
  final int graceDays; // masa tenang: tanpa krisis acak & serangan balasan
  final double rivalThreat; // ambang ancaman agar blok lawan menyerang
  final double rivalChance;
  final int rivalPassiveDamage;
  final double rivalFluentLoss;
  final double randomCrisisChance; // peluang krisis acak per hari
  final int maxRandomCrises; // batas krisis aktif bersamaan
  final double crisisPrestigeDrain;
  final int dilemmaInterval;
  final double dilemmaChance;

  // --- Dewan Politik ---
  final int councilInterval;
  final double voteFactor; // sekutu harus >= oposisi * faktor ini
  final double sanctionLoss;
  final int councilRewardCIP;
  final double councilFailPrestige;

  // --- Laju dunia ---
  final double threatMult;
  final double aiSpeedMult;

  // --- Karakter bahasa pesaing ---
  final double rivalStartMult; // pengali pengaruh awal di negara asal
  final double rivalPrestigeBias; // geseran prestise target pesaing
  final double rivalGrowthMult; // laju pertumbuhan pengaruh di negara
  final double rivalSpreadMult; // peluang loncat ke negara baru
  final double rivalEvolveMult; // kecepatan prestise/daya tular mengejar target
  final double rivalSurgeChance; // peluang lonjakan viral per hari
  final double rivalPlayerErosionMult; // seberapa mudah pemain menggerus pesaing
  final double rivalReactivity; // agresi naik saat pemain mendekati menang
  final int rivalMaxOpsPerDay; // batas serangan balasan serentak per hari
  final double rivalTargetAdoption; // adopsi minimum negara agar jadi sasaran
  final bool rivalTargetsStrongest; // true = incar benteng terkuat pemain

  // --- Auto-collect gelembung kuning ---
  final double autoCollectRewardMult; // pengali hadiah bila dikumpulkan otomatis

  // --- Pangkalan (pusat & sayap) ---
  final double rivalWingGrowthMult; // kecepatan sayap pesaing tumbuh
  final double rivalWingCollapseThreshold; // kefasihan pemain yang meruntuhkan sayap
  final int rivalWingHoldDays; // hari bertahan di bawah tekanan sebelum runtuh
  final int rivalWingCooldown; // jeda sebelum sayap pengganti tumbuh
  final int wingUpkeep; // CIP pemeliharaan per sayap pemain tiap 30 hari
  final double wingThreatRise; // kenaikan ancaman dunia saat mendirikan sayap

  const DifficultyProfile({
    required this.id,
    required this.startCIP,
    required this.startThreat,
    required this.prideOffset,
    required this.opennessOffset,
    required this.bubbleRewardMult,
    required this.bubbleLifetimeSec,
    required this.bubbleChanceMult,
    required this.grantEveryDays,
    required this.techCostMult,
    required this.minAdoptionToSpread,
    required this.spreadMult,
    required this.tier1PrestigeGate,
    required this.growthMult,
    required this.decayMult,
    required this.crisisFluentDecay,
    required this.coercionRiseMult,
    required this.stage1Trigger,
    required this.stage2Trigger,
    required this.stage3Trigger,
    required this.stage1PrideBump,
    required this.stage1OnlyIfProud,
    required this.stage2Penalty,
    required this.stage2LostFraction,
    required this.crisisDays,
    required this.graceDays,
    required this.rivalThreat,
    required this.rivalChance,
    required this.rivalPassiveDamage,
    required this.rivalFluentLoss,
    required this.randomCrisisChance,
    required this.maxRandomCrises,
    required this.crisisPrestigeDrain,
    required this.dilemmaInterval,
    required this.dilemmaChance,
    required this.councilInterval,
    required this.voteFactor,
    required this.sanctionLoss,
    required this.councilRewardCIP,
    required this.councilFailPrestige,
    required this.threatMult,
    required this.aiSpeedMult,
    required this.rivalStartMult,
    required this.rivalPrestigeBias,
    required this.rivalGrowthMult,
    required this.rivalSpreadMult,
    required this.rivalEvolveMult,
    required this.rivalSurgeChance,
    required this.rivalPlayerErosionMult,
    required this.rivalReactivity,
    required this.rivalMaxOpsPerDay,
    required this.rivalTargetAdoption,
    required this.rivalTargetsStrongest,
    required this.autoCollectRewardMult,
    required this.rivalWingGrowthMult,
    required this.rivalWingCollapseThreshold,
    required this.rivalWingHoldDays,
    required this.rivalWingCooldown,
    required this.wingUpkeep,
    required this.wingThreatRise,
  });

  /// SANTAI: dunia ramah. Krisis nyaris tidak ada, CIP melimpah, kesalahan
  /// dimaafkan. Pemain bebas bereksperimen.
  static const DifficultyProfile easy = DifficultyProfile(
    id: 'Santai',
    startCIP: 24,
    startThreat: 0.02,
    prideOffset: -0.10,
    opennessOffset: 0.10,
    bubbleRewardMult: 1.5,
    bubbleLifetimeSec: 18,
    bubbleChanceMult: 1.4,
    grantEveryDays: 6,
    techCostMult: 0.8,
    minAdoptionToSpread: 0.025,
    spreadMult: 1.25,
    tier1PrestigeGate: 18.0,
    growthMult: 1.28,
    decayMult: 0.42,
    crisisFluentDecay: 0.003,
    coercionRiseMult: 0.65,
    stage1Trigger: 0.20,
    stage2Trigger: 0.42,
    stage3Trigger: 0.70,
    stage1PrideBump: 0.04,
    stage1OnlyIfProud: true,
    stage2Penalty: false,
    stage2LostFraction: 0.0,
    crisisDays: 20,
    graceDays: 120,
    rivalThreat: 0.65,
    rivalChance: 0.03,
    rivalPassiveDamage: 600,
    rivalFluentLoss: 0.0,
    randomCrisisChance: 0.0,
    maxRandomCrises: 0,
    crisisPrestigeDrain: 0.5,
    dilemmaInterval: 120,
    dilemmaChance: 0.6,
    councilInterval: 55,
    voteFactor: 0.8,
    sanctionLoss: 0.10,
    councilRewardCIP: 14,
    councilFailPrestige: 3.0,
    threatMult: 0.6,
    aiSpeedMult: 0.48,
    rivalStartMult: 0.8,
    rivalPrestigeBias: -8.0,
    rivalGrowthMult: 0.6,
    rivalSpreadMult: 0.6,
    rivalEvolveMult: 0.6,
    rivalSurgeChance: 0.002,
    rivalPlayerErosionMult: 1.6,
    rivalReactivity: 0.0,
    rivalMaxOpsPerDay: 1,
    rivalTargetAdoption: 0.35,
    rivalTargetsStrongest: false,
    autoCollectRewardMult: 1.0,
    rivalWingGrowthMult: 0.6,
    rivalWingCollapseThreshold: 0.30,
    rivalWingHoldDays: 6,
    rivalWingCooldown: 60,
    wingUpkeep: 0,
    wingThreatRise: 0.02,
  );

  /// NORMAL: perilaku baku. Tekanan datang bertahap seiring Anda tumbuh.
  static const DifficultyProfile normal = DifficultyProfile(
    id: 'Normal',
    startCIP: 15,
    startThreat: 0.06,
    prideOffset: 0.0,
    opennessOffset: 0.0,
    bubbleRewardMult: 1.0,
    bubbleLifetimeSec: 14,
    bubbleChanceMult: 1.0,
    grantEveryDays: 0,
    techCostMult: 1.0,
    minAdoptionToSpread: 0.04,
    spreadMult: 1.0,
    tier1PrestigeGate: 24.0,
    growthMult: 1.0,
    decayMult: 1.0,
    crisisFluentDecay: 0.005,
    coercionRiseMult: 1.0,
    stage1Trigger: 0.16,
    stage2Trigger: 0.36,
    stage3Trigger: 0.62,
    stage1PrideBump: 0.10,
    stage1OnlyIfProud: false,
    stage2Penalty: true,
    stage2LostFraction: 0.12,
    crisisDays: 30,
    graceDays: 40,
    rivalThreat: 0.45,
    rivalChance: 0.08,
    rivalPassiveDamage: 1500,
    rivalFluentLoss: 0.0,
    randomCrisisChance: 0.004,
    maxRandomCrises: 3,
    crisisPrestigeDrain: 1.0,
    dilemmaInterval: 85,
    dilemmaChance: 0.75,
    councilInterval: 65,
    voteFactor: 1.0,
    sanctionLoss: 0.20,
    councilRewardCIP: 10,
    councilFailPrestige: 5.0,
    threatMult: 1.0,
    aiSpeedMult: 0.90,
    rivalStartMult: 1.0,
    rivalPrestigeBias: 0.0,
    rivalGrowthMult: 1.0,
    rivalSpreadMult: 1.0,
    rivalEvolveMult: 1.0,
    rivalSurgeChance: 0.004,
    rivalPlayerErosionMult: 1.0,
    rivalReactivity: 0.2,
    rivalMaxOpsPerDay: 2,
    rivalTargetAdoption: 0.25,
    rivalTargetsStrongest: false,
    autoCollectRewardMult: 0.85,
    rivalWingGrowthMult: 1.0,
    rivalWingCollapseThreshold: 0.35,
    rivalWingHoldDays: 10,
    rivalWingCooldown: 40,
    wingUpkeep: 1,
    wingThreatRise: 0.04,
  );

  /// PURIS EKSTREM: dipukul dari segala arah. Purisme tinggi sejak awal,
  /// krisis acak sering, blok lawan menyerang cepat dan keras, Dewan
  /// berat sebelah, CIP seret, riset AI ngebut.
  static const DifficultyProfile hard = DifficultyProfile(
    id: 'Puris Ekstrem',
    startCIP: 10,
    startThreat: 0.14,
    prideOffset: 0.12,
    opennessOffset: -0.08,
    bubbleRewardMult: 0.7,
    bubbleLifetimeSec: 9,
    bubbleChanceMult: 0.85,
    grantEveryDays: 0,
    techCostMult: 1.25,
    minAdoptionToSpread: 0.06,
    spreadMult: 0.78,
    tier1PrestigeGate: 32.0,
    growthMult: 0.80,
    decayMult: 1.65,
    crisisFluentDecay: 0.009,
    coercionRiseMult: 1.35,
    stage1Trigger: 0.10,
    stage2Trigger: 0.28,
    stage3Trigger: 0.52,
    stage1PrideBump: 0.15,
    stage1OnlyIfProud: false,
    stage2Penalty: true,
    stage2LostFraction: 0.22,
    crisisDays: 45,
    graceDays: 0,
    rivalThreat: 0.25,
    rivalChance: 0.15,
    rivalPassiveDamage: 3500,
    rivalFluentLoss: 0.02,
    randomCrisisChance: 0.018,
    maxRandomCrises: 5,
    crisisPrestigeDrain: 1.0,
    dilemmaInterval: 55,
    dilemmaChance: 0.9,
    councilInterval: 80,
    voteFactor: 1.25,
    sanctionLoss: 0.30,
    councilRewardCIP: 8,
    councilFailPrestige: 8.0,
    threatMult: 1.5,
    aiSpeedMult: 1.42,
    rivalStartMult: 1.2,
    rivalPrestigeBias: 8.0,
    rivalGrowthMult: 1.5,
    rivalSpreadMult: 1.6,
    rivalEvolveMult: 1.4,
    rivalSurgeChance: 0.008,
    rivalPlayerErosionMult: 0.6,
    rivalReactivity: 0.8,
    rivalMaxOpsPerDay: 3,
    rivalTargetAdoption: 0.12,
    rivalTargetsStrongest: true,
    autoCollectRewardMult: 0.7,
    rivalWingGrowthMult: 1.6,
    rivalWingCollapseThreshold: 0.45,
    rivalWingHoldDays: 18,
    rivalWingCooldown: 20,
    wingUpkeep: 2,
    wingThreatRise: 0.07,
  );

  static DifficultyProfile of(String name) {
    switch (name) {
      case 'Santai':
        return easy;
      case 'Puris Ekstrem':
        return hard;
      default:
        return normal;
    }
  }
}