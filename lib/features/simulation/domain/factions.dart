part of 'commonwealth.dart';

/// The first three blocs compete for the mandates outside the player's list.
/// Estates exert pressure but cannot also claim parliamentary seats.
enum Bloc {
  reform(
    'Partai Pembaruan',
    'Ketua partai',
    'Membuka parlemen bagi pemilih baru',
    Move.print,
    Move.franchise,
  ),
  order(
    'Partai Ketertiban',
    'Ketua partai',
    'Menguasai kabinet dengan dukungan perwira',
    Move.military,
    Move.mobilize,
  ),
  people(
    'Partai Rakyat',
    'Ketua partai',
    'Menghimpun suara pekerja dan petani',
    Move.organize,
    Move.labor,
  ),
  nobility(
    'Bangsawan',
    'Kepala keluarga',
    'Mempertahankan hak tanah dan warisan',
    Move.festival,
    Move.relief,
  ),
  industry(
    'Industrialis',
    'Pemilik pabrik',
    'Memenangkan kontrak pembangunan',
    Move.enterprise,
    Move.works,
  ),
  union(
    'Serikat buruh',
    'Sekretaris serikat',
    'Memperoleh perlindungan bagi buruh',
    Move.organize,
    Move.labor,
  ),
  officers(
    'Korps perwira',
    'Jenderal',
    'Memimpin pasukan yang siap dikerahkan',
    Move.military,
    Move.mobilize,
  ),
  clergy(
    'Pemuka agama',
    'Pemimpin umat',
    'Mendirikan sekolah bagi komunitasnya',
    Move.assembly,
    Move.schools,
  ),
  court(
    'Elite kerajaan',
    'Penasihat takhta',
    'Menjaga wibawa dinasti dan hak istana',
    Move.festival,
    Move.relief,
  );

  const Bloc(this.label, this.rank, this.ambition, this.campaign, this.policy);
  final String label, rank, ambition;
  final Move campaign, policy;
  static const parties = [reform, order, people];
  bool get party => parties.contains(this);
  bool present(Government g) => this != court || g.sovereign != null;

  String nameIn(Government g) {
    if (this == nobility && g.sovereign == null) return 'Elite pemilik tanah';
    if (party && g.regime.appointed) {
      return label.replaceFirst('Partai', 'Gerakan');
    }
    return label;
  }

  int influence(Government g) {
    final industryBase = g.base.economy == Economy.industry;
    final palace = g.regime.palace;
    final value = switch (this) {
      reform => 18 + g.access ~/ 2 + g.output ~/ 5,
      order => 20 + g.strength ~/ 3 + (palace ? 20 : 0) + g.legitimacy ~/ 6,
      people => 15 + g.access ~/ 3 + g.levy * 5 + g.fatigue ~/ 3,
      nobility =>
        75 - g.access ~/ 2 + (g.base.economy == Economy.farm ? 15 : 0),
      industry => g.output ~/ 2 + (industryBase ? 35 : 18),
      union => g.output ~/ 3 + g.access ~/ 4 + (industryBase ? 28 : 10),
      officers =>
        15 + g.strength ~/ 2 + (g.mobilized ? 25 : 0) + (palace ? 15 : 0),
      clergy => 60 - g.access ~/ 4 + (g.regime.appointed ? 15 : 0),
      court => g.sovereign == null ? 0 : (palace ? 60 : 30) + g.legitimacy ~/ 3,
    };
    return value.clamp(0, 100);
  }

  /// Policies have supporters and opponents, including outside elections.
  int reaction(Move m) {
    if (m == policy) return 14;
    if (m == campaign) return 8;
    return switch (m) {
      Move.constitution || Move.franchise => switch (this) {
        reform || people || union => 12,
        nobility || order || court => -18,
        _ => 0,
      },
      Move.labor =>
        this == industry
            ? -18
            : this == nobility
            ? -9
            : 0,
      Move.enterprise || Move.works => this == union ? -6 : 0,
      Move.levy =>
        this == industry || this == nobility
            ? -14
            : this == people
            ? -6
            : 0,
      Move.relief => this == industry ? 9 : 0,
      Move.mobilize || Move.takeover || Move.military => switch (this) {
        officers || order => 12,
        reform || union || people => m == Move.military ? -4 : -14,
        court => m == Move.takeover ? -25 : 5,
        _ => 0,
      },
      Move.standDown =>
        this == officers || this == order
            ? -12
            : this == union
            ? 12
            : 0,
      Move.liberty || Move.print => switch (this) {
        reform => 12,
        officers || court || order => -8,
        _ => 0,
      },
      Move.organize => this == industry || this == nobility ? -6 : 0,
      Move.teach => this == clergy || this == reform ? 7 : 0,
      Move.autonomy =>
        this == people
            ? 12
            : this == order
            ? -12
            : 0,
      _ => 0,
    };
  }
}

int _countryCode(String id) => id.codeUnits.fold(0, (v, c) => v * 31 + c);

enum Temper {
  patient('Diplomatis', 50, 12),
  proud('Berwibawa', 55, 16),
  hard('Garis keras', 60, 20);

  const Temper(this.label, this.threshold, this.penalty);
  final String label;
  final int threshold, penalty;
}

/// Fictional leaders serve staggered terms. IDs and names stay stable on reload.
class BlocLeader {
  final Bloc bloc;
  final String name;
  final Temper temper;
  final int born, until, portraitSet;
  const BlocLeader._(
    this.bloc,
    this.name,
    this.temper,
    this.born,
    this.until,
    this.portraitSet,
  );

  factory BlocLeader.at(Bloc b, Government g, int year) {
    final seed = _countryCode(g.id);
    final offset = (seed + b.index * 7) % 17;
    final term = (year - 1900 + offset) ~/ 20;
    final since = 1900 + term * 20 - offset;
    final names = switch (g.id) {
      'IDN' || 'ACE' || 'MYS' || 'BRN' =>
        'Wirakusuma Hardjono Iskandar Suradipa Tanuwijaya Santosa Prawira Hidayat Adiningrat',
      'RUS' || 'POL' || 'FIN' || 'BGR' || 'SRB' =>
        'Volkov Sokolov Belov Orlov Petrov Markov Lebedev Morozov Kuznetsov',
      'DEU' || 'AUT' || 'CHE' || 'BNL' =>
        'Keller Weiss Hartmann Vogel Bauer Schneider Hofmann Ritter Berger',
      'FRA' ||
      'BEL' ||
      'LUX' => 'Morel Girard Lefèvre Garnier Dumont Petit Lambert Roux Laurent',
      'CHN' || 'TWN' => 'Lin Chen Liang Xu Zhou Luo Wu Guo Deng',
      'JPN' => 'Ishida Kato Sato Arai Ito Takeda Inoue Mori Tanaka',
      'IND' ||
      'NPL' ||
      'LKA' => 'Das Singh Patel Roy Bose Sharma Mehta Rao Sen',
      'TUR' ||
      'IRN' ||
      'EGY' ||
      'MAR' => 'Farid Hassan Hamdi Hakim Amin Nuri Rashid Karim Mansur',
      'ESP' ||
      'PRT' ||
      'MEX' ||
      'CHL' ||
      'ARG' ||
      'BRA' => 'Torres Ramos Silva Cruz Santos Costa Vega Flores Castro',
      'ETH' ||
      'ERI' ||
      'SOM' ||
      'KEN' ||
      'UGA' ||
      'ZAN' ||
      'TZA' => 'Abdi Hussein Ali Musa Issa Omar Hassan Farah Juma',
      'LBR' ||
      'GHA' ||
      'ASH' ||
      'NGA' ||
      'SOK' ||
      'SEN' ||
      'GIN' ||
      'SLE' => 'Mensah Kamara Musa Diallo Adeyemi Sani Nwosu Bello Cissé',
      'KOR' => 'Kim Park Choi Han Cho Kang Yoon Lee Lim',
      'THA' || 'VNM' || 'MMR' => 'Min Linh Kiet An Somchai Noi Htin Lwin Quang',
      _ => 'Bennett Ward Morgan Price Ellis Mason Clarke Fletcher Bell',
    };
    final family = names.split(' ')[(seed + b.index + term * 4) % 9];
    final letter = String.fromCharCode(
      65 + (seed + b.index * 11 + term * 5) % 26,
    );
    // Each faction has two sitters. Keep a face for the full term, including
    // after a reload, and rotate on succession without changing saved data.
    const easternStart = {
      'IDN',
      'ACE',
      'MYS',
      'BRN',
      'CHN',
      'TWN',
      'KOR',
      'JPN',
      'IND',
      'NPL',
      'BTN',
      'LKA',
      'THA',
      'VNM',
      'MMR',
      'PHL',
      'KHM',
      'LAO',
      'SGP',
    };
    return BlocLeader._(
      b,
      '$letter. $family',
      Temper.values[(seed + b.index + term) % 3],
      since - 32 - (seed + b.index * 3 + term) % 14,
      since + 19,
      (term + (easternStart.contains(g.id) ? 1 : 0)) % 2,
    );
  }

  ({String title, int value, int target}) goal(
    Government g,
    PoliticalLife life,
  ) {
    final extra = temper.index * 5;
    final (title, value, target) = switch (bloc) {
      Bloc.reform => ('Partisipasi', g.access, 65 + extra),
      Bloc.order => ('Legitimasi kabinet', g.legitimacy, 70 + extra),
      Bloc.people => ('Pengaruh politik', life.power(Power.party), 60 + extra),
      Bloc.nobility => (
        'Pengaruh budaya',
        life.power(Power.culture),
        55 + extra,
      ),
      Bloc.industry => ('Produksi', g.output, 80 + extra),
      Bloc.union => (
        'Dukungan kebijakan buruh',
        life._laws.contains(Move.labor) ? 100 : life.power(Power.party),
        70 + extra,
      ),
      Bloc.officers => ('Kesiapan', g.strength, 75 + extra),
      Bloc.clergy => ('Pendidikan', life.power(Power.schools), 60 + extra),
      Bloc.court => ('Legitimasi takhta', g.legitimacy, 75 + extra),
    };
    return (title: title, value: value, target: target);
  }
}

/// Saved per campaign. Only _Session mutates a copy of this network.
class FactionNetwork {
  final Map<Bloc, FileStatus> _files = {};
  final Map<Bloc, int> _wealth = {};
  final Map<Bloc, List<String>> _diary = {};
  final Map<Portfolio, Bloc> _appointments = {};
  String? _lastVote;
  String? get lastVote => _lastVote;

  void _remember(Bloc b, String line) {
    _diary[b] = [line, ...diary(b)].take(5).toList();
    _memories[b] = line;
  }

  final Map<Bloc, int> _trust = {}, _until = {}, _weights = {};
  final Map<Bloc, String> _memories = {};
  final Map<Bloc, int> _milestones = {};
  int? milestone(Bloc b) => _milestones[b];
  Bloc? _invitation;
  Bloc? get invitation => _invitation;
  Bloc? _patron;
  Move? _demand;
  int _deadline = 0;
  Bloc? get patron => _patron;
  Move? get demand => _demand;
  int get deadline => _deadline;
  int trust(Bloc b) => _trust[b] ?? 45;
  String? memory(Bloc b) => _memories[b];
  int until(Bloc b) => _until[b] ?? 0;
  bool aligned(Bloc b, int year) => until(b) >= year && trust(b) >= 45;
  Bloc? partner(int year) =>
      Bloc.parties.where((b) => aligned(b, year)).firstOrNull;

  Move request(Bloc b, PoliticalLife life, Government g, int year) {
    if (_patron == b) return _demand!;
    final m = b.policy;
    if (life.executive &&
        !life._laws.contains(m) &&
        (m.order == null || g.restriction(m.order!) == null) &&
        (m != Move.mobilize || life.power(Power.army) >= 40)) {
      return m;
    }
    final leader = BlocLeader.at(b, g, year);
    return leader.temper == Temper.patient
        ? switch (b) {
            Bloc.reform || Bloc.clergy => Move.teach,
            Bloc.nobility || Bloc.court => Move.assembly,
            Bloc.people || Bloc.union => Move.print,
            _ => b.campaign,
          }
        : b.campaign;
  }

  int bonus(Government g, int year) {
    var total = 0;
    for (final b in Bloc.values.where((b) => b.present(g))) {
      final reach = 1 + b.influence(g) ~/ 20;
      if (aligned(b, year)) total += reach;
      if (trust(b) < 25) total -= reach;
    }
    return total.clamp(-12, 12);
  }

  int leverage(Bloc b, int year) => aligned(b, year)
      ? 8
      : trust(b) < 25
      ? -8
      : 0;

  void _poll(Government g, int year) {
    for (final b in Bloc.parties) {
      final cycle = (_countryCode(g.id) + year * 7 + b.index * 11) % 23;
      _weights[b] = b.influence(g) + cycle;
    }
  }

  // Largest remainders keep the whole chamber at exactly 100.
  Map<Bloc, int> seats(Government g, int own) {
    final pool = 100 - own;
    final weights = {
      for (final b in Bloc.parties) b: _weights[b] ?? b.influence(g),
    };
    final total = weights.values.reduce((a, b) => a + b);
    final result = {
      for (final b in Bloc.parties) b: pool * weights[b]! ~/ total,
    };
    final order = [...Bloc.parties]
      ..sort((a, b) {
        final r = (pool * weights[b]! % total).compareTo(
          pool * weights[a]! % total,
        );
        return r == 0 ? a.index.compareTo(b.index) : r;
      });
    for (final b in order.take(pool - result.values.reduce((a, b) => a + b))) {
      result[b] = result[b]! + 1;
    }
    return result;
  }

  void _shift(Bloc b, int delta, int year, String reason) {
    final before = trust(b);
    _trust[b] = (before + delta).clamp(0, 100);
    final change = trust(b) - before;
    _remember(b, '$year · $reason (${change >= 0 ? "+" : ""}$change)');
    if (trust(b) < 45) _until.remove(b);
  }

  String? _block(
    Move m,
    int? target,
    Government? g,
    int year,
    PoliticalLife life,
  ) {
    if (g == null ||
        target == null ||
        target < 0 ||
        target >= Bloc.values.length) {
      return 'Pilih pemimpin faksi.';
    }
    final b = Bloc.values[target];
    if (!b.present(g)) return 'Faksi tidak aktif.';
    if (m == Move.visitBloc) {
      return trust(b) >= 100 ? 'Kepercayaan sudah penuh.' : null;
    }
    if (m != Move.contract) {
      return _roomBlock(m, BlocLeader.at(b, g, year), life, g);
    }
    if (_patron != null) return 'Selesaikan janji yang sedang berjalan.';
    if (aligned(b, year)) return 'Masih mendukung hingga ${until(b)}.';
    if (b.party && partner(year) != null) {
      return 'Hanya satu mitra partai dalam satu waktu.';
    }
    final leader = BlocLeader.at(b, g, year);
    if (leader.until < year + 2) {
      return 'Pemimpin akan berganti sebelum tenggat.';
    }
    if (_invitation != b && trust(b) < leader.temper.threshold) {
      return 'Perlu kepercayaan ${leader.temper.threshold}. Temui pemimpin.';
    }
    return null;
  }

  void _act(_Session e, Government g, Move m, int? target) {
    final year = e.year;
    if (m.isFaction) {
      final b = Bloc.values[target!];
      if (m == Move.visitBloc) {
        _shift(b, 15, year, 'Pertemuan pribadi');
      } else if (m == Move.contract) {
        _demand = request(b, e.life, g, year);
        _patron = b;
        _invitation = null;
        _deadline = year + 2;
        _remember(b, '$year · Menanti ${_demand!.title} hingga $_deadline');
      } else {
        _roomAction(e, g, m, b);
      }
      return;
    }
    for (final b in Bloc.values.where((b) => b.present(g))) {
      final delta = b.reaction(m);
      final ally = aligned(b, year);
      if (delta != 0) _shift(b, delta, year, m.title);
      if (ally && !aligned(b, year)) {
        e.politicalNote('${b.nameIn(g)} menarik dukungan.');
      }
    }
    if (m == _demand && _patron != null) {
      final b = _patron!;
      _shift(b, max(12, 45 - trust(b)), year, 'Janji ditepati');
      _until[b] = min(year + 4, BlocLeader.at(b, g, year).until);
      e.life._rep(5);
      e.politicalNote(
        '${b.nameIn(g)} mendukung Anda hingga ${until(b)}. Reputasi +5.',
      );
      _clearPromise();
    }
  }

  void _clearPromise() {
    _patron = null;
    _demand = null;
    _deadline = 0;
  }

  void _inherit(int year, String predecessor) {
    _invitation = null;
    // An heir without a ministry can still champion the same constituency.
    if (_patron case final Bloc patron) {
      if (_demand == patron.policy) _demand = patron.campaign;
      _deadline = max(year + 1, _deadline);
      _remember(
        patron,
        '$year · Janji $predecessor diteruskan • ${_demand!.title}.',
      );
    }
    _until.clear();
    _milestones.clear();
    _appointments.clear();
    for (final b in Bloc.values) {
      _trust[b] = 45 + (trust(b) - 45) ~/ 2;
    }
  }

  bool _courtAbsent(Government g) =>
      !Bloc.court.present(g) &&
      (_patron == Bloc.court ||
          _invitation == Bloc.court ||
          _until.containsKey(Bloc.court));

  void _closeCourt(_Session e) {
    if (_invitation == Bloc.court) _invitation = null;
    _until.remove(Bloc.court);
    if (_patron == Bloc.court) {
      _clearPromise();
      e.politicalNote(
        'Takhta dihapus. Janji kepada elite kerajaan dibatalkan.',
      );
    }
  }

  void _advance(_Session e, Government g) {
    final y = e.year;
    _invitation = null;
    if (g.due(y)) _poll(g, y);
    for (final b in Bloc.values) {
      if (!b.present(g)) continue;
      final leader = BlocLeader.at(b, g, y);
      if (leader.until == y + 19) {
        _milestones.remove(b);
        _files.remove(b);
        _wealth.remove(b);
        _diary.remove(b);
        _appointments.removeWhere((_, minister) => minister == b);
        final wasAlly = aligned(b, y - 1);
        _until.remove(b);
        _trust[b] = 45 + (trust(b) - 45) ~/ 2;
        _memories[b] = '$y · ${leader.name} mengambil alih kepemimpinan.';
        if (wasAlly) {
          e.politicalNote(
            '${leader.name} memimpin ${b.nameIn(g)}. Rundingkan kembali dukungan.',
          );
        }
      } else if (until(b) == y - 1) {
        e.politicalNote('Dukungan ${b.nameIn(g)} berakhir.');
      }
      final goal = leader.goal(g, e.life);
      if (aligned(b, y) &&
          !_milestones.containsKey(b) &&
          goal.value >= goal.target) {
        _milestones[b] = y;
        _until[b] = min(leader.until, until(b) + 2);
        _shift(b, 8, y, 'Ambisi tercapai');
        e.politicalNote(
          '${leader.name} mencapai ambisi ${goal.title}. Dukungan bertahan hingga ${until(b)}.',
        );
      }
      if (_patron == b && y > _deadline) {
        _shift(b, -leader.temper.penalty - 20, y, 'Janji dilanggar');
        e.life._rep(-10);
        e.politicalNote(
          '${leader.name} mengecam janji yang dilanggar. Reputasi −10.',
        );
        _clearPromise();
      }
    }
  }

  void _invite(_Session e, Government g) {
    final y = e.year;
    if (_patron != null ||
        g.due(y) ||
        (g.term > 2 && g.offer(y)) ||
        (g.term > 3 && g.nextSession(y) - y != 1)) {
      return;
    }
    final choices = Bloc.values
        .where(
          (b) =>
              b.present(g) &&
              !aligned(b, y) &&
              trust(b) >= 30 &&
              (!b.party || partner(y) == null) &&
              BlocLeader.at(b, g, y).until >= y + 2,
        )
        .toList();
    if (choices.isEmpty) return;
    // Rotate attention between leaders. Influence and dissatisfaction
    // determine who can outbid the others for an audience.
    int bid(Bloc b) =>
        b.influence(g) -
        trust(b) +
        (y * 13 + b.index * 29 + _countryCode(g.id)) % 73;
    final b = choices.reduce((a, b) => bid(a) > bid(b) ? a : b);
    _invitation = b;
    final leader = BlocLeader.at(b, g, y);
    e.politicalNote(
      '${leader.name} meminta perundingan untuk ${b.nameIn(g)}. Tawaran berlaku tahun ini.',
    );
  }

  Map<String, dynamic> toJson() => {
    'files': {for (final e in _files.entries) e.key.name: e.value.name},
    'wealth': {for (final e in _wealth.entries) e.key.name: e.value},
    'diary': {
      for (final e in _diary.entries) e.key.name: [...e.value],
    },
    'appointments': {
      for (final e in _appointments.entries) e.key.name: e.value.name,
    },
    'lastVote': _lastVote,
    'invitation': _invitation?.name,
    'milestones': {for (final x in _milestones.entries) x.key.name: x.value},
    'trust': {for (final x in _trust.entries) x.key.name: x.value},
    'until': {for (final x in _until.entries) x.key.name: x.value},
    'weights': {for (final x in _weights.entries) x.key.name: x.value},
    'memories': {for (final x in _memories.entries) x.key.name: x.value},
    'patron': _patron?.name,
    'demand': _demand?.name,
    'deadline': deadline,
  };
  FactionNetwork();
  FactionNetwork.fromJson(Map<String, dynamic>? j) {
    if (j == null) return;
    void read<T>(String key, Map<Bloc, T> dest) {
      for (final e in (j[key] as Map).entries) {
        dest[Bloc.values.byName(e.key)] = e.value as T;
      }
    }

    _lastVote = j['lastVote'];
    if (j['wealth'] != null) read('wealth', _wealth);
    for (final e in (j['files'] as Map? ?? {}).entries) {
      _files[Bloc.values.byName(e.key)] = FileStatus.values.byName(e.value);
    }
    for (final e in (j['diary'] as Map? ?? {}).entries) {
      _diary[Bloc.values.byName(e.key)] = List<String>.from(e.value);
    }
    for (final e in (j['appointments'] as Map? ?? {}).entries) {
      _appointments[Portfolio.values.byName(e.key)] = Bloc.values.byName(
        e.value,
      );
    }
    if (j['milestones'] != null) read('milestones', _milestones);
    read('trust', _trust);
    read('until', _until);
    read('weights', _weights);
    read('memories', _memories);
    if (j['invitation'] != null) {
      _invitation = Bloc.values.byName(j['invitation']);
    }
    if (j['patron'] != null) {
      _patron = Bloc.values.byName(j['patron']);
      _demand = Move.values.byName(j['demand']);
      _deadline = j['deadline'];
    }
  }
}

extension BlocPolitics on Commonwealth {
  int popularSupport(Constituency d) =>
      d.government == null ? 0 : life.network.bonus(d.government!, year);
  int partySeats(Constituency d) {
    final partner = life.network.partner(year);
    if (d.government == null || partner == null || life.seats == 0) return 0;
    return life.network.seats(d.government!, life.seats)[partner]!;
  }

  int supportFor(Constituency d) => min(100, billSupport + partySeats(d));
  bool canFormMinistry(Constituency d) =>
      d.regime == Regime.crown ||
      d.regime == Regime.parliamentary ||
      d.regime == Regime.autonomous;
  bool minorityLost(Constituency d) =>
      canFormMinistry(d) &&
      life.executive &&
      life.office != Office.emergency &&
      life.seats + partySeats(d) < 51;
}

/// One contest for the public agenda every three years. International
/// simulations use the same economic conditions, without personal loyalties.
class DomesticPressure {
  final String message;
  final int output, legitimacy, readiness, tension;
  const DomesticPressure(
    this.message, {
    this.output = 0,
    this.legitimacy = 0,
    this.readiness = 0,
    this.tension = 0,
  });

  static DomesticPressure? resolve(
    Government g,
    int year,
    int unrest, {
    FactionNetwork? contacts,
  }) {
    if ((year + _countryCode(g.id)) % 3 != 0) return null;
    final candidates = <Bloc, int>{};
    for (final b in Bloc.values.where((b) => b.present(g))) {
      final trust = contacts?.trust(b) ?? 45;
      final grievances = switch (b) {
        Bloc.union => g.levy >= 3 || g.fatigue >= 35,
        Bloc.industry => g.cash < 0 || g.levy >= 3,
        Bloc.clergy => unrest >= 45,
        Bloc.court => g.legitimacy < 40,
        Bloc.nobility => g.access > 70,
        Bloc.officers => g.fatigue > 45 || g.strength < 30,
        Bloc.people => g.output < 25,
        Bloc.order => unrest >= 55,
        Bloc.reform => g.access < 25,
      };
      if ((grievances && trust < 60) ||
          trust < 25 ||
          (contacts?.aligned(b, year) ?? false)) {
        candidates[b] =
            b.influence(g) +
            BlocLeader.at(b, g, year).temper.index * 5 +
            (trust < 25 ? 65 : 0) +
            (contacts?.aligned(b, year) == true ? 30 : 0);
      }
    }
    if (candidates.isEmpty) return null;
    final b = candidates.keys.reduce(
      (x, y) => candidates[x]! >= candidates[y]! ? x : y,
    );
    final speaker = BlocLeader.at(b, g, year);
    final who = '${speaker.name} · ${b.nameIn(g)}';
    if (contacts?.aligned(b, year) == true) {
      return switch (b) {
        Bloc.industry || Bloc.union => DomesticPressure(
          '$who menyepakati kontrak kerja. Produksi +4.',
          output: 4,
        ),
        Bloc.officers => DomesticPressure(
          '$who melatih cadangan. Kesiapan +5.',
          readiness: 5,
        ),
        Bloc.clergy || Bloc.nobility => DomesticPressure(
          '$who menengahi sengketa. Ketegangan −5.',
          tension: -5,
        ),
        _ => DomesticPressure(
          '$who membela pemerintah. Legitimasi +4.',
          legitimacy: 4,
        ),
      };
    }
    return switch (b) {
      Bloc.union => DomesticPressure(
        '$who menyerukan mogok. Produksi −5.',
        output: -5,
      ),
      Bloc.industry => DomesticPressure(
        '$who menunda investasi. Produksi −4.',
        output: -4,
      ),
      Bloc.officers => DomesticPressure(
        '$who menahan pasukan. Kesiapan −6.',
        readiness: -6,
      ),
      Bloc.nobility => DomesticPressure(
        '$who menentang reformasi tanah. Ketegangan +4.',
        tension: 4,
      ),
      Bloc.clergy => DomesticPressure(
        '$who menghimpun protes umat. Ketegangan +4.',
        tension: 4,
      ),
      Bloc.court => DomesticPressure(
        '$who mempertanyakan kesetiaan kabinet. Legitimasi −6.',
        legitimacy: -6,
      ),
      _ => DomesticPressure(
        '$who menggalang oposisi. Legitimasi −3.',
        legitimacy: -3,
      ),
    };
  }
}
