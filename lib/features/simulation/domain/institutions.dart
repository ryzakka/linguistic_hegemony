import 'dart:math';
import '../../map/domain/atlas.dart';

part 'institutions_1900.dart';

enum Regime {
  republic('Republik presidensial', 'Presiden'),
  restricted('Republik elite', 'Presiden'),
  parliamentary('Republik parlementer', 'Perdana Menteri'),
  federal('Republik direktorial', 'Anggota Dewan Federal'),
  crown('Monarki parlementer', 'Perdana Menteri'),
  imperial('Monarki konstitusional eksekutif', 'Kepala kabinet'),
  absolute('Monarki otokratis', 'Menteri utama'),
  council('Pemerintahan dewan', 'Ketua dewan'),
  colonial('Administrasi kolonial', 'Gubernur'),
  protectorate('Protektorat', 'Penguasa setempat'),
  autonomous('Pemerintahan sendiri', 'Perdana Menteri daerah');

  const Regime(this.label, this.executive);
  final String label, executive;
  bool get palace => this == absolute || this == imperial;
  bool get dependent =>
      this == colonial || this == protectorate || this == autonomous;
  bool get local => this == colonial || this == protectorate;
  bool get appointed => this == absolute || this == council || local;
  String get session => switch (this) {
    absolute => 'Audiensi istana',
    council => 'Musyawarah',
    colonial => 'Delegasi daerah',
    protectorate => 'Dewan penasihat',
    autonomous => 'Sidang daerah',
    _ => 'Pemilu',
  };
  int get threshold => switch (this) {
    restricted => 58,
    absolute => 45,
    council => 60,
    _ => 51,
  };
  String get requirements => local
      ? 'Raih 25 dukungan untuk merundingkan otonomi daerah.'
      : '$executive • $threshold dukungan${palace ? " dan restu istana 50" : ""}.';
}

enum Economy {
  industry('Industri', 80, 76, 25),
  trade('Perdagangan', 60, 70, 32),
  farm('Pertanian', 32, 45, 10),
  export('Ekspor hasil bumi', 42, 43, 26),
  pastoral('Peternakan dan kafilah', 22, 31, 12);

  const Economy(this.label, this.output, this.cash, this.exposure);
  final String label;
  final int output, cash, exposure;
}

enum Forces {
  navy('Armada dan ekspedisi', 76, 17),
  conscript('Wajib militer', 71, 16),
  regular('Tentara tetap', 56, 12),
  militia('Milisi daerah', 39, 7),
  garrison('Garnisun kolonial', 45, 10);

  const Forces(this.label, this.strength, this.cost);
  final String label;
  final int strength, cost;
}

/// Dates after January 1900 are campaign parameters, never scripted regime changes.
class Foundation {
  final Regime regime;
  final Economy economy;
  final Forces forces;
  final String charter;
  final int term, first;
  final String? monarch;
  final int succession;
  final String? heir;
  const Foundation(
    this.regime,
    this.economy,
    this.forces,
    this.charter, {
    this.term = 5,
    this.first = 1905,
    this.monarch,
    this.succession = 1920,
    this.heir,
  });
}

enum StateOrder {
  franchise(10),
  constitution(20),
  levy(0),
  relief(0),
  works(24),
  mobilize(18),
  standDown(0);

  const StateOrder(this.cost);
  final int cost;
}

/// One fiscal ledger per polity, shared by its internal map subdivisions.
/// Numbers are game indices, not estimates of GDP, population or troop counts.
class Government {
  final String id;
  final Regime regime;
  final int cash, output, strength, fatigue, legitimacy, access, levy;
  final int generation, first, term;
  final bool mobilized;
  final int? revision;
  final String report;
  const Government._(
    this.id,
    this.regime,
    this.cash,
    this.output,
    this.strength,
    this.fatigue,
    this.legitimacy,
    this.access,
    this.levy,
    this.generation,
    this.first,
    this.term,
    this.mobilized,
    this.revision,
    this.report,
  );

  factory Government.start(String id) {
    final info = foundations[id]!;
    final access = switch (info.regime) {
      Regime.absolute || Regime.colonial || Regime.protectorate => 10,
      Regime.restricted || Regime.imperial => 30,
      Regime.federal || Regime.parliamentary => 65,
      _ => 45,
    };
    return Government._(
      id,
      info.regime,
      info.economy.cash,
      info.economy.output,
      info.forces.strength,
      0,
      60,
      access,
      2,
      0,
      info.first,
      info.term,
      false,
      null,
      '',
    );
  }
  Foundation get base => foundations[id]!;
  String get charter => revision == null
      ? base.charter
      : '${regime == Regime.republic ? "Konstitusi kemerdekaan" : "Piagam parlementer"} $revision';
  String? get sovereign {
    if (base.monarch == null || regime == Regime.republic) return null;
    if (generation == 0) return base.monarch;
    if (generation == 1 && base.heir != null) return base.heir;
    return 'Penerus takhta ke-$generation';
  }

  int get nextSuccession => base.succession + generation * 24;
  bool due(int year) => year >= first && (year - first) % term == 0;
  int nextSession(int year) =>
      year < first ? first : year + term - (year - first) % term;
  bool offer(int year) => nextSession(year) - year == min(3, term - 1);
  int get personalIncome => (output - 40) ~/ 3 - (levy - 2) * 6 - fatigue ~/ 6;
  int get defenseCost => base.forces.cost + (mobilized ? 12 : 0);
  int get strain =>
      (levy - 2) * 2 +
      fatigue ~/ 15 +
      (cash < 0 ? 5 : 0) +
      (legitimacy < 35 ? 3 : 0) -
      (access >= 65 ? 2 : 0);
  int get coupThreshold =>
      (65 + legitimacy ~/ 5 - strength ~/ 6 + (regime.palace ? -5 : 4)).clamp(
        50,
        90,
      );
  int get billThreshold => regime.threshold;
  String get overview =>
      '${regime.label}  ·  ${regime.session} ${nextSession(1900)}\n${regime.requirements}';
  String? restriction(StateOrder order) {
    if (order == StateOrder.franchise && access >= 90) {
      return 'Partisipasi sudah maksimal.';
    }
    if (order == StateOrder.constitution &&
        !(regime.palace || regime == Regime.restricted)) {
      return 'Piagam ini tidak dapat diubah lewat jalur tersebut.';
    }
    if (order == StateOrder.works && output >= 100) {
      return 'Produksi sudah maksimal.';
    }
    if (order == StateOrder.relief && levy <= 1) return 'Pajak sudah minimal.';
    if (order == StateOrder.levy && levy >= 4) return 'Pajak sudah maksimal.';
    if (order == StateOrder.mobilize && mobilized) {
      return 'Pasukan sudah dikerahkan.';
    }
    if (order == StateOrder.standDown && !mobilized) {
      return 'Pasukan belum dikerahkan.';
    }
    if (order.cost > 0 && cash < order.cost) {
      return 'Kas negara perlu ${order.cost} unit.';
    }
    return null;
  }

  Government apply(StateOrder order, int year) {
    final reason = restriction(order);
    if (reason != null) throw StateError(reason);
    final reform = order == StateOrder.constitution;
    final newRegime = regime == Regime.restricted
        ? Regime.parliamentary
        : Regime.crown;
    final deploy = order == StateOrder.mobilize;
    final recall = order == StateOrder.standDown;
    final tax = order == StateOrder.levy;
    final relief = order == StateOrder.relief;
    final expand = order == StateOrder.franchise;
    return Government._(
      id,
      reform ? newRegime : regime,
      cash - order.cost + (tax ? 15 : 0),
      min(100, output + (order == StateOrder.works ? 12 : 0)),
      (strength +
              (deploy
                  ? 18
                  : recall
                  ? -18
                  : 0))
          .clamp(0, 100),
      max(0, fatigue - (recall ? 15 : 0)),
      (legitimacy +
              (tax
                  ? -10
                  : relief || expand
                  ? 6
                  : reform
                  ? -8
                  : 0))
          .clamp(0, 100),
      min(
        90,
        access +
            (expand
                ? 15
                : reform
                ? 25
                : 0),
      ),
      levy +
          (tax
              ? 1
              : relief
              ? -1
              : 0),
      generation,
      reform ? year + 4 : first,
      reform ? 4 : term,
      deploy || (!recall && mobilized),
      reform ? year : revision,
      report,
    );
  }

  Government independent(int year) => Government._(
    id,
    Regime.republic,
    cash,
    output,
    strength,
    fatigue,
    60,
    max(45, access),
    levy,
    0,
    year + 4,
    4,
    mobilized,
    year,
    'Kedaulatan diakui. Pemilu pertama pada ${year + 4}.',
  );

  Government advance(
    int year, {
    required bool war,
    required bool blockade,
    required bool crisis,
    required int tension,
    required bool managed,
    required int transfers,
    required int market,
    int productionShock = 0,
    int readinessShock = 0,
    int legitimacyShock = 0,
    String? pressureReport,
  }) {
    final succession = sovereign != null && year >= nextSuccession;
    final aiDeploy =
        !managed && war && !mobilized && cash >= 18 && fatigue < 55;
    final aiRecall =
        !managed && mobilized && (!war || fatigue >= 70 || cash < 0);
    final deployed = aiDeploy || (mobilized && !aiRecall);
    final taxes = !managed && cash < 0
        ? min(4, levy + 1)
        : !managed && cash > 90 && levy > 2
        ? levy - 1
        : levy;
    // A mandate also changes policy in countries without a player cabinet.
    final assembly = !managed && due(year) && !war;
    final concession =
        assembly && !regime.palace && tension >= 35 && access < 85;
    final patronage = assembly && regime.palace && cash >= 30 && strength < 85;
    final investment =
        !managed && cash >= 70 && output < 90 && !war && !patronage ? 15 : 0;
    final loss = (blockade ? base.economy.exposure : 0) + (crisis ? 6 : 0);
    final income = 14 + output * taxes ~/ 8 + market - loss;
    final spending =
        6 +
        base.forces.cost +
        (deployed ? 12 : 0) +
        (war ? 14 : 0) +
        investment +
        (patronage ? 10 : 0) +
        (aiDeploy ? 18 : 0);
    final balance = income + transfers - spending;
    final reserve = (cash + balance).clamp(-150, 500);
    final exhaustion =
        (fatigue +
                (war
                    ? 11
                    : deployed
                    ? 5
                    : -7))
            .clamp(0, 100);
    final production =
        (output +
                productionShock +
                (investment > 0 ? 5 : 0) +
                (market > 1 ? 1 : 0) -
                (war ? 4 : 0) -
                (loss ~/ 6) -
                (reserve < 0 ? 2 : 0) -
                (taxes - 2))
            .clamp(5, 100);
    final troops =
        (strength +
                readinessShock +
                (patronage ? 8 : 0) +
                (aiDeploy
                    ? 18
                    : aiRecall
                    ? -18
                    : 0) +
                (war
                    ? -6
                    : strength < base.forces.strength
                    ? 3
                    : 0) -
                (reserve < 0 ? 5 : 0))
            .clamp(0, 100);
    final support =
        (legitimacy +
                legitimacyShock +
                (concession ? 8 : 0) +
                (tension < 35 ? 1 : -2) -
                (succession ? 12 : 0) -
                (reserve < 0 ? 5 : 0) -
                (taxes - 2) * 2 -
                (exhaustion ~/ 20))
            .clamp(0, 100);
    final report =
        '$year · Penerimaan $income · Belanja $spending · Transfer $transfers · Saldo ${balance >= 0 ? "+" : ""}$balance'
        '${patronage
            ? " · Istana memperkuat pasukan"
            : concession
            ? " · Dewan memperluas perwakilan"
            : ""}'
        '${pressureReport == null ? "" : " · $pressureReport"}'
        '${war ? " · Perang" : ""}${blockade ? " · Blokade" : ""}${investment > 0 ? " · Investasi" : ""}';
    final next = Government._(
      id,
      regime,
      reserve,
      production,
      troops,
      exhaustion,
      support,
      access + (concession ? 5 : 0),
      taxes,
      generation + (succession ? 1 : 0),
      first,
      term,
      deployed,
      revision,
      report,
    );
    if (!managed &&
        support < 30 &&
        tension >= 50 &&
        (regime.palace || regime == Regime.restricted) &&
        reserve >= 20) {
      return next.apply(StateOrder.constitution, year);
    }
    return next;
  }

  Map<String, dynamic> toJson() => {
    'form': regime.name,
    'cash': cash,
    'output': output,
    'strength': strength,
    'fatigue': fatigue,
    'legitimacy': legitimacy,
    'access': access,
    'tax': levy,
    'generation': generation,
    'first': first,
    'term': term,
    'mobilized': mobilized,
    'revision': revision,
    'report': report,
  };
  factory Government.fromJson(String id, Map<String, dynamic> j) =>
      Government._(
        id,
        Regime.values.byName(j['form']),
        j['cash'],
        j['output'],
        j['strength'],
        j['fatigue'],
        j['legitimacy'],
        j['access'],
        j['tax'],
        j['generation'],
        j['first'],
        j['term'],
        j['mobilized'],
        j['revision'],
        j['report'],
      );
}
