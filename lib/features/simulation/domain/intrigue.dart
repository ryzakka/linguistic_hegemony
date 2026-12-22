part of 'commonwealth.dart';

/// A political list uses the player's mandates, never a second pool of seats.
/// Its chair is independent of both the founding board and the government.
class PartyPolitics {
  int? _chair;
  int _congress = 0, _scandalUntil = 0, _nextPlot = 1901;
  String? _lastCongress, _lastMotion, _report;
  Bloc? _broker;
  int? _insider;
  int _deadline = 0;
  bool _betrayal = false;
  Motive _motive = Motive.confidence;
  bool _settled = false;
  int? _endorsed;
  Motive get motive => _motive;
  bool get settled => _settled;
  int? get endorsed => _endorsed;

  int? get chair => _chair;
  int get congress => _congress;
  int get scandalUntil => _scandalUntil;
  String? get lastCongress => _lastCongress;
  String? get lastMotion => _lastMotion;
  String? get report => _report;
  Bloc? get broker => _broker;
  int? get insider => _insider;
  int get deadline => _deadline;
  bool get betrayal => _betrayal;
  bool get plotting => _broker != null;
  bool get founded => _chair != null;
  String get accusation => switch (broker) {
    Bloc.order => 'memalsukan daftar pemilih',
    Bloc.reform => 'membayar redaktur untuk membungkam kritik',
    Bloc.people => 'menggelapkan sumbangan warga',
    Bloc.industry => 'menjual kontrak kepada kerabat',
    Bloc.union => 'menerima uang untuk memecah aksi buruh',
    Bloc.nobility => 'memalsukan surat kepemilikan tanah',
    Bloc.officers => 'menyelewengkan anggaran perbekalan',
    Bloc.court => 'menjual akses audiensi istana',
    Bloc.clergy => 'mengalihkan dana sekolah ke kas politik',
    null => '',
  };

  PartyPolitics();

  void _found(int id, int year) {
    _chair = id;
    _congress = year + 4;
  }

  void _endPlot() {
    _insider = null;
    _broker = null;
    _deadline = 0;
    _betrayal = false;
    _settled = false;
    _motive = Motive.confidence;
  }

  Map<String, dynamic> toJson() => {
    'chair': chair,
    'congress': congress,
    'lastCongress': lastCongress,
    'lastMotion': lastMotion,
    'report': report,
    'broker': broker?.name,
    'insider': insider,
    'deadline': deadline,
    'motive': motive.name,
    'settled': settled,
    'endorsed': endorsed,
    'betrayal': betrayal,
    'scandalUntil': scandalUntil,
    'nextPlot': _nextPlot,
  };

  PartyPolitics.fromJson(Map<String, dynamic> j) {
    _chair = j['chair'];
    _congress = j['congress'];
    _lastCongress = j['lastCongress'];
    _lastMotion = j['lastMotion'];
    _report = j['report'];
    if (j['broker'] != null) _broker = Bloc.values.byName(j['broker']);
    _insider = j['insider'];
    _deadline = j['deadline'];
    _motive = Motive.values.byName(j['motive'] ?? 'confidence');
    _settled = j['settled'] ?? false;
    _endorsed = j['endorsed'];
    _betrayal = j['betrayal'];
    _scandalUntil = j['scandalUntil'];
    _nextPlot = j['nextPlot'];
  }
}

extension Intrigue on Commonwealth {
  PartyPolitics get party => life.party;
  String get partyName =>
      life.movement == Movement.party ? title : 'Partai $title';
  bool get chairsParty => party.chair == life.actor;
  bool get scandal => party.scandalUntil >= year;
  int get campaignEffect =>
      (chairsParty
          ? 4
          : party.founded
          ? -2
          : 0) -
      (scandal ? 6 : 0);
  Citizen get challenger =>
      party.founded && !chairsParty && people[party.chair!].alive
      ? people[party.chair!]
      : endorsedRival ?? rival;

  Citizen? get endorsedRival =>
      partners.where((p) => p.id == party.endorsed).firstOrNull;

  int get endorsementPenalty => endorsedRival == null ? 0 : 10;

  int get congressVotes {
    final electors = partners;
    final loyaltySum = electors.fold<int>(0, (n, p) => n + loyalty(p));
    return (16 +
            grassrootsVotes -
            endorsementPenalty +
            loyaltySum ~/ (4 * electors.length) +
            life.power(Power.party) ~/ 4 +
            life.reputation ~/ 4 +
            (chairsParty ? 6 : 0) +
            (life.ally == null ? 0 : 5) -
            (scandal ? 15 : 0) -
            (challenger.trait == 2 ? 3 : 0))
        .clamp(0, 100);
  }

  bool get allyWillDefect =>
      life.ally != null && loyalty(people[life.ally!]) < 70;
  int get extraordinaryVotes =>
      (congressVotes + (allyWillDefect ? -20 : 15)).clamp(0, 100);

  /// A motion uses mandates, not popularity or the board's informal influence.
  /// An incumbent in scandal can lose a quarter of their own caucus.
  Division confidence(Constituency d) {
    final g = d.government!;
    final n = life.network;
    final own = life.seats;
    final defection = life.executive && scandal ? own ~/ 4 : 0;
    final supporting = Bloc.parties
        .where(
          (b) => n.aligned(b, year) || n.trust(b) >= (life.executive ? 60 : 70),
        )
        .toSet();
    return Division._(n.seats(g, own), supporting, own - defection);
  }

  Move? get counterMove {
    final id = party.insider;
    if (id == null || party.motive == Motive.refusal) return null;
    return party.motive.remedy ?? people[id].constituency.campaign;
  }

  bool get plotBlocked {
    final b = party.broker;
    if (b == null) return false;
    return party.settled ||
        life.network.trust(b) >= 60 ||
        life.network.aligned(b, year) ||
        life.network.file(b) == FileStatus.public ||
        party.motive == Motive.confidence &&
            loyalty(people[party.insider!]) >= 70;
  }

  String? _intrigueBlock(Move m, Constituency d) {
    switch (m) {
      case Move.grant:
      case Move.backChallenger:
      case Move.reconcile:
        if (!party.plotting || counterMove != m || plotBlocked) {
          return 'Tidak ada tuntutan ini.';
        }
        if (m == Move.backChallenger && party.endorsed != null) {
          return 'Sudah menjanjikan dukungan di kongres.';
        }
      case Move.foundParty:
        if (party.founded) return 'Partai sudah berdiri.';
        if (life.ally == null) return 'Teken koalisi dengan seorang pengurus.';
      case Move.conspire:
        if (!party.founded || chairsParty) {
          return 'Hanya penantang ketua partai.';
        }
        if (life.ally == null || life.ally == party.chair) {
          return 'Pilih sekutu selain ketua partai.';
        }
      case Move.reply:
        if (!scandal) return 'Tidak ada skandal aktif.';
      case Move.noConfidence:
        if (d.government == null || !canFormMinistry(d)) {
          return 'Konstitusi tidak mengenal mosi parlementer.';
        }
        if (life.executive) return 'Anda memimpin kabinet.';
        if (life.seats < 25) return 'Perlu mandat sedikitnya 25 kursi.';
        if (life.head == null) {
          return 'Belum ada kepala kabinet yang bisa digugat.';
        }
      default:
        break;
    }
    return null;
  }
}

extension _PartySession on _Session {
  void _congress({bool extraordinary = false}) {
    final c = finish();
    final p = life.party;
    final rival = c.challenger;
    final votes = extraordinary ? c.extraordinaryVotes : c.congressVotes;
    if (extraordinary && c.allyWillDefect) {
      _betray(life.ally!);
      _scandal('Rencana menggulingkan ketua bocor ke pers.');
    }
    final id = votes >= 51 ? life.actor : rival.id;
    p._found(id, year);
    p._endorsed = null;
    final verdict =
        '${people[id].name} memimpin ${c.partyName}. Anda meraih $votes dari 100 suara kongres.';
    p._lastCongress = '$year · $verdict';
    record(id, 'Terpilih sebagai ketua ${c.partyName}.');
    politicalNote(verdict);
  }

  void _betray(int id) {
    life._ally = null;
    record(
      id,
      'Membelot dari koalisi ${people[life.actor].name}.',
      rapport: -15,
    );
    relate(id, life.actor, -12);
    politicalNote(
      '${people[id].name} mengkhianati Anda dan meninggalkan koalisi.',
    );
  }

  void _scandal(String reason) {
    life.party._scandalUntil = year + 2;
    life._rep(-10);
    life.party._report = '$year · $reason Reputasi −10.';
    politicalNote(
      '$reason Reputasi −10. Skandal berlangsung hingga ${year + 2}.',
    );
  }

  void _motion(Constituency d) {
    final c = finish();
    final division = c.confidence(d);
    final defending = life.executive;
    final votes = defending ? 100 - division.yes : division.yes;
    final passed = votes >= 51;
    if (passed) {
      life.network._appointments.clear();
      if (defending) {
        life._office = Office.opposition;
        life._head = c.rival.id;
        life._seats = division.own;
      } else {
        life._office = d.leadership;
        life._head = life.actor;
      }
    }
    if (!defending) life._rep(passed ? 5 : -5);
    final verdict =
        'Mosi tidak percaya ${passed ? "lolos" : "gagal"} dengan $votes suara. ${people[life.head ?? life.actor].name} memimpin kabinet.';
    life.party._lastMotion = '$year · $verdict';
    politicalNote(verdict);
  }

  void _resolveDemand(Move move) {
    final p = life.party;
    if (p.settled ||
        p.motive == Motive.confidence ||
        move != finish().counterMove) {
      return;
    }
    final id = p.insider!;
    p._settled = true;
    record(
      id,
      'Menarik tuduhan setelah ${move.title.toLowerCase()}.',
      rapport: 5,
    );
    life._note(
      year,
      '${people[id].name} menarik tuduhan setelah ${move.title.toLowerCase()}.',
    );
  }

  void _intrigueAction(Move move, Constituency district) {
    switch (move) {
      case Move.grant:
      case Move.backChallenger:
      case Move.reconcile:
        final id = life.party.insider!;
        if (move == Move.reconcile) {
          life._rep(-6);
          relate(id, life.actor, 15);
          politicalNote(
            '${people[life.actor].name} meminta maaf kepada ${people[id].name}.',
          );
        } else {
          final bid = move == Move.backChallenger;
          if (bid) life.party._endorsed = id;
          people[id] = people[id].update(
            following: min(4, people[id].following + (bid ? 2 : 1)),
          );
        }
        _resolveDemand(move);
      case Move.foundParty:
        life.party._found(life.actor, year);
        life._boost(Power.party, 10);
        record(
          life.ally!,
          'Mendirikan ${finish().partyName} bersama ${people[life.actor].name}.',
          rapport: 5,
        );
        politicalNote(
          '${finish().partyName} berdiri. Kongres berikutnya ${year + 4}.',
        );
      case Move.conspire:
        _congress(extraordinary: true);
      case Move.reply:
        life.party._scandalUntil = 0;
        life._rep(4);
        life.party._report = '$year · Hak jawab diterbitkan. Reputasi +4.';
        politicalNote('Hak jawab diterbitkan. Reputasi +4.');
      case Move.noConfidence:
        _motion(district);
      default:
        throw ArgumentError.value(move);
    }
  }

  void _partyYear(Constituency d) {
    final p = life.party;
    final g = d.government;
    if (p.endorsed != null && !board.contains(p.endorsed)) p._endorsed = null;
    if (p.plotting && year >= p.deadline) {
      final b = p.broker!;
      final id = p.insider!;
      final c = finish();
      if (g == null ||
          !b.present(g) ||
          !people[id].alive ||
          !board.contains(id) ||
          BlocLeader.at(b, g, year).until == year + 19 ||
          c.plotBlocked) {
        p._report =
            '$year · Persekongkolan gagal. Penggalangan dukungan terhenti.';
        life._note(year, 'Rencana lawan gagal.');
      } else {
        if (p.betrayal && life.ally == id) _betray(id);
        _scandal(
          '${people[id].name} dan ${BlocLeader.at(b, g, year).name} menuduh Anda ${p.accusation}.',
        );
        life.network._shift(b, -10, year, 'Menyerang Anda di pers');
        relate(id, life.actor, -8);
        if (life.executive && canHoldVote(d) && !d.due(year)) _motion(d);
      }
      p._endPlot();
    }
    if (p.founded && (year >= p.congress || !people[p.chair!].alive)) {
      _congress();
    }
  }

  bool canHoldVote(Constituency d) =>
      life.office != Office.emergency && finish().canFormMinistry(d);

  void _plotYear(Government g) {
    final p = life.party;
    if (p.plotting || year < p._nextPlot || finish().scandal) return;
    final c = finish();
    final n = life.network;
    final candidates = Bloc.values
        .where(
          (b) =>
              b.present(g) &&
              n.trust(b) < 55 &&
              !n.aligned(b, year) &&
              n.file(b) != FileStatus.public &&
              BlocLeader.at(b, g, year).until > year &&
              (n.trust(b) < 25 || life.governs || p.founded),
        )
        .toList();
    if (candidates.isEmpty) return;
    int pressure(Bloc b) => b.influence(g) - 2 * n.trust(b);
    final organizer = candidates.reduce(
      (a, b) => pressure(a) >= pressure(b) ? a : b,
    );
    final betrayal = c.allyWillDefect;
    final susceptible = c.partners.where((member) => c.loyalty(member) < 70);
    if (susceptible.isEmpty) return;
    // Ambition and personal affinity make some insiders easier to recruit.
    int bid(Citizen member) =>
        member.skill(Discipline.politics.index) +
        (member.trait == 2 ? 15 : 0) +
        3 * member.following +
        (member.constituency.campaign == organizer.campaign ? 10 : 0) -
        c.loyalty(member);
    final insider = betrayal
        ? people[life.ally!]
        : susceptible.reduce((a, b) => bid(a) >= bid(b) ? a : b);
    // A neutral patron needs a credible opening, not just a party to attack.
    if (!betrayal &&
        !life.governs &&
        n.trust(organizer) >= 40 &&
        insider.trait != 2 &&
        insider.following == 0 &&
        c.loyalty(insider) >= 55 &&
        !g.due(year + 1)) {
      return;
    }
    p._motive = c.motiveOf(insider);
    if (p._motive == Motive.leadership &&
        (!c.chairsParty || p.endorsed != null)) {
      p._motive = Motive.principle;
    }
    p._broker = organizer;
    p._insider = insider.id;
    p._deadline = year + 1;
    p._betrayal = betrayal;
    // Neutral contacts wait for a new opening. Hostile groups move sooner.
    p._nextPlot =
        year + (n.trust(organizer) < 25 ? 4 : 5 + (insider.trait == 5 ? 1 : 0));
    final note =
        '${p.motive.label} • ${insider.name} bertemu diam-diam dengan ${BlocLeader.at(organizer, g, year).name}. Tanggapi sebelum Januari ${year + 1}.';
    p._report = '$year · $note';
    life._note(year, note);
  }
}
