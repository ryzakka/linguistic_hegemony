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

/// BARU (#3): Pilihan Sistem Aksara di Conlang Studio
enum WritingScript {
  phonemicAlphabet, // Alfabet Fonemis (Daya Tular +6, Risiko Kreol +4)
  abugidaSyllabary, // Aksara Silabis/Abugida (Seimbang: Daya Tular +3, Prestise +4)
  logographic,      // Aksara Logografis/Ideogram (Prestise +8, Risiko Kreol -8, Daya Tular -3)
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

  String get effectText {
    switch (this) {
      case WritingScript.phonemicAlphabet:
        return '+6 Daya Tular, +4 Risiko Kreol (Mudah diketik & cepat viral)';
      case WritingScript.abugidaSyllabary:
        return '+3 Daya Tular, +4 Prestise (Harmoni estetika & fonetik)';
      case WritingScript.logographic:
        return '+8 Prestise, -8 Risiko Kreol, -3 Daya Tular (Kuat secara filosofis)';
    }
  }
}

/// BARU (#3): Pilihan Struktur Fonologi & Morfologi di Conlang Studio
enum PhonologyStyle {
  analyticIsolating,   // Isolatif Analitik (Daya Tular +5, Dominasi +2)
  harmonicAgglutinative, // Aglutinatif Harmonis (Prestise +5, Risiko Kreol -5)
  tonalMelodic,        // Tonal Melodis (Dominasi L1 +6, Prestise +3, Daya Tular -2)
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

  String get effectText {
    switch (this) {
      case PhonologyStyle.analyticIsolating:
        return '+5 Daya Tular, +2 Dominasi (Tanpa imbuhan rumit)';
      case PhonologyStyle.harmonicAgglutinative:
        return '+5 Prestise, -5 Risiko Kreol (Imbuhan sistematis & teratur)';
      case PhonologyStyle.tonalMelodic:
        return '+6 Dominasi L1, +3 Prestise, -2 Daya Tular (Kaya makna per suku kata)';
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

  String get subtitle {
    switch (this) {
      case LanguageDoctrine.tradePidgin:
        return 'Cepat menular via pelabuhan & minim ancaman politik. Sulit menjadi bahasa akademik & rawan pecah dialek.';
      case LanguageDoctrine.sacredLiturgical:
        return 'Penutur fasih tidak pernah lupa (0% Decay) & kebal pecah dialek. Penyebaran awal lambat.';
      case LanguageDoctrine.popSlang:
        return 'Viral sangat cepat & banyak gelembung CIP. Namun penutur pemula cepat bosan/lupa jika tak dibakukan.';
      case LanguageDoctrine.technocratic:
        return 'Mampu menembus negara maju (Tier-1) tanpa syarat & meredam AI. Sulit menyebar di wilayah agraris.';
      case LanguageDoctrine.imperialDecree:
        return 'Modal awal besar & dekrit pemaksaan (koersi) lebih murah, tetapi memicu kewaspadaan Dewan Politik lebih cepat.';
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