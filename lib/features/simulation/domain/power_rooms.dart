part of 'commonwealth.dart';

/// Rival camps compete for the same portfolio. The court is outside cabinet.
enum Portfolio {
  interior('Dalam negeri', Bloc.reform, Bloc.order, Power.network),
  treasury('Keuangan', Bloc.industry, Bloc.union, Power.economy),
  defense('Pertahanan', Bloc.officers, Bloc.nobility, Power.army),
  education('Pendidikan', Bloc.clergy, Bloc.people, Power.schools);

  const Portfolio(this.label, this.first, this.second, this.power);
  final String label;
  final Bloc first, second;
  final Power power;

  Bloc other(Bloc b) => b == first ? second : first;
}

enum FileStatus { sealed, known, protected, public }

extension PrivateLife on BlocLeader {
  Portfolio? get portfolio => Portfolio.values
      .where((p) => p.first == bloc || p.second == bloc)
      .firstOrNull;

  Creed get ideology => switch (bloc) {
    Bloc.reform => temper == Temper.patient ? Creed.liberal : Creed.reform,
    Bloc.order || Bloc.officers => Creed.order,
    Bloc.union || Bloc.people => Creed.socialist,
    Bloc.industry => Creed.liberal,
    Bloc.nobility || Bloc.court || Bloc.clergy => Creed.conservative,
  };

  int get fortune {
    final capital = switch (bloc) {
      Bloc.industry || Bloc.nobility || Bloc.court => 680,
      Bloc.union || Bloc.people => 90,
      _ => 240,
    };
    // Bound each step so native and web saves calculate the same fortune.
    return capital +
        name.codeUnits.fold<int>(born, (n, ch) => (31 * n + ch) % 200);
  }

  // The contents are revealed only after an investigation.
  String get secret {
    if (temper == Temper.proud) {
      return 'Ia membayar redaktur untuk menyiarkan pujian bagi ${bloc.label.toLowerCase()}.';
    }
    if (temper == Temper.hard) {
      return 'Ia menyembunyikan sumbangan untuk ${bloc.label.toLowerCase()} dari pembukuan resmi.';
    }
    return switch (bloc) {
      Bloc.reform => 'Percetakannya dibiayai pemilik tanah yang ia kritik.',
      Bloc.order => 'Ia pernah mendanai selebaran oposisi dengan nama samaran.',
      Bloc.people => 'Ia menyewakan rumah kepada seorang pemilik pabrik.',
      Bloc.nobility =>
        'Surat gadai membuktikan tanah keluarganya terlilit utang.',
      Bloc.industry => 'Saham perusahaan pemasok disimpan atas nama kerabat.',
      Bloc.union =>
        'Ia diam-diam berunding dengan direksi untuk menunda mogok.',
      Bloc.officers => 'Saudaranya mendapat kontrak seragam tanpa lelang.',
      Bloc.clergy => 'Ia menyisihkan dana sekolah untuk penerbitan politik.',
      Bloc.court => 'Ia menyurati bangsawan yang menentang garis suksesi.',
    };
  }

  Power get cause => switch (bloc) {
    Bloc.reform => Power.press,
    Bloc.order => Power.army,
    Bloc.people => Power.party,
    _ => throw ArgumentError.value(bloc),
  };

  String get petition => switch (bloc) {
    Bloc.reform => 'Buka sidang untuk pers',
    Bloc.order => 'Perkuat pengawasan perbatasan',
    Bloc.people => 'Batasi jam kerja pabrik',
    _ => throw ArgumentError(
      'Hanya partai atau gerakan dapat mengusulkan petisi.',
    ),
  };
}

/// Consultative votes measure public support, never bypassing a charter or
/// enacting a law. An ally contributes their seats only once.
class Division {
  final Map<Bloc, int> seats;
  final Set<Bloc> supporters;
  final int own;
  const Division._(this.seats, this.supporters, this.own);
  int get yes => supporters.fold(own, (n, b) => n + seats[b]!);
  bool get passed => yes >= 51;
}

extension ChamberPolitics on FactionNetwork {
  FileStatus file(Bloc b) => _files[b] ?? FileStatus.sealed;
  int wealth(BlocLeader leader) => _wealth[leader.bloc] ?? leader.fortune;
  List<String> diary(Bloc b) =>
      List.unmodifiable(_diary[b] ?? [if (memory(b) != null) memory(b)!]);

  String attitude(Bloc b) => switch (trust(b)) {
    >= 75 => 'Sahabat',
    >= 60 => 'Bersahabat',
    >= 40 => 'Netral',
    >= 25 => 'Curiga',
    _ => 'Memusuhi Anda',
  };

  Bloc minister(Portfolio p, Government g) =>
      _appointments[p] ??
      (p.first.influence(g) >= p.second.influence(g) ? p.first : p.second);

  Division vote(PoliticalLife life, Government g, int year, Bloc sponsor) {
    if (!sponsor.party) throw ArgumentError.value(sponsor);
    final supporters = <Bloc>{};
    for (final b in Bloc.parties) {
      if (aligned(b, year) ||
          trust(b) >= BlocLeader.at(b, g, year).temper.threshold ||
          b == sponsor && trust(b) >= 40) {
        supporters.add(b);
      }
    }
    return Division._(seats(g, life.seats), supporters, life.seats);
  }

  String? _roomBlock(
    Move m,
    BlocLeader leader,
    PoliticalLife life,
    Government g,
  ) {
    final b = leader.bloc;
    switch (m) {
      case Move.investigate:
        return file(b) == FileStatus.sealed ? null : 'Berkas sudah diselidiki.';
      case Move.protect:
      case Move.disclose:
        return file(b) == FileStatus.known
            ? null
            : 'Perlu rahasia yang belum dipakai.';
      case Move.petition:
        return b.party ? null : 'Pilih pengusul dari partai atau gerakan.';
      case Move.appoint:
        final p = leader.portfolio;
        if (p == null || g.regime.local) return 'Jabatan tidak tersedia.';
        if (!life.executive) return 'Hanya kepala pemerintahan.';
        if (minister(p, g) == b) return 'Sudah menjabat.';
        if (trust(b) < 55) return 'Perlu kepercayaan 55.';
        return null;
      default:
        return null;
    }
  }

  void _roomAction(_Session e, Government g, Move m, Bloc b) {
    final leader = BlocLeader.at(b, g, e.year);
    final y = e.year;
    switch (m) {
      case Move.investigate:
        _files[b] = FileStatus.known;
      case Move.protect:
        _files[b] = FileStatus.protected;
        _shift(b, 20, y, 'Rahasia dijaga');
      case Move.disclose:
        _files[b] = FileStatus.public;
        _wealth[b] = wealth(leader) ~/ 2;
        _shift(b, -40, y, 'Rahasia dibocorkan kepada pers');
        if (leader.portfolio case final Portfolio p) {
          _shift(p.other(b), 5, y, 'Skandal pesaing di kabinet');
        }
        e.life._boost(Power.press, 8);
        e.life._rep(4);
      case Move.appoint:
        final p = leader.portfolio!;
        final former = minister(p, g);
        _appointments[p] = b;
        _shift(
          former,
          -15,
          y,
          'Dicopot dari kabinet oleh ${e.old.player.name}',
        );
        _shift(b, 10, y, 'Diangkat ke kabinet');
        e.politicalNote(
          '${leader.name} menggantikan ${BlocLeader.at(former, g, y).name} di kementerian ${p.label.toLowerCase()}.',
        );
      case Move.petition:
        final result = vote(e.life, g, y, b);
        final verdict = result.passed ? 'diterima' : 'ditolak';
        _shift(b, result.passed ? 8 : -5, y, 'Petisi $verdict');
        e.life._rep(result.passed ? 5 : -3);
        if (result.passed) e.life._boost(leader.cause, 5);
        _lastVote =
            '$y · ${leader.petition} $verdict. ${result.yes} setuju, ${100 - result.yes} menolak.';
        e.politicalNote(_lastVote!);
      default:
        throw StateError('Keputusan tidak dikenal.');
    }
  }

  void _yearInOffice(_Session e, Government g) {
    if (!e.life.executive || g.regime.local) {
      _appointments.clear();
    } else {
      for (final p in Portfolio.values) {
        if (trust(minister(p, g)) >= 60) e.life._boost(p.power, 1);
      }
    }
    // One independent intervention per cycle. The politician has to finance it.
    if ((e.year - 1900) % 3 != 0) return;
    // Only long-standing positions can lead to a funded campaign. A January
    // event (e.g. breaking a promise) already has its own immediate penalty.
    final candidates = Bloc.values
        .where((b) {
          final previous = e.old.life.network.trust(b);
          return b.present(g) &&
              ((trust(b) < 25 && previous < 25) ||
                  (trust(b) >= 75 && previous >= 75));
        })
        .map((b) => BlocLeader.at(b, g, e.year))
        .where((l) => wealth(l) >= 60);
    if (candidates.isEmpty) return;
    final speaker = candidates.reduce((a, b) => wealth(a) >= wealth(b) ? a : b);
    final friendly = trust(speaker.bloc) >= 75;
    _wealth[speaker.bloc] = wealth(speaker) - 60;
    e.life._rep(friendly ? 3 : -3);
    final event = friendly
        ? 'membela Anda di pers. Reputasi +3'
        : 'mendanai kampanye melawan Anda. Reputasi −3';
    _remember(speaker.bloc, '${e.year} · ${speaker.name} $event.');
    e.politicalNote('${speaker.name} $event.');
  }
}

extension Envoy on BlocLeader {
  int get concessionCost => 4 + 2 * temper.index;
}

extension TreatyConcession on Commonwealth {
  Commonwealth concedeCredit(BlocLeader envoy, String partner) {
    if (life.reputation < envoy.concessionCost) {
      throw StateError('Reputasi tidak cukup.');
    }
    final e = _Session(this);
    e.life._rep(-envoy.concessionCost);
    e.politicalNote(
      'Hak mengumumkan traktat diserahkan kepada ${envoy.name} dari $partner. Reputasi −${envoy.concessionCost}.',
    );
    return e.finish();
  }
}
