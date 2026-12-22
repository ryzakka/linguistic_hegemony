part of 'politics_screen.dart';

enum _File {
  plot('Laporan', 'Pertemuan rahasia', Icons.visibility_outlined),
  party('Partai', 'Kongres partai', Icons.groups),
  press('Pers', 'Skandal pers', Icons.newspaper),
  motion('Mosi', 'Mosi tidak percaya', Icons.how_to_vote);

  const _File(this.label, this.title, this.icon);
  final String label, title;
  final IconData icon;
}

extension _IntrigueDesk on _PoliticsState {
  Widget _plate() => LayoutBuilder(
    builder: (_, box) {
      final narrow = box.maxWidth < 520;
      final height = narrow ? 152.0 : 186.0;
      return ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Stack(
          alignment: Alignment.bottomLeft,
          children: [
            Positioned.fill(
              child: Container(
                color: night,
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: narrow ? box.maxWidth : height * 2.25,
                  child: Engraving(
                    file.index,
                    height: double.infinity,
                    sheet: 'intrigue',
                    aspectRatio: 1.5,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: rim),
                  gradient: LinearGradient(
                    begin: narrow
                        ? Alignment.bottomCenter
                        : Alignment.centerLeft,
                    end: narrow ? Alignment.topCenter : Alignment.centerRight,
                    colors: const [
                      night,
                      Color(0xe609191c),
                      Colors.transparent,
                    ],
                    stops: narrow
                        ? const [0, .21, .66]
                        : [
                            0,
                            math.max(.1, 1 - height * 2.25 / box.maxWidth),
                            .85,
                          ],
                  ),
                ),
              ),
            ),
            Container(
              constraints: BoxConstraints(minHeight: height),
              alignment: narrow ? Alignment.bottomLeft : Alignment.centerLeft,
              padding: EdgeInsets.fromLTRB(
                14,
                12,
                narrow ? 12 : box.maxWidth * .5,
                14,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  caption('Politik dalam negeri  /  ${c.year}'),
                  const SizedBox(height: 6),
                  heading(file.title, size: narrow ? 19 : 25),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _portrait(Widget portrait, String role, String name, String note) =>
      Frame(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            portrait,
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  caption(role),
                  heading(name, size: 17),
                  Text(note, style: const TextStyle(color: muted)),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _citizen(Citizen member, String role, String note) =>
      _portrait(Portrait(member, c.year, size: 64), role, member.name, note);

  List<Widget> intrigueDesk() => [
    _plate(),
    AtlasTabs(
      items: [for (final f in _File.values) (f.icon, f.label)],
      selected: file.index,
      onSelect: (i) => openFile(_File.values[i]),
    ),
    const SizedBox(height: 14),
    ...switch (file) {
      _File.plot => _plot(),
      _File.party => _congress(),
      _File.press => _press(),
      _File.motion => _motion(),
    },
  ];

  List<Widget> _plot() {
    final p = c.party;
    if (!p.plotting) {
      final risk = Bloc.values.where(
        (b) => b.present(polity) && ties.trust(b) < 25,
      );
      return [
        heading('Tidak ada komplotan aktif', size: 19),
        if (p.report != null)
          Text(p.report!, style: const TextStyle(color: brass)),
        const SizedBox(height: 8),
        const Text(
          'Pemimpin faksi yang kecewa bisa mendekati pengurus Anda. Setelah mendirikan partai atau masuk pemerintahan, waspadai juga faksi netral.',
        ),
        if (life.ally == null) ...[
          section('Persaingan di pengurus'),
          pair(
            _citizen(c.rival, 'Pesaing', 'Loyalitas ${c.loyalty(c.rival)}/100'),
            order(Move.meet, target: c.rival.id),
          ),
        ],
        if (life.ally case final int id) ...[
          section('Kesetiaan sekutu'),
          _citizen(
            c.people[id],
            c.allyWillDefect ? 'Rentan membelot' : 'Setia',
            'Loyalitas ${c.loyalty(c.people[id])}/100',
          ),
          if (c.allyWillDefect) order(Move.meet, target: id),
        ],
        if (risk.isNotEmpty) ...[
          section('Faksi yang memusuhi Anda'),
          for (final b in risk) contact(b, 'Kepercayaan ${ties.trust(b)}/100'),
        ],
        pair(
          link('Urus partai', Icons.groups, () => openFile(_File.party)),
          link('Buka berkas faksi', Icons.folder_open, () => select(6)),
        ),
      ];
    }
    final b = p.broker!;
    final agent = c.people[p.insider!];
    final leader = person(b);
    final danger = !c.plotBlocked;
    final response = c.counterMove;
    final personal = p.motive == Motive.confidence;
    final afterVisit = (ties.trust(b) + 15).clamp(0, 100);
    return [
      caption(
        danger
            ? 'Bertindak sebelum Januari ${p.deadline}'
            : 'Ancaman terkendali',
        color: danger ? coral : jade,
      ),
      const SizedBox(height: 8),
      pair(
        _citizen(
          agent,
          p.betrayal ? 'Sekutu yang goyah' : 'Orang dalam',
          personal
              ? 'Loyalitas ${c.loyalty(agent)}  ·  Target 70'
              : '${traits[agent.trait]} · ${agent.constituency.label}',
        ),
        _portrait(
          LeaderPortrait(leader, size: 64),
          'Penggerak',
          leader.name,
          'Kepercayaan ${ties.trust(b)}  ·  Target 60',
        ),
      ),
      const SizedBox(height: 10),
      Text(
        '${agent.name} bertemu ${leader.name} dari ${b.nameIn(polity)}. Mereka akan menuduh Anda ${p.accusation}.',
      ),
      if (p.betrayal && life.ally == agent.id)
        const Text(
          'Sekutu Anda akan membelot jika rencana ini berhasil.',
          style: TextStyle(color: coral),
        ),
      if (danger) ...[
        section(p.motive.label),
        Text(switch (p.motive) {
          Motive.refusal =>
            '“Keputusan saya sudah bulat.” Konflik prinsip atau permusuhan pribadi menutup jalur damai. Hadapi ${leader.name} atau siapkan hak jawab.',
          Motive.confidence =>
            '“Saya ingin didengar.” Naikkan loyalitas ${agent.name} ke 70.',
          Motive.leadership =>
            '“Dukung pencalonan saya di kongres.” Harga kesepakatan ini adalah 10 suara Anda.',
          Motive.principle =>
            '“Buktikan dukungan Anda untuk ${agent.constituency.label}.” Ia hanya mundur jika Anda menjalankan programnya.',
          Motive.funds =>
            '“Kami memerlukan modal.” Danai ${agent.constituency.label} dengan 110 koin.',
          Motive.grievance =>
            '“Pulihkan nama baik saya di muka umum.” Permintaan maaf akan mengurangi reputasi Anda.',
        }),
        if (response != null)
          order(response, target: personal ? agent.id : null, primary: true),
        section('Risiko • reputasi −10'),
        const Text(
          'Skandal menekan proyeksi mandat dan suara kongres selama tiga tahun.',
        ),
        if (life.executive &&
            c.canFormMinistry(district) &&
            life.office != Office.emergency &&
            !district.due(p.deadline))
          const Text(
            'Oposisi akan mengajukan mosi. Seperempat kursi Anda berbalik menentang kabinet.',
            style: TextStyle(color: coral),
          ),
        section('Hadapi penggerak • ${leader.name}'),
        Text(
          'Kepercayaan setelah pertemuan $afterVisit/60. ${afterVisit < 60 ? "Satu pertemuan belum cukup." : "Cukup untuk menarik dukungan penggerak."}',
        ),
        order(Move.visitBloc, target: b.index),
        const SizedBox(height: 8),
        Text(
          ties.file(b) == FileStatus.protected
              ? 'Rahasia sudah dilindungi. Dapatkan dukungan faksi lewat kesepakatan.'
              : 'Anda juga bisa memenuhi tuntutan faksi atau membocorkan rahasia pemimpinnya.',
        ),
      ] else
        Text(
          p.settled
              ? '${agent.name} sudah menarik tuduhan. Perkara ditutup pada Januari.'
              : 'Pertahankan dukungan hingga Januari agar komplotan bubar.',
          style: const TextStyle(color: jade),
        ),
      link('Berkas ${leader.name}', Icons.folder_open, () => audience(b)),
    ];
  }

  List<Widget> _congress() {
    final p = c.party;
    if (!p.founded) {
      return [
        heading('Bentuk ${c.partyName}', size: 21),
        const Text(
          'Ajak satu pengurus menjadi sekutu di Koalisi. Anda akan memimpin partai selama empat tahun pertama. Kursi partai mengikuti mandat pribadi Anda.',
        ),
        if (life.ally case final int id)
          _citizen(
            c.people[id],
            'Rekan pendiri',
            'Loyalitas ${c.loyalty(c.people[id])}',
          ),
        order(Move.foundParty, primary: true),
        link('Pilih sekutu', Icons.handshake, () => select(2)),
      ];
    }
    final other = c.challenger;
    final votes = c.congressVotes;
    return [
      heading(c.partyName, size: 21),
      Text(
        'Kongres ${p.congress}   ·   Mayoritas 51 suara',
        style: const TextStyle(color: brass),
      ),
      const SizedBox(height: 10),
      pair(
        _citizen(
          c.player,
          c.chairsParty ? 'Ketua partai' : 'Penantang',
          '$votes suara',
        ),
        _citizen(
          other,
          c.chairsParty ? 'Penantang' : 'Ketua partai',
          '${100 - votes} suara',
        ),
      ),
      const SizedBox(height: 10),
      stat('Proyeksi suara Anda', votes, color: votes >= 51 ? jade : coral),
      Text(
        'Ketua mendapat +4 pada proyeksi mandat. Jika rival memimpin, dampaknya −2. Ketua organisasi tetap ${c.leader.name}.',
      ),
      Text(
        'Dukungan perkumpulan • ${c.grassrootsVotes >= 0 ? "+" : ""}${c.grassrootsVotes} suara',
      ),
      if (c.endorsedRival case final Citizen candidate)
        Text(
          'Janji kepada ${candidate.name} • −10 suara',
          style: const TextStyle(color: coral),
        ),
      if (p.lastCongress != null)
        Text(p.lastCongress!, style: const TextStyle(color: brass)),
      section('Bersiap menghadapi kongres'),
      const Text(
        'Perkuat pengaruh politik, reputasi dan loyalitas pengurus. Sekutu menambah 5 suara. Skandal mengurangi 15 suara.',
      ),
      if (!c.chairsParty) ...[
        if (life.ally case final int id) ...[
          Text(
            'Sekutu • ${c.people[id].name}  ·  Loyalitas ${c.loyalty(c.people[id])}/70',
            style: TextStyle(color: c.allyWillDefect ? coral : jade),
          ),
          if (c.allyWillDefect) order(Move.meet, target: id),
        ],
        order(Move.conspire, primary: true),
      ],
      pair(
        order(Move.organize),
        link('Rundingkan koalisi', Icons.handshake, () => select(2)),
      ),
    ];
  }

  List<Widget> _press() => [
    heading(
      c.scandal ? 'Skandal hingga ${c.party.scandalUntil}' : 'Reputasi Anda',
      size: 20,
    ),
    stat('Reputasi pribadi', life.reputation, color: c.scandal ? coral : jade),
    if (c.party.report case final String line) Text(line),
    if (c.scandal) ...[
      const Text(
        'Proyeksi mandat −6. Dukungan kongres −15. Menerbitkan hak jawab menghentikan kedua dampak ini.',
        style: TextStyle(color: coral),
      ),
      order(Move.reply, primary: true),
    ],
    section('Redaksi dan sumber'),
    const Text(
      'Penyelidikan bersifat rahasia. Membocorkan berkas meningkatkan pengaruh pers dan dapat menggagalkan komplotan, tetapi kepercayaan pemilik rahasia turun 40.',
    ),
    for (final b in Bloc.values.where(
      (b) => b.present(polity) && ties.file(b) != FileStatus.sealed,
    ))
      contact(b, switch (ties.file(b)) {
        FileStatus.known => 'Rahasia ditemukan • pilih tindakan',
        FileStatus.public => 'Terbit di pers',
        _ => 'Berkas ditutup',
      }),
    link('Selidiki pemimpin faksi', Icons.manage_search, () => select(6)),
    order(Move.print),
  ];

  List<Widget> _motion() {
    if (!c.canFormMinistry(district)) {
      return [
        heading(polity.regime.label, size: 20),
        Text(polity.charter),
        const Text(
          'Konstitusi ini tidak mengatur pergantian kabinet melalui mosi parlementer. Periksa jalur kekuasaan sesuai rezim di Negara.',
        ),
        link('Lihat konstitusi', Icons.account_balance, () => select(3)),
      ];
    }
    final vote = c.confidence(district);
    final defending = life.executive;
    final yes = defending ? 100 - vote.yes : vote.yes;
    return [
      heading(c.ruler?.name ?? 'Kabinet petahana', size: 20),
      Text(
        'Proyeksi mosi   ·   $yes setuju   ·   ${100 - yes} menolak',
        style: const TextStyle(color: brass),
      ),
      stat(defending ? 'Dukungan kabinet' : 'Dukungan oposisi', vote.yes),
      Text(
        'Mandat Anda ${vote.own} dari ${life.seats}. Satu kursi hanya punya satu suara. Mitra partai dan ketua dengan kepercayaan minimal ${defending ? 60 : 70} mendukung Anda.',
      ),
      if (defending)
        const Text(
          'Skandal akibat persekongkolan memicu mosi di luar tahun pemilu. Kabinet jatuh jika 51 suara menolak Anda.',
        )
      else
        order(Move.noConfidence, primary: true),
      if (c.party.lastMotion != null)
        Text(c.party.lastMotion!, style: const TextStyle(color: brass)),
      section('Temui ketua partai'),
      for (final b in Bloc.parties)
        contact(
          b,
          '${vote.seats[b]} kursi  ·  ${vote.supporters.contains(b) ? "Mendukung Anda" : "Menentang Anda"}  ·  Kepercayaan ${ties.trust(b)}',
        ),
      const SizedBox(height: 8),
      const Text(
        'Dukungan pribadi berlaku untuk mosi. Agar kabinet bertahan pada Januari, amankan mayoritas 51 kursi sendiri atau bersama partai mitra.',
      ),
    ];
  }
}
