part of 'main_game_screen.dart';

enum _Panel {
  politics,
  menu,
  home,
  search,
  key,
  agenda,
  founders,
  research,
  report,
  diplomacy,
  news,
  routes,
  identity,
  ranking,
  council,
  victory,
  ai,
  guide,
}

typedef _Open = Future<void> Function(_Panel panel, [Country? country]);
typedef _Choice = ({_Panel panel, Country? country});
typedef _Step = ({String title, _Panel panel});

String _date(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

_Step _nextStep(GameState game, bool rail, bool sea) {
  final c = game.commonwealth;
  if (c != null && c.party.plotting && !c.plotBlocked) {
    return (
      title: 'Intrik • sebelum ${c.party.deadline}',
      panel: _Panel.politics,
    );
  }
  if (c != null && c.scandal) {
    return (title: 'Tanggapi skandal', panel: _Panel.politics);
  }
  if (c != null && c.life.successionYear == c.year && game.isPaused) {
    return (title: 'Warisan ${c.player.name}', panel: _Panel.politics);
  }
  if (c != null &&
      c.year > 1900 &&
      game.district.due(c.year) &&
      game.isPaused &&
      game.currentDate.month == 1) {
    return (title: 'Hasil mandat ${c.year}', panel: _Panel.politics);
  }
  if (c != null && c.sponsor != null && !c.life.pledged) {
    return (title: 'Tawaran ${c.sponsor!.name}', panel: _Panel.politics);
  }
  if (c != null && c.life.network.invitation != null) {
    return (title: 'Undangan faksi', panel: _Panel.politics);
  }
  if (c != null &&
      c.life.network.patron != null &&
      c.life.network.deadline == c.year) {
    return (title: 'Janji faksi jatuh tempo', panel: _Panel.politics);
  }
  if (game.activeCrisesCount > 0) {
    return (
      title: 'Tanggapi ${game.activeCrisesCount} krisis',
      panel: _Panel.agenda,
    );
  }
  if (c?.due != null) {
    return (title: 'Tepati janji hingga ${c!.due}', panel: _Panel.founders);
  }
  if (c != null &&
      c.year == 1900 &&
      !c.life.running &&
      c.life.actions > 0 &&
      c.life.money >= Move.run.cost) {
    return (
      title: '${game.district.registration} ${game.district.next(c.year)}',
      panel: _Panel.politics,
    );
  }
  if (c != null && c.agendaOpen && c.proposers.isNotEmpty) {
    return (title: 'Pilih program sidang', panel: _Panel.founders);
  }
  if (game.activeResolution != null) {
    return (title: 'Tinjau suara dewan', panel: _Panel.council);
  }
  if (c != null && c.life.actions > 0) {
    if (!c.life.running && c.life.money >= Move.run.cost) {
      return (
        title: '${game.district.registration} ${game.district.next(c.year)}',
        panel: _Panel.politics,
      );
    }
    return (
      title: '${c.life.actions} tindakan politik',
      panel: _Panel.politics,
    );
  }
  if (!rail) return (title: 'Pelajari jalur kereta', panel: _Panel.research);
  if (game.activeBubbles.isNotEmpty) {
    return (
      title: 'Tinjau ${game.activeBubbles.length} misi',
      panel: _Panel.agenda,
    );
  }
  final hub = game.countries.where((v) => v.id == game.playerHubId).firstOrNull;
  if (!sea && hub != null && hub.neighbors.isEmpty && hub.hasMajorSeaport) {
    return (title: 'Pelajari armada niaga', panel: _Panel.research);
  }
  if (game.currentEraMandate.isCompleted) {
    return (title: 'Tinjau pengaruh dunia', panel: _Panel.victory);
  }
  return (title: 'Tinjau sasaran traktat', panel: _Panel.agenda);
}

Widget _strip(List<Widget> children, {bool bottom = false}) => DecoratedBox(
  decoration: BoxDecoration(
    gradient: railFinish,
    border: bottom
        ? const Border(top: BorderSide(color: brass))
        : const Border(bottom: BorderSide(color: rim)),
    boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 10)],
  ),
  child: Material(
    type: MaterialType.transparency,
    child: SizedBox(
      height: bottom ? 60 : 54,
      child: Row(children: children),
    ),
  ),
);

/// The ribbon leaves the map interactive, including the political briefing.
class _PauseRibbon extends StatelessWidget {
  const _PauseRibbon(this.reason, this.speed, this.onResume);
  final PauseReason reason;
  final int speed;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final label = reason.automatic
        ? 'JEDA OTOMATIS'
        : reason == PauseReason.manual
        ? 'JEDA MANUAL'
        : 'WAKTU DIJEDA';
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        height: 58,
        constraints: const BoxConstraints(maxWidth: 378),
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xff692e27), Color(0xff391d20)],
          ),
          border: Border.all(color: brass, width: 1.5),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(10),
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 9,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.pause_circle_outline, color: brass, size: 30),
            const SizedBox(width: 9),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: display(14, brass)),
                      Text(
                        reason.label,
                        style: const TextStyle(
                          color: ivory,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            FilledButton(
              key: const ValueKey('resume-clock'),
              onPressed: onResume,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.play_arrow_rounded, size: 20),
                  Text(
                    '${reason == PauseReason.start ? "Mulai" : "Lanjut"} $speed×',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AutoPauseSetting extends ConsumerWidget {
  const _AutoPauseSetting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(
      gameControllerProvider.select((game) => game.autoPause),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        caption('Jeda otomatis'),
        DropdownButton<AutoPause>(
          key: const ValueKey('auto-pause'),
          isExpanded: true,
          value: mode,
          icon: const Icon(Icons.expand_more, color: brass),
          items: [
            for (final option in AutoPause.values)
              DropdownMenuItem(value: option, child: Text(option.label)),
          ],
          onChanged: (value) {
            if (value != null) {
              ref.read(gameControllerProvider.notifier).setAutoPause(value);
            }
          },
        ),
        Text(
          mode.description,
          style: const TextStyle(color: muted, height: 1.25),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _CampaignHeader extends StatelessWidget {
  const _CampaignHeader(this.game, this.controller, this.open);
  final GameState game;
  final GameController controller;
  final _Open open;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      final choosing = game.status == GameStatus.selectingOrigin;
      final paused = game.isPaused;
      final speed = game.gameSpeed;
      final wide = w >= 920;
      final expanded = w >= 580;
      final number = NumberFormat.compact();
      final c = game.commonwealth;
      final fg = paused ? night : ivory;
      Widget speedButton(int n, {bool cycle = false}) {
        final chosen = speed == n;
        return Tooltip(
          message: cycle
              ? 'Ubah kecepatan dan jalankan waktu'
              : 'Jalankan waktu $n×',
          child: Semantics(
            button: true,
            selected: chosen,
            child: Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Material(
                color: chosen ? const Color(0xff38594d) : pine,
                shape: RoundedRectangleBorder(
                  side: BorderSide(
                    color: chosen ? brass : rim,
                    width: chosen ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: InkWell(
                  onTap: () => controller.setSpeed(
                    cycle ? (speed == 4 ? 1 : speed * 2) : n,
                  ),
                  child: SizedBox(
                    width: cycle ? 48 : 40,
                    height: 42,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$n×',
                          style: TextStyle(
                            color: chosen ? brass : ivory,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (cycle)
                          const Icon(Icons.swap_horiz, size: 15, color: brass),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      return _strip([
        IconButton(
          tooltip: 'Menu kampanye',
          color: brass,
          icon: const Icon(Icons.menu),
          onPressed: () => open(_Panel.menu),
        ),
        if (wide || (choosing && expanded))
          Flexible(
            flex: 2,
            fit: FlexFit.tight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Frame(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                onTap: () => open(
                  choosing || c == null ? _Panel.identity : _Panel.politics,
                ),
                child: Row(
                  children: [
                    if (c != null)
                      Portrait(c.player, c.year, size: 40)
                    else
                      Icon(Icons.shield, color: game.playerColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        c?.player.name ?? game.languageName,
                        style: display(16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: brass, size: 18),
                  ],
                ),
              ),
            ),
          ),
        _LayerMenu(
          mode: game.colorMode,
          accentColor: game.playerColor,
          onSelected: controller.setMapColorMode,
        ),
        if (wide && !choosing) ...[
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Frame(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 10,
                ),
                onTap: () => open(c == null ? _Panel.victory : _Panel.politics),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        c == null
                            ? '${number.format(game.totalFluentAndNative)} fasih'
                            : '${c.occupation}   ·   ${c.life.money} koin   ·   Reputasi ${c.life.reputation}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: jade,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: brass, size: 18),
                  ],
                ),
              ),
            ),
          ),
          if (w >= 1120)
            TextButton.icon(
              onPressed: () => open(_Panel.routes),
              icon: const AtlasIcon(AtlasObject.compass, size: 27),
              label: Text(game.globalizationPhase.shortLabel),
            ),
        ] else if (choosing || expanded)
          const Spacer(),
        Expanded(
          flex: wide ? 1 : 2,
          child: Center(
            child: Text(
              _date(game.currentDate),
              maxLines: 1,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: ivory,
              ),
            ),
          ),
        ),
        if (!choosing) ...[
          Tooltip(
            message: paused ? 'Jalankan waktu (Spasi)' : 'Jeda waktu (Spasi)',
            child: Material(
              color: paused ? brass : pine,
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: brass),
                borderRadius: BorderRadius.circular(5),
              ),
              child: InkWell(
                onTap: controller.togglePause,
                child: SizedBox(
                  height: 42,
                  width: expanded ? 104 : 42,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                        color: fg,
                      ),
                      if (expanded)
                        Flexible(
                          child: Text(
                            paused ? 'Lanjutkan' : 'Jeda',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: fg,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (expanded)
            for (final n in [1, 2, 4]) speedButton(n)
          else
            speedButton(speed, cycle: true),
        ],
        const SizedBox(width: 5),
      ]);
    },
  );
}

class _CampaignDock extends StatelessWidget {
  const _CampaignDock(this.game, this.open);
  final GameState game;
  final _Open open;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth >= 920;
      final c = game.commonwealth;
      if (game.status == GameStatus.selectingOrigin) {
        return _strip([
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              wide
                  ? 'Pilih markas  ·  Ketuk wilayah di peta untuk melihat kondisi setempat.'
                  : 'Pilih markas',
              style: TextStyle(
                color: ivory,
                fontSize: wide ? 17 : 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          OrderButton('Cari wilayah', Icons.search, () => open(_Panel.search)),
          const SizedBox(width: 10),
        ], bottom: true);
      }
      // Leave room for both the title and status on smaller tablets.
      final compact = wide && box.maxWidth < 1120;
      final gap = compact ? 6.0 : 10.0;
      Widget item(
        _Panel panel,
        AtlasObject icon,
        String title,
        String detail, {
        int flex = 1,
        Color tint = brass,
      }) {
        final symbol = AtlasIcon(icon, size: wide ? (compact ? 32 : 38) : 30);
        final label = Text(
          title,
          style: TextStyle(
            fontSize: wide
                ? (compact ? 14 : 16)
                : box.maxWidth < 380
                ? 11.5
                : 13,
            fontFamily: wide ? "Cinzel" : "SourceSans",
            color: tint == coral ? coral : ivory,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
        return Expanded(
          flex: wide ? flex : 1,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 3 : 1.5,
              vertical: 4,
            ),
            child: Semantics(
              button: true,
              child: Material(
                clipBehavior: Clip.antiAlias,
                color: pine,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: tint == coral ? coral : actionRim),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Tooltip(
                  message: detail,
                  child: InkWell(
                    onTap: () => open(panel),
                    child: SizedBox.expand(
                      child: wide
                          ? Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: compact ? 4 : 8,
                              ),
                              child: Row(
                                children: [
                                  symbol,
                                  SizedBox(width: gap),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        label,
                                        Text(
                                          detail,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: compact ? 12 : 13,
                                            color: tint == coral
                                                ? coral
                                                : muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!compact)
                                    const Icon(
                                      Icons.chevron_right,
                                      color: brass,
                                      size: 16,
                                    ),
                                ],
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                symbol,
                                FittedBox(fit: BoxFit.scaleDown, child: label),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      final urgent = game.activeCrisesCount;
      final count = urgent > 0 ? urgent : game.activeBubbles.length;
      return _strip([
        if (c != null)
          item(
            _Panel.politics,
            AtlasObject.parliament,
            'Politik',
            '${c.life.actions}/2 tindakan',
            tint: jade,
          ),
        if (c != null)
          item(
            _Panel.founders,
            AtlasObject.gavel,
            'Sidang',
            'Kohesi ${c.cohesion}%',
          ),
        item(
          _Panel.research,
          AtlasObject.microscope,
          'Riset',
          '${game.culturalPoints} CIP',
          tint: jade,
        ),
        item(
          _Panel.report,
          AtlasObject.map,
          'Wilayah',
          game.selectedCountry?.name ?? 'Cari wilayah',
        ),
        item(
          _Panel.agenda,
          AtlasObject.scroll,
          'Agenda',
          urgent > 0
              ? '$urgent krisis'
              : count > 0
              ? '$count misi'
              : 'Mandat era',
          tint: urgent > 0 ? coral : brass,
        ),
        item(
          _Panel.news,
          AtlasObject.newspaper,
          'Kabar',
          game.newsFeed.firstOrNull?.title ?? 'Belum ada kabar',
          flex: 2,
        ),
      ], bottom: true);
    },
  );
}

class _Briefing extends StatefulWidget {
  const _Briefing(this.game, this.step, this.open);
  final GameState game;
  final _Step step;
  final _Open open;

  @override
  State<_Briefing> createState() => _BriefingState();
}

class _BriefingState extends State<_Briefing> {
  bool folded = false;
  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final size = MediaQuery.sizeOf(context);
    final narrow = size.width < 820;
    final step = widget.step;
    final urgent = game.activeCrisesCount > 0;
    final election = game.commonwealth;
    return Frame(
      padding: EdgeInsets.zero,
      child: SizedBox(
        width: folded ? 44 : math.min(narrow ? 268.0 : 318.0, size.width - 78),
        child: Row(
          children: [
            if (!folded && !narrow)
              const Padding(
                padding: EdgeInsets.only(left: 10),
                child: AtlasBezel(
                  size: 43,
                  child: AtlasIcon(AtlasObject.scroll),
                ),
              ),
            if (!folded)
              Expanded(
                child: InkWell(
                  onTap: () => widget.open(step.panel),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          [
                            'ARAHAN',
                            if (narrow)
                              '${game.culturalPoints} CIP'
                            else
                              'MANDAT ${game.district.next(game.currentDate.year)}',
                          ].join('   ·   '),
                          style: TextStyle(
                            color: urgent ? coral : brass,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                step.title,
                                style: TextStyle(
                                  color: ivory,
                                  fontWeight: FontWeight.bold,
                                  fontSize: narrow ? 15 : 17,
                                ),
                              ),
                            ),
                            const ActionMark(),
                          ],
                        ),
                        if (!narrow) ...[
                          const SizedBox(height: 5),
                          LinearProgressIndicator(
                            value: election == null
                                ? 0
                                : 1 -
                                      (game.district.next(election.year) -
                                              election.year -
                                              (game.currentDate.month - 1) /
                                                  12) /
                                          (game.district.government?.term ?? 5),
                            color: brass,
                            backgroundColor: pine,
                            minHeight: 3,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            IconButton(
              tooltip: folded ? 'Tampilkan arahan' : 'Ringkas arahan',
              onPressed: () => setState(() => folded = !folded),
              icon: Icon(
                folded ? Icons.assignment_outlined : Icons.remove,
                color: urgent ? coral : brass,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<_Choice?> _orders(
  BuildContext context,
  WidgetRef ref,
  GameState game,
  _Panel panel,
) {
  final menu = panel == _Panel.menu;
  final playing = game.status == GameStatus.playing;
  final ctrl = ref.read(gameControllerProvider.notifier);
  final tech = ref.read(techTreeProvider.notifier);
  final nodes = ref.read(techTreeProvider);
  final c = game.commonwealth;
  final mandate = game.currentEraMandate;
  final targets = <({Country country, int cost})>[];
  if (!menu) {
    for (final country in game.countries) {
      if (country.officialStatus == OfficialLanguageStatus.coOfficialState) {
        continue;
      }
      final check = ctrl.checkTreatyUpgrade(country.id);
      if (check.ok) targets.add((country: country, cost: check.cost));
    }
    targets.sort(
      (a, b) => a.cost == b.cost
          ? a.country.name.compareTo(b.country.name)
          : a.cost.compareTo(b.cost),
    );
  }
  final nextRoute = nodes
      .where(
        (n) =>
            !n.isUnlocked &&
            [
              'vec_rail_telegraph',
              'vec_maritime_shipping',
              'vec_commercial_aviation',
            ].contains(n.id),
      )
      .firstOrNull;
  final selected = game.selectedCountry;
  final check = selected == null ? null : ctrl.checkTreatyUpgrade(selected.id);
  var automatic = game.autoCollectYellow;
  return showDialog<_Choice>(
    context: context,
    builder: (ctx) {
      Widget action(
        IconData icon,
        String title,
        String detail,
        _Panel? panel, {
        Country? country,
        Color color = brass,
      }) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        leading: switch (panel) {
          _Panel.politics ||
          _Panel.council => const AtlasIcon(AtlasObject.parliament),
          _Panel.founders => const AtlasIcon(AtlasObject.gavel),
          _Panel.research => const AtlasIcon(AtlasObject.microscope),
          _Panel.search ||
          _Panel.report ||
          _Panel.key => const AtlasIcon(AtlasObject.map),
          _Panel.news => const AtlasIcon(AtlasObject.newspaper),
          _Panel.identity || _Panel.guide => const AtlasIcon(AtlasObject.pen),
          _Panel.victory => const AtlasIcon(AtlasObject.globe),
          _Panel.routes => const AtlasIcon(AtlasObject.compass),
          _ => Icon(icon, color: color),
        },
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: ivory,
          ),
        ),
        subtitle: detail.isEmpty
            ? null
            : Text(
                detail,
                style: const TextStyle(
                  color: muted,
                  fontSize: 14,
                  height: 1.25,
                ),
              ),
        trailing: panel == null ? null : const ActionMark(),
        onTap: panel == null
            ? null
            : () => Navigator.pop(ctx, (panel: panel, country: country)),
      );
      Widget section(String title) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 6),
        child: caption(title),
      );
      return Theme(
        data: atlasTheme,
        child: Dialog(
          insetPadding: const EdgeInsets.all(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540, maxHeight: 680),
            child: Frame(
              padding: const EdgeInsets.fromLTRB(16, 6, 10, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (MediaQuery.sizeOf(context).width >= 360) ...[
                        AtlasIcon(
                          menu ? AtlasObject.compass : AtlasObject.scroll,
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: heading(menu ? 'Kampanye' : 'Agenda', size: 20),
                      ),
                      if (playing)
                        Text(
                          '${game.culturalPoints} CIP',
                          style: const TextStyle(
                            color: jade,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const Divider(color: rim, height: 1),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(right: 8),
                      children: menu
                          ? [
                              action(
                                Icons.shield,
                                game.languageName,
                                c?.title ?? 'Identitas bahasa',
                                _Panel.identity,
                              ),
                              if (playing) ...[
                                const Divider(color: rim),
                                const _AutoPauseSetting(),
                                const Divider(color: rim),
                                action(
                                  Icons.public,
                                  'Pengaruh dunia',
                                  '${game.totalFluentAndNative} penutur fasih dan ibu di antara ${game.totalSpeakers} pengguna bahasa',
                                  _Panel.victory,
                                ),
                                action(
                                  Icons.route,
                                  'Mandat dan jalur perjalanan',
                                  game.globalizationPhase.title,
                                  _Panel.routes,
                                ),
                                action(
                                  Icons.emoji_events_outlined,
                                  'Peringkat bahasa',
                                  '',
                                  _Panel.ranking,
                                ),
                                action(
                                  game.isCouncilUnlocked
                                      ? Icons.account_balance
                                      : Icons.lock_outline,
                                  'Dewan politik',
                                  game.isCouncilUnlocked
                                      ? 'Tinjau suara dan resolusi'
                                      : 'Terbuka tahun 1945, saat jangkauan dunia mencapai 12%, atau saat 25% warga fasih di masing-masing dari 3 wilayah.',
                                  game.isCouncilUnlocked
                                      ? _Panel.council
                                      : null,
                                ),
                                if (game.digitalEra)
                                  action(
                                    Icons.memory,
                                    'Riset penerjemah AI',
                                    '${(game.aiTranslationProgress * 100).toStringAsFixed(1)}%',
                                    _Panel.ai,
                                  ),
                                StatefulBuilder(
                                  builder: (_, refresh) => SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: const Text(
                                      'Kumpulkan misi kuning otomatis',
                                    ),
                                    subtitle: const Text(
                                      'Imbalan CIP bisa berkurang. Bonus pelajar hanya didapat secara manual.',
                                    ),
                                    value: automatic,
                                    onChanged: (v) {
                                      ctrl.toggleAutoCollectYellow();
                                      ctrl.saveNow();
                                      refresh(() => automatic = v);
                                    },
                                  ),
                                ),
                              ],
                              const Divider(color: rim),
                              action(
                                Icons.menu_book_outlined,
                                'Panduan bermain',
                                'Aturan dan ensiklopedia',
                                _Panel.guide,
                              ),
                              action(
                                Icons.home_outlined,
                                playing
                                    ? 'Simpan dan kembali ke menu'
                                    : 'Kembali ke menu utama',
                                '',
                                _Panel.home,
                              ),
                            ]
                          : [
                              if (c != null) ...[
                                section('Politik   /   ${c.year}'),
                                action(
                                  Icons.how_to_vote,
                                  '${c.player.name}   ·   ${c.occupation}',
                                  '${c.life.money} koin · ${c.life.actions}/2 tindakan · ${game.district.regime.session} ${game.district.next(c.year)}\n${c.life.history.first}',
                                  _Panel.politics,
                                ),
                              ],
                              section(game.globalizationPhase.shortLabel),
                              Text(
                                mandate.objectiveText,
                                style: const TextStyle(
                                  color: ivory,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: mandate.progress,
                                color: brass,
                                backgroundColor: pine,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${mandate.isCompleted ? "Tuntas" : "Hadiah"}   ·   ${mandate.rewardText}',
                                style: const TextStyle(color: jade),
                              ),
                              for (final region in game.countries.where(
                                (v) => v.hasCrisis,
                              ))
                                action(
                                  Icons.warning_amber_rounded,
                                  region.name,
                                  region.activeCrisis.title,
                                  _Panel.diplomacy,
                                  country: region,
                                  color: coral,
                                ),
                              if (game.activeResolution != null)
                                action(
                                  Icons.account_balance,
                                  'Pemungutan suara',
                                  game.activeResolution!.title,
                                  _Panel.council,
                                ),
                              if (c != null)
                                action(
                                  Icons.groups,
                                  c.agendaOpen
                                      ? 'Pilih program sidang'
                                      : 'Sidang ${c.title}',
                                  c.due != null
                                      ? 'Sisihkan 4 CIP untuk menepati janji paling lambat ${c.due}.'
                                      : c.agendaOpen
                                      ? '${c.proposers.map((p) => p.name).join(" dan ")} mengajukan program. Pilih satu sebelum pemilihan ${c.nextElection}.'
                                      : '${c.program?.effect ?? "Belum ada program"}   ·   Pemilihan ${c.nextElection}',
                                  _Panel.founders,
                                ),
                              if (nextRoute != null)
                                action(
                                  Icons.route,
                                  '${nextRoute.title}   ·   ${tech.getEffectiveCost(nextRoute)} CIP',
                                  !tech.canUnlockNode(
                                        nextRoute,
                                        game.globalPrestige,
                                      )
                                      ? 'Lihat syarat yang belum terpenuhi di Riset.'
                                      : tech.getEffectiveCost(nextRoute) >
                                            game.culturalPoints
                                      ? 'Dana belum cukup. Jalankan waktu dan kumpulkan misi untuk mendapatkan CIP.'
                                      : nextRoute.description,
                                  _Panel.research,
                                ),
                              section('Misi dan dana'),
                              if (game.activeBubbles.isEmpty)
                                const Text(
                                  'CIP membiayai riset dan diplomasi. Jalankan waktu untuk memunculkan misi. Ketuk penanda di peta atau ambil imbalannya di sini.',
                                ),
                              for (final b in game.activeBubbles)
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(b.headline),
                                  subtitle: Text(b.detail),
                                  trailing: Text(
                                    '+${b.rewardCIP} CIP',
                                    style: const TextStyle(
                                      color: jade,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  onTap: () {
                                    SoundFX.playBubblePop(b.type);
                                    ctrl.popBubble(b.id);
                                    ctrl.saveNow();
                                    Navigator.pop(ctx);
                                  },
                                ),
                              section('Diplomasi   /   ${targets.length} siap'),
                              if (selected != null &&
                                  check != null &&
                                  !check.ok)
                                action(
                                  Icons.location_on_outlined,
                                  selected.name,
                                  check.reason,
                                  _Panel.diplomacy,
                                  country: selected,
                                ),
                              if (targets.isEmpty)
                                const Text(
                                  'Belum ada traktat yang siap. Periksa jalur, dana dan syarat untuk wilayah tujuan di bagian Diplomasi & Aksi.',
                                )
                              else ...[
                                const Text(
                                  'Pilih wilayah untuk meninjau dan mengesahkan traktat.',
                                ),
                                for (final item in targets.take(6))
                                  action(
                                    Icons.handshake_outlined,
                                    '${item.country.name}   ·   ${item.cost} CIP',
                                    item.country.officialStatus.nextTreatyTitle,
                                    _Panel.diplomacy,
                                    country: item.country,
                                  ),
                              ],
                              action(
                                Icons.search,
                                'Cari wilayah',
                                'Pilih wilayah lalu buka laporan melalui tombol Wilayah.',
                                _Panel.search,
                              ),
                              action(
                                Icons.map_outlined,
                                'Jalur dan mandat era',
                                game.globalizationPhase.title,
                                _Panel.routes,
                              ),
                              const Divider(color: rim),
                              const Text(
                                'P  ·  Politik     Spasi  ·  Jeda / lanjut     1, 2, 4  ·  Kecepatan\nS  ·  Sidang      T  ·  Riset      A  ·  Agenda      F  ·  Cari',
                                style: TextStyle(color: muted),
                              ),
                            ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
