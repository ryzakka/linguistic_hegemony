import 'country.dart';

/// Batas & biaya pangkalan.
const int maxRivalWingsPerBloc = 2;
const int maxPlayerWings = 3;

/// Biaya dasar sayap pemain ke-1, ke-2, ke-3 (dikali pengali biaya kesulitan).
const List<int> playerWingBaseCosts = [30, 45, 65];

/// Syarat mendirikan sayap pemain.
const double wingMinAdoption = 0.75; // semua jenis penutur
const double wingMinDeepFluency = 0.35; // fasih + asli
const double wingMinPrestige = 30.0;
const double wingCollapseAdoption = 0.40; // di bawah ini sayap runtuh
/// Rata-rata kefasihan (fasih + asli) sebuah kawasan makro untuk membangun landmark.
const double wonderMinAvgFluency = 0.20;

/// Pusat bawaan tiap blok bahasa pesaing (blok lokal tidak punya pusat).
const Map<LinguaFrancaBloc, String> defaultRivalHubs = {
  LinguaFrancaBloc.anglophone: 'USA',
  LinguaFrancaBloc.sinophone: 'CHN',
  LinguaFrancaBloc.hispanophone: 'ESP',
  LinguaFrancaBloc.francophone: 'FRA',
  LinguaFrancaBloc.arabophone: 'EGY',
  LinguaFrancaBloc.russophone: 'RUS',
};

/// Negara tempat penanda landmark digambar untuk tiap kawasan makro.
const Map<String, String> landmarkHosts = {
  'Asia Tenggara & Oseania': 'IDN',
  'Asia Timur': 'CHN',
  'Asia Selatan & Tengah': 'IND',
  'Timur Tengah & Afrika Utara': 'EGY',
  'Afrika Sub-Sahara': 'NGA',
  'Eropa Barat & Utara': 'DEU',
  'Eropa Timur & Eurasia': 'UKR',
  'Benua Amerika': 'USA',
};

/// Sayap pangkalan sebuah blok pesaing.
class RivalWing {
  final String countryId;
  final int strain; // hari berturut-turut ditekan bahasa pemain

  const RivalWing({required this.countryId, this.strain = 0});

  RivalWing copyWith({int? strain}) =>
      RivalWing(countryId: countryId, strain: strain ?? this.strain);

  Map<String, dynamic> toJson() => {'id': countryId, 'strain': strain};

  factory RivalWing.fromJson(Map<String, dynamic> j) => RivalWing(
    countryId: j['id'] as String? ?? '',
    strain: (j['strain'] as num?)?.toInt() ?? 0,
  );
}

/// Jaringan pangkalan satu blok pesaing: 1 pusat + maksimal 2 sayap.
class RivalNetwork {
  final String hubId;
  final List<RivalWing> wings;
  final double meter; // 0..1 menuju sayap berikutnya
  final int cooldown; // jeda setelah sayap runtuh
  final bool hubWeakened; // pusat sedang direbut kefasihan pemain

  const RivalNetwork({
    required this.hubId,
    this.wings = const [],
    this.meter = 0.0,
    this.cooldown = 0,
    this.hubWeakened = false,
  });

  RivalNetwork copyWith({
    List<RivalWing>? wings,
    double? meter,
    int? cooldown,
    bool? hubWeakened,
  }) {
    return RivalNetwork(
      hubId: hubId,
      wings: wings ?? this.wings,
      meter: meter ?? this.meter,
      cooldown: cooldown ?? this.cooldown,
      hubWeakened: hubWeakened ?? this.hubWeakened,
    );
  }

  Map<String, dynamic> toJson() => {
    'hub': hubId,
    'wings': wings.map((w) => w.toJson()).toList(),
    'meter': meter,
    'cooldown': cooldown,
    'weak': hubWeakened,
  };

  factory RivalNetwork.fromJson(Map<String, dynamic> j) => RivalNetwork(
    hubId: j['hub'] as String? ?? '',
    wings: ((j['wings'] as List<dynamic>?) ?? [])
        .map((w) => RivalWing.fromJson(w as Map<String, dynamic>))
        .where((w) => w.countryId.isNotEmpty)
        .toList(),
    meter: (j['meter'] as num?)?.toDouble() ?? 0.0,
    cooldown: (j['cooldown'] as num?)?.toInt() ?? 0,
    hubWeakened: j['weak'] as bool? ?? false,
  );
}

/// Sayap ekspansi milik pemain.
class PlayerWing {
  final String countryId;
  final bool dormant; // CIP pemeliharaan habis: manfaat padam sementara
  final int foundedDay;

  const PlayerWing({
    required this.countryId,
    this.dormant = false,
    this.foundedDay = 0,
  });

  PlayerWing copyWith({bool? dormant}) => PlayerWing(
    countryId: countryId,
    dormant: dormant ?? this.dormant,
    foundedDay: foundedDay,
  );

  Map<String, dynamic> toJson() =>
      {'id': countryId, 'dormant': dormant, 'day': foundedDay};

  factory PlayerWing.fromJson(Map<String, dynamic> j) => PlayerWing(
    countryId: j['id'] as String? ?? '',
    dormant: j['dormant'] as bool? ?? false,
    foundedDay: (j['day'] as num?)?.toInt() ?? 0,
  );
}

/// Hasil pengecekan lokasi sayap pemain.
class WingCheck {
  final bool ok;
  final String message;
  final int cost;
  const WingCheck(this.ok, this.message, this.cost);
}