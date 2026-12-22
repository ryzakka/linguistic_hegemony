import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/commonwealth.dart';
import '../domain/country.dart';
import '../domain/game_state.dart';
import '../domain/institutions.dart';
import 'atlas_ui.dart';
import 'commonwealth_screen.dart';
import 'founding.dart';
import 'game_controller.dart';
import 'political_art.dart';

part 'faction_desk.dart';
part 'chambers.dart';
part 'intrigue_desk.dart';

class PoliticsScreen extends ConsumerStatefulWidget {
  const PoliticsScreen({super.key});
  @override
  ConsumerState<PoliticsScreen> createState() => _PoliticsState();
}

class _PoliticsState extends ConsumerState<PoliticsScreen> {
  int page = 0;
  _File file = _File.plot;
  bool returnToFile = false;

  void openFile(_File next) {
    file = next;
    select(7);
  }

  _Room? room;
  Bloc petitioner = Bloc.reform;
  String? mission;
  void changePetition(Bloc b) => setState(() => petitioner = b);
  void changeMission(String? id) => setState(() => mission = id);
  Bloc? focusBloc;
  void openBloc(Bloc b) {
    setState(() => focusBloc = b);
  }

  late GameState game;
  Commonwealth get c => game.commonwealth!;
  PoliticalLife get life => c.life;
  Constituency get district => game.district;
  final scroll = ScrollController();

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void enter(_Room? next) {
    setState(() {
      page = 0;
      room = next;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void audience(Bloc b) {
    if (page == 7) returnToFile = true;
    setState(() {
      page = 6;
      focusBloc = b;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void select(int p) {
    room = null;
    returnToFile = false;
    if (p == 6) focusBloc = currentOffer;
    setState(() => page = p);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void organization(int tab) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CommonwealthScreen(initialTab: tab)),
    );
  }

  String title(Move m) => m == Move.run ? district.registration : m.title;

  String effect(Move m) => [
    if (m.marriage)
      '${c.proposal(m).name} · ${c.proposal(m).age(c.year)} tahun.',
    for (final asset in Estate.values)
      if (asset.start == m && !life.estates.containsKey(asset))
        'Aset baru • ${asset.label}.',
    if (m.power != null) '${m.power!.label} +${c.gain(m)}.',
    if (m == Move.run)
      'Bersaing untuk 100 ${district.unit}. Petahana otomatis ikut lagi.'
    else
      m.detail,
    if (m.order != null && m.order!.cost > 0) 'Kas negara −${m.order!.cost}.',
  ].join(' ');

  Future<void> choose(Move m, int? target) async {
    final leader = m.isFaction
        ? BlocLeader.at(Bloc.values[target!], polity, c.year)
        : null;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        insetPadding: const EdgeInsets.all(12),
        scrollable: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: rim),
        ),
        title: heading(title(m), size: 20),
        content: SizedBox(
          width: 370,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (leader != null)
                Row(
                  children: [
                    LeaderPortrait(leader, size: 60),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          caption(leader.bloc.nameIn(polity)),
                          Text(leader.name, style: display(17, brass)),
                        ],
                      ),
                    ),
                  ],
                )
              else if (target != null)
                Text(c.people[target].name, style: display(17, brass)),
              if (m.marriage) _candidate(c.proposal(m)),
              if (m == Move.retire && c.party.plotting && !c.plotBlocked)
                const Text(
                  'Tuduhan yang belum ditangani akan menjadi skandal keluarga.',
                  style: TextStyle(color: coral),
                ),
              if (m == Move.retire && ties.patron != null)
                Text(
                  'Pewaris menanggung janji kepada ${ties.patron!.label}.',
                  style: const TextStyle(color: brass),
                ),
              if (m == Move.retire)
                Text(
                  'Penerus • ${c.people[life.heir!].name}',
                  style: display(17, brass),
                ),
              const SizedBox(height: 8),
              Text(effect(m)),
              if (m == Move.noConfidence)
                Text(
                  'Proyeksi • ${c.confidence(district).yes} suara setuju. Pertahankan 51 kursi dengan partai mitra atau mandat sendiri sebelum Januari.',
                  style: const TextStyle(color: brass),
                ),
              if (m == Move.conspire)
                Text(
                  '${c.people[life.ally!].name} • ${c.allyWillDefect ? "Akan membelot" : "Setia"}. Proyeksi ${c.extraordinaryVotes} suara.',
                  style: TextStyle(color: c.allyWillDefect ? coral : jade),
                ),
              ...reactions(m, target),
              const Divider(height: 24),
              if (m.order != null)
                Text(
                  'Kas negara   ${district.government!.cash} → ${district.government!.apply(m.order!, c.year).cash} unit',
                  style: const TextStyle(color: brass),
                ),
              Text(
                'Kas pribadi   ${life.money} → ${life.money - m.cost} koin',
                style: const TextStyle(color: jade),
              ),
              if (m.usesAction)
                Text('Sisa tindakan   ${life.actions} → ${life.actions - 1}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          OrderButton('Putuskan', Icons.draw, () => Navigator.pop(ctx, true)),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final ok = ref
        .read(gameControllerProvider.notifier)
        .politicalAction(m, target: target);
    final latest = ref.read(gameControllerProvider).commonwealth!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            ok ? latest.life.history.first : 'Keputusan tidak lagi tersedia.',
          ),
        ),
      );
    if (ok && m == Move.retire) select(0);
  }

  Widget order(Move m, {int? target, bool primary = false}) {
    final reason = c.blocked(m, district, target: target);
    final available = reason == null;
    final tint = available ? brass : muted;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Frame(
        selected: primary && available,
        padding: const EdgeInsets.all(12),
        onTap: available ? () => choose(m, target) : null,
        child: Row(
          children: [
            Opacity(
              opacity: available ? 1 : .55,
              child: m.isFaction
                  ? FactionSeal(Bloc.values[target!], size: 36)
                  : PowerSeal(m.power),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title(m),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: available ? ivory : muted,
                    ),
                  ),
                  Text(
                    effect(m),
                    style: const TextStyle(color: muted, fontSize: 14),
                  ),
                  if (reason != null)
                    Text(
                      reason,
                      style: const TextStyle(color: coral, fontSize: 14),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              children: [
                if (available)
                  const ActionMark(label: 'Tinjau')
                else
                  const Icon(
                    Icons.lock_outline,
                    semanticLabel: 'Terkunci',
                    size: 20,
                    color: muted,
                  ),
                const SizedBox(height: 4),
                Text(
                  m.order != null
                      ? 'Negara'
                      : m.cost == 0
                      ? 'Gratis'
                      : '${m.cost} koin',
                  style: TextStyle(color: tint, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget section(String text) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 6),
    child: caption(text),
  );

  Widget link(String text, IconData icon, VoidCallback action) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: OrderButton(text, icon, action, primary: false),
  );

  Widget stat(String name, int n, {Color color = jade}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(name, style: const TextStyle(color: ivory)),
            ),
            Text(
              '$n',
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: n / 100,
          color: color,
          backgroundColor: night,
          minHeight: 4,
        ),
      ],
    ),
  );

  Widget profile() => Frame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Inlay(caption('Generasi ${life.generations}')),
        const SizedBox(height: 14),
        Center(child: Portrait(c.player, c.year, size: 114)),
        const SizedBox(height: 8),
        Text(c.player.name, style: display(21), textAlign: TextAlign.center),
        Text(
          '${c.occupation}  ·  ${c.player.age(c.year)} tahun',
          style: const TextStyle(color: brass, fontSize: 16),
          textAlign: TextAlign.center,
        ),
        const Divider(height: 24),
        Text('${traits[c.player.trait]}    ·    ${life.creed.label}'),
        Text(life.origin.label, style: const TextStyle(color: muted)),
        Text('${c.player.study.label}   ·   ${c.player.study.job}'),
        stat('Kesehatan', c.player.health(c.year)),
        stat('Reputasi', life.reputation, color: brass),
        section('Keuangan pribadi'),
        Text(
          '${life.money} koin   ·   +${c.incomeIn(district)} / tahun',
          style: const TextStyle(
            color: jade,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        section(life.movement.label),
        heading(c.title, size: 16),
        Text('Ketua organisasi • ${c.leader.name}'),
        if (c.party.chair case final int id)
          Text(
            'Ketua partai • ${c.people[id].name}',
            style: const TextStyle(color: brass),
          ),
        link('Buka sidang', Icons.groups, () => organization(0)),
      ],
    ),
  );

  Widget pair(Widget left, Widget right) => LayoutBuilder(
    builder: (_, box) => box.maxWidth < 580
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [left, const SizedBox(height: 10), right],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: left),
              const SizedBox(width: 14),
              Expanded(child: right),
            ],
          ),
  );

  List<Widget> career() {
    final forecast = c.forecast(district);
    final hub = game.countries.firstWhere((v) => v.id == game.playerHubId);
    return [
      if (c.party.plotting || c.scandal)
        link(
          c.party.plotting
              ? 'Laporan intrik • Januari ${c.party.deadline}'
              : 'Tanggapi skandal pers',
          Icons.visibility,
          () => openFile(c.party.plotting ? _File.plot : _File.press),
        ),
      ...office(hub),
      if (currentOffer case final Bloc faction)
        link(
          ties.patron == null
              ? 'Undangan • ${faction.nameIn(polity)}'
              : 'Janji ${ties.deadline} • ${ties.demand!.title}',
          Icons.mark_email_unread,
          () => select(6),
        ),
      if (c.sponsor != null) ...[
        const SizedBox(height: 10),
        Frame(
          selected: true,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Portrait(c.sponsor!, c.year, size: 52),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${c.sponsor!.name}   ·   ${life.pledged ? "Janji politik" : "Tawaran politik"}',
                      style: display(16, brass),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '“Perjuangkan ${c.demand.label.toLowerCase()} hingga 55 sebelum ${district.regime.session} ${district.next(c.year)}.”',
              ),
              stat(c.demand.label, life.power(c.demand)),
              if (!life.pledged) ...[
                const Text(
                  'Jawab tahun ini. Jika diabaikan, tawaran akan kedaluwarsa.',
                  style: TextStyle(color: muted),
                ),
                pair(order(Move.promise), order(Move.decline)),
              ] else
                link('Buka pengaruh', Icons.auto_graph, () => select(1)),
            ],
          ),
        ),
      ],
      if (district.due(c.year) && c.year > 1900 ||
          life.successionYear == c.year)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            life.history.first,
            style: const TextStyle(color: jade, fontWeight: FontWeight.bold),
          ),
        ),

      Text(
        '${district.regime.label} · ${game.world.jurisdiction(hub, c.year)}',
        style: const TextStyle(color: muted),
      ),
      const SizedBox(height: 14),
      pair(
        Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 155,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _Seats(forecast)),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      heading('$forecast', size: 30, color: brass),
                      caption(district.regime.appointed ? 'Poin' : 'Kursi'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Proyeksi dari 100 ${district.unit}   ·   Kini ${life.seats}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            caption(
              life.running ? 'Terdaftar' : 'Belum terdaftar',
              color: life.running ? jade : coral,
            ),
            const SizedBox(height: 7),
            Text(
              district.regime.local
                  ? district.regime.requirements
                  : 'Mandat mulai 25. ${district.regime.requirements}',
            ),
            if (district.regime.palace)
              Text(
                'Restu istana ${district.palaceSupport(life, c.year)}/100',
                style: const TextStyle(color: brass),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Portrait(c.rival, c.year, size: 48),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      caption('Pesaing'),
                      Text(c.rival.name),
                      Text(
                        c.ideology(c.rival).label,
                        style: const TextStyle(color: muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      const Divider(height: 24),
      Text(
        'Partai dan skandal ${c.campaignEffect}   ·   Faksi ${c.popularSupport(district)}   ·   Lembaga ${c.institutionalBonus(district)}   ·   Koalisi +${c.coalition}   ·   Kefasihan +${district.literacy ~/ 10}   ·   Ketegangan −${district.tension ~/ 10}${district.crisis ? "   ·   Krisis −6" : ""}',
        style: const TextStyle(color: brass),
      ),
      const Text(
        'Proyeksi juga mengikuti reputasi, delapan sumber pengaruh, kohesi organisasi dan kekuatan pesaing. Mandat ditentukan saat pergantian tahun.',
        style: TextStyle(color: muted, fontSize: 14),
      ),
      if (!life.running) order(Move.run, primary: true),
      if (life.actions > 0)
        pair(order(Move.organize), order(Move.enterprise))
      else
        const Padding(
          padding: EdgeInsets.only(top: 10),
          child: Text(
            'Jalankan waktu di peta. Dua tindakan tersedia lagi pada Januari mendatang.',
            style: TextStyle(color: jade),
          ),
        ),
      section('Kabar pribadi'),
      Text(
        life.history.first,
        style: const TextStyle(color: ivory, fontSize: 16),
      ),
      if (life.seats > 0 || life.executive) order(Move.resign),
      if (life.ally == null)
        link('Cari sekutu', Icons.handshake_outlined, () => select(2)),
    ];
  }

  Widget influenceCard(Power power) {
    final move = switch (power) {
      Power.economy => Move.enterprise,
      Power.party => Move.organize,
      Power.army => Move.military,
      Power.press => Move.print,
      Power.schools => Move.teach,
      Power.culture => Move.festival,
      Power.faith => Move.assembly,
      Power.network => null,
    };
    return Column(
      key: ValueKey(power),
      children: [
        stat(power.label, life.power(power)),
        if (move != null)
          order(move)
        else
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Frame(
              padding: const EdgeInsets.all(12),
              onTap: () => select(2),
              child: const Row(
                children: [
                  PowerSeal(Power.network),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Bangun relasi',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  ActionMark(),
                ],
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> influence() => [
    heading('Sumber kekuasaan', size: 23),
    const Text(
      'Pilih dua tindakan berbeda setiap tahun. Biaya menggunakan koin pribadi. CIP tetap menjadi kas organisasi.',
      style: TextStyle(color: muted),
    ),
    for (var i = 0; i < Power.values.length; i += 2)
      pair(influenceCard(Power.values[i]), influenceCard(Power.values[i + 1])),
  ];

  List<Widget> coalition() => [
    const PoliticalBanner(PoliticalScene.pact, 'Meja perundingan'),
    link('Rundingkan dukungan faksi', Icons.groups, () => select(6)),
    if (life.lastInitiative != null) ...[
      section('Gerak pengurus'),
      Text(c.constituencyNews, style: const TextStyle(color: brass)),
    ],
    section('Sekutu pengurus'),
    const Text(
      'Satu sekutu dapat membawa suara hingga penetapan mandat. Sekutu meninggalkan koalisi bila keluar dari pengurus atau kepercayaannya turun di bawah 45.',
    ),
    for (final p in c.partners) ...[
      const Divider(height: 28),
      Row(
        children: [
          Portrait(p, c.year, size: 64),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                caption(
                  life.ally == p.id
                      ? 'Sekutu'
                      : c.rival.id == p.id
                      ? 'Pesaing'
                      : c.ideology(p).label,
                ),
                heading(p.name, size: 18),
                Text('${p.study.job}  ·  ${p.study.cause}'),
                stat('Kepercayaan pribadi', c.loyalty(p)),
              ],
            ),
          ),
        ],
      ),
      Text(
        '${traits[p.trait]} · ${p.aim}',
        style: const TextStyle(color: brass),
      ),
      Text('${p.constituency.label} · Basis ${p.following}/4'),
      if (c.partners.any((other) => (p.ties[other.id] ?? 0) != 0))
        Text(
          [
            for (final other in c.partners)
              if ((p.ties[other.id] ?? 0) != 0)
                '${other.name} ${p.ties[other.id]! > 0 ? "+" : ""}${p.ties[other.id]}',
          ].join('  ·  '),
          style: const TextStyle(color: muted),
        ),
      if (p.memories.isNotEmpty)
        Text(p.memories.first, style: const TextStyle(color: muted)),
      pair(order(Move.meet, target: p.id), order(Move.pact, target: p.id)),
    ],
  ];

  List<Widget> government() {
    final g = district.government!;
    return [
      PoliticalBanner(
        PoliticalScene.cabinet,
        g.regime.label,
        subtitle: '${g.regime.session}  /  ${district.next(c.year)}',
      ),
      pair(
        link('Buka ruang kabinet', Icons.groups, () => enter(_Room.cabinet)),
        link(
          g.sovereign == null ? 'Buka ruang sidang' : 'Buka istana',
          Icons.account_balance,
          () => enter(g.sovereign == null ? _Room.parliament : _Room.palace),
        ),
      ),
      const SizedBox(height: 10),
      Text(g.charter, style: const TextStyle(color: brass)),
      if (g.sovereign != null) Text('Takhta • ${g.sovereign}'),
      if (c.ruler != null && !g.regime.local)
        Text('Kepala pemerintahan • ${c.ruler!.name}'),
      Text(
        '${c.occupation} · ${life.seats} ${district.unit} · Sekutu +${c.coalition} · Partai +${c.partySeats(district)}',
      ),
      Text(g.regime.requirements, style: const TextStyle(color: muted)),
      if (g.regime.palace)
        Text(
          'Restu istana ${district.palaceSupport(life, c.year)} · relasi, militer, legitimasi dan dukungan istana.',
        ),
      pair(
        stat('Legitimasi', g.legitimacy),
        stat('Partisipasi', g.access, color: brass),
      ),
      const Text(
        'Reputasi di bawah 20 atau legitimasi di bawah 15 dapat menjatuhkan kabinet. Partisipasi yang tinggi memperkuat suara warga dan pers.',
        style: TextStyle(color: muted),
      ),
      if (district.dependent) ...[
        stat('Otonomi', game.world.of(g.id).selfRule),
        order(Move.autonomy),
      ],
      if (c.canFormMinistry(district) && !life.executive) order(Move.ministry),
      if (!life.governs) order(Move.cabinet),
      if (g.regime.palace || g.regime == Regime.restricted)
        order(Move.constitution),
      if (!g.regime.local) ...[
        section('Anggaran   /   ${g.base.economy.label}'),
        Frame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading(
                'Kas negara   ${g.cash}',
                size: 21,
                color: g.cash < 0 ? coral : brass,
              ),
              Text(
                'Tingkat pajak ${g.levy}/4   ·   Biaya militer ${g.defenseCost} per tahun',
              ),
              stat('Produksi', g.output),
              Text(
                g.report.isEmpty
                    ? 'Anggaran pertama ditutup pada Januari mendatang.'
                    : g.report,
                style: const TextStyle(color: muted),
              ),
            ],
          ),
        ),
        order(Move.works),
        pair(order(Move.levy), order(Move.relief)),
        section('Pertahanan   /   ${g.base.forces.label}'),
        pair(
          stat('Kesiapan', g.strength),
          stat('Kelelahan', g.fatigue, color: coral),
        ),
        Text(
          'Ketegangan daerah ${district.tension}/100 · ${g.mobilized ? "Mobilisasi aktif" : "Siaga"}',
        ),
        order(g.mobilized ? Move.standDown : Move.mobilize),
        if (!life.executive) order(Move.takeover),
        section('Konstitusi dan kebijakan'),
        order(Move.franchise),
      ] else ...[
        section('Laporan pemerintah wilayah'),
        Text('${g.base.economy.label} · Produksi ${g.output} · Kas ${g.cash}'),
        Text('${g.base.forces.label} · Kesiapan ${g.strength}'),
        Text(g.report, style: const TextStyle(color: muted)),
      ],
      section('Undang-undang   /   ${life.laws} dari 3'),
      order(Move.schools),
      if (!g.regime.local) pair(order(Move.labor), order(Move.liberty)),
      link('Otonomi dan referendum', Icons.flag, () => organization(3)),
    ];
  }

  Widget _candidate(Citizen p) => Row(
    children: [
      Portrait(p, c.year, size: 58),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heading(p.name, size: 17),
            Text('${p.occupation(c.year)} · ${traits[p.trait]}'),
            Text(p.constituency.label, style: const TextStyle(color: brass)),
          ],
        ),
      ),
    ],
  );

  Widget _estate(Estate a, int year) {
    final reason = a.interruption(district, life);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: PowerSeal(a.power),
      title: Text('${a.label} · $year'),
      subtitle: Text(
        reason == null
            ? '+${a.revenue(district)} koin, ${a.power.label} +1/tahun. ${switch (a) {
                Estate.school => 'Pendapatan dari kurikulum multibahasa.',
                Estate.firm => 'Traktat dan kereta memperkuat perdagangan.',
                Estate.paper => 'Radio memperluas jangkauan. Era digital menekan penjualan.',
              }}'
            : '$reason • kegiatan terhenti',
        style: TextStyle(color: reason == null ? jade : coral),
      ),
    );
  }

  List<Widget> family() => [
    PoliticalBanner(PoliticalScene.dynasty, 'Warisan ${c.player.surname}'),
    const Text(
      'Pemain beralih saat wafat atau pensiun. Penerus menerima 70% kas, sebagian reputasi dan jaringan, lalu membangun karier sendiri.',
    ),
    if (c.spouse case final Citizen spouse) ...[
      section('Pasangan'),
      _candidate(spouse),
      if (spouse.alive) ...[
        Text(
          'Tinjauan keluarga pada Januari ${c.year + 3 - c.year % 3}. Dukung program pada ${c.year + 2 - c.year % 3} agar hubungan naik 6. Jika terlewat, hubungan turun 3.',
        ),
        Text(
          'Hubungan pribadi ${spouse.ties[life.actor] ?? 0}  ·  ${(spouse.ties[life.actor] ?? 0) >= 0 ? "Mendukung" : "Menjauh"}',
          style: const TextStyle(color: brass),
        ),
        order(spouse.constituency.campaign),
      ],
    ] else ...[
      section('Aliansi keluarga'),
      Text(
        life.deferMarriage
            ? 'Pernikahan otomatis ditunda.'
            : 'Jika tidak memilih, tokoh dapat menikah sendiri saat pergantian tahun.',
      ),
      pair(order(Move.marryTrade), order(Move.marryLabor)),
      if (!life.deferMarriage) order(Move.deferMarriage),
    ],
    section('Anak dan pendidikan'),
    for (final p in c.people.where((p) => p.parent == life.actor))
      Text('${p.name}  ·  ${p.age(c.year)} tahun  ·  ${p.occupation(c.year)}'),
    link(
      'Silsilah dan beasiswa',
      Icons.account_tree_outlined,
      () => organization(2),
    ),
    section('Harta keluarga • +${c.estateIncome(district)} koin/tahun'),
    if (life.estates.isEmpty)
      link(
        'Bangun usaha, sekolah atau surat kabar',
        Icons.account_balance,
        () => select(1),
      ),
    for (final e in life.estates.entries) _estate(e.key, e.value),
    if (life.estates.containsKey(Estate.school) && district.dependent)
      Text(
        c.supportsAutonomy(district)
            ? 'Jaringan alumni memperkuat otonomi daerah +1 per tahun damai.'
            : 'Sekolah aktif membantu otonomi dengan gerakan kemerdekaan atau pengaruh budaya 45.',
      ),
    if (c.scandal || ties.patron != null)
      const Text(
        'Skandal dan janji faksi tetap membebani penerus.',
        style: TextStyle(color: coral),
      ),
    section('Pewaris dewasa'),
    const Text(
      'Keluarga yang lebih muda diprioritaskan. Jika belum tersedia, pilih penerus angkat. Tanpa penunjukan, calon terbaik yang memenuhi syarat dipilih saat wafat.',
      style: TextStyle(color: muted),
    ),
    if (c.successors.isEmpty) const Text('Belum ada calon dewasa.'),
    for (final p in c.successors.take(8)) ...[
      const Divider(height: 24),
      Row(
        children: [
          Portrait(p, c.year, size: 58),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                caption(
                  life.heir == p.id ? 'Pewaris terpilih' : c.relationship(p),
                ),
                heading(p.name, size: 18),
                Text(
                  '${p.age(c.year)} tahun  ·  ${p.study.job}  ·  Pengalaman ${p.experience}/24',
                ),
              ],
            ),
          ),
        ],
      ),
      pair(order(Move.heir, target: p.id), order(Move.tutor, target: p.id)),
    ],
    order(Move.retire),
  ];

  List<Widget> legacy() => [
    heading('Ambisi dinasti', size: 23),
    const Text(
      'Ambisi utama memberi 10 reputasi. Setiap pencapaian lain memberi 4. Kampanye terus berjalan.',
      style: TextStyle(color: muted),
    ),
    for (final a in [
      life.ambition,
      ...Ambition.values.where((a) => a != life.ambition),
    ])
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          life.achieved(a) ? Icons.verified : Icons.emoji_events_outlined,
          color: life.achieved(a) ? jade : brass,
        ),
        title: Text(
          '${a.label}${a == life.ambition ? "   ·   Utama" : ""}',
          style: const TextStyle(fontWeight: FontWeight.bold, color: ivory),
        ),
        subtitle: Text(a.goal),
      ),
    section('Riwayat kekuasaan'),
    for (final line in life.history)
      Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(line)),
  ];

  @override
  Widget build(BuildContext context) {
    game = ref.watch(gameControllerProvider);
    final wide = MediaQuery.sizeOf(context).width >= 930;
    return Scene(
      hall: true,
      child: Column(
        children: [
          RailBar(
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: 'Kembali ke peta',
                  icon: const Icon(Icons.arrow_back),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    wide ? 'Politik   /   ${c.player.name}' : 'Politik',
                    style: display(wide ? 20 : 15),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (wide) caption('${c.year}    /    '),
                Text(
                  '${life.money} koin   ·   ${life.actions}/2 ${wide ? "tindakan" : "aksi"}',
                  style: const TextStyle(
                    color: brass,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          AtlasTabs(
            items: const [
              (Icons.how_to_vote, 'Karier'),
              (Icons.auto_graph, 'Pengaruh'),
              (Icons.handshake, 'Koalisi'),
              (Icons.account_balance, 'Negara'),
              (Icons.account_tree, 'Dinasti'),
              (Icons.emoji_events, 'Ambisi'),
              (Icons.groups, 'Faksi'),
              (Icons.visibility_outlined, 'Intrik'),
            ],
            selected: page,
            onSelect: select,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final split = box.maxWidth >= 900;
                final body = Frame(
                  padding: EdgeInsets.all(split ? 22 : 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: switch (page) {
                      0 => room == null ? career() : visit(room!),
                      1 => influence(),
                      2 => coalition(),
                      3 => government(),
                      4 => family(),
                      6 => factions(),
                      7 => intrigueDesk(),
                      _ => legacy(),
                    },
                  ),
                );
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1210),
                    child: Padding(
                      padding: EdgeInsets.all(split ? 18 : 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (split) ...[
                            SizedBox(
                              width: 288,
                              child: SingleChildScrollView(child: profile()),
                            ),
                            const SizedBox(width: 16),
                          ],
                          Expanded(
                            child: Scrollbar(
                              controller: scroll,
                              child: SingleChildScrollView(
                                controller: scroll,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (!split &&
                                        room == null &&
                                        page != 7) ...[
                                      Frame(
                                        padding: const EdgeInsets.all(10),
                                        child: Row(
                                          children: [
                                            Portrait(
                                              c.player,
                                              c.year,
                                              size: 56,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    c.player.name,
                                                    style: display(16),
                                                  ),
                                                  Text(
                                                    '${c.occupation}  ·  ${c.player.age(c.year)} tahun',
                                                  ),
                                                  Text(
                                                    'Reputasi ${life.reputation}  ·  +${c.incomeIn(district)} koin/tahun',
                                                    style: const TextStyle(
                                                      color: jade,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                    ],
                                    body,
                                    if (!split && page == 4) ...[
                                      const SizedBox(height: 10),
                                      profile(),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Five concentric benches with 12 + 16 + 20 + 24 + 28 seats.
class _Seats extends CustomPainter {
  const _Seats(this.count, [this.groups]);
  final Map<Bloc, int>? groups;
  final int count;
  @override
  void paint(Canvas canvas, Size size) {
    final unit = math.min(size.width / 2, size.height);
    final center = Offset(size.width / 2, size.height);
    final points = <({double angle, Offset at})>[];
    for (int row = 0; row < 5; row++) {
      final n = 12 + row * 4;
      for (int i = 0; i < n; i++) {
        final angle = math.pi * (i + .5) / n;
        points.add((
          angle: angle,
          at:
              center +
              Offset(-math.cos(angle), -math.sin(angle)) *
                  unit *
                  (.49 + row * .115),
        ));
      }
    }
    points.sort((a, b) => a.angle.compareTo(b.angle));
    final paint = Paint();
    final colors = [
      ...List.filled(count, brass),
      if (groups != null)
        for (final group in groups!.entries)
          ...List.filled(group.value, _ribbons[group.key.index]),
    ];
    for (final (i, p) in points.indexed) {
      paint.color = i < colors.length ? colors[i] : const Color(0xff486967);
      canvas.drawCircle(p.at, unit * .042, paint);
    }
  }

  @override
  bool shouldRepaint(_Seats old) => old.count != count || old.groups != groups;
}
