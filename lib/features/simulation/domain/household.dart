part of 'commonwealth.dart';

enum Estate {
  firm('Rumah dagang', Move.enterprise, Power.economy),
  paper('Surat kabar', Move.print, Power.press),
  school('Sekolah rakyat', Move.teach, Power.schools);

  const Estate(this.label, this.start, this.power);
  final String label;
  final Move start;
  final Power power;

  String? interruption(Constituency district, PoliticalLife life) {
    if (district.crisis) return 'Krisis di markas';
    if (this == firm &&
        life.network.trust(Bloc.union) < 25 &&
        !life._laws.contains(Move.labor)) {
      return 'Mogok buruh';
    }
    if (this == paper &&
        !life._laws.contains(Move.liberty) &&
        district.regime.appointed &&
        life.network.trust(Bloc.order) < 25) {
      return 'Sensor pemerintah';
    }
    if (this == school && district.restrictedSchools) {
      return 'Kuota bahasa asing';
    }
    return null;
  }

  int revenue(Constituency d) => switch (this) {
    firm => 8 + 2 * min<int>(6, d.treaties) + (d.rail ? 4 : 0),
    paper => (d.digital ? 4 : 10) + (d.radio ? 4 : 0),
    school => d.multilingual ? 8 : 0,
  };
}

extension FamilyLife on Commonwealth {
  Citizen? get spouse =>
      player.partner == null ? null : people[player.partner!];

  /// Preview and acceptance have the same stable name even if another
  /// household recruits someone before the player acts.
  Citizen proposal(Move m) {
    final trade = m == Move.marryTrade;
    final index = seed + player.id * 7 + (trade ? 0 : 5);
    final name = _names[index % _names.length];
    final family = _surnames[index % _surnames.length];
    final surname = family == player.surname
        ? _surnames[(index + 1) % _surnames.length]
        : family;
    return Citizen(
      id: people.length,
      name: '$name $surname',
      born: player.born + (trade ? -3 : 0),
      portrait: index % 48 + 50,
      study: trade ? Discipline.finance : Discipline.administration,
      trait: trade ? 1 : 0,
      partner: player.id,
      memories: ['$year · Menikah dengan ${player.name}.'],
    );
  }

  bool supportsAutonomy(Constituency d) =>
      d.dependent &&
      life._estates.containsKey(Estate.school) &&
      Estate.school.interruption(d, life) == null &&
      (life.movement == Movement.independence ||
          life.power(Power.culture) >= 45);
  int estateIncome(Constituency d) => life.estates.keys
      .where((a) => a.interruption(d, life) == null)
      .fold(0, (total, a) => total + a.revenue(d));
  int incomeIn(Constituency d) =>
      life.income + (d.government?.personalIncome ?? 0) + estateIncome(d);
}

extension _Household on _Session {
  void _marry(Move m) {
    final applicant = finish().proposal(m);
    final actor = life.actor;
    people.add(applicant);
    people[actor] = people[actor].update(partner: applicant.id);
    record(actor, 'Menikah dengan ${applicant.name}.');
    relate(actor, applicant.id, 12);
    relate(applicant.id, actor, 12);
    final trade = m == Move.marryTrade;
    final forBloc = trade ? Bloc.industry : Bloc.union;
    final against = trade ? Bloc.union : Bloc.industry;
    life.network._shift(
      forBloc,
      15,
      year,
      'Pernikahan dengan ${applicant.name}',
    );
    life.network._shift(against, -10, year, 'Menentang aliansi keluarga');
    politicalNote(
      '${people[actor].name} menikah dengan ${applicant.name}. ${forBloc.label} mendukung aliansi ini.',
    );
  }

  void _householdYear(Constituency d) {
    final c = finish();
    life._money += c.incomeIn(d);
    for (final asset in life.estates.keys) {
      final reason = asset.interruption(d, life);
      if (reason != null) {
        if (life._suspended.add(asset)) {
          politicalNote(
            '${asset.label} berhenti • $reason. Pendapatan dan pengaruh tahunan terhenti.',
          );
        }
      } else {
        if (life._suspended.remove(asset)) {
          politicalNote('${asset.label} beroperasi kembali.');
        }
        life._boost(asset.power, 1);
      }
    }
    final partner = c.spouse;
    if (partner == null || !partner.alive || !c.player.alive || year % 3 != 0) {
      return;
    }
    // The spouse advocates their own cause regardless of the player's office.
    final goal = partner.constituency;
    final active = old.life._used.contains(goal.campaign);
    final next = active ? 6 : -3;
    relate(partner.id, c.player.id, next);
    final backing = people[partner.id].ties[c.player.id] ?? 0;
    final power = goal.campaign.power!;
    final help = backing >= 0;
    if (help) life._boost(power, 2);
    final line = help
        ? '${partner.name} menggalang ${goal.label}. ${power.label} +2.'
        : '${partner.name} menarik dukungan ${goal.label}. Usulan • ${goal.campaign.title}.';
    record(partner.id, line);
    politicalNote(line);
  }
}
