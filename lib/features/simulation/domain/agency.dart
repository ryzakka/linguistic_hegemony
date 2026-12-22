part of 'commonwealth.dart';

/// A character's political base survives defeat and transfers of office.
enum Constituents {
  teachers('Persatuan guru', Move.teach),
  communities('Perhimpunan lintas iman', Move.assembly),
  workers('Serikat pekerja', Move.organize),
  merchants('Kamar dagang', Move.enterprise),
  editors('Persatuan redaktur', Move.print),
  cultural('Perkumpulan bahasa', Move.festival);

  const Constituents(this.label, this.campaign);
  final String label;
  final Move campaign;
}

extension PersonalPolitics on Citizen {
  Constituents get constituency => Constituents.values[study.index];
  String get aim => switch (trait) {
    0 => 'Memperjuangkan program anggota',
    1 => 'Mencari modal untuk perkumpulan',
    2 => 'Merebut kursi ketua',
    3 => 'Mendamaikan pengurus yang berseteru',
    4 => 'Memperluas pengaruh profesinya',
    _ => 'Melindungi sekutu terdekat',
  };
}

enum Motive {
  confidence('Merasa diabaikan', Move.meet),
  principle('Menuntut tindakan nyata', null),
  refusal('Menolak perundingan', null),
  leadership('Mengincar kursi ketua', Move.backChallenger),
  funds('Kekurangan modal', Move.grant),
  grievance('Menuntut pemulihan nama baik', Move.reconcile);

  const Motive(this.label, this.remedy);
  final String label;
  final Move? remedy;
}

extension PublicLife on Commonwealth {
  // Historical treatment matters more than temperament. Do not translate
  // strings from the memory log back into simulation state.
  Motive motiveOf(Citizen member) {
    if ((member.ties[player.id] ?? 0) <= -15 ||
        member.trait == 0 && ideology(member) != life.creed) {
      return Motive.refusal;
    }
    if ((member.ties[player.id] ?? 0) < 0 ||
        member.trust < 48 ||
        dissenter == member.id && due != null) {
      return Motive.grievance;
    }
    return switch (member.trait) {
      0 || 4 => Motive.principle,
      1 => Motive.funds,
      2 when member.following > 0 || member.id == life.ally =>
        Motive.leadership,
      _ => Motive.confidence,
    };
  }

  int get grassrootsVotes => partners.fold(0, (total, member) {
    final backing = loyalty(member);
    return total +
        (member.id == challenger.id || backing < 55
            ? -member.following
            : backing >= 70
            ? member.following
            : 0);
  });

  String get constituencyNews =>
      life.lastInitiative ?? 'Belum ada kegiatan pengurus.';
}

extension _Organizers on _Session {
  // One public contest every two years. Members seek an ally of their
  // own, even in a campaign where the player never takes a turn.
  void _mobilizeMembers(Constituency d) {
    if (year.isOdd) return;
    final c = finish();
    final pool = c.partners;
    int initiative(Citizen p) =>
        p.skill(Discipline.politics.index) ~/ 4 +
        (p.trait == 2 ? 5 : 0) +
        (p.study == program ? 6 : 0) +
        (p.trait == 0 && d.dependent ? 5 : 0) +
        (p.study == Discipline.finance && d.crisis ? -8 : 0) -
        6 * p.following +
        (year ~/ 2 + p.id * 3 + old.seed) % 9;
    final actor = pool.reduce((a, b) => initiative(a) >= initiative(b) ? a : b);
    final others = pool.where((p) => p.id != actor.id);
    int match(Citizen p) =>
        actor.affinity(p) +
        (c.ideology(p) == c.ideology(actor) ? 14 : 0) +
        (p.trait == 3 ? 8 : 0) +
        p.following * 2;
    final rival = others.reduce((a, b) => match(a) <= match(b) ? a : b);
    final repair = actor.trait == 3 && match(rival) < 0;
    final partner = repair
        ? rival
        : others.reduce((a, b) => match(a) >= match(b) ? a : b);
    final accepts =
        repair || partner.affinity(actor) >= 0 && partner.trait != 2;
    final change = accepts ? 8 : -6;
    final base = actor.constituency.label;
    final result = repair
        ? '${actor.name} berdamai dengan ${partner.name} lewat $base.'
        : accepts
        ? '${actor.name} mengajak ${partner.name} memperluas $base.'
        : '${partner.name} menolak ajakan ${actor.name} bergabung dengan $base.';
    relate(actor.id, partner.id, change);
    relate(partner.id, actor.id, change);
    final winner = accepts ? actor : partner;
    people[winner.id] = people[winner.id].update(
      following: min(4, winner.following + 1),
    );
    if (actor.trait == 2 && accepts && rival.id != partner.id) {
      relate(rival.id, actor.id, -6);
      record(rival.id, 'Menentang kubu ${actor.name}.');
    }
    record(actor.id, result);
    record(partner.id, result);
    final report =
        '$result Basis ${winner.name} kini ${people[winner.id].following}/4.';
    life._lastInitiative = '$year · $report';
    politicalNote(report);
  }

  void _passOnTies(Citizen previous, Citizen successor) {
    for (final id in board) {
      if (id == successor.id || id == previous.id) continue;
      final weight = (people[id].ties[previous.id] ?? 0) ~/ 2;
      if (weight == 0) continue;
      relate(id, successor.id, weight);
      record(
        id,
        'Mengingat ${weight > 0 ? "jasa" : "perselisihan dengan"} ${previous.name} saat menyambut ${successor.name}.',
      );
    }
  }
}
