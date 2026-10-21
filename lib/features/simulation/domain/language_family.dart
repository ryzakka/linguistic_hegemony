import 'package:flutter/material.dart';

/// Palet 8 warna identitas bahasa pemain yang bisa dipilih saat Setup Awal.
const List<(String, Color)> kPlayerColorPalette = [
  ('Zamrud Nusantara', Color(0xFF00ADB5)),
  ('Merah Imperium', Color(0xFFE53935)),
  ('Biru Samudra', Color(0xFF1E88E5)),
  ('Ungu Byzantium', Color(0xFF8E24AA)),
  ('Emas Surya', Color(0xFFF59E0B)),
  ('Hijau Khatulistiwa', Color(0xFF2E7D32)),
  ('Koral Tropis', Color(0xFFFF6D00)),
  ('Indigo Kosmik', Color(0xFF3949AB)),
];

enum LanguageFamily {
  austronesian,
  indoEuroWest,
  indoEuroSlavic,
  indoEuroIranian,
  sinoTibetan,
  kraDaiAustro,
  afroasiatic,
  nigerCongo,
  japonicKoreanic,
  turkicUralic,
  dravidianConlang,
}

enum LanguageDoctrine {
  tradePidgin,
  sacredLiturgical,
  popSlang,
  technocratic,
  imperialDecree,
}

/// Pilihan Sistem Aksara di Conlang Studio
enum WritingScript {
  phonemicAlphabet, // Alfabet Fonemis
  abugidaSyllabary, // Aksara Silabis/Abugida
  logographic,      // Aksara Logografis/Ideogram
}

extension WritingScriptExt on WritingScript {
  String get title {
    switch (this) {
      case WritingScript.phonemicAlphabet:
        return 'Alfabet Fonemis Latin';
      case WritingScript.abugidaSyllabary:
        return 'Abugida / Aksara Silabis';
      case WritingScript.logographic:
        return 'Aksara Logografis Klasik';
    }
  }

  /// Glif singkat yang tampil di HUD, lencana pangkalan, dan peta.
  String get badgeGlyph {
    switch (this) {
      case WritingScript.phonemicAlphabet:
        return 'Aa';
      case WritingScript.abugidaSyllabary:
        return '☸';
      case WritingScript.logographic:
        return '字';
    }
  }

  String get effectText {
    switch (this) {
      case WritingScript.phonemicAlphabet:
        return '+6 Daya Tular, +25% sebaran di negara digital tinggi & diskon Ekspedisi Media (6 CIP), namun +20% laju kreol.';
      case WritingScript.abugidaSyllabary:
        return '+3 Daya Tular, +4 Prestise, +15% konversi Fasih & lobi/gelembung purisme 1,5x lebih ampuh meredam nasionalisme.';
      case WritingScript.logographic:
        return '+8 Prestise, -8 Risiko Kreol, kebal Krisis Mutasi Pijin Liar, syarat Tier-1 turun -8 & Sertifikasi Baku hemat (5 CIP).';
    }
  }
}

/// Pilihan Struktur Fonologi & Morfologi di Conlang Studio
enum PhonologyStyle {
  analyticIsolating,    // Isolatif Analitik
  harmonicAgglutinative, // Aglutinatif Harmonis
  tonalMelodic,         // Tonal Melodis
}

extension PhonologyStyleExt on PhonologyStyle {
  String get title {
    switch (this) {
      case PhonologyStyle.analyticIsolating:
        return 'Isolatif Non-Tonal';
      case PhonologyStyle.harmonicAgglutinative:
        return 'Aglutinatif Harmonis';
      case PhonologyStyle.tonalMelodic:
        return 'Tonal Melodis Presisi';
    }
  }

  /// Simbol gelombang suara singkat untuk HUD.
  String get waveBadge {
    switch (this) {
      case PhonologyStyle.analyticIsolating:
        return '∿';
      case PhonologyStyle.harmonicAgglutinative:
        return '≋';
      case PhonologyStyle.tonalMelodic:
        return '♪';
    }
  }

  String get effectText {
    switch (this) {
      case PhonologyStyle.analyticIsolating:
        return '+5 Daya Tular, +20% pertumbuhan pemula harian & Ekspedisi Media menjangkau 15.000 penutur awal.';
      case PhonologyStyle.harmonicAgglutinative:
        return '+5 Prestise, -5 Risiko Kreol, +20% konversi Fasih & struktur imbuhan memperlambat riset AI lawan -12%.';
      case PhonologyStyle.tonalMelodic:
        return '+6 Dominasi L1, +35% laju asimilasi Penutur Asli (L1) & penutur 25% lebih tahan lupa bahasa (atresi).';
    }
  }
}

extension LanguageDoctrineExt on LanguageDoctrine {
  String get title {
    switch (this) {
      case LanguageDoctrine.tradePidgin:
        return 'Pidgin Niaga (Pasar & Maritim)';
      case LanguageDoctrine.sacredLiturgical:
        return 'Bahasa Kitab & Sastra Klasik';
      case LanguageDoctrine.popSlang:
        return 'Gelombang Pop & Slang Internet';
      case LanguageDoctrine.technocratic:
        return 'Bahasa Teknokrat & Sains';
      case LanguageDoctrine.imperialDecree:
        return 'Dekrit Birokrasi Imperial';
    }
  }

  String get shortTag {
    switch (this) {
      case LanguageDoctrine.tradePidgin:
        return 'Niaga';
      case LanguageDoctrine.sacredLiturgical:
        return 'Kitab';
      case LanguageDoctrine.popSlang:
        return 'Pop';
      case LanguageDoctrine.technocratic:
        return 'Tekno';
      case LanguageDoctrine.imperialDecree:
        return 'Imperial';
    }
  }

  IconData get icon {
    switch (this) {
      case LanguageDoctrine.tradePidgin:
        return Icons.directions_boat_rounded;
      case LanguageDoctrine.sacredLiturgical:
        return Icons.menu_book_rounded;
      case LanguageDoctrine.popSlang:
        return Icons.podcasts_rounded;
      case LanguageDoctrine.technocratic:
        return Icons.memory_rounded;
      case LanguageDoctrine.imperialDecree:
        return Icons.gavel_rounded;
    }
  }

  String get subtitle {
    switch (this) {
      case LanguageDoctrine.tradePidgin:
        return 'Cepat menular via pelabuhan (+1 CIP ekstra tiap pelabuhan baru) & minim ancaman politik. Sulit menembus negara maju.';
      case LanguageDoctrine.sacredLiturgical:
        return 'Penutur fasih tidak pernah lupa (kebal atresi) & kebal pecah dialek. Penyebaran awal lambat.';
      case LanguageDoctrine.popSlang:
        return 'Viral sangat cepat & banyak gelembung CIP. Namun penutur pemula cepat bosan/lupa jika tak dibakukan.';
      case LanguageDoctrine.technocratic:
        return 'Mampu menembus negara maju (Tier-1) tanpa syarat & meredam AI. Sulit menyebar di wilayah agraris.';
      case LanguageDoctrine.imperialDecree:
        return 'Modal awal besar, dekrit/lobi murah & diskon biaya Sayap Ekspansi -20%, tetapi memicu kewaspadaan Dewan Politik.';
    }
  }
}

extension LanguageFamilyExt on LanguageFamily {
  String get displayName {
    switch (this) {
      case LanguageFamily.austronesian:
        return 'Austronesia';
      case LanguageFamily.indoEuroWest:
        return 'Indo-Eropa (Barat/Roman-Jermanik)';
      case LanguageFamily.indoEuroSlavic:
        return 'Indo-Eropa (Balto-Slavia)';
      case LanguageFamily.indoEuroIranian:
        return 'Indo-Eropa (Indo-Iran)';
      case LanguageFamily.sinoTibetan:
        return 'Sino-Tibet';
      case LanguageFamily.kraDaiAustro:
        return 'Kra-Dai & Austroasiatik';
      case LanguageFamily.afroasiatic:
        return 'Afroasiatik';
      case LanguageFamily.nigerCongo:
        return 'Niger-Kongo (Bantu)';
      case LanguageFamily.japonicKoreanic:
        return 'Japonik-Koreanik';
      case LanguageFamily.turkicUralic:
        return 'Turkik-Uralik';
      case LanguageFamily.dravidianConlang:
        return 'Dravida / Kosmopolit';
    }
  }

  String get traitsDescription {
    switch (this) {
      case LanguageFamily.austronesian:
        return 'Adaptif di wilayah kepulauan & maritim. Mudah menyerap kosakata lintas budaya.';
      case LanguageFamily.indoEuroWest:
        return 'Jaringan institusi Barat & Amerika luas, namun memicu resistensi anti-hegemoni di Timur.';
      case LanguageFamily.indoEuroSlavic:
        return 'Morfologi kasus yang kaya; sangat tangguh menyebar melalui jaringan kereta darat Eurasia.';
      case LanguageFamily.indoEuroIranian:
        return 'Basis populasi masif di Asia Selatan & Dataran Persia dengan tradisi puitis kuat.';
      case LanguageFamily.sinoTibetan:
        return 'Populasi raksasa di Asia Timur dengan sistem aksara logografis berprestise tinggi.';
      case LanguageFamily.kraDaiAustro:
        return 'Harmoni fonologi tonal di jantung daratan Asia Tenggara (Indocina).';
      case LanguageFamily.afroasiatic:
        return 'Ikatan kultural, historis, dan filosofis yang sangat erat di Timur Tengah & Afrika Utara.';
      case LanguageFamily.nigerCongo:
        return 'Pertumbuhan demografi muda tercepat di dunia dengan kekuatan transmisi lisan.';
      case LanguageFamily.japonicKoreanic:
        return 'Daya dobrak ekspor budaya pop, teknologi, dan media digital sangat tinggi.';
      case LanguageFamily.turkicUralic:
        return 'Struktur aglutinatif sistematis; menghubungkan koridor stepa Eurasia hingga Eropa Utara.';
      case LanguageFamily.dravidianConlang:
        return 'Fleksibilitas sintaksis tinggi untuk jembatan komunikasi lintas benua.';
    }
  }
}

class LinguisticMatrix {
  static double calculateDistance(LanguageFamily source, LanguageFamily target) {
    if (source == target) return 1.0;

    final indoEuroGroup = {
      LanguageFamily.indoEuroWest,
      LanguageFamily.indoEuroSlavic,
      LanguageFamily.indoEuroIranian,
    };
    if (indoEuroGroup.contains(source) && indoEuroGroup.contains(target)) {
      return 1.55;
    }

    final eastSeaGroup = {
      LanguageFamily.austronesian,
      LanguageFamily.kraDaiAustro,
      LanguageFamily.sinoTibetan,
      LanguageFamily.japonicKoreanic,
    };
    if (eastSeaGroup.contains(source) && eastSeaGroup.contains(target)) {
      return 1.85;
    }

    final pair = {source, target};
    if (pair.containsAll([LanguageFamily.indoEuroIranian, LanguageFamily.dravidianConlang])) {
      return 1.65;
    }
    if (pair.containsAll([LanguageFamily.afroasiatic, LanguageFamily.indoEuroIranian])) {
      return 1.90;
    }
    if (pair.containsAll([LanguageFamily.afroasiatic, LanguageFamily.nigerCongo])) {
      return 1.95;
    }
    if (pair.containsAll([LanguageFamily.indoEuroSlavic, LanguageFamily.turkicUralic])) {
      return 1.85;
    }
    if (source == LanguageFamily.dravidianConlang || target == LanguageFamily.dravidianConlang) {
      return 1.75;
    }

    return 2.95;
  }
}