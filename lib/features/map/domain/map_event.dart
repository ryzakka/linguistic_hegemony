import 'package:flutter/material.dart';

enum BubbleType {
  origin,
  trend,
  purism,
  dialectWarning,
  rivalBacklash,
}

class MapBubble {
  final String id;
  final String countryId;
  final double lat;
  final double lon;
  final BubbleType type;
  final int rewardCIP;
  final DateTime expiresAt;

  /// Salinan dengan waktu kedaluwarsa digeser (dipakai saat gim habis dijeda).
  MapBubble shifted(Duration d) => MapBubble(
    id: id,
    countryId: countryId,
    lat: lat,
    lon: lon,
    type: type,
    rewardCIP: rewardCIP,
    expiresAt: expiresAt.add(d),
  );

  const MapBubble({
    required this.id,
    required this.countryId,
    required this.lat,
    required this.lon,
    required this.type,
    this.rewardCIP = 3,
    required this.expiresAt,
  });
}

enum BaseMarkerKind { playerHub, playerWing, rivalHub, rivalWing, landmark }

/// Penanda tetap di peta: pusat, sayap, dan lokasi landmark.
class BaseMarker {
  final String id;
  final String countryId;
  final double lat;
  final double lon;
  final BaseMarkerKind kind;
  final Color color;
  final String label;
  final bool dimmed; // sayap dorman / pusat yang sedang melemah

  const BaseMarker({
    required this.id,
    required this.countryId,
    required this.lat,
    required this.lon,
    required this.kind,
    required this.color,
    required this.label,
    this.dimmed = false,
  });
}

enum RouteType { air, sea, land }

class TransmissionArc {
  final String fromCountryId;
  final String toCountryId;
  final double fromLat;
  final double fromLon;
  final double toLat;
  final double toLon;
  final RouteType routeType;
  final bool isRivalCounter; // Menandai serangan balasan blok lawan

  /// Warna blok bahasa pesaing pelaku. Bila terisi, panah digambar dengan
  /// warna ini: dipakai untuk serangan balasan (isRivalCounter = true)
  /// maupun ekspansi biasa pesaing (isRivalCounter = false).
  final Color? rivalColor;
  final DateTime createdAt;

  const TransmissionArc({
    required this.fromCountryId,
    required this.toCountryId,
    required this.fromLat,
    required this.fromLon,
    required this.toLat,
    required this.toLon,
    this.routeType = RouteType.air,
    this.isRivalCounter = false,
    this.rivalColor,
    required this.createdAt,
  });
}

class NewsItem {
  final String title;
  final String countryName;
  final DateTime timestamp;
  final Color headlineColor;

  const NewsItem({
    required this.title,
    required this.countryName,
    required this.timestamp,
    this.headlineColor = Colors.white70,
  });
}

class HistoricalSnapshot {
  final int dayIndex;
  final double exposureRatio;
  final double deepFluencyRatio;
  final double aiProgress;

  const HistoricalSnapshot({
    required this.dayIndex,
    required this.exposureRatio,
    required this.deepFluencyRatio,
    required this.aiProgress,
  });

  Map<String, dynamic> toJson() => {
    'dayIndex': dayIndex,
    'exposureRatio': exposureRatio,
    'deepFluencyRatio': deepFluencyRatio,
    'aiProgress': aiProgress,
  };

  factory HistoricalSnapshot.fromJson(Map<String, dynamic> json) {
    return HistoricalSnapshot(
      dayIndex: (json['dayIndex'] as num?)?.toInt() ?? 0,
      exposureRatio: (json['exposureRatio'] as num?)?.toDouble() ?? 0.0,
      deepFluencyRatio: (json['deepFluencyRatio'] as num?)?.toDouble() ?? 0.0,
      aiProgress: (json['aiProgress'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Model Landmark Eksklusif 1 Per Kawasan Makro (Hanya bisa dibangun lewat Dewan Politik)
class MacroRegionalWonder {
  final String macroRegion;
  final String title;
  final String effectSummary;
  final int cipCost;
  final bool isBuilt;

  const MacroRegionalWonder({
    required this.macroRegion,
    required this.title,
    required this.effectSummary,
    required this.cipCost,
    this.isBuilt = false,
  });

  MacroRegionalWonder copyWith({bool? isBuilt}) {
    return MacroRegionalWonder(
      macroRegion: macroRegion,
      title: title,
      effectSummary: effectSummary,
      cipCost: cipCost,
      isBuilt: isBuilt ?? this.isBuilt,
    );
  }
}

/// Model Resolusi Genting di Dewan Politik Bangsa-Bangsa
class CouncilResolution {
  final String id;
  final String title;
  final String description;
  final String passEffectText;
  final String failEffectText;
  final int daysUntilVote;

  const CouncilResolution({
    required this.id,
    required this.title,
    required this.description,
    required this.passEffectText,
    required this.failEffectText,
    required this.daysUntilVote,
  });

  CouncilResolution copyWith({int? daysUntilVote}) {
    return CouncilResolution(
      id: id,
      title: title,
      description: description,
      passEffectText: passEffectText,
      failEffectText: failEffectText,
      daysUntilVote: daysUntilVote ?? this.daysUntilVote,
    );
  }
}

class DilemmaOption {
  final String label;
  final String effectSummary;
  final int cipCost;
  final double opennessDelta;
  final double prideDelta;
  final double driftDelta;
  final double aiDelta;
  final double threatDelta;
  final double prestigeDelta;

  /// Nama enum `RegionalCrisis` yang akan meletus bila opsi ini dipilih.
  final String? triggeredCrisisId;
  final int triggeredCrisisDays;

  /// Penanda bahwa opsi ini adalah "Kunci Penjinak" dari Setup Awal pemain.
  final bool isTraitOption;
  final String? traitBadge;

  const DilemmaOption({
    required this.label,
    required this.effectSummary,
    this.cipCost = 0,
    this.opennessDelta = 0.0,
    this.prideDelta = 0.0,
    this.driftDelta = 0.0,
    this.aiDelta = 0.0,
    this.threatDelta = 0.0,
    this.prestigeDelta = 0.0,
    this.triggeredCrisisId,
    this.triggeredCrisisDays = 35,
    this.isTraitOption = false,
    this.traitBadge,
  });
}

class DilemmaEvent {
  final String id;
  final String title;
  final String description;
  final String targetCountryId;
  final String? macroRegion;
  final List<DilemmaOption> options;

  const DilemmaEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.targetCountryId,
    this.macroRegion,
    required this.options,
  });
}