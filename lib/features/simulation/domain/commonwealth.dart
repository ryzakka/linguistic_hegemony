import 'dart:math';

import 'institutions.dart';

part 'political_life.dart';
part 'factions.dart';
part 'power_rooms.dart';
part 'intrigue.dart';
part 'agency.dart';
part 'household.dart';

/// The order of these six disciplines is part of the save format.
enum Discipline {
  language(
    'Linguistik',
    'Filolog',
    'Pendidikan',
    'Aksara untuk semua',
    'Terbitkan buku ajar gratis.',
    'Laju kefasihan +25%',
  ),
  diplomacy(
    'Diplomasi',
    'Diplomat',
    'Kerja sama',
    'Misi antarbangsa',
    'Rundingkan perwakilan dengan mitra asing.',
    'Biaya traktat −2 CIP',
  ),
  administration(
    'Administrasi',
    'Administrator',
    'Pelayanan',
    'Sekolah daerah',
    'Berikan bantuan pengajar ke cabang terpencil.',
    'Pelupaan pemula −30%',
  ),
  finance(
    'Ekonomi',
    'Pengusaha',
    'Perdagangan',
    'Royalti penerbitan',
    'Biayai organisasi lewat lisensi percetakan.',
    'Pemasukan +2 CIP per tahun',
  ),
  culture(
    'Karisma',
    'Sastrawan',
    'Kebudayaan',
    'Festival keliling',
    'Kirim seniman ke kota pelabuhan.',
    'Pertumbuhan pelajar +20%',
  ),
  politics(
    'Strategi politik',
    'Organisator',
    'Otonomi',
    'Kongres dialek',
    'Akui variasi regional di dalam piagam.',
    'Laju fragmentasi −35%',
  );

  const Discipline(
    this.label,
    this.job,
    this.cause,
    this.title,
    this.pitch,
    this.effect,
  );
  final String label, job, cause, title, pitch, effect;
}

const traits = [
  'Idealis',
  'Pragmatis',
  'Ambisius',
  'Pendamai',
  'Perfeksionis',
  'Setia',
];
const offices = [
  'Ketua',
  'Sekretaris',
  'Bendahara',
  'Kepala Akademi',
  'Kepala Ekspansi',
];
const candidates = [
  ('Helena van der Meer', 34, 0, 4),
  ('Thomas Bennett', 48, 3, 2),
  ('Fatimah Zahra', 28, 4, 0),
  ('Étienne Laurent', 52, 1, 1),
  ('Ahmad Zulkifli', 39, 2, 5),
  ('Mei Lian', 31, 3, 1),
  ('Samuel Mensah', 43, 5, 3),
  ('Isabella Conti', 36, 4, 2),
  ('Kenji Nakamura', 37, 2, 4),
  ('Maria Santos', 32, 5, 0),
  ('Amina Rahman', 29, 0, 5),
  ('Miguel Costa', 41, 1, 3),
];
const _names = [
  'Ratna',
  'Bima',
  'Surya',
  'Maya',
  'Elena',
  'Idris',
  'Dara',
  'Sofia',
  'Amara',
  'Lukas',
  'Sari',
  'Hana',
  'Emil',
  'Jun',
  'Noor',
  'Aditya',
  'Nadia',
  'Rosa',
  'Leo',
  'Sasha',
  'Ari',
  'Alya',
  'Clara',
  'Marcel',
  'Eka',
  'Tari',
  'Akira',
  'Ayu',
  'Malik',
  'Sora',
  'Ravi',
];
const _surnames = [
  'Wijaya',
  'Laurens',
  'Gomes',
  'Adiprana',
  'Diallo',
  'Ito',
  'Moreau',
  'Khan',
  'Torres',
  'Lee',
  'Basu',
];

enum Charter { congress, founder }

enum CivicStage { community, autonomy, republic }

enum CouncilAction {
  endorse,
  scholarship,
  pledge,
  fulfill,
  mediate,
  support,
  petition,
  referendum,
  budget,
}

class Citizen {
  final int id, born, portrait, trait, trust, experience, following;
  final int? parent, partner, mentor, died;
  final String name;
  final Discipline study;
  final bool sponsored;
  final List<String> memories;
  // A directed relation. A public defeat matters more to the losing party.
  final Map<int, int> ties;
  int affinity(Citizen other) =>
      (ties[other.id] ?? 0) +
      (study == other.study ? 10 : 0) +
      (partner == other.id || parent == other.id || mentor == other.id
          ? 18
          : 0);

  const Citizen({
    required this.id,
    required this.name,
    required this.born,
    required this.portrait,
    required this.trait,
    required this.study,
    this.parent,
    this.partner,
    this.mentor,
    this.died,
    this.sponsored = false,
    this.trust = 60,
    this.experience = 0,
    this.following = 0,
    this.memories = const [],
    this.ties = const {},
  });
  int age(int year) => (died ?? year) - born;
  int health(int year) =>
      died != null ? 0 : max(0, 100 - max(0, age(year) - 45) * 2);
  String get surname => name.split(' ').last;
  bool get alive => died == null;
  int skill(int index) => min(
    100,
    22 +
        (trait * 13 + index * 17 + study.index * 7) % 27 +
        experience +
        (study.index == index ? 38 : 0) +
        (trait == 4 ? 4 : 0) +
        (sponsored ? 6 : 0),
  );
  int score(int year) =>
      skill(study.index) +
      skill(5) ~/ 2 +
      trust +
      health(year) ~/ 5 +
      (trait == 2 ? 10 : 0);
  String occupation(int year) {
    if (!alive) return 'Wafat $died';
    if (age(year) < 6) return 'Usia dini';
    if (age(year) < 18) return 'Pelajar';
    if (age(year) < 23) return 'Mahasiswa';
    if (age(year) >= 75) return 'Purnatugas';
    return '${experience >= 16 ? 'Senior · ' : ''}${study.job}';
  }

  Citizen update({
    int? partner,
    int? mentor,
    int? died,
    Discipline? study,
    Map<int, int>? ties,
    int rapport = 0,
    bool? sponsored,
    int training = 0,
    int? following,
    String? note,
  }) => Citizen(
    id: id,
    name: name,
    born: born,
    portrait: portrait,
    trait: trait,
    ties: ties ?? this.ties,
    parent: parent,
    partner: partner ?? this.partner,
    mentor: mentor ?? this.mentor,
    died: died ?? this.died,
    study: study ?? this.study,
    sponsored: sponsored ?? this.sponsored,
    following: following ?? this.following,
    experience: min(24, experience + training),
    trust: (trust + rapport).clamp(0, 100),
    memories: note == null ? memories : [note, ...memories],
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'born': born,
    'portrait': portrait,
    'trait': trait,
    'study': study.index,
    'parent': parent,
    'partner': partner,
    'mentor': mentor,
    'died': died,
    'trust': trust,
    'experience': experience,
    'following': following,
    'sponsored': sponsored,
    'memories': memories,
    'ties': {for (final e in ties.entries) e.key.toString(): e.value},
  };
  factory Citizen.fromJson(Map<String, dynamic> j) => Citizen(
    id: j['id'],
    name: j['name'],
    born: j['born'],
    portrait: j['portrait'],
    trait: j['trait'],
    study: Discipline.values[j['study']],
    parent: j['parent'],
    partner: j['partner'],
    mentor: j['mentor'],
    died: j['died'],
    trust: j['trust'],
    experience: j['experience'],
    following: j['following'] ?? 0,
    sponsored: j['sponsored'],
    memories: List<String>.from(j['memories']),
    ties: {
      for (final e in (j['ties'] as Map? ?? {}).entries)
        int.parse(e.key): e.value as int,
    },
  );
}

class Commonwealth {
  final PoliticalLife life;
  final String title;
  final int year, seed, cohesion, term, chosenYear, lastMediation, lastBudget;
  final Charter charter;
  final CivicStage stage;
  final int? nominee, autonomyYear, referendumYear, dissenter, due;
  final Discipline? program;
  final List<Citizen> people;
  final List<int> board;
  final List<String> archive;
  const Commonwealth._({
    required this.life,
    required this.title,
    required this.year,
    required this.seed,
    required this.charter,
    required this.people,
    required this.board,
    required this.archive,
    this.cohesion = 65,
    this.nominee,
    this.dissenter,
    this.due,
    this.term = 1900,
    this.program,
    this.chosenYear = -1,
    this.lastMediation = -1,
    this.stage = CivicStage.community,
    this.autonomyYear,
    this.referendumYear,
    this.lastBudget = -1,
  });

  factory Commonwealth.found({
    String name = 'Arya Wiratama',
    String title = 'Persemakmuran',
    int age = 36,
    int portrait = 0,
    Discipline study = Discipline.language,
    int trait = 0,
    Charter charter = Charter.congress,
    List<int> hires = const [4, 1, 0, 2],
    int seed = 1900,
    bool joinExisting = false,
    Origin origin = Origin.teachers,
    Movement movement = Movement.association,
    Creed creed = Creed.reform,
    Ambition ambition = Ambition.nation,
  }) {
    if (hires.length != 4 ||
        hires.toSet().length != 4 ||
        name.trim().isEmpty ||
        title.trim().isEmpty ||
        age < 22 ||
        age > 70) {
      throw ArgumentError('Pendiri atau susunan pengurus tidak sah.');
    }
    final seats = joinExisting ? const [1, 0, 2, 3, 4] : const [0, 1, 2, 3, 4];
    final roster = [
      (name.trim(), age, study.index, trait),
      for (final i in hires) candidates[i],
    ];
    final life = PoliticalLife.start(origin, movement, ambition, creed, study);
    if (movement == Movement.party) life.party._found(seats.first, 1900);
    return Commonwealth._(
      life: life,
      title: title.trim(),
      year: 1900,
      seed: seed,
      charter: joinExisting ? Charter.congress : charter,
      board: seats,
      archive: [
        joinExisting
            ? '1900 · ${name.trim()} bergabung dengan ${title.trim()} sebagai sekretaris.'
            : '1900 · Lima pendiri mengesahkan piagam ${title.trim()}.',
      ],
      people: [
        for (final (i, r) in roster.indexed)
          Citizen(
            id: i,
            name: r.$1,
            born: 1900 - r.$2,
            portrait: i == 0 ? portrait : hires[i - 1] + 10,
            trait: r.$4,
            study: Discipline.values[r.$3],
            experience: min(16, (r.$2 - 20) ~/ 2),
            trust: i == 0
                ? 72
                : r.$3 == study.index
                ? 70
                : 60,
            memories: [
              '1900 · ${joinExisting ? "Pengurus" : "Pendiri"} dan ${offices[seats.indexOf(i)]}.',
            ],
          ),
      ],
    );
  }
  Citizen get leader => people[board.first];
  int get nextElection => term + 5;
  bool get lifetime =>
      charter == Charter.founder &&
      board.first == 0 &&
      stage != CivicStage.republic;
  bool get agendaOpen => chosenYear < term;
  List<Citizen> get delegates => board.map((i) => people[i]).toList();
  int get annualIncome =>
      (program == Discipline.finance ? 2 : 0) +
      (stage == CivicStage.republic ? 1 : 0);
  int get tuitionBonus => people[board[3]].skill(0) ~/ 20;
  int get capital => people[board[2]].skill(3) ~/ 20;
  int get outreach => people[board[4]].skill(4) ~/ 20;
  int get discount => program == Discipline.diplomacy ? 2 : 0;
  List<Citizen> get proposers {
    final pool = delegates..sort((a, b) => a.trust.compareTo(b.trust));
    final first = pool[(term - 1900) ~/ 5 % pool.length];
    return [
      first,
      pool.firstWhere(
        (p) => p.study != first.study,
        orElse: () => pool.firstWhere((p) => p.id != first.id),
      ),
    ];
  }

  int backing(Citizen p) =>
      p.score(year) + 4 * p.following + (p.id == nominee ? 35 : 0);
  int voteOf(Citizen voter) {
    int weight(Citizen candidate) =>
        backing(candidate) +
        voter.affinity(candidate) +
        (candidate.id == voter.id && voter.trait == 2 ? 20 : 0);
    return delegates.reduce((a, b) => weight(a) >= weight(b) ? a : b).id;
  }

  int support(double fluency) =>
      (cohesion * .36 + fluency * 42 + leader.trust * .14).round().clamp(
        0,
        100,
      );
  int get generations =>
      1 + people.fold<int>(0, (a, p) => max(a, generation(p)));
  int generation(Citizen p) =>
      p.parent == null ? 0 : 1 + generation(people[p.parent!]);

  /// Costs and eligibility are shared by the UI and controller.
  int? cost(
    CouncilAction action,
    int id, {
    required double fluency,
    required bool crisis,
  }) {
    if (id < 0 || id >= people.length) return null;
    final p = people[id];
    if (!p.alive) return null;
    switch (action) {
      case CouncilAction.support:
        return agendaOpen && proposers.contains(p) ? 0 : null;
      case CouncilAction.endorse:
        return nominee == null &&
                (!lifetime || id != leader.id) &&
                board.contains(id) &&
                p.age(year) < 70
            ? 2
            : null;
      case CouncilAction.pledge:
        return dissenter == id &&
                due == null &&
                chosenYear == year &&
                nextElection > year + 2
            ? 0
            : null;
      case CouncilAction.fulfill:
        return dissenter == id && due != null && year <= due! ? 4 : null;
      case CouncilAction.scholarship:
        return !p.sponsored && p.age(year) >= 6 && p.age(year) < 23 ? 3 : null;
      case CouncilAction.mediate:
        return lastMediation != year && board.contains(id) && id != leader.id
            ? 2
            : null;
      case CouncilAction.petition:
        return stage == CivicStage.community &&
                year >= 1940 &&
                generations >= 3 &&
                fluency >= .35 &&
                cohesion >= 70 &&
                !crisis
            ? 15
            : null;
      case CouncilAction.referendum:
        return stage == CivicStage.autonomy &&
                !crisis &&
                year >= (referendumYear ?? autonomyYear!) + 5
            ? 10
            : null;
      case CouncilAction.budget:
        return stage == CivicStage.republic && lastBudget != year ? 5 : null;
    }
  }

  Commonwealth act(
    CouncilAction action,
    int id, {
    double fluency = 0,
    bool crisis = false,
  }) {
    if (cost(action, id, fluency: fluency, crisis: crisis) == null) {
      throw StateError('Tindakan tidak tersedia');
    }
    final edit = _Session(this);
    final p = people[id];
    switch (action) {
      case CouncilAction.support:
        edit.program = p.study;
        edit.chosenYear = year;
        edit.record(id, 'Usul diterima • ${p.study.title}', rapport: 10);
        final rival = proposers.firstWhere((other) => other.id != id);
        final loss = rival.trait == 0
            ? 15
            : rival.trait == 3
            ? 4
            : rival.trait == 5
            ? 2
            : 9;
        edit.record(
          rival.id,
          'Kalah sidang melawan ${p.name}.',
          rapport: -loss,
        );
        edit.life._boost(_training[p.study.index], 4);
        if (rival.id != life.actor) edit.relate(rival.id, life.actor, -4);
        edit.dissenter = rival.id;
        edit.relate(rival.id, id, -loss);
        edit.relate(id, rival.id, -3);
        edit.cohesion += rival.trust < 45 ? -6 : 2;
        edit.log(
          '${p.name} memenangkan sidang. ${rival.name} kehilangan $loss kepercayaan.',
        );
      case CouncilAction.endorse:
        edit.nominee = id;
        edit.record(id, 'Mendapat dukungan untuk suksesi.', rapport: 4);
        edit.log('${p.name} didukung untuk pemilihan berikutnya.');
      case CouncilAction.pledge:
        edit.due = year + 2;
        edit.record(
          id,
          'Dijanjikan dana untuk program ${p.study.cause}.',
          rapport: 8,
        );
        edit.life._rep(5);
        edit.log('Janji kepada ${p.name} • 4 CIP paling lambat ${edit.due}.');
      case CouncilAction.fulfill:
        edit.due = null;
        edit.dissenter = null;
        edit.record(id, 'Dana untuk ${p.study.cause} diterima.', rapport: 8);
        edit.cohesion += 6;
        edit.life._rep(5);
        edit.log('Janji kepada ${p.name} ditepati. Kohesi +6.');
      case CouncilAction.scholarship:
        final mentor = delegates
            .where((a) => a.id != id)
            .reduce(
              (a, b) =>
                  a.skill(p.study.index) >= b.skill(p.study.index) ? a : b,
            );
        edit.people[id] = p.update(
          mentor: mentor.id,
          sponsored: true,
          rapport: 10,
          note: '$year · Beasiswa ${p.study.label} bersama ${mentor.name}.',
        );
        edit.record(mentor.id, 'Membimbing ${p.name}.', rapport: 3);
        edit.log('${p.name} menerima beasiswa. Mentor • ${mentor.name}.');
      case CouncilAction.mediate:
        edit.lastMediation = year;
        for (final other in board.where((other) => other != id)) {
          edit.relate(id, other, 6);
          edit.relate(other, id, 3);
        }
        edit.record(id, 'Berdamai dengan ${leader.name}.', rapport: 12);
        edit.cohesion += 4;
        edit.log('${leader.name} dan ${p.name} mencapai kesepakatan.');
      case CouncilAction.petition:
        edit.stage = CivicStage.autonomy;
        edit.autonomyYear = year;
        edit.log(
          'Perjanjian otonomi wilayah markas disahkan. Referendum tersedia setelah lima tahun.',
        );
      case CouncilAction.referendum:
        final vote = support(fluency);
        edit.referendumYear = year;
        if (vote > 50) {
          edit.stage = CivicStage.republic;
          edit.log(
            'Republik ${title.trim()} berdiri dengan $vote% suara. Mandat publik mengikuti konstitusi wilayah.',
          );
        } else {
          edit.log(
            'Referendum ditolak ($vote%). Pemungutan berikutnya paling cepat ${year + 5}.',
          );
        }
      case CouncilAction.budget:
        edit.lastBudget = year;
        edit.cohesion += 5;
        edit.log(
          'Sekolah dwibahasa menerima dana. Kohesi +5 dan wibawa akademik +1.',
        );
    }
    return edit.finish();
  }

  Commonwealth advance(
    int target, {
    Constituency district = const Constituency(),
  }) {
    var current = this;
    while (current.year < target) {
      if (district.government != null) {
        current = current.underCharter(district.government!);
      }
      current =
          (_Session(current)
                ..newYear()
                ..politicalYear(district))
              .finish();
    }
    return current;
  }

  Map<String, dynamic> toJson() => {
    'life': life.toJson(),
    'title': title,
    'year': year,
    'seed': seed,
    'charter': charter.name,
    'board': board,
    'people': people.map((p) => p.toJson()).toList(),
    'archive': archive,
    'term': term,
    'program': program?.index,
    'chosenYear': chosenYear,
    'nominee': nominee,
    'dissenter': dissenter,
    'due': due,
    'lastMediation': lastMediation,
    'cohesion': cohesion,
    'stage': stage.name,
    'autonomyYear': autonomyYear,
    'referendumYear': referendumYear,
    'lastBudget': lastBudget,
  };
  factory Commonwealth.fromJson(Map<String, dynamic> j) {
    final roster = [for (final p in j['people']) Citizen.fromJson(p)];
    final actor = roster.first.alive ? roster.first : roster[j['board'].first];
    final life = j['life'] == null
        ? PoliticalLife.start(
            Origin.teachers,
            Movement.association,
            Ambition.nation,
            Creed.reform,
            actor.study,
            actor: actor.id,
            year: j['year'],
          )
        : PoliticalLife.fromJson(j['life']);
    if (life.movement == Movement.party && j['life']?['party'] == null) {
      life.party._found(j['board'].first, j['year']);
    }
    return Commonwealth._(
      life: life,
      title: j['title'],
      year: j['year'],
      seed: j['seed'],
      charter: Charter.values.byName(j['charter']),
      board: List<int>.from(j['board']),
      people: roster,
      archive: List<String>.from(j['archive']),
      term: j['term'],
      chosenYear: j['chosenYear'],
      nominee: j['nominee'],
      dissenter: j['dissenter'],
      due: j['due'],
      lastMediation: j['lastMediation'],
      cohesion: j['cohesion'],
      program: j['program'] == null ? null : Discipline.values[j['program']],
      stage: CivicStage.values.byName(j['stage']),
      autonomyYear: j['autonomyYear'],
      referendumYear: j['referendumYear'],
      lastBudget: j['lastBudget'],
    );
  }
}

/// Mutable only during one transaction. Earlier snapshots remain unchanged.
class _Session {
  final Commonwealth old;
  final PoliticalLife life;
  final List<Citizen> people;
  final List<int> board;
  final List<String> archive;
  int year, term, cohesion, chosenYear, lastMediation, lastBudget;
  int? nominee, autonomyYear, referendumYear, dissenter, due;
  Discipline? program;
  CivicStage stage;
  _Session(this.old)
    : life = PoliticalLife.fromJson(old.life.toJson()),
      people = [...old.people],
      board = [...old.board],
      archive = [...old.archive],
      year = old.year,
      term = old.term,
      cohesion = old.cohesion,
      chosenYear = old.chosenYear,
      lastMediation = old.lastMediation,
      lastBudget = old.lastBudget,
      nominee = old.nominee,
      dissenter = old.dissenter,
      due = old.due,
      autonomyYear = old.autonomyYear,
      referendumYear = old.referendumYear,
      program = old.program,
      stage = old.stage;
  void record(int id, String text, {int rapport = 0}) {
    people[id] = people[id].update(rapport: rapport, note: '$year · $text');
  }

  void log(String text) => archive.insert(0, '$year · $text');

  void relate(int id, int other, int change) {
    final p = people[id];
    people[id] = p.update(
      ties: {...p.ties, other: ((p.ties[other] ?? 0) + change).clamp(-60, 60)},
    );
  }

  void newYear() {
    year++;
    final rng = Random(old.seed + year * 997);
    Citizen recruit(int birth, {int? parent, int? partner}) {
      final id = people.length;
      final family = parent == null
          ? _surnames[id % _surnames.length]
          : people[parent].surname;
      final name = '${_names[(id * 7 + old.seed) % _names.length]} $family';
      return Citizen(
        id: id,
        name: name,
        born: birth,
        parent: parent,
        partner: partner,
        study: Discipline.values[rng.nextInt(6)],
        trait: rng.nextInt(6),
        portrait: id + 50,
        memories: ['$birth · Lahir di keluarga $family.'],
      );
    }

    for (final initial in old.people.where((p) => p.alive)) {
      final i = initial.id;
      final age = initial.age(year);
      if (age >= 95 || (age >= 68 && rng.nextInt(150) < age - 65)) {
        people[i] = initial.update(
          died: year,
          note: '$year · Wafat pada usia $age tahun.',
        );
        if (nominee == i) nominee = null;
        log('${initial.name} wafat pada usia $age tahun.');
        continue;
      }
      if (age == 6) record(i, 'Mulai sekolah.');
      if (age == 18) record(i, 'Mendalami ${initial.study.label}.');
      if (age == 23) record(i, 'Memulai karier sebagai ${initial.study.job}.');
      if (age >= 18 && age < 75) {
        people[i] = people[i].update(
          training: age < 23 && !initial.sponsored ? 0 : 1,
        );
      }
      // The active household may raise two heirs. Spouses do not
      // independently spawn a duplicate generation.
      if ((i < 5 || initial.parent != null) &&
          (i != life.actor || !life.deferMarriage) &&
          initial.partner == null &&
          age >= 25 + (old.seed + i * 3) % 8 &&
          (i >= 5 || year >= 1901 + (old.seed + i * 3) % 5)) {
        final partner = recruit(year - max(24, min(60, age - 2)), partner: i);
        people.add(partner);
        people[i] = people[i].update(
          partner: partner.id,
          note: '$year · Menikah dengan ${partner.name}.',
        );
        record(partner.id, 'Menikah dengan ${initial.name}.');
        log('${initial.name} menikah dengan ${partner.name}.');
      }
      final spouse = people[i].partner;
      if (spouse != null &&
          i < spouse &&
          age >= 28 + (old.seed + i * 3) % 9 &&
          initial.partner != null &&
          people[spouse].alive &&
          (people.every((p) => p.parent != i) ||
              (i == life.actor &&
                  people.where((p) => p.parent == i).length == 1 &&
                  people.firstWhere((p) => p.parent == i).age(year) >= 4))) {
        final child = recruit(year, parent: i);
        people.add(child);
        final verb = age > 45 ? 'mengadopsi' : 'menyambut kelahiran';
        for (final parent in [i, spouse]) {
          record(parent, 'Keluarga $verb ${child.name}.');
        }
        log('${initial.name} dan ${people[spouse].name} $verb ${child.name}.');
      }
      if (age == 40 && initial.sponsored) {
        record(
          i,
          'Menerbitkan karya utama di bidang ${initial.study.label}.',
          rapport: 6,
        );
        log(
          '${initial.name}, alumni beasiswa, menerbitkan karya ${initial.study.label}.',
        );
        cohesion += 3;
      }
    }
    if (dissenter != null) {
      final p = people[dissenter!];
      if (!p.alive) {
        if (due != null) log('Janji berakhir setelah ${p.name} wafat.');
        due = null;
        dissenter = null;
      } else if (due != null && year > due!) {
        record(p.id, 'Janji dana tidak ditepati.', rapport: -25);
        cohesion -= 8;
        life._rep(-8);
        log('Janji kepada ${p.name} dilanggar. Kepercayaan −25 dan kohesi −8.');
        due = null;
        dissenter = null;
      }
    }
    final leaderLeft = !people[board.first].alive;
    final election = year >= term + 5 || leaderLeft;
    final departing = <int>{};
    for (int seat = 0; seat < board.length; seat++) {
      final p = people[board[seat]];
      final resign = p.trust < 30 && seat != 0;
      if (p.alive &&
          !resign &&
          (p.age(year) < 75 || (seat == 0 && old.lifetime))) {
        continue;
      }
      departing.add(p.id);
      if (p.alive) {
        final reason = resign
            ? 'Mundur setelah konflik pengurus'
            : 'Purnatugas';
        record(p.id, '$reason.');
        log('${p.name} • $reason.');
        if (resign) cohesion -= 6;
      }
      final pool = people
          .where(
            (c) =>
                c.alive &&
                c.age(year) >= 23 &&
                c.age(year) < 70 &&
                c.trust >= 30 &&
                !board.contains(c.id) &&
                !departing.contains(c.id),
          )
          .toList();
      pool.sort((a, b) => b.score(year).compareTo(a.score(year)));
      if (pool.isEmpty) {
        final outsider = recruit(year - 30);
        people.add(outsider);
        pool.add(outsider);
      }
      board[seat] = pool.first.id;
      record(board[seat], 'Mengisi kursi ${offices[seat]}.');
      log(
        '${pool.first.name} menggantikan ${p.name} di kursi ${offices[seat]}.',
      );
    }
    if (nominee != null && !board.contains(nominee)) nominee = null;
    if (election || old.leader.id != board.first) {
      if (due != null) {
        log('Kongres baru membatalkan janji lama. Kohesi −4.');
        cohesion -= 4;
      }
      due = null;
      dissenter = null;
      term = year;
      if (program == null) cohesion -= 2;
      program = null;
      if (!old.lifetime || leaderLeft) {
        int score(int id) =>
            people[id].score(year) +
            4 * people[id].following +
            (id == nominee ? 35 : 0);
        final ballot = finish();
        final votes = board.map((id) => ballot.voteOf(people[id])).toList();
        int votesFor(int id) => votes.where((v) => v == id).length;
        final winner = board.reduce(
          (a, b) => votesFor(a) == votesFor(b)
              ? (score(a) >= score(b) ? a : b)
              : (votesFor(a) > votesFor(b) ? a : b),
        );
        for (final voter in board) {
          record(
            voter,
            'Memilih ${people[votes[board.indexOf(voter)]].name} di kongres.',
          );
        }
        final seat = board.indexOf(winner);
        board[seat] = board.first;
        board[0] = winner;
        if (nominee != null && winner != nominee) {
          record(
            nominee!,
            'Kalah pemilihan meski didukung ketua.',
            rapport: -8,
          );
        }
        nominee = null;
        const job = 'Ketua';
        record(winner, 'Terpilih sebagai $job.', rapport: 5);
        log(
          '$job terpilih • ${people[winner].name} (${votesFor(winner)}/5 suara). Agenda baru menunggu.',
        );
      } else {
        log(
          'Sidang lima tahunan. ${people[0].name} tetap memimpin sesuai piagam.',
        );
      }
    }
  }

  Commonwealth finish() => Commonwealth._(
    life: life,
    title: old.title,
    seed: old.seed,
    charter: old.charter,
    people: people,
    board: board,
    archive: archive,
    year: year,
    term: term,
    chosenYear: chosenYear,
    cohesion: cohesion.clamp(0, 100),
    lastMediation: lastMediation,
    program: program,
    nominee: nominee,
    dissenter: dissenter,
    due: due,
    stage: stage,
    autonomyYear: autonomyYear,
    referendumYear: referendumYear,
    lastBudget: lastBudget,
  );
}
