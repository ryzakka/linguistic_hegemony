part of 'politics_screen.dart';

const _badges = [
  Icons.history_edu,
  Icons.account_balance,
  Icons.groups,
  Icons.castle,
  Icons.factory,
  Icons.handyman,
  Icons.military_tech,
  Icons.temple_buddhist,
  Icons.diamond,
];
const _ribbons = [jade, Color(0xff8fb6ec), coral];

extension _FactionDesk on _PoliticsState {
  FactionNetwork get ties => life.network;
  Government get polity => district.government!;
  Bloc? get currentOffer => ties.patron ?? ties.invitation;

  String leaderName(int id) =>
      BlocLeader.at(Bloc.values[id], polity, c.year).name;

  List<Widget> reactions(Move m, int? target) {
    if (m.isFaction) {
      final b = Bloc.values[target!];
      final leader = BlocLeader.at(b, polity, c.year);
      return [
        caption(b.nameIn(polity)),
        if (m == Move.contract) ...[
          Text(
            'Tuntutan • ${ties.request(b, life, polity, c.year).title}',
            style: const TextStyle(color: brass),
          ),
          Text(
            'Tenggat akhir ${c.year + 2} · Jika ingkar, kepercayaan −${leader.temper.penalty + 20}.',
          ),
        ],
      ];
    }
    final list = Bloc.values.where(
      (b) => b.present(polity) && b.reaction(m) != 0,
    );
    if (list.isEmpty && ties.demand != m) return [];
    return [
      const Divider(height: 24),
      caption('Tanggapan faksi'),
      if (ties.demand == m)
        Text(
          'Janji kepada ${ties.patron!.nameIn(polity)} terpenuhi. Kepercayaan tambahan minimal +12.',
          style: const TextStyle(color: jade),
        ),
      for (final b in list)
        Text(
          '${b.nameIn(polity)}  ${b.reaction(m) > 0 ? "+" : ""}${b.reaction(m)}${ties.aligned(b, c.year) && ties.trust(b) + b.reaction(m) < 45 ? "  •  Dukungan dicabut" : ""}',
          style: TextStyle(color: b.reaction(m) > 0 ? jade : coral),
        ),
    ];
  }

  Widget chamber() {
    final shares = ties.seats(polity, life.seats);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: heading(
                district.regime.appointed ? 'Peta dukungan' : 'Kekuatan dewan',
                size: 21,
              ),
            ),
            Text(
              '${life.seats + c.partySeats(district)} / 100',
              style: display(18, brass),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 10,
          child: Row(
            children: [
              if (life.seats > 0)
                Expanded(
                  flex: life.seats,
                  child: const ColoredBox(
                    color: brass,
                    child: SizedBox.expand(),
                  ),
                ),
              for (final x in shares.entries)
                if (x.value > 0)
                  Expanded(
                    flex: x.value,
                    child: ColoredBox(
                      color: _ribbons[x.key.index],
                      child: const SizedBox.expand(),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 14,
          runSpacing: 3,
          children: [
            Text('Anda ${life.seats}', style: const TextStyle(color: brass)),
            for (final x in shares.entries)
              Text(
                '${x.key.nameIn(polity)} ${x.value}',
                style: TextStyle(color: _ribbons[x.key.index]),
              ),
          ],
        ),
        if (ties.partner(c.year) case final Bloc partner)
          Text(
            'Mitra • ${partner.nameIn(polity)} hingga ${ties.until(partner)}',
            style: const TextStyle(color: jade),
          ),
      ],
    );
  }

  Widget delegation(Bloc selected, void Function(Bloc) open) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final b in Bloc.values.where((b) => b.present(polity))) ...[
          if (b == Bloc.reform || b == Bloc.nobility)
            Padding(
              padding: const EdgeInsets.only(bottom: 6, top: 5),
              child: caption(
                b.party ? 'Partai dan gerakan' : 'Kelompok kepentingan',
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Frame(
              selected: b == selected,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              onTap: () => open(b),
              child: Row(
                children: [
                  Icon(
                    _badges[b.index],
                    size: 19,
                    color: b.party ? _ribbons[b.index] : brass,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      b.nameIn(polity),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (currentOffer == b)
                    const Icon(Icons.mail, size: 17, color: brass)
                  else if (ties.aligned(b, c.year))
                    const Icon(Icons.handshake, size: 17, color: jade),
                  const SizedBox(width: 6),
                  Text(
                    '${ties.trust(b)}',
                    style: TextStyle(
                      color: ties.trust(b) < 25
                          ? coral
                          : ties.trust(b) >= 60
                          ? jade
                          : muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const Text(
          'Angka menunjukkan kepercayaan pribadi.',
          style: TextStyle(color: muted, fontSize: 14),
        ),
      ],
    );
  }

  Widget dossier(Bloc b) {
    final leader = BlocLeader.at(b, polity, c.year);
    final request = ties.request(b, life, polity, c.year);
    final aligned = ties.aligned(b, c.year);
    final goal = leader.goal(polity, life);
    return Frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Portrait(leader.likeness, c.year, size: 68),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    caption(b.nameIn(polity)),
                    heading(leader.name, size: 20),
                    Text('${b.rank} · ${c.year - leader.born} tahun'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${leader.temper.label}   ·   Menjabat hingga ${leader.until}',
            style: const TextStyle(color: muted),
          ),
          stat('Pengaruh', b.influence(polity), color: brass),
          stat('Kepercayaan', ties.trust(b)),
          section('Ambisi'),
          Text('${b.ambition}.'),
          Text(
            ties.milestone(b) != null
                ? 'Tercapai pada ${ties.milestone(b)}'
                : '${goal.title}  ${goal.value}/${goal.target} · Dukungan +2 tahun jika tercapai saat bersekutu.',
            style: const TextStyle(color: brass),
          ),
          if (ties.memory(b) != null)
            Text(ties.memory(b)!, style: const TextStyle(color: muted)),
          if (aligned) ...[
            section('Mendukung Anda'),
            Text(
              'Hingga ${math.min(leader.until, ties.until(b))}. Dukungan hilang jika kepercayaan turun di bawah 45.',
              style: const TextStyle(color: jade),
            ),
          ] else if (ties.patron == b) ...[
            section('Janji • akhir ${ties.deadline}'),
            order(request, primary: true),
          ] else ...[
            section(ties.invitation == b ? 'Undangan tahun ini' : 'Tuntutan'),
            Text(
              request.title,
              style: const TextStyle(
                fontSize: 18,
                color: ivory,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              ties.invitation == b
                  ? 'Pemimpin mengundang Anda. Ambang kepercayaan dibebaskan tahun ini.'
                  : 'Kepercayaan minimal ${leader.temper.threshold}. Satu janji aktif dan satu mitra partai.',
              style: const TextStyle(color: muted),
            ),
          ],
          order(Move.visitBloc, target: b.index),
          if (!aligned && ties.patron != b)
            order(
              Move.contract,
              target: b.index,
              primary: ties.invitation == b,
            ),
        ],
      ),
    );
  }

  List<Widget> factions() {
    final chosen = focusBloc ?? currentOffer ?? Bloc.reform;
    final b = chosen.present(polity) ? chosen : Bloc.reform;
    return [
      chamber(),
      const Divider(height: 24),
      LayoutBuilder(
        builder: (context, box) {
          if (box.maxWidth < 610) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<Bloc>(
                  key: ValueKey(b),
                  isExpanded: true,
                  initialValue: b,
                  dropdownColor: pine,
                  decoration: const InputDecoration(labelText: 'Pilih faksi'),
                  items: [
                    for (final group in Bloc.values.where(
                      (v) => v.present(polity),
                    ))
                      DropdownMenuItem(
                        value: group,
                        child: Text(
                          '${group.nameIn(polity)} · ${ties.trust(group)}',
                        ),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) openBloc(v);
                  },
                ),
                const SizedBox(height: 12),
                dossier(b),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 4, child: delegation(b, openBloc)),
              const SizedBox(width: 16),
              Expanded(flex: 6, child: dossier(b)),
            ],
          );
        },
      ),
      if (c.canFormMinistry(district) && !life.executive) order(Move.ministry),
      const SizedBox(height: 10),
      const Text(
        'Di bawah 25 kepercayaan, faksi berkampanye melawan Anda. Pengaruh mereka menentukan dampaknya pada proyeksi mandat.',
        style: TextStyle(color: muted),
      ),
    ];
  }
}
