part of 'commonwealth.dart';

enum Power {
  economy('Ekonomi'),
  party('Politik'),
  army('Militer'),
  press('Pers'),
  schools('Pendidikan'),
  culture('Bahasa dan budaya'),
  faith('Agama dan ideologi'),
  network('Relasi');

  const Power(this.label);
  final String label;
}

enum Origin {
  workers('Keluarga pekerja', 320, Power.party),
  merchants('Keluarga pedagang', 620, Power.economy),
  teachers('Keluarga guru', 420, Power.schools),
  officers('Keluarga perwira', 480, Power.army),
  clerics('Keluarga pemuka agama', 380, Power.faith);

  const Origin(this.label, this.capital, this.power);
  final String label;
  final int capital;
  final Power power;
}

enum Creed {
  reform('Reformis', Power.schools),
  socialist('Sosialis', Power.party),
  national('Nasionalis', Power.culture),
  liberal('Liberal', Power.press),
  conservative('Konservatif', Power.faith),
  order('Sentralis', Power.army);

  const Creed(this.label, this.power);
  final String label;
  final Power power;
}

enum Movement {
  association('Perkumpulan bahasa', Power.culture),
  party('Partai politik', Power.party),
  academy('Perkumpulan pelajar', Power.schools),
  company('Perusahaan', Power.economy),
  union('Serikat buruh', Power.network),
  congregation('Organisasi keagamaan', Power.faith),
  media('Surat kabar', Power.press),
  independence('Gerakan kemerdekaan', Power.army);

  const Movement(this.label, this.power);
  final String label;
  final Power power;
}

enum Ambition {
  nation('Pendiri bangsa', 'Pimpin republik setelah referendum.'),
  dynasty('Dinasti abadi', 'Mainkan tiga generasi dan capai reputasi 60.'),
  industry('Industrialis', 'Kumpulkan 2.000 koin dan pengaruh ekonomi 75.'),
  culture(
    'Arsitek peradaban',
    'Raih pengaruh budaya 70 dan 8 traktat, atau capai dominasi bahasa dunia.',
  ),
  world('Pemimpin dunia', 'Pimpin negara dengan 12 traktat dan 65 kursi.'),
  reform('Reformis', 'Sahkan tiga reformasi pemerintahan berbeda.'),
  shadow(
    'Penguasa bayangan',
    'Raih pengaruh pers dan relasi 75 tanpa jabatan pemerintahan.',
  ),
  revolution('Revolusioner', 'Ambil alih pemerintahan lewat mosi luar biasa.');

  const Ambition(this.label, this.goal);
  final String label, goal;
}

enum Office {
  citizen('Warga'),
  opposition('Oposisi'),
  deputy('Anggota dewan'),
  minister('Menteri'),
  president('Presiden'),
  premier('Perdana Menteri'),
  chancellor('Kepala kabinet'),
  chief('Menteri utama'),
  director('Anggota Dewan Federal'),
  speaker('Ketua dewan'),
  regional('Perdana Menteri daerah'),
  emergency('Pemimpin darurat');

  const Office(this.label);
  final String label;
}

enum Move {
  marryTrade(
    'Menikah dengan keluarga pedagang',
    80,
    null,
    'Industrialis +15, serikat buruh −10. Pasangan mendukung usaha keluarga.',
  ),
  marryLabor(
    'Menikah dengan keluarga pekerja',
    40,
    null,
    'Serikat buruh +15, industrialis −10. Pasangan menggalang dukungan warga.',
  ),
  deferMarriage(
    'Tunda pernikahan',
    0,
    null,
    'Hentikan pernikahan otomatis. Anda tetap bisa memilih pasangan kelak.',
  ),
  backChallenger(
    'Dukung pencalonannya',
    25,
    null,
    'Basis pendukungnya naik 2 tingkat. Anda kehilangan 10 suara pada kongres berikutnya jika ia masih di pengurus.',
  ),
  grant(
    'Danai perkumpulannya',
    110,
    null,
    'Ia menarik tuduhan dan mendapat 1 tingkat basis pendukung.',
  ),
  reconcile(
    'Minta maaf di depan umum',
    0,
    null,
    'Reputasi −6. Hubungan pribadi +15. Ia menarik tuduhan.',
  ),
  foundParty(
    'Dirikan partai',
    100,
    null,
    'Bersama sekutu pengurus, bentuk partai dan pimpin hingga kongres. Pengaruh politik +10.',
  ),
  conspire(
    'Gelar kongres luar biasa',
    65,
    null,
    'Perlu 51 suara. Sekutu dengan loyalitas 70 memberi 15 suara tambahan. Di bawah 70, sekutu membelot, suara −20 dan skandal pecah.',
  ),
  reply(
    'Terbitkan hak jawab',
    60,
    null,
    'Akhiri skandal dan pulihkan 4 reputasi.',
  ),
  noConfidence(
    'Ajukan mosi tidak percaya',
    80,
    null,
    'Raih 51 suara untuk mengganti kabinet dan memimpin pemerintahan. Reputasi +5 jika lolos, −5 jika gagal.',
  ),

  investigate(
    'Selidiki rahasia',
    45,
    null,
    'Buka berkas pribadi pemimpin ini tanpa mengubah kepercayaan.',
  ),
  protect('Jaga rahasia', 0, null, 'Kepercayaan +20. Berkas ditutup permanen.'),
  disclose(
    'Bocorkan ke pers',
    0,
    null,
    'Pers +8, reputasi +4. Kepercayaan −40 dan harta tokoh berkurang separuh. Berkas ditutup permanen.',
  ),
  appoint(
    'Angkat menjadi menteri',
    60,
    null,
    'Kepercayaan menteri baru +10, pendahulunya −15.',
  ),
  petition(
    'Gelar pemungutan suara',
    30,
    null,
    'Petisi membutuhkan 51 suara. Lolos memberi reputasi +5 dan kepercayaan pengusul +8. Jika gagal, reputasi −3 dan kepercayaan −5.',
  ),

  visitBloc('Temui pemimpin', 35, null, 'Kepercayaan pribadi +15.'),
  contract(
    'Sepakati tuntutan',
    30,
    null,
    'Penuhi permintaan dalam dua tahun. Dukungan berlaku sejak janji ditepati sampai empat tahun kemudian atau pergantian pemimpin. Reputasi +5 jika ditepati, −10 jika gagal.',
  ),
  ministry(
    'Bentuk kabinet koalisi',
    90,
    null,
    'Pimpin kabinet dengan suara partai mitra. Kehilangan mayoritas dapat menjatuhkan kabinet pada Januari.',
  ),
  franchise(
    'Perluas perwakilan',
    0,
    null,
    'Partisipasi +15, legitimasi +6 dan reputasi +4.',
    StateOrder.franchise,
  ),
  constitution(
    'Ajukan piagam parlementer',
    0,
    null,
    'Kabinet bertanggung jawab kepada parlemen. Partisipasi +25, legitimasi −8 dan reputasi +8. Pemilu dalam 4 tahun.',
    StateOrder.constitution,
  ),
  relief(
    'Ringankan pajak',
    0,
    null,
    'Pajak turun satu tingkat. Legitimasi +6, penerimaan berkurang.',
    StateOrder.relief,
  ),
  levy(
    'Naikkan pajak',
    0,
    null,
    'Kas negara +15 dan penerimaan tahunan naik. Legitimasi −10 dan reputasi −5. Beban usaha dan ketegangan meningkat.',
    StateOrder.levy,
  ),
  works(
    'Danai jalur produksi',
    0,
    null,
    'Produksi +12. Penerimaan pajak dan pendapatan pribadi mengikuti produksi.',
    StateOrder.works,
  ),
  mobilize(
    'Mobilisasi pasukan',
    0,
    null,
    'Kesiapan +18. Belanja tahunan +12. Perang lebih singkat bila kesiapan mencapai 60.',
    StateOrder.mobilize,
  ),
  standDown(
    'Pulangkan pasukan',
    0,
    null,
    'Kesiapan −18 dan kelelahan −15. Akhiri biaya mobilisasi.',
    StateOrder.standDown,
  ),
  enterprise(
    'Bangun usaha',
    120,
    Power.economy,
    'Penghasilan tahunan bertambah. Reputasi −2.',
  ),
  organize('Galang dukungan warga', 70, Power.party, 'Reputasi +5.'),
  military('Temui korps perwira', 90, Power.army, 'Kepercayaan pers −4.'),
  print(
    'Terbitkan surat kabar',
    80,
    Power.press,
    'Reputasi +4 dan daya tarik bahasa +2.',
  ),
  teach(
    'Buka sekolah rakyat',
    100,
    Power.schools,
    'Reputasi +5 dan pedagogi +2.',
  ),
  festival(
    'Adakan kongres bahasa',
    70,
    Power.culture,
    'Kas organisasi +3 CIP dan wibawa akademik +2.',
  ),
  assembly(
    'Gelar dialog lintas iman',
    60,
    Power.faith,
    'Reputasi +3 dan kohesi +3.',
  ),
  meet(
    'Bangun relasi',
    40,
    Power.network,
    'Kepercayaan tokoh +10 dan hubungan pribadi +12.',
  ),
  pact(
    'Teken koalisi',
    80,
    Power.network,
    'Ganti sekutu hingga penetapan mandat. Bonus dukungan mengikuti kepercayaan.',
  ),
  run(
    'Daftar pemilihan',
    120,
    Power.party,
    'Bersaing memperebutkan 100 kursi. Petahana otomatis ikut lagi.',
  ),
  cabinet(
    'Rundingkan kursi kabinet',
    100,
    Power.network,
    'Dapatkan wewenang pendidikan sebagai menteri.',
  ),
  schools(
    'Sahkan sekolah dwibahasa',
    80,
    Power.schools,
    'Kebijakan wilayah menjadi multibahasa. Kohesi +5 dan pedagogi +4.',
  ),
  labor(
    'Sahkan perlindungan buruh',
    100,
    Power.party,
    'Reputasi +10 dan ketegangan lokal −15. Ekonomi −12.',
  ),
  liberty(
    'Jamin kebebasan pers',
    90,
    Power.press,
    'Reputasi +8 dan kohesi +4. Dukungan militer −12.',
  ),
  autonomy(
    'Rundingkan pemerintahan sendiri',
    120,
    Power.culture,
    'Otonomi wilayah +15 dan ketegangan +8. Kemerdekaan diperiksa setiap tahun.',
  ),
  takeover(
    'Ajukan mosi luar biasa',
    150,
    Power.army,
    'Ambil alih pemerintahan sampai penetapan mandat. Reputasi −20 dan ketegangan +25.',
  ),
  resign(
    'Mundur dari jabatan',
    0,
    null,
    'Masuk oposisi dan lepaskan kursi. Reputasi +3.',
  ),
  tutor(
    'Didik penerus',
    90,
    Power.network,
    'Pengalaman calon penerus +5 dan kepercayaan +8.',
  ),
  heir(
    'Tetapkan pewaris',
    0,
    null,
    'Pilih penerus kendali saat wafat. Jabatan harus diperjuangkan kembali.',
  ),
  promise(
    'Teken janji politik',
    0,
    null,
    'Jika terpenuhi, reputasi +8 dan kepercayaan +12. Ingkar janji mengurangi reputasi 12 dan kepercayaan 25.',
  ),
  decline('Tolak tuntutan', 0, null, 'Reputasi +2. Kepercayaan pengusul −7.'),
  retire(
    'Serahkan warisan',
    0,
    null,
    'Pensiun permanen. Beralih ke pewaris dengan 70% kekayaan dan sebagian jaringan.',
  );

  bool get marriage => this == marryTrade || this == marryLabor;
  bool get intrigue => const {
    backChallenger,
    grant,
    reconcile,
    foundParty,
    conspire,
    reply,
    noConfidence,
  }.contains(this);
  bool get confidential =>
      this == deferMarriage ||
      this == investigate ||
      this == protect ||
      this == grant ||
      this == backChallenger;
  bool get isFaction => const {
    visitBloc,
    contract,
    investigate,
    protect,
    disclose,
    appoint,
    petition,
  }.contains(this);
  bool get usesAction =>
      this != Move.deferMarriage &&
      this != Move.heir &&
      this != Move.retire &&
      this != Move.promise &&
      this != Move.decline;
  const Move(this.title, this.cost, this.power, this.detail, [this.order]);
  final StateOrder? order;
  final String title, detail;
  final int cost;
  final Power? power;
}

/// Public context is supplied by the map. A party cannot hold a national
/// executive office while its territory is still governed from abroad.
class Constituency {
  final Government? government;
  Regime get regime =>
      government?.regime ?? (dependent ? Regime.colonial : Regime.republic);
  int next(int year) => government?.nextSession(year) ?? year + 5 - year % 5;
  bool due(int year) => government?.due(year) ?? year % 5 == 0;
  bool offer(int year) => government?.offer(year) ?? year % 5 == 2;
  String get unit => regime.appointed ? 'dukungan' : 'kursi';
  String get registration =>
      regime.appointed ? 'Ajukan delegasi' : 'Daftar pemilihan';
  int coup(PoliticalLife life, int year) =>
      (government?.coupThreshold ?? 70) -
      life.network.leverage(Bloc.officers, year);
  int palaceSupport(PoliticalLife life, [int? year]) =>
      (((life.power(Power.network) +
                      life.power(Power.army) +
                      (government?.legitimacy ?? 60)) ~/
                  3) +
              (year == null || government?.sovereign == null
                  ? 0
                  : life.network.leverage(Bloc.court, year)))
          .clamp(0, 100);
  Office get leadership => switch (regime) {
    Regime.republic || Regime.restricted => Office.president,
    Regime.parliamentary || Regime.crown => Office.premier,
    Regime.federal => Office.director,
    Regime.council => Office.speaker,
    Regime.imperial => Office.chancellor,
    Regime.absolute => Office.chief,
    Regime.autonomous => Office.regional,
    _ => Office.deputy,
  };
  final bool dependent,
      crisis,
      dominant,
      ai,
      digital,
      restrictedSchools,
      multilingual,
      rail,
      radio;
  final int tension, treaties, literacy;
  const Constituency({
    this.government,
    this.dependent = false,
    this.crisis = false,
    this.tension = 0,
    this.treaties = 0,
    this.literacy = 0,
    this.dominant = false,
    this.ai = false,
    this.digital = false,
    this.radio = false,
    this.rail = false,
    this.restrictedSchools = false,
    this.multilingual = false,
  });
}

const _training = [
  Power.schools,
  Power.network,
  Power.party,
  Power.economy,
  Power.press,
  Power.faith,
];

/// Each Commonwealth snapshot owns its own political record. All writes
/// happen on the private copy held by a _Session.
class PoliticalLife {
  bool _deferMarriage = false;
  bool get deferMarriage => _deferMarriage;
  final Map<Estate, int> _estates = {};
  Map<Estate, int> get estates => Map.unmodifiable(_estates);
  final Set<Estate> _suspended = {};
  void _restoreEstate(Map<String, dynamic> j) {
    _deferMarriage = j['deferMarriage'] ?? false;
    for (final e in (j['estates'] as Map? ?? {}).entries) {
      _estates[Estate.values.byName(e.key)] = e.value;
    }
    for (final name in j['suspended'] ?? []) {
      _suspended.add(Estate.values.byName(name));
    }
  }

  String? _lastInitiative;
  String? get lastInitiative => _lastInitiative;
  PartyPolitics _party = PartyPolitics();
  PartyPolitics get party => _party;
  FactionNetwork _network = FactionNetwork();
  FactionNetwork get network => _network;
  final Origin origin;
  final Movement movement;
  final Ambition ambition;
  Creed _creed;
  Office _office;
  int _actor, _money, _reputation, _seats, _transfers, _successionYear;
  int? _heir, _ally, _head, _sponsor;
  bool _pledged;
  bool _running;
  final List<int> _power;
  final Set<Move> _used, _laws;
  final Set<Ambition> _honors;
  final List<int> _line;
  final List<String> _history;
  PoliticalLife._(
    this.origin,
    this.movement,
    this.ambition,
    this._creed,
    this._office,
    this._actor,
    this._money,
    this._reputation,
    this._seats,
    this._transfers,
    this._successionYear,
    this._heir,
    this._ally,
    this._head,
    this._running,
    this._power,
    this._used,
    this._laws,
    this._honors,
    this._line,
    this._history,
    this._sponsor,
    this._pledged,
  );

  factory PoliticalLife.start(
    Origin origin,
    Movement movement,
    Ambition ambition,
    Creed creed,
    Discipline field, {
    int actor = 0,
    int year = 1900,
  }) {
    final power = List.filled(Power.values.length, 15);
    for (final p in [
      origin.power,
      movement.power,
      creed.power,
      _training[field.index],
    ]) {
      power[p.index] += 10;
    }
    return PoliticalLife._(
      origin,
      movement,
      ambition,
      creed,
      Office.citizen,
      actor,
      origin.capital,
      origin == Origin.workers ? 42 : 32,
      0,
      0,
      -1,
      null,
      null,
      null,
      false,
      power,
      {},
      {},
      {},
      [actor],
      ['$year · Mulai bergerak melalui ${movement.label.toLowerCase()}.'],
      null,
      false,
    );
  }

  int? get sponsor => _sponsor;
  bool get pledged => _pledged;
  int get actor => _actor;
  int get money => _money;
  int get reputation => _reputation;
  int get seats => _seats;
  int get successionYear => _successionYear;
  int get generations => _transfers + 1;
  int? get heir => _heir;
  int? get ally => _ally;
  int? get head => _head;
  Creed get creed => _creed;
  Office get office => _office;
  bool get executive =>
      office != Office.citizen &&
      office != Office.opposition &&
      office != Office.deputy &&
      office != Office.minister;
  bool get governs => executive || office == Office.minister;
  bool get running => _running || seats > 0 || executive;
  int get actions => 2 - _used.length;
  int power(Power p) => _power[p.index];
  bool achieved(Ambition a) => _honors.contains(a);
  int get laws => _laws.length;
  List<String> get history => List.unmodifiable(_history);
  int get income =>
      60 +
      power(Power.economy) * 2 +
      (governs
          ? 80
          : seats > 0
          ? 40
          : 0);
  void _boost(Power p, int n) => _power[p.index] = (power(p) + n).clamp(0, 100);
  void _rep(int n) => _reputation = (_reputation + n).clamp(0, 100);
  void _note(int year, String note) => _history.insert(0, '$year · $note');
  Map<String, dynamic> toJson() => {
    'initiative': _lastInitiative,
    'deferMarriage': _deferMarriage,
    'estates': {for (final e in _estates.entries) e.key.name: e.value},
    'suspended': [for (final a in _suspended) a.name],
    'network': _network.toJson(),
    'party': _party.toJson(),
    'origin': origin.name,
    'movement': movement.name,
    'ambition': ambition.name,
    'creed': creed.name,
    'office': office.name,
    'actor': actor,
    'sponsor': _sponsor,
    'pledged': _pledged,
    'money': money,
    'reputation': reputation,
    'seats': seats,
    'transfers': _transfers,
    'succession': _successionYear,
    'heir': heir,
    'ally': ally,
    'head': head,
    'running': _running,
    'power': [..._power],
    'used': [for (final x in _used) x.name],
    'laws': [for (final x in _laws) x.name],
    'honors': [for (final x in _honors) x.name],
    'line': [..._line],
    'history': [..._history],
  };
  factory PoliticalLife.fromJson(Map<String, dynamic> j) =>
      PoliticalLife._(
          Origin.values.byName(j['origin']),
          Movement.values.byName(j['movement']),
          Ambition.values.byName(j['ambition']),
          Creed.values.byName(j['creed']),
          Office.values.byName(j['office']),
          j['actor'],
          j['money'],
          j['reputation'],
          j['seats'],
          j['transfers'],
          j['succession'],
          j['heir'],
          j['ally'],
          j['head'],
          j['running'],
          List<int>.from(j['power']),
          {for (final v in j['used']) Move.values.byName(v)},
          {for (final v in j['laws']) Move.values.byName(v)},
          {for (final v in j['honors']) Ambition.values.byName(v)},
          List<int>.from(j['line']),
          List<String>.from(j['history']),
          j['sponsor'],
          j['pledged'] ?? false,
        )
        .._restoreEstate(j)
        .._lastInitiative = j['initiative']
        .._network = FactionNetwork.fromJson(j['network'])
        .._party = j['party'] == null
            ? PartyPolitics()
            : PartyPolitics.fromJson(j['party']);
}

extension PoliticalCareer on Commonwealth {
  Citizen? get sponsor => life.sponsor == null ? null : people[life.sponsor!];
  Power get demand => _training[sponsor!.study.index];
  Citizen get player => people[life.actor];
  Citizen? get ruler => life.head == null ? null : people[life.head!];
  int institutionalBonus(Constituency district) {
    final g = district.government;
    if (g == null) return 0;
    final elite =
        (life.power(Power.network) +
            life.power(g.regime.palace ? Power.army : Power.economy)) ~/
        2;
    final popular = (life.power(Power.party) + life.power(Power.press)) ~/ 2;
    return ((elite * (100 - g.access) + popular * g.access) ~/ 100 - 30) ~/ 5 +
        (life.governs ? (g.legitimacy - 50) ~/ 8 : 0);
  }

  int get billSupport => life.seats + coalition;
  String get occupation =>
      life.office == Office.citizen ? player.study.job : life.office.label;
  List<Citizen> get partners =>
      delegates.where((p) => p.id != player.id).toList();
  Citizen get rival => partners
      .where((p) => p.id != life.ally)
      .reduce(
        (a, b) => a.score(year) - a.trust > b.score(year) - b.trust ? a : b,
      );
  int loyalty(Citizen p) => (p.trust + (p.ties[player.id] ?? 0)).clamp(0, 100);
  int get coalition => life.ally == null ? 0 : loyalty(people[life.ally!]) ~/ 8;
  Creed ideology(Citizen p) => p.id == player.id
      ? life.creed
      : Creed.values[(seed + p.trait + p.study.index + p.id) %
            Creed.values.length];
  int gain(Move move) {
    final p = move.power;
    if (p == null) return 0;
    return min(
      100 - life.power(p),
      12 +
          (life.creed.power == p ? 4 : 0) +
          (life.movement.power == p ? 3 : 0) +
          (_training[player.study.index] == p ? 2 : 0),
    );
  }

  /// Three equally visible sources of legitimacy and an opposing campaign.
  int forecast(Constituency district) {
    final power = life._power.reduce((a, b) => a + b) / 8;
    final pressure =
        rival.score(year) ~/ 24 +
        district.tension ~/ 10 +
        (district.crisis ? 6 : 0);
    return (power * .40 +
            life.reputation * .32 +
            cohesion * .12 +
            life.power(Power.party) * .14 +
            coalition +
            institutionalBonus(district) +
            popularSupport(district) +
            campaignEffect +
            district.literacy ~/ 10 +
            (life.executive ? 3 : 0) -
            pressure)
        .round()
        .clamp(0, 100);
  }

  bool _kin(Citizen p) {
    var root = p;
    while (root.parent != null) {
      if (life._line.contains(root.parent)) return true;
      root = people[root.parent!];
    }
    return root.id == 0 || life._line.contains(root.id);
  }

  List<Citizen> get successors {
    final adults = people
        .where(
          (p) =>
              p.alive &&
              !life._line.contains(p.id) &&
              p.age(year) >= 18 &&
              p.born > player.born,
        )
        .toList();
    final family = adults.where(_kin).toList();
    final pool = family.isNotEmpty
        ? family
        : adults.where((p) => p.partner != player.id).toList();
    pool.sort((a, b) => b.score(year).compareTo(a.score(year)));
    final designated = adults.where((p) => p.id == life.heir).firstOrNull;
    if (designated != null) {
      pool.remove(designated);
      pool.insert(0, designated);
    }
    return pool;
  }

  String relationship(Citizen p) => p.parent == player.id
      ? 'Anak'
      : _kin(p)
      ? 'Kerabat'
      : 'Anak angkat';
  String? blocked(Move m, Constituency district, {int? target}) {
    if (m.marriage || m == Move.deferMarriage) {
      if (target != null || player.partner != null || player.age(year) < 18) {
        return 'Tidak memenuhi syarat pernikahan.';
      }
      if (m == Move.deferMarriage && life.deferMarriage) {
        return 'Pernikahan sudah ditunda.';
      }
    }
    if (m.intrigue) {
      if (target != null) return 'Tindakan ini tidak memerlukan sasaran.';
      final issue = _intrigueBlock(m, district);
      if (issue != null) return issue;
    }
    if ((m == Move.decline || m == Move.promise) &&
        (life.sponsor == null || life.pledged)) {
      return 'Tidak ada tuntutan baru.';
    }
    if (m.isFaction) {
      final reason = life.network._block(
        m,
        target,
        district.government,
        year,
        life,
      );
      if (reason != null) return reason;
    } else if (target != null && (target < 0 || target >= people.length)) {
      return 'Tokoh tidak ditemukan.';
    }
    if (m == Move.heir || m == Move.tutor) {
      if (!successors.any((p) => p.id == target)) {
        return 'Pilih penerus dewasa yang lebih muda.';
      }
      if (m == Move.heir && life.heir == target) return 'Pewaris terpilih';
    }
    if (m == Move.meet || m == Move.pact) {
      if (!partners.any((p) => p.id == target)) {
        return 'Pilih anggota pengurus.';
      }
      if (m == Move.pact) {
        if (life.ally == target) return 'Sudah berkoalisi';
        if (loyalty(people[target!]) < 55) {
          return 'Perlu kepercayaan 55. Bangun relasi dahulu.';
        }
      }
    }
    if (m == Move.ministry) {
      if (!canFormMinistry(district)) {
        return 'Konstitusi tidak mengenal kabinet koalisi.';
      }
      if (life.executive) return 'Sudah memimpin kabinet.';
      if (life.seats < 25 ||
          partySeats(district) == 0 ||
          life.seats + partySeats(district) < 51) {
        return 'Perlu mandat dewan dan mayoritas 51 bersama partai mitra.';
      }
    }
    if (m == Move.run && life.running) {
      return 'Sudah terdaftar untuk ${district.next(year)}.';
    }
    final g = district.government;
    if (m.order != null) {
      if ((m == Move.levy && life._used.contains(Move.relief)) ||
          (m == Move.relief && life._used.contains(Move.levy))) {
        return 'Pajak sudah diubah tahun ini.';
      }
      if ((m == Move.mobilize && life._used.contains(Move.standDown)) ||
          (m == Move.standDown && life._used.contains(Move.mobilize))) {
        return 'Pengerahan sudah diubah tahun ini.';
      }
      if (g == null) return 'Belum memilih wilayah.';
      if (m == Move.constitution) {
        if ((life.ally == null && partySeats(district) == 0) ||
            supportFor(district) < 60 ||
            life.reputation < 45) {
          return 'Perlu sekutu, 60 dukungan termasuk koalisi dan reputasi 45.';
        }
      } else if (!life.executive) {
        return 'Hanya kepala pemerintahan.';
      }
      final restriction = g.restriction(m.order!);
      if (restriction != null) return restriction;
      if (m == Move.mobilize && life.power(Power.army) < 40) {
        return 'Perlu pengaruh militer 40.';
      }
    }
    if (g != null &&
        life.executive &&
        life.office != Office.emergency &&
        (m == Move.levy ||
            m == Move.relief ||
            m == Move.franchise ||
            m == Move.labor ||
            m == Move.liberty ||
            m == Move.mobilize ||
            m == Move.works)) {
      if (g.regime.palace && district.palaceSupport(life, year) < 50) {
        return 'Perlu restu istana 50.';
      }
      if (!g.regime.palace && supportFor(district) < g.billThreshold) {
        return 'Perlu ${g.billThreshold} dukungan termasuk koalisi.';
      }
    }
    if (m == Move.cabinet &&
        (life.office != Office.deputy ||
            life.seats < 30 ||
            life.ally == null)) {
      return 'Perlu 30 ${district.unit} sebagai anggota dewan dan satu sekutu.';
    }
    if (m == Move.schools && !life.governs) {
      return 'Hanya untuk menteri atau kepala pemerintahan.';
    }
    if ((m == Move.labor || m == Move.liberty) && !life.executive) {
      return 'Hanya untuk kepala pemerintahan.';
    }
    if (life._laws.contains(m)) return 'Sudah disahkan.';
    if (m == Move.autonomy && !district.dependent) {
      return 'Wilayah telah berdaulat.';
    }
    if (m == Move.autonomy && life.seats < 25) {
      return 'Perlu sedikitnya 25 ${district.unit}.';
    }
    if (m == Move.takeover) {
      if (life.executive) return 'Sudah memimpin pemerintahan.';
      if (district.dependent) return 'Wilayah harus berdaulat.';
      if (life.power(Power.army) < district.coup(life, year) ||
          life.seats < 30 ||
          life.ally == null) {
        return 'Perlu militer ${district.coup(life, year)}, koalisi dan 30 ${district.unit}.';
      }
    }
    if (m == Move.resign && life.seats == 0 && !life.executive) {
      return 'Belum menjabat.';
    }
    if (m == Move.retire && (player.age(year) < 55 || life.heir == null)) {
      return 'Tetapkan pewaris dan capai usia 55.';
    }
    if (m.usesAction) {
      if (life._used.contains(m)) return 'Sudah dilakukan tahun ini.';
      if (life.actions <= 0) {
        return 'Dua tindakan baru tersedia pada ${year + 1}.';
      }
    }
    if (life.money < m.cost) return 'Kekurangan ${m.cost - life.money} koin.';
    return null;
  }

  // A legacy president or a regional premier cannot retain executive
  // authority under an incompatible charter. The individual keeps the mandate.
  Commonwealth underCharter(Government government) {
    final endsOffice =
        life.executive &&
        life.office != Office.emergency &&
        life.office != Constituency(government: government).leadership;
    if (!endsOffice && !life.network._courtAbsent(government)) return this;
    final session = _Session(this);
    if (session.life.network._courtAbsent(government)) {
      session.life.network._closeCourt(session);
    }
    if (endsOffice) {
      session.life._office = Office.deputy;
      session.life._head = null;
      session.life.network._appointments.clear();
      session.politicalNote(
        'Mandat eksekutif berakhir saat konstitusi berganti.',
      );
    }
    return session.finish();
  }

  Commonwealth pursue(Move m, Constituency district, {int? target}) {
    final reason = blocked(m, district, target: target);
    if (reason != null) throw StateError(reason);
    final e = _Session(this);
    final l = e.life;
    if (m.usesAction) l._used.add(m);
    l._money -= m.cost;
    if (m.power != null) l._boost(m.power!, gain(m));
    for (final a in Estate.values) {
      if (m == a.start) l._estates.putIfAbsent(a, () => year);
    }
    switch (m) {
      case Move.marryTrade:
      case Move.marryLabor:
        l._deferMarriage = false;
        e._marry(m);
        return e.finish();
      case Move.deferMarriage:
        l._deferMarriage = true;
        l._note(year, 'Pernikahan otomatis ditunda.');
        return e.finish();
      case Move.grant:
      case Move.reconcile:
      case Move.backChallenger:
      case Move.foundParty:
      case Move.conspire:
      case Move.reply:
      case Move.noConfidence:
        e.record(player.id, m.title);
        e._intrigueAction(m, district);
        e.honors(district);
        return e.finish();
      case Move.investigate:
      case Move.protect:
      case Move.disclose:
      case Move.appoint:
      case Move.petition:
      case Move.visitBloc:
      case Move.contract:
        break;
      case Move.ministry:
        l._office = district.leadership;
        l._head = l.actor;
      case Move.franchise:
        l._rep(4);
      case Move.levy:
        l._rep(-5);
      case Move.relief:
      case Move.works:
      case Move.mobilize:
      case Move.standDown:
        break;
      case Move.constitution:
        if (l.executive) l._office = Office.premier;
        l._rep(8);
      case Move.enterprise:
        l._rep(-2);
      case Move.organize:
        l._rep(5);
      case Move.military:
        l._boost(Power.press, -4);
      case Move.print:
        l._rep(4);
      case Move.teach:
        l._rep(5);
      case Move.festival:
        break;
      case Move.assembly:
        l._rep(3);
        e.cohesion += 3;
      case Move.meet:
        e.record(target!, 'Bertemu ${player.name}.', rapport: 10);
        e.relate(target, player.id, 12);
      case Move.pact:
        l._ally = target;
        e.record(target!, 'Menjadi sekutu ${player.name}.', rapport: 3);
      case Move.run:
        l._running = true;
      case Move.cabinet:
        l._office = Office.minister;
      case Move.schools:
        l._laws.add(m);
        e.cohesion += 5;
      case Move.labor:
        l._laws.add(m);
        l._boost(Power.economy, -12);
        l._rep(10);
      case Move.liberty:
        l._laws.add(m);
        l._boost(Power.army, -12);
        l._rep(8);
        e.cohesion += 4;
      case Move.autonomy:
        break;
      case Move.takeover:
        l._office = Office.emergency;
        l._head = player.id;
        l._rep(-20);
      case Move.resign:
        if (l.executive) l._head = rival.id;
        l._office = Office.opposition;
        l.network._appointments.clear();
        l._seats = 0;
        l._running = false;
        l._rep(3);
      case Move.tutor:
        e.people[target!] = people[target].update(
          training: 5,
          rapport: 8,
          note: '$year · Dibimbing oleh ${player.name}.',
        );
      case Move.heir:
        l._heir = target;
      case Move.promise:
        l._pledged = true;
        e.record(
          l.sponsor!,
          '${player.name} menjanjikan dukungan untuk ${demand.label}.',
        );
      case Move.decline:
        l._rep(2);
        e.record(
          l.sponsor!,
          '${player.name} menolak tuntutan saya.',
          rapport: -7,
        );
        l._sponsor = null;
      case Move.retire:
        e.transfer();
        return e.finish();
    }
    final g = district.government;
    final recipient = target == null
        ? ''
        : m.isFaction
        ? BlocLeader.at(Bloc.values[target], g!, year).name
        : people[target].name;
    final entry =
        '${m == Move.run ? district.registration : m.title}${recipient.isEmpty ? "" : " • $recipient"}';
    e.record(player.id, entry);
    if (m.confidential) {
      l._note(year, entry);
    } else {
      e.politicalNote('${player.name} · $entry');
    }
    if (g != null) l.network._act(e, g, m, target);
    e._resolveDemand(m);
    e.honors(district);
    return e.finish();
  }
}

extension _PoliticalYear on _Session {
  void politicalNote(String text) {
    life._note(year, text);
    this.log(text);
  }

  void honors(Constituency district) {
    final l = life;
    for (final a in Ambition.values) {
      if (l.achieved(a)) continue;
      final success = switch (a) {
        Ambition.nation => stage == CivicStage.republic && l.executive,
        Ambition.dynasty => l.generations >= 3 && l.reputation >= 60,
        Ambition.industry => l.money >= 2000 && l.power(Power.economy) >= 75,
        Ambition.culture =>
          district.dominant ||
              l.power(Power.culture) >= 70 && district.treaties >= 8,
        Ambition.world =>
          l.executive && district.treaties >= 12 && l.seats >= 65,
        Ambition.reform => l.laws >= 3,
        Ambition.shadow =>
          !l.governs &&
              l.power(Power.press) >= 75 &&
              l.power(Power.network) >= 75,
        Ambition.revolution => l.office == Office.emergency,
      };
      if (success) {
        l._honors.add(a);
        l._rep(a == l.ambition ? 10 : 4);
        politicalNote('Warisan diraih • ${a.label}. Perjalanan berlanjut.');
      }
    }
  }

  void transfer() {
    final l = life;
    final previous = people[l.actor];
    final ballot = finish();
    final choices = ballot.successors;
    final successor =
        choices.firstOrNull ??
        ballot.partners.firstWhere(
          (p) => !l._line.contains(p.id),
          orElse: () => ballot.partners.first,
        );
    final wasExecutive = l.executive;
    _passOnTies(previous, successor);
    l.network._inherit(year, previous.name);
    if (l.network.patron != null) {
      politicalNote(
        'Janji keluarga kepada ${l.network.patron!.label} berlaku hingga ${l.network.deadline} • ${l.network.demand!.title}.',
      );
    }
    final party = l.party;
    if (party.plotting) {
      // A personal accusation ends with the old career, but the instigator
      // can damage the family name even when the old leader retires.
      final threat =
          !ballot.plotBlocked &&
          people[party.insider!].alive &&
          board.contains(party.insider);
      if (threat) {
        party._scandalUntil = year + 1;
        party._report =
            '$year · Tuduhan terhadap ${previous.name} membayangi ${successor.name} hingga ${party.scandalUntil}.';
        politicalNote(party.report!);
      } else {
        party._report = '$year · Komplotan bubar saat pergantian generasi.';
      }
      party._endPlot();
    }
    if (party.endorsed == successor.id) party._endorsed = null;
    if (party.chair == previous.id ||
        party.chair != null && !people[party.chair!].alive) {
      party._chair = board.firstWhere(
        (i) => i != successor.id && i != previous.id && people[i].alive,
      );
      party._congress = year + 1;
    } else if (party.founded && party.congress <= year) {
      // A succession replaces this year's political session.
      party._congress = year + 1;
    }
    l._deferMarriage = false;
    l._actor = successor.id;
    l._line.add(successor.id);
    l._transfers++;
    l._successionYear = year;
    l._money = (l.money * .70).round();
    l._reputation =
        (l.reputation * .30 + successor.trust * .30 + successor.experience / 2)
            .round()
            .clamp(0, 100);
    for (final p in Power.values) {
      l._power[p.index] =
          (l.power(p) * .45).round() +
          (_training[successor.study.index] == p ? 20 : 5);
    }
    l._creed = old.ideology(successor);
    l._seats = 0;
    l._office = Office.citizen;
    l._running = false;
    l._ally = null;
    l._heir = null;
    if (!l.pledged || l.sponsor == successor.id || !people[l.sponsor!].alive) {
      l._sponsor = null;
      l._pledged = false;
    }
    if (!previous.alive) l._used.clear();
    if (wasExecutive ||
        l.head == successor.id ||
        l.head != null && !people[l.head!].alive) {
      l._head = finish().rival.id;
    }
    record(successor.id, 'Meneruskan warisan ${previous.name}.');
    politicalNote(
      '${previous.name} ${previous.alive ? "pensiun" : "wafat"}. Anda kini memainkan ${successor.name}. Jabatan publik tidak diwariskan.',
    );
  }

  void politicalYear(Constituency district) {
    final l = life;
    l._used.clear();
    final g = district.government;
    _householdYear(district);
    if (l.heir != null && !people[l.heir!].alive) l._heir = null;
    if (l.sponsor != null && (!people[l.sponsor!].alive || !l.pledged)) {
      l._sponsor = null;
      l._pledged = false;
    }
    if (l.sponsor != null && district.due(year)) {
      final member = people[l.sponsor!];
      final cause = _training[member.study.index];
      final delivered = l.power(cause) >= 55;
      l._rep(delivered ? 8 : -12);
      final note =
          'Janji ${cause.label} kepada ${member.name} ${delivered ? "dipenuhi" : "dilanggar"}. Reputasi ${delivered ? "+8" : "−12"}.';
      record(member.id, note, rapport: delivered ? 12 : -25);
      politicalNote(note);
      l._sponsor = null;
      l._pledged = false;
    }
    if (l.ally != null &&
        (!board.contains(l.ally) || finish().loyalty(people[l.ally!]) < 45)) {
      politicalNote('${people[l.ally!].name} keluar dari koalisi.');
      l._ally = null;
    }
    if (g != null) l.network._advance(this, g);
    if (!people[l.actor].alive) {
      transfer();
      return;
    }
    _partyYear(district);
    _mobilizeMembers(district);
    final ballot = finish();
    if (l.head != null && !people[l.head!].alive) l._head = ballot.rival.id;
    if (district.offer(year) && l.sponsor == null) {
      final member = l.ally == null ? ballot.rival : people[l.ally!];
      l._sponsor = member.id;
      politicalNote(
        '${member.name} menuntut pengaruh ${ballot.demand.label} 55 sebelum ${district.regime.session} ${district.next(year)}.',
      );
    }
    if (district.crisis) l._rep(-3);
    if (district.ai) l._boost(Power.culture, -2);
    if (l.governs &&
        (l.reputation < 20 ||
            ballot.minorityLost(district) ||
            (g != null &&
                (g.legitimacy < 15 ||
                    g.regime.palace && district.palaceSupport(l, year) < 35)) ||
            (l.office == Office.minister && l.ally == null))) {
      if (l.executive) l._head = ballot.rival.id;
      l._office = Office.opposition;
      l._seats = 0;
      l._running = false;
      politicalNote('Mosi tidak percaya. ${ballot.player.name} masuk oposisi.');
    }
    if (district.due(year)) {
      final rival = ballot.rival;
      if (l.running) {
        final previous = l.office;
        final seats = ballot.forecast(district);
        l._seats = seats;
        l._running = false;
        final approval =
            !district.regime.palace || district.palaceSupport(l, year) >= 50;
        l._office =
            seats >= district.regime.threshold &&
                approval &&
                !district.regime.local
            ? district.leadership
            : seats >= 25
            ? Office.deputy
            : Office.opposition;
        if (l.office == Office.opposition) l._seats = 0;
        l._head = district.regime.local
            ? null
            : l.executive
            ? l.actor
            : rival.id;
        final authority = district.regime.local
            ? 'Kuasa nasional berada di luar wilayah.'
            : '${district.regime.executive} • ${people[l.head!].name}.';
        final result =
            '${ballot.player.name} meraih $seats/100 ${district.unit}. ${l.office.label}${seats < 25 ? " • ambang 25 tidak tercapai" : ""}. ${approval ? "" : "Istana menolak. "}$authority';
        record(l.actor, result);
        if (previous != l.office) l._rep(l.executive ? 5 : -2);
        record(rival.id, 'Bersaing dengan ${ballot.player.name}.', rapport: -5);
        politicalNote(result);
      } else {
        l._head = district.regime.local ? null : rival.id;
        politicalNote(
          '${rival.name} unggul dalam ${district.regime.session.toLowerCase()}. Anda tidak mencalonkan diri.',
        );
      }
      l._ally = null;
    }
    if (g != null) {
      l.network._yearInOffice(this, g);
      l.network._invite(this, g);
      _plotYear(g);
    }
    honors(district);
  }
}
