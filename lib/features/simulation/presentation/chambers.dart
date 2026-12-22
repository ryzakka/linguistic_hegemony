part of 'politics_screen.dart';

// Reading order on the location plate.
enum _Room { parliament, cabinet, palace, diplomacy }

extension _PowerRooms on _PoliticsState {
  BlocLeader person(Bloc b) => BlocLeader.at(b, polity, c.year);

  String location(_Room r) => switch (r) {
    _Room.parliament => district.regime.appointed ? 'Dewan' : 'Parlemen',
    _Room.cabinet => district.regime.local ? 'Administrasi' : 'Kabinet',
    _Room.palace => 'Istana',
    _Room.diplomacy => 'Diplomasi',
  };

  Iterable<_Room> get rooms =>
      _Room.values.where((r) => r != _Room.palace || polity.sovereign != null);

  Widget scene(
    _Room? r,
    String title, {
    String? subtitle,
    VoidCallback? onTap,
  }) {
    final tile = onTap != null;
    return Semantics(
      button: tile,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Stack(
          children: [
            Positioned.fill(
              child: r == null
                  ? Image.asset(
                      'assets/atlas/study.webp',
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, .25),
                    )
                  : Engraving(
                      r.index,
                      height: double.infinity,
                      sheet: 'chambers',
                      aspectRatio: 1.5,
                    ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: onTap == null ? rim : actionRim),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0x33000c0c),
                      Color(0xf509191c),
                    ],
                    stops: [0, .47, 1],
                  ),
                ),
              ),
            ),
            if (onTap != null)
              const Positioned(
                top: 7,
                right: 7,
                child: ActionMark(label: 'Masuk'),
              ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                hoverColor: const Color(0x33e6bd78),
                child: Container(
                  constraints: BoxConstraints(
                    minHeight: tile
                        ? 110
                        : r == null
                        ? 148
                        : 194,
                  ),
                  padding: EdgeInsets.all(tile ? 8 : 16),
                  alignment: Alignment.bottomLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (subtitle != null) caption(subtitle),
                      Text(
                        title,
                        style: display(tile ? 15 : 24).copyWith(
                          shadows: const [
                            Shadow(color: Colors.black, blurRadius: 6),
                          ],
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
    );
  }

  Widget contact(Bloc b, String note, {String? badge}) {
    final l = person(b);
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Frame(
        padding: const EdgeInsets.all(10),
        onTap: () => audience(b),
        child: Row(
          children: [
            LeaderPortrait(l, size: 62),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  caption(badge ?? b.nameIn(polity)),
                  heading(l.name, size: 17),
                  Text(note, style: const TextStyle(color: muted)),
                ],
              ),
            ),
            const ActionMark(),
          ],
        ),
      ),
    );
  }

  List<Widget> office(Country hub) {
    final guests = Bloc.values.where((b) => b.present(polity)).toList()
      ..sort((a, b) => ties.trust(a).compareTo(ties.trust(b)));
    final danger = guests.first;
    final visitor =
        currentOffer ??
        (ties.trust(danger) < 25
            ? danger
            : guests[(c.year - 1900) % guests.length]);
    return [
      scene(null, 'Kantor pribadi', subtitle: '${hub.name}   /   ${c.year}'),
      const SizedBox(height: 10),
      LayoutBuilder(
        builder: (_, box) {
          final columns = box.maxWidth > 570
              ? rooms.length
              : box.maxWidth >= 365 && rooms.length == 3
              ? 3
              : 2;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in rooms)
                SizedBox(
                  width: (box.maxWidth - 8 * (columns - 1)) / columns,
                  child: scene(r, location(r), onTap: () => enter(r)),
                ),
            ],
          );
        },
      ),
      section(
        'Agenda   /   ${district.regime.session} ${district.next(c.year)}',
      ),
      Text(
        life.running
            ? 'Pencalonan tercatat. Perkuat dukungan sebelum sidang.'
            : 'Belum terdaftar. Siapkan ${Move.run.cost} koin untuk mengikuti ${district.regime.session.toLowerCase()}.',
      ),
      contact(
        visitor,
        ties.trust(visitor) < 25
            ? 'Menentang Anda. Kepercayaan ${ties.trust(visitor)}/100.'
            : '“Saya ingin Anda mendukung usul ini.”  ${ties.request(visitor, life, polity, c.year).title}.',
        badge: currentOffer == visitor
            ? 'Surat masuk'
            : ties.trust(visitor) < 25
            ? 'Laporan intelijen'
            : 'Tamu tahun ini',
      ),
      if (guests.any((b) => ties.trust(b) < 25 || ties.trust(b) >= 75)) ...[
        section('Laporan intelijen  /  ${c.year + 3 - (c.year - 1900) % 3}'),
        const Text(
          'Setiap tiga tahun, tokoh terkaya di antara sahabat dan lawan dapat menghabiskan 60 koin untuk kampanye pers. Reputasi Anda berubah +3 atau −3.',
        ),
        for (final b in guests.where(
          (b) => ties.trust(b) < 25 || ties.trust(b) >= 75,
        ))
          Text(
            '${person(b).name}  ·  ${ties.attitude(b)}  ·  ${ties.wealth(person(b))} koin',
            style: TextStyle(color: ties.trust(b) < 25 ? coral : jade),
          ),
      ],
      if (guests.any((b) => ties.file(b) == FileStatus.known)) ...[
        section('Berkas rahasia terbuka'),
        for (final b in guests.where((b) => ties.file(b) == FileStatus.known))
          contact(b, person(b).secret),
      ],
      const SizedBox(height: 8),
    ];
  }

  List<Widget> visit(_Room r) => [
    Row(
      children: [
        TextButton.icon(
          onPressed: () => enter(null),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Kantor'),
        ),
        const Spacer(),
        DropdownButton<_Room>(
          value: r,
          underline: const SizedBox.shrink(),
          dropdownColor: pine,
          items: [
            for (final v in rooms)
              DropdownMenuItem(value: v, child: Text(location(v))),
          ],
          onChanged: enter,
        ),
      ],
    ),
    scene(r, location(r), subtitle: '${polity.regime.label}   /   ${c.year}'),
    const SizedBox(height: 12),
    ...switch (r) {
      _Room.parliament => assemblyRoom(),
      _Room.cabinet => cabinetRoom(),
      _Room.palace => palaceRoom(),
      _Room.diplomacy => embassy(),
    },
  ];

  List<Widget> assemblyRoom() {
    final division = ties.vote(life, polity, c.year, petitioner);
    final proposer = person(petitioner);
    return [
      pair(
        SizedBox(
          height: 130,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _Seats(life.seats, division.seats)),
              ),
              Text('${life.seats}/100', style: display(18, brass)),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            caption('Sebaran ${district.unit}'),
            Text(
              'Anda  ·  ${life.seats}',
              style: const TextStyle(color: brass),
            ),
            for (final b in Bloc.parties)
              Text(
                '${b.nameIn(polity)}  ·  ${division.seats[b]}',
                style: TextStyle(color: _ribbons[b.index]),
              ),
            if (ties.partner(c.year) case final Bloc ally)
              Text('Mitra • ${ally.nameIn(polity)}'),
          ],
        ),
      ),
      if (ties.lastVote != null) ...[
        section('Putusan terakhir'),
        Text(ties.lastVote!, style: const TextStyle(color: brass)),
      ],
      section('Petisi warga  /  pilih usul'),
      Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final b in Bloc.parties)
            ChoiceChip(
              label: Text(person(b).petition),
              selected: petitioner == b,
              onSelected: (_) => changePetition(b),
            ),
        ],
      ),
      section('Perdebatan  /  ketuk tokoh untuk berunding'),
      for (final b in Bloc.parties)
        contact(
          b,
          b == petitioner
              ? (division.supporters.contains(b)
                    ? '“Saya mengajukan petisi ini.”'
                    : '“Saya menarik dukungan sampai kepercayaan pulih ke 40.”')
              : division.supporters.contains(b)
              ? (ties.aligned(b, c.year)
                    ? '“Kami terikat perjanjian koalisi.”'
                    : '“Kami percaya pada kepemimpinan Anda.”')
              : '“Saya menolak.”  Kepercayaan ${ties.trust(b)}/${person(b).temper.threshold}.',
          badge:
              '${division.seats[b]} ${division.supporters.contains(b) ? "setuju" : "menolak"} • ${b.nameIn(polity)}',
        ),
      section('Proyeksi suara'),
      Text(
        '${division.yes} setuju  ·  ${100 - division.yes} menolak',
        style: display(18, division.passed ? jade : coral),
      ),
      Text(
        'Semua ${district.unit} Anda mendukung petisi. Jika lolos, pengaruh ${proposer.cause.label.toLowerCase()} +5. Petisi tidak mengubah hukum.',
      ),
      order(Move.petition, target: petitioner.index, primary: true),
      if (c.canFormMinistry(district))
        link('Mosi parlemen', Icons.how_to_vote, () => openFile(_File.motion)),
      link('Perundingan koalisi', Icons.handshake, () => select(2)),
      link(
        'Undang-undang dan kebijakan',
        Icons.account_balance,
        () => select(3),
      ),
    ];
  }

  List<Widget> palaceRoom() {
    final court = polity;
    return [
      heading(court.sovereign!, size: 22),
      Text(court.charter, style: const TextStyle(color: brass)),
      section('Garis suksesi'),
      Text(
        'Pewaris • ${court.generation == 0 && court.base.heir != null ? court.base.heir : "Belum diumumkan"}',
      ),
      Text(
        'Perkiraan pergantian takhta ${court.nextSuccession}. Legitimasi turun 12 saat suksesi.',
      ),
      stat('Legitimasi', court.legitimacy),
      if (court.regime.palace) ...[
        stat(
          'Restu istana',
          district.palaceSupport(life, c.year),
          color: brass,
        ),
        const Text(
          'Perlu restu 50 untuk memimpin. Di bawah 35, kabinet terancam jatuh.',
        ),
      ] else
        const Text('Kepercayaan parlemen menentukan pemerintahan.'),
      section('Audiensi'),
      contact(Bloc.court, 'Penasihat takhta  ·  ${ties.attitude(Bloc.court)}'),
      contact(
        Bloc.nobility,
        'Kepala keluarga  ·  ${ties.attitude(Bloc.nobility)}',
      ),
      if (court.regime.palace) order(Move.constitution),
      link('Dinasti Anda', Icons.account_tree, () => select(4)),
    ];
  }

  List<Widget> cabinetRoom() {
    final local = district.regime.local;
    final acting = life.executive ? c.player : c.ruler;
    return [
      if (acting != null && !local)
        Row(
          children: [
            Portrait(acting, c.year, size: 72),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  caption(polity.regime.executive),
                  heading(acting.name, size: 20),
                ],
              ),
            ),
          ],
        )
      else
        heading(local ? 'Pemerintah wilayah' : 'Kabinet petahana', size: 21),
      Text(
        '${polity.charter}  ·  Kas ${polity.cash}  ·  Legitimasi ${polity.legitimacy}',
      ),
      section(local ? 'Pejabat daerah' : 'Dewan menteri'),
      if (local)
        const Text('Pemerintah pusat menentukan pengangkatan pejabat wilayah.')
      else
        const Text(
          'Jika Anda memimpin, setiap menteri dengan kepercayaan 60 atau lebih memberi +1 pengaruh di bidangnya setiap Januari.',
        ),
      const SizedBox(height: 6),
      for (var i = 0; i < Portfolio.values.length; i += 2)
        pair(
          ministerCard(Portfolio.values[i]),
          ministerCard(Portfolio.values[i + 1]),
        ),
      if (!local) ...[
        section('Perombakan kabinet'),
        for (final p in Portfolio.values)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(p.label),
            subtitle: Text(
              'Calon • ${person(p.other(ties.minister(p, polity))).name}',
            ),
            children: [
              contact(p.other(ties.minister(p, polity)), 'Temui calon menteri'),
              order(
                Move.appoint,
                target: p.other(ties.minister(p, polity)).index,
              ),
            ],
          ),
      ],
      if (c.canFormMinistry(district) && !life.executive) order(Move.ministry),
      link('Kelola negara', Icons.account_balance, () => select(3)),
    ];
  }

  Widget ministerCard(Portfolio p) {
    final b = ties.minister(p, polity);
    if (p == Portfolio.education && life.office == Office.minister) {
      return Row(
        children: [
          Portrait(c.player, c.year, size: 60),
          const SizedBox(width: 10),
          Expanded(child: Text('${c.player.name} • Menteri pendidikan')),
        ],
      );
    }
    return contact(
      b,
      '${p.power.label}  ·  Kepercayaan ${ties.trust(b)}',
      badge: p.label,
    );
  }

  List<Widget> embassy() {
    final ctrl = ref.read(gameControllerProvider.notifier);
    final options =
        game.countries
            .where((v) => game.world.polity(v.id) != polity.id)
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    if (options.isEmpty) return [const Text('Belum ada mitra asing.')];
    final id = mission ?? game.selectedCountryId;
    final other =
        options.where((v) => v.id == id).firstOrNull ??
        options.where((v) => ctrl.checkTreatyUpgrade(v.id).ok).firstOrNull ??
        options.first;
    final g = game.world.government(other.id);
    final envoy = ctrl.treatyEnvoy(other);
    final offer = ctrl.checkTreatyUpgrade(other.id, concede: true);
    final terms = ctrl.checkTreatyUpgrade(other.id);
    final status = other.officialStatus;
    return [
      DropdownButtonFormField<String>(
        key: ValueKey(other.id),
        initialValue: other.id,
        isExpanded: true,
        dropdownColor: pine,
        decoration: const InputDecoration(labelText: 'Mitra perundingan'),
        items: [
          for (final v in options)
            DropdownMenuItem(
              value: v.id,
              child: Text(v.name, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: changeMission,
      ),
      const SizedBox(height: 14),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: [
                Portrait(c.player, c.year, size: 80),
                Text(
                  c.player.name,
                  style: display(16),
                  textAlign: TextAlign.center,
                ),
                Text(c.title, textAlign: TextAlign.center),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 25),
            child: Icon(Icons.handshake_outlined, color: brass, size: 32),
          ),
          Expanded(
            child: Column(
              children: [
                LeaderPortrait(envoy, size: 80),
                Text(
                  envoy.name,
                  style: display(16),
                  textAlign: TextAlign.center,
                ),
                Text('Utusan ${other.name}', textAlign: TextAlign.center),
              ],
            ),
          ),
        ],
      ),
      section('Hubungan  /  ${status.shortBadge}'),
      Text('${g.regime.label}  ·  ${g.sovereign ?? g.charter}'),
      const Divider(height: 22),
      heading(status.nextTreatyTitle, size: 19),
      Text(terms.reason, style: TextStyle(color: terms.ok ? jade : coral)),
      const SizedBox(height: 8),
      Text('Kas organisasi ${game.culturalPoints} CIP'),
      if (status != OfficialLanguageStatus.coOfficialState && terms.cost > 0)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: OrderButton(
            'Rundingkan traktat  ·  ${terms.cost} CIP',
            Icons.draw,
            terms.ok ? () => ratify(other, terms.cost) : null,
          ),
        ),
      if (status != OfficialLanguageStatus.coOfficialState &&
          terms.cost > 0) ...[
        section('Tawaran balik  /  ${envoy.temper.label}'),
        Text(
          '“Serahkan hak pengumuman traktat kepada kami. Kami akan menanggung 2 CIP.” — ${envoy.name}',
        ),
        Text(
          'Reputasi pribadi −${envoy.concessionCost}.',
          style: const TextStyle(color: coral),
        ),
        if (!offer.ok && (terms.ok || offer.reason != terms.reason))
          Text(offer.reason),
        const SizedBox(height: 8),
        OrderButton(
          'Terima konsesi${offer.cost > 0 ? "  ·  ${offer.cost} CIP" : ""}',
          Icons.handshake,
          offer.ok ? () => ratify(other, offer.cost, envoy: envoy) : null,
          primary: false,
        ),
      ],
    ];
  }

  Future<void> ratify(Country other, int cost, {BlocLeader? envoy}) async {
    final concede = envoy != null;
    final approved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: heading(other.name, size: 21),
        content: Text(
          '${other.officialStatus.nextTreatyTitle}\nKas organisasi −$cost CIP.${envoy == null ? "" : "\nHak pengumuman untuk ${envoy.name}. Reputasi −${envoy.concessionCost}."}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          OrderButton(
            'Tanda tangani',
            Icons.draw,
            () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    if (approved != true || !mounted) return;
    final ctrl = ref.read(gameControllerProvider.notifier);
    final now = ref.read(gameControllerProvider);
    final current = now.countries.firstWhere((v) => v.id == other.id);
    final success =
        now.status == GameStatus.playing &&
        now.activeDilemma == null &&
        current.officialStatus == other.officialStatus &&
        (envoy == null || ctrl.treatyEnvoy(current).name == envoy.name) &&
        ctrl.checkTreatyUpgrade(other.id, concede: concede).cost == cost &&
        ctrl.advanceOfficialStatus(other.id, concede: concede);
    changeMission(other.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Traktat dengan ${other.name} disahkan.'
              : 'Syarat telah berubah. Periksa kembali tawaran.',
        ),
      ),
    );
  }
}
