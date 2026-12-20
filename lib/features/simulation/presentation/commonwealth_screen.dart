import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/commonwealth.dart';
import '../domain/game_state.dart';
import '../domain/regional_politics.dart';
import 'founding.dart';
import 'atlas_ui.dart';
import 'game_controller.dart';

class CommonwealthScreen extends ConsumerStatefulWidget {
  final int initialTab;
  const CommonwealthScreen({super.key, this.initialTab = 0});
  @override
  ConsumerState<CommonwealthScreen> createState() => _CommonwealthScreenState();
}

class _CommonwealthScreenState extends ConsumerState<CommonwealthScreen> {
  late int tab = widget.initialTab;
  int? selected;
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void view(int page, [int? id]) {
    setState(() {
      tab = page;
      selected = id;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  late GameState game;
  Commonwealth get c => game.commonwealth!;
  @override
  Widget build(BuildContext context) {
    game = ref.watch(gameControllerProvider);
    final compact = MediaQuery.sizeOf(context).width < 940;
    const sections = [
      'Sidang',
      'Pengurus',
      'Keluarga',
      'Negara',
      'Dunia',
      'Kronik',
    ];
    const icons = [
      Icons.gavel,
      Icons.groups,
      Icons.account_tree_outlined,
      Icons.account_balance,
      Icons.public,
      Icons.history_edu,
    ];
    return Scene(
      hall: true,
      child: Column(
        children: [
          RailBar(
            Row(
              children: [
                IconButton(
                  tooltip: 'Kembali ke peta',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
                Expanded(
                  child: Text(
                    c.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: display(compact ? 15 : 21),
                  ),
                ),
                if (!compact) ...[
                  const Icon(Icons.handshake_outlined, color: brass),
                  const SizedBox(width: 8),
                  caption('Kohesi ${c.cohesion}%'),
                  const SizedBox(width: 28),
                ],
                caption('${c.year}    •    ${game.culturalPoints} CIP'),
              ],
            ),
          ),
          ColoredBox(
            color: const Color(0xe50c2125),
            child: Row(
              children: [
                for (final (i, t) in sections.indexed)
                  Expanded(
                    child: InkWell(
                      onTap: () => view(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: i == tab
                              ? const Color(0xff284844)
                              : Colors.transparent,
                          border: Border(
                            bottom: BorderSide(
                              color: i == tab ? brass : rim,
                              width: 2,
                            ),
                          ),
                        ),
                        child: Flex(
                          direction: compact ? Axis.vertical : Axis.horizontal,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              icons[i],
                              color: tab == i ? brass : muted,
                              size: 19,
                            ),
                            if (!compact) const SizedBox(width: 8),
                            FittedBox(
                              child: Text(
                                t,
                                style: TextStyle(
                                  color: tab == i ? ivory : muted,
                                  fontSize: compact ? 12 : 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Scrollbar(
              controller: scroll,
              child: SingleChildScrollView(
                controller: scroll,
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 28,
                  vertical: compact ? 10 : 26,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1020),
                    child: Frame(
                      padding: EdgeInsets.all(compact ? 12 : 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: selected != null
                            ? profile(c.people[selected!])
                            : switch (tab) {
                                0 => meeting(),
                                1 => members(),
                                2 => families(),
                                3 => nation(),
                                4 => world(),
                                _ => archive(),
                              },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget card(List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Frame(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    ),
  );

  Widget action(
    CouncilAction a,
    Citizen p,
    String label, {
    String? unavailable,
  }) {
    final h = game.countries.firstWhere((v) => v.id == game.playerHubId);
    final price = c.cost(
      a,
      p.id,
      fluency: h.deepFluencyRatio,
      crisis:
          h.hasCrisis ||
          h.isCoerced ||
          h.isBorderClosed ||
          game.world.of(h.id).conflict(c.year),
    );
    if (price == null) {
      return unavailable != null
          ? Text(unavailable, style: const TextStyle(color: muted))
          : const SizedBox.shrink();
    }
    final enough = game.culturalPoints >= price;
    return FilledButton(
      onPressed: !enough
          ? null
          : () {
              if (ref
                  .read(gameControllerProvider.notifier)
                  .councilAction(a, p.id)) {
                final msg = ref
                    .read(gameControllerProvider)
                    .commonwealth!
                    .archive
                    .first;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(msg),
                      duration: const Duration(seconds: 3),
                    ),
                  );
              }
            },

      child: Text(
        '$label${price == 0 ? '' : '   ·   $price CIP'}${enough ? '' : ' (kurang)'}',
      ),
    );
  }

  Widget person(Citizen p, {String? subtitle}) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Portrait(p, c.year, size: 48),
    onTap: () => view(tab, p.id),
    title: Text(
      p.name,
      style: const TextStyle(fontWeight: FontWeight.bold, color: ivory),
    ),
    subtitle: Text(subtitle ?? '${p.occupation(c.year)} · ${p.age(c.year)} th'),
    trailing: const Icon(Icons.chevron_right, color: muted),
  );
  Widget proposal(Citizen p) {
    // Run the same immutable turn as the real vote so caps and traits match.
    final result = c.act(CouncilAction.support, p.id);
    final rival = c.people[result.dissenter!];
    final after = result.people[rival.id];
    final cohesion = result.cohesion - c.cohesion;
    return card([
      caption(p.study.cause),
      const SizedBox(height: 4),
      heading(p.study.title, size: 21),
      const SizedBox(height: 10),
      InkWell(
        onTap: () => view(tab, p.id),
        child: Row(
          children: [
            Portrait(p, c.year, size: 84),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${traits[p.trait]}   ·   Kepercayaan ${p.trust}%',
                    style: const TextStyle(color: muted),
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: p.trust / 100,
                    color: brass,
                    backgroundColor: night,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: brass),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Text(
        '“${p.study.pitch}”',
        style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
      ),
      Text(
        p.study.effect,
        style: const TextStyle(
          fontSize: 16,
          color: jade,
          fontWeight: FontWeight.w700,
        ),
      ),
      const Divider(height: 22),
      Text(
        'Kohesi ${cohesion >= 0 ? "+" : ""}$cohesion   ·   Kepercayaan pengusul +${result.people[p.id].trust - p.trust}',
        style: TextStyle(color: cohesion < 0 ? coral : ivory),
      ),
      Text(
        '${rival.name}   ·   ${rival.trust}% → ${after.trust}% kepercayaan',
        style: const TextStyle(color: coral),
      ),
      if (after.trust < 30 && rival.id != c.leader.id)
        const Text(
          'Berisiko mundur saat tahun berganti',
          style: TextStyle(color: coral),
        ),
      const SizedBox(height: 10),
      SizedBox(
        width: double.infinity,
        child: action(CouncilAction.support, p, 'Dukung usul'),
      ),
    ]);
  }

  List<Widget> meeting() => [
    Row(
      children: [
        InkWell(
          onTap: () => view(tab, c.leader.id),
          child: Portrait(c.leader, c.year, size: 68),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              caption(
                'Sidang ${c.year} – ${c.nextElection}   /   Kohesi ${c.cohesion}%',
              ),
              heading(
                c.agendaOpen ? 'Tentukan agenda lima tahun' : 'Agenda berjalan',
                size: 23,
              ),
              Text(
                'Ketua ${c.leader.name}   ·   ${c.lifetime ? "Seumur hidup" : "Pemilihan ${c.nextElection}"}',
                style: const TextStyle(color: muted),
              ),
            ],
          ),
        ),
      ],
    ),
    const SizedBox(height: 16),
    if (c.agendaOpen) ...[
      LayoutBuilder(
        builder: (context, box) => Wrap(
          spacing: 14,
          children: [
            for (final p in c.proposers)
              SizedBox(
                width: box.maxWidth < 650
                    ? box.maxWidth
                    : (box.maxWidth - 14) / 2,
                child: proposal(p),
              ),
          ],
        ),
      ),
    ] else
      card([
        caption('Berlaku sampai ${c.nextElection}'),
        heading(c.program!.title),
        Text(c.program!.effect),
      ]),
    if (c.dissenter != null &&
        (c.due != null ||
            (c.chosenYear == c.year && c.nextElection > c.year + 2)))
      card([
        caption(
          'Buku janji   /   ${c.people[c.dissenter!].name}',
          color: brass,
        ),
        Text(
          c.due == null
              ? 'Redakan perselisihan dengan menjanjikan 4 CIP untuk program ${c.people[c.dissenter!].study.cause}. Kepercayaan naik 8. Tenggat dua tahun.'
              : 'Tenggat ${c.due} • Dana untuk program ${c.people[c.dissenter!].study.cause}. Menepati janji memberi +6 kohesi dan +8 kepercayaan.',
        ),
        const Text('Jika ingkar, kepercayaan turun 25 dan kohesi turun 8.'),
        if (c.due == null)
          action(CouncilAction.pledge, c.people[c.dissenter!], 'Janjikan dana')
        else
          action(CouncilAction.fulfill, c.people[c.dissenter!], 'Tepati janji'),
      ]),
    Text(
      c.archive.first,
      style: const TextStyle(color: brass, fontWeight: FontWeight.w600),
    ),
    const SizedBox(height: 10),
    const Text(
      'Ketuk potret untuk membuka profil. Jika sidang terlewat, kohesi turun 2 poin.',
    ),
  ];

  List<Widget> members() => [
    heading('Lingkaran Lima'),
    const SizedBox(height: 6),
    Text(
      c.lifetime
          ? 'Pendiri memimpin seumur hidup. Siapkan pengganti jika kursi ketua kosong.'
          : 'Pemilihan ${c.nextElection} · Tiap pengurus memilih berdasarkan skor, kedekatan, dan ambisi. Suara terbanyak menang. Jika seri, skor tertinggi menang.',
    ),
    const SizedBox(height: 10),
    if (c.nominee != null)
      caption('Dukungan +35   /   ${c.people[c.nominee!].name}', color: brass),
    LayoutBuilder(
      builder: (context, box) {
        final columns = box.maxWidth > 880
            ? 5
            : box.maxWidth > 450
            ? 2
            : 1;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (seat, p) in c.delegates.indexed)
              SizedBox(
                width: (box.maxWidth - (columns - 1) * 10) / columns,
                child: Frame(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 16,
                  ),
                  selected: c.nominee == p.id,
                  onTap: () => view(tab, p.id),
                  child: Column(
                    children: [
                      FittedBox(child: caption(offices[seat])),
                      const SizedBox(height: 12),
                      Portrait(p, c.year, size: 96),
                      const SizedBox(height: 10),
                      Text(
                        p.name,
                        style: const TextStyle(
                          color: ivory,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        '${p.age(c.year)} th  ·  Skor ${c.backing(p)}',
                        style: const TextStyle(color: muted),
                      ),
                      const SizedBox(height: 12),
                      Text('Kepercayaan ${p.trust}%'),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: p.trust / 100,
                        color: p.trust < 30 ? coral : jade,
                        backgroundColor: night,
                      ),
                      const SizedBox(height: 14),
                      caption('Mendukung', color: muted),
                      Text(
                        c.people[c.voteOf(p)].name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: brass),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${c.delegates.where((other) => c.voteOf(other) == p.id).length} suara',
                        style: display(16),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
    const SizedBox(height: 14),
    const Text(
      'Ketuk nama untuk membuka profil. Pengurus pensiun pada usia 75 tahun, kecuali pendiri dengan mandat seumur hidup. Pengganti dipilih dari calon dewasa dengan skor tertinggi.',
    ),
  ];
  List<Widget> profile(Citizen p) {
    final relatives = <int, String>{
      if (p.partner != null) p.partner!: 'Pasangan',
      if (p.parent != null) p.parent!: 'Orang tua',
      if (p.parent != null && c.people[p.parent!].partner != null)
        c.people[p.parent!].partner!: 'Orang tua',
      if (p.mentor != null) p.mentor!: 'Mentor',
      for (final other in c.people)
        if (other.parent != null &&
            (other.parent == p.id || c.people[other.parent!].partner == p.id))
          other.id: 'Anak',
      for (final other in c.people)
        if (other.mentor == p.id) other.id: 'Murid',
    };
    return [
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => view(tab),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Kembali ke daftar'),
        ),
      ),
      Row(
        children: [
          Portrait(p, c.year, size: 94),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                caption(
                  '${p.born} — ${p.died ?? 'kini'}   •   ${p.age(c.year)} tahun',
                  color: brass,
                ),
                heading(p.name),
                Text(
                  '${p.occupation(c.year)}   /   ${traits[p.trait]}   /   ${p.study.cause}',
                ),
                Text(
                  'Kesehatan ${p.health(c.year)}%    •    Kepercayaan ${p.trust}%',
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(traitNotes[p.trait]),
      if (p.alive)
        Wrap(
          spacing: 8,
          children: [
            action(CouncilAction.endorse, p, 'Dukung pencalonan +35'),
            action(
              CouncilAction.mediate,
              p,
              'Mediasi +12 kepercayaan, +4 kohesi',
            ),
            action(CouncilAction.scholarship, p, 'Beasiswa +6 semua keahlian'),
          ],
        ),
      const SizedBox(height: 14),
      card([
        caption('Kemampuan  /  Minat ${p.study.label}'),
        Wrap(
          spacing: 18,
          runSpacing: 8,
          children: [
            for (final d in Discipline.values)
              SizedBox(
                width: 190,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [Text(d.label), Text('${p.skill(d.index)}')],
                    ),
                    LinearProgressIndicator(
                      value: p.skill(d.index) / 100,
                      color: jade,
                      backgroundColor: night,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ]),
      if (relatives.isNotEmpty)
        card([
          caption('Keluarga dan relasi'),
          for (final r in relatives.entries)
            person(
              c.people[r.key],
              subtitle: '${r.value}  ·  ${c.people[r.key].occupation(c.year)}',
            ),
        ]),
      if (c.board.contains(p.id))
        card([
          caption('Hubungan politik'),
          for (final other in c.delegates.where((o) => o.id != p.id))
            person(
              other,
              subtitle:
                  'Sikap ${p.name} • ${p.affinity(other)}    /    Timbal balik • ${other.affinity(p)}',
            ),
        ]),
      caption('Riwayat hidup', color: brass),
      for (final line in p.memories)
        Padding(padding: const EdgeInsets.only(top: 8), child: Text(line)),
    ];
  }

  List<Widget> families() => [
    heading('Lima keluarga pendiri'),
    const SizedBox(height: 6),
    Text(
      '${c.generations} generasi • Beasiswa tersedia pada usia 6–22 tahun. Buka profil anak untuk memilih penerima.',
    ),
    const SizedBox(height: 14),
    for (final founder in c.people.take(5))
      card([
        caption('Keluarga ${founder.surname}', color: brass),
        ...lineage(founder),
      ]),
    if (c.people.any((p) => p.id >= 5 && p.parent == null && p.partner == null))
      card([
        caption('Anggota independen'),
        for (final p in c.people.where(
          (p) => p.id >= 5 && p.parent == null && p.partner == null,
        ))
          person(p),
      ]),
  ];
  Iterable<Widget> lineage(Citizen p) sync* {
    yield person(
      p,
      subtitle: 'Generasi ${c.generation(p) + 1}   •   ${p.occupation(c.year)}',
    );
    if (p.partner != null) {
      yield Padding(
        padding: const EdgeInsets.only(left: 24),
        child: person(c.people[p.partner!], subtitle: 'Pasangan ${p.name}'),
      );
    }
    for (final child in c.people.where((v) => v.parent == p.id)) {
      yield* lineage(child);
    }
  }

  String? focusId;
  List<Widget> world() {
    final id = focusId ?? game.selectedCountryId ?? game.playerHubId;
    final region = game.countries.firstWhere((v) => v.id == id);
    final politics = game.world.of(region.id);
    return [
      caption('Sejarah alternatif   /   ${c.year}', color: brass),
      heading('Politik wilayah'),
      const SizedBox(height: 12),
      card([
        DropdownButton<String>(
          isExpanded: true,
          value: region.id,
          items: [
            for (final v in game.countries)
              DropdownMenuItem(value: v.id, child: Text(v.name)),
          ],
          onChanged: (v) => setState(() => focusId = v),
        ),
        if (jurisdictions1900.containsKey(region.id) ||
            historicNames.containsKey(region.id))
          Text(
            '1900  •  ${jurisdictions1900[region.id] ?? historicNames[region.id]}',
          ),
        if (jurisdictions1900.containsKey(region.id))
          Text(
            politics.independentSince == null
                ? 'Gerakan kemerdekaan ${politics.selfRule}%'
                : game.world.jurisdiction(region, c.year),
          ),
        Text(
          'Ketegangan ${politics.tension}%   •   ${politics.conflict(c.year) ? 'Konflik hingga ${politics.warUntil}' : 'Damai'}',
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: politics.tension / 100,
          backgroundColor: night,
          color: coral,
        ),
        const SizedBox(height: 14),
        Text(
          '${politics.policy.label}   •   Jangkauan pengajaran ${(100 * politics.reach(c.year)).round()}%',
        ),
        const SizedBox(height: 8),
        const Text(
          'Kurikulum ditinjau setiap lima tahun. Sekolah lokal mempercepat kemandirian. Krisis, embargo, dan asimilasi paksa memicu ketegangan. Konflik menekan pengajaran dan memengaruhi tetangga.',
        ),
      ]),
      caption('Kabar dunia', color: brass),
      if (game.world.events.isEmpty)
        const Text('Belum ada perubahan kedaulatan atau konflik.'),
      for (final event in game.world.events)
        Padding(padding: const EdgeInsets.only(top: 10), child: Text(event)),
    ];
  }

  List<Widget> nation() {
    final hub = game.countries.firstWhere((h) => h.id == game.playerHubId);
    final fluency = hub.deepFluencyRatio;

    final crisis =
        hub.hasCrisis ||
        hub.isBorderClosed ||
        hub.isCoerced ||
        game.world.of(hub.id).conflict(c.year);
    final rows = [
      'Tahun 1940 atau sesudahnya',
      'Tiga generasi keluarga pendiri',
      'Kohesi minimal 70%',
      'Kefasihan markas minimal 35%',
      'Tanpa konflik, krisis, embargo, atau asimilasi paksa',
    ];
    final conditions = [
      c.year >= 1940,
      c.generations >= 3,
      c.cohesion >= 70,
      fluency >= .35,
      !crisis,
    ];
    return [
      caption('Wilayah markas   /   ${hub.name}', color: brass),
      const SizedBox(height: 6),
      heading(
        [
          'Perjuangan otonomi',
          'Pemerintahan otonom',
          'Republik ${c.title}',
        ][c.stage.index],
      ),
      const SizedBox(height: 12),
      Text(
        'Kefasihan ${(100 * fluency).toStringAsFixed(1)}%   •   Kohesi ${c.cohesion}%   •   ${c.generations} generasi',
      ),
      const SizedBox(height: 12),
      if (c.stage == CivicStage.community)
        card([
          caption(
            'Syarat terpenuhi   ${conditions.where((done) => done).length} / 5',
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: conditions.where((done) => done).length / 5,
            color: jade,
            backgroundColor: night,
            minHeight: 7,
          ),
          const SizedBox(height: 14),
          const Text(
            'Jalur opsional. Bangun dukungan masyarakat sebelum mengajukan otonomi.',
          ),
          for (final (i, t) in rows.indexed)
            Row(
              children: [
                Icon(
                  conditions[i]
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  size: 18,
                  color: conditions[i] ? jade : rim,
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(t)),
              ],
            ),
          action(CouncilAction.petition, c.leader, 'Ajukan otonomi'),
        ])
      else if (c.stage == CivicStage.autonomy)
        card([
          heading('Dukungan ${c.support(fluency)}%', size: 21),
          const Text(
            'Kohesi, kefasihan, dan kepercayaan ketua menentukan suara warga. Perlu lebih dari 50%. Republik menerima 1 CIP per tahun.',
          ),
          action(
            CouncilAction.referendum,
            c.leader,
            'Gelar referendum',
            unavailable: crisis
                ? 'Selesaikan konflik, krisis, embargo, atau asimilasi paksa.'
                : 'Pemungutan suara tersedia pada tahun ${(c.referendumYear ?? c.autonomyYear!) + 5}.',
          ),
        ])
      else
        card([
          if (c.ruler != null)
            person(
              c.ruler!,
              subtitle: 'Kepala pemerintahan  •  ${game.district.regime.session} ${game.district.next(c.year)}',
            )
          else
            Text('Pemerintahan transisi hingga ${game.district.regime.session} ${game.district.next(c.year)}.'),
          const Text(
            'Pendapatan republik +1 CIP per tahun. Sekolah dwibahasa menaikkan kohesi 5 poin dan wibawa akademik 1 poin.',
          ),
          if (!c.life.governs)
            const Text(
              'Wewenang anggaran memerlukan jabatan menteri atau kepala pemerintahan.',
            )
          else
            action(
              CouncilAction.budget,
              c.leader,
              'Danai sekolah',
              unavailable: 'Anggaran tahun ini sudah digunakan.',
            ),
        ]),
      const Text(
        'Referendum yang berhasil mengakhiri pemerintahan kolonial di wilayah induk markas. Konstitusi mengatur pemilihan kepala pemerintahan.',
      ),
    ];
  }

  List<Widget> archive() => [
    heading('Arsip persemakmuran'),
    const SizedBox(height: 14),
    for (final line in c.archive)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            const Icon(Icons.diamond_outlined, size: 17, color: brass),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                line,
                style: const TextStyle(
                  color: ivory,
                  fontSize: 16,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
  ];
}
