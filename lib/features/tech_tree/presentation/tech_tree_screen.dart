import 'dart:math' show min;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../simulation/domain/game_state.dart';
import '../../simulation/presentation/atlas_ui.dart';
import '../../simulation/presentation/game_controller.dart';
import '../domain/tech_node.dart';
import 'tech_tree_controller.dart';

const _branches = [
  (Icons.menu_book, 'Linguistik'),
  (Icons.train, 'Jaringan & media'),
  (Icons.account_balance, 'Institusi'),
  (Icons.handshake_outlined, 'Diplomasi'),
];

// Short map labels keep the connections legible. The dossier has the full title.
const _labels = {
  'ling_lexicon_codex': (Icons.menu_book_rounded, 'Kamus besar'),
  'ling_slang_flexibility': (Icons.forum_rounded, 'Glosarium niaga'),
  'ling_pedagogical_grammar': (Icons.school_rounded, 'Institut guru'),
  'ling_loanword_matrix': (Icons.compare_arrows_rounded, 'Komisi serapan'),
  'ling_technical_neologism': (Icons.verified_rounded, 'Sertifikasi'),
  'ling_typewriter_unicode': (Icons.keyboard_alt_rounded, 'Papan ketik'),
  'ling_braille_sign': (Icons.pan_tool_rounded, 'Braille & isyarat'),
  'ling_universal_grammar': (Icons.psychology_rounded, 'Hak cipta'),
  'vec_rail_telegraph': (Icons.train_rounded, 'Jalur kereta'),
  'vec_maritime_shipping': (Icons.directions_boat_rounded, 'Armada niaga'),
  'vec_radio_gramophone': (Icons.radio_rounded, 'Siaran radio'),
  'vec_commercial_aviation': (Icons.flight_takeoff_rounded, 'Penerbangan'),
  'vec_global_pop_wave': (Icons.live_tv_rounded, 'Sinema & TV'),
  'vec_fansub_network': (Icons.vpn_key_rounded, 'Komunitas daring'),
  'vec_literary_nobel': (Icons.workspace_premium_rounded, 'Festival sastra'),
  'vec_dubbing_monopoly': (Icons.ondemand_video_rounded, 'Media global'),
  'inst_consular_schools': (Icons.location_city_rounded, 'Atase budaya'),
  'inst_maritime_law': (Icons.gavel_rounded, 'Hukum maritim'),
  'inst_academic_journals': (Icons.science_rounded, 'Jurnal sains'),
  'inst_icao_telekom': (Icons.radar_rounded, 'Navigasi & pos'),
  'inst_central_bank': (Icons.account_balance_wallet_rounded, 'Bursa global'),
  'inst_school_mandate': (Icons.history_edu_rounded, 'Dwibahasa'),
  'inst_code_llm_corpus': (Icons.terminal_rounded, 'Regulasi AI'),
  'inst_un_treaty': (Icons.account_balance_rounded, 'Piagam PBB'),
  'soc_polite_neutrality': (Icons.handshake_rounded, 'Protokol sapaan'),
  'soc_folklore_translation': (
    Icons.local_fire_department_rounded,
    'Sastra lokal',
  ),
  'soc_culinary_tourism': (Icons.restaurant_rounded, 'Kota kembar'),
  'soc_bilingual_signage': (Icons.signpost_rounded, 'Marka publik'),
  'soc_interfaith_liturgy': (Icons.self_improvement_rounded, 'Forum filsafat'),
  'soc_mixed_marriage': (Icons.family_restroom_rounded, 'Sekolah diaspora'),
  'soc_heritage_coexistence': (Icons.park_rounded, 'Bahasa ibu'),
  'soc_global_identity': (Icons.public_rounded, 'Warga dunia'),
};

class TechTreeScreen extends ConsumerStatefulWidget {
  const TechTreeScreen({super.key});
  @override
  ConsumerState<TechTreeScreen> createState() => _AcademyState();
}

class _AcademyState extends ConsumerState<TechTreeScreen> {
  TechCategory branch = TechCategory.vectors;
  String? focus;
  bool reading = false;
  late GameState game;
  late List<TechNode> nodes;
  late TechTreeController controller;
  bool ready(TechNode n) => controller.canUnlockNode(n, game.globalPrestige);
  int cost(TechNode n) => controller.getEffectiveCost(n);

  void inspect(TechNode n) => setState(() {
    focus = n.id;
    branch = n.category;
    reading = true;
  });

  void decide(TechNode n) {
    final ok = n.isUnlocked
        ? controller.revertNode(n.id)
        : controller.unlockNode(n.id);
    // Keep the reviewed item in focus after its cost and state change.
    if (ok) inspect(n);
  }

  @override
  Widget build(BuildContext context) {
    game = ref.watch(gameControllerProvider);
    nodes = ref.watch(techTreeProvider);
    controller = ref.read(techTreeProvider.notifier);
    final group = nodes.where((n) => n.category == branch).toList();
    final picked = group.firstWhere(
      (n) => n.id == focus,
      orElse: () => group.firstWhere(ready, orElse: () => group.first),
    );
    final learned = nodes.where((n) => n.isUnlocked).map((n) => n.id).toSet();
    final specimen = game.generateLiveSpecimen(learned);
    return Scene(
      child: LayoutBuilder(
        builder: (context, box) {
          final compact = box.maxWidth < 960 || box.maxHeight < 600;
          final phone = box.maxWidth < 540;
          final detail = _dossier(picked, compact);
          return Column(
            children: [
              RailBar(
                Row(
                  children: [
                    IconButton(
                      tooltip: phone && reading
                          ? 'Kembali ke cabang'
                          : 'Kembali ke peta',
                      onPressed: () {
                        if (phone && reading) {
                          setState(() => reading = false);
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Pohon teknologi',
                        style: display(phone ? 15 : 21),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!phone) ...[
                      caption(
                        '${game.currentDate.year}    /    ${learned.length} dari ${nodes.length} disahkan',
                      ),
                      const SizedBox(width: 24),
                    ],
                    const Icon(
                      Icons.monetization_on_outlined,
                      color: brass,
                      size: 20,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '${game.culturalPoints} CIP',
                      style: display(17, brass),
                    ),
                  ],
                ),
              ),
              AtlasTabs(
                items: _branches,
                selected: branch.index,
                onSelect: (i) => setState(() {
                  branch = TechCategory.values[i];
                  focus = null;
                  reading = false;
                }),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(compact ? 6 : 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!phone || !reading)
                        Expanded(
                          child: compact
                              ? _catalog(group, picked, specimen)
                              : _graph(group, picked, specimen),
                        ),
                      if (!phone) SizedBox(width: compact ? 6 : 14),
                      if (!phone || reading)
                        SizedBox(
                          width: phone
                              ? box.maxWidth - 12
                              : compact
                              ? box.maxWidth * .53
                              : (box.maxWidth * .315).clamp(342, 460),
                          child: detail,
                        ),
                    ],
                  ),
                ),
              ),
              if (!compact)
                RailBar(
                  Row(
                    children: [
                      SizedBox(
                        width: 100,
                        child: caption(
                          picked.isUnlocked
                              ? (controller.canRevertNode(picked)
                                    ? 'Jika dicabut'
                                    : 'Saat ini')
                              : 'Jika disahkan',
                        ),
                      ),
                      Expanded(child: _metrics(picked)),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _sample(String text) => Row(
    children: [
      const Icon(Icons.history_edu, color: brass, size: 26),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            caption(game.languageName),
            Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                fontStyle: FontStyle.italic,
                color: ivory,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _catalog(List<TechNode> group, TechNode picked, String specimen) =>
      Material(
        color: night,
        child: ListView(
          key: ValueKey(branch),
          children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Ketuk riset untuk melihat biaya dan syaratnya.',
                style: TextStyle(color: muted),
              ),
            ),
            for (final node in group)
              ListTile(
                key: ValueKey(node.id),
                selected: node == picked,
                selectedTileColor: pine,
                leading: Icon(_labels[node.id]!.$1, color: _tone(node)),
                title: Text(_labels[node.id]!.$2),
                subtitle: Text('${node.requiredYear}   ·   ${_price(node)}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      node.isUnlocked
                          ? Icons.check_circle
                          : ready(node)
                          ? Icons.arrow_forward
                          : Icons.lock_outline,
                      color: _tone(node),
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    const ActionMark(),
                  ],
                ),
                onTap: () => inspect(node),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: _sample(specimen),
            ),
          ],
        ),
      );

  Color _tone(TechNode n) => n.isUnlocked
      ? jade
      : ready(n)
      ? brass
      : muted;
  String _price(TechNode n) => n.isUnlocked ? 'Disahkan' : '${cost(n)} CIP';

  Widget _graph(
    List<TechNode> group,
    TechNode picked,
    String specimen,
  ) => Frame(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Column(
      children: [
        Inlay(heading(_branches[branch.index].$2, size: 20)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 22,
          children: [
            for (final (icon, label, color) in const [
              (Icons.check_circle, 'Disahkan', jade),
              (Icons.lock_open, 'Syarat terpenuhi', brass),
              (Icons.lock_outline, 'Terkunci', muted),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: color, size: 15),
                  const SizedBox(width: 5),
                  Text(label, style: TextStyle(color: color)),
                ],
              ),
          ],
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final width = box.maxWidth;
              final height = box.maxHeight;
              final positions = <String, Offset>{};
              // Institutions have a longer chain through the global exchange.
              final institutions = branch == TechCategory.institutional;
              final columns = institutions ? 6 : 5;
              final step = width / columns;
              final rows = switch (branch) {
                TechCategory.institutional => const [1, 0, 2, 0, 0, 0, 2, 1],
                TechCategory.sociocultural => const [1, 0, 2, 2, 0, 2, 0, 1],
                _ => const [1, 0, 2, 0, 2, 0, 2, 1],
              };
              final top = height * .20;
              final bottom = min(height * .72, height - 84);
              for (final (i, n) in group.indexed) {
                final col = institutions
                    ? const [0, 1, 1, 2, 3, 4, 4, 5][i]
                    : const [0, 1, 1, 2, 2, 3, 3, 4][i];
                positions[n.id] = Offset(
                  step * (col + .5),
                  top + (bottom - top) * rows[i] / 2,
                );
              }
              return Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _ResearchLines(group, positions, picked),
                    ),
                  ),
                  for (final node in group)
                    Positioned(
                      left: positions[node.id]!.dx - step * .49,
                      top: positions[node.id]!.dy - 35,
                      width: step * .98,
                      child: _seal(node, picked == node),
                    ),
                ],
              );
            },
          ),
        ),
        const Divider(color: rim, height: 18),
        _sample(specimen),
      ],
    ),
  );

  Widget _seal(TechNode n, bool selected) {
    final tint = _tone(n);
    final (icon, name) = _labels[n.id]!;
    return Tooltip(
      message: 'Lihat syarat dan dampak • ${n.title}',
      child: InkWell(
        key: ValueKey(n.id),
        onTap: () => inspect(n),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 70,
              width: 70,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: night,
                border: Border.all(
                  color: selected ? brass : actionRim,
                  width: selected ? 2 : 1,
                ),
                boxShadow: [
                  if (selected)
                    const BoxShadow(color: Color(0x50ebb362), blurRadius: 21),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: selected
                              ? const [ivory, brass]
                              : n.isUnlocked
                              ? const [Color(0xff306356), pine]
                              : const [pine, night],
                        ),
                        border: Border.all(color: selected ? ivory : tint),
                      ),
                      child: Icon(
                        icon,
                        color: selected ? night : tint,
                        size: 29,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -4,
                    bottom: -3,
                    child: CircleAvatar(
                      radius: 11,
                      backgroundColor: night,
                      child: Icon(
                        n.isUnlocked
                            ? Icons.check_circle
                            : ready(n)
                            ? Icons.lock_open
                            : Icons.lock_outline,
                        size: 15,
                        color: tint,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: selected ? brass : ivory,
                    ),
                  ),
                  if (!selected)
                    const Icon(Icons.chevron_right, size: 16, color: brass),
                ],
              ),
            ),
            Text(
              _price(n),
              style: TextStyle(
                color:
                    !n.isUnlocked && ready(n) && cost(n) > game.culturalPoints
                    ? coral
                    : tint,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metrics(TechNode n, {bool stack = false}) {
    final after = n.isUnlocked
        ? controller.canRevertNode(n)
              ? GameController.withoutTechnology(game, n)
              : game
        : GameController.withTechnology(game, n);
    final stats = [
      ('Daya tarik', game.globalVirality, after.globalVirality),
      ('Prestise', game.globalPrestige, after.globalPrestige),
      ('Niaga', game.globalCommercial, after.globalCommercial),
      ('Pedagogi', game.globalPedagogy, after.globalPedagogy),
      ('Diplomasi', game.globalDominance, after.globalDominance),
      ('Dialek', game.globalDriftRisk, after.globalDriftRisk),
      ('Gesekan', game.globalThreat * 100, after.globalThreat * 100),
    ];
    return LayoutBuilder(
      builder: (_, box) => Wrap(
        runSpacing: 6,
        children: [
          for (final (i, (label, before, value)) in stats.indexed)
            SizedBox(
              width: box.maxWidth / (stack ? 2 : 7),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(color: muted, fontSize: 13),
                    ),
                    Row(
                      children: [
                        Text(
                          '${before.round()}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        if (value.round() != before.round())
                          Text(
                            '  →  ${value.round()}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: (value > before) == (i < 5) ? jade : coral,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: value / 100,
                      color: i < 5 ? brass : coral,
                      backgroundColor: pine,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dossier(TechNode node, bool compact) {
    final approved = node.isUnlocked,
        allowed = ready(node),
        canUndo = controller.canRevertNode(node);
    final price = cost(node), refund = controller.getRefundAmount(node);
    final enough = game.culturalPoints >= price;
    final synergy = controller.getDoctrineSynergyReason(node);
    final related = nodes.where((n) => n.prerequisites.contains(node.id));
    final needs = [
      ('Prestise', game.globalPrestige, node.requiredPrestige),
      ('Niaga', game.globalCommercial, node.minCommercial),
      ('Pedagogi', game.globalPedagogy, node.minPedagogy),
      ('Diplomasi', game.globalDominance, node.minDiplomacy),
    ].where((r) => r.$3 > 0);
    return Frame(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              key: ValueKey((node.id, approved)),
              children: [
                if (!compact) Engraving(branch.index, height: 124),
                Padding(
                  padding: EdgeInsets.all(compact ? 10 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      caption(
                        '${node.requiredYear}   /   ${approved
                            ? "Disahkan"
                            : allowed
                            ? "Siap dikaji"
                            : "Terkunci"}',
                        color: _tone(node),
                      ),
                      const SizedBox(height: 6),
                      heading(node.title, size: compact ? 16 : 19),
                      const SizedBox(height: 10),
                      Text(
                        node.description,
                        style: const TextStyle(
                          fontSize: 15,
                          color: muted,
                          height: 1.32,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (node.unlockTag != null)
                        caption(node.unlockTag!, color: jade),
                      if (node.aiSlowdownRate > 0)
                        Text(
                          'Laju riset AI −${(node.aiSlowdownRate * 100).round()}%',
                          style: const TextStyle(color: jade),
                        ),
                      if (!approved && synergy != null)
                        Text(synergy, style: const TextStyle(color: jade)),
                      if (!approved && controller.isAheadOfEra(node))
                        const Text(
                          'Mendahului era   +40% biaya',
                          style: TextStyle(color: coral),
                        ),
                      if (node.prerequisites.isNotEmpty ||
                          needs.isNotEmpty) ...[
                        const Divider(color: rim, height: 22),
                        caption('Prasyarat'),
                        for (final n in nodes.where(
                          (n) => node.prerequisites.contains(n.id),
                        ))
                          _jump(n),
                        for (final (label, current, min) in needs)
                          Text(
                            '$label    ${current.toStringAsFixed(1)} / ${min.round()}',
                            style: TextStyle(
                              color: current >= min ? jade : coral,
                            ),
                          ),
                      ],
                      if (related.isNotEmpty) ...[
                        const Divider(color: rim, height: 22),
                        caption('Membuka jalan ke'),
                        for (final next in related) _jump(next),
                      ],
                      if (compact) ...[
                        const Divider(height: 22),
                        caption(
                          approved
                              ? (canUndo ? 'Jika dicabut' : 'Kondisi saat ini')
                              : 'Jika disahkan',
                        ),
                        _metrics(node, stack: true),
                      ],
                      if (approved && !canUndo)
                        Text(
                          node.canRevert
                              ? 'Cabut kebijakan lanjutan terlebih dahulu.'
                              : 'Kebijakan ini permanen.',
                          style: const TextStyle(color: brass),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: OrderButton(
              approved
                  ? canUndo
                        ? 'Cabut   +$refund CIP'
                        : 'Sudah berlaku'
                  : !allowed
                  ? 'Terkunci  ·  $price CIP'
                  : !enough
                  ? 'Kurang ${price - game.culturalPoints} CIP'
                  : 'Sahkan   ·   $price CIP',
              approved
                  ? Icons.undo
                  : allowed
                  ? Icons.draw
                  : Icons.lock_outline,
              (approved ? canUndo : allowed && enough)
                  ? () => decide(node)
                  : null,
              primary: !approved,
            ),
          ),
        ],
      ),
    );
  }

  Widget _jump(TechNode n) => TextButton.icon(
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 9),
      minimumSize: const Size(0, 40),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    icon: Icon(
      n.isUnlocked ? Icons.check_circle : Icons.arrow_forward,
      size: 16,
      color: _tone(n),
    ),
    label: Text(_labels[n.id]!.$2),
    onPressed: () => inspect(n),
  );
}

class _ResearchLines extends CustomPainter {
  final List<TechNode> nodes;
  final Map<String, Offset> positions;
  final TechNode picked;
  _ResearchLines(this.nodes, this.positions, this.picked);
  @override
  void paint(Canvas canvas, Size size) {
    for (final node in nodes) {
      final end = positions[node.id]!;
      for (final id in node.prerequisites) {
        final start = positions[id]!;
        final active = node == picked || picked.id == id;
        final color = node.isUnlocked
            ? jade
            : active
            ? brass
            : rim;
        final mid = (start.dx + end.dx) / 2;
        final line = Path()..moveTo(start.dx, start.dy);
        if (end.dx - start.dx > size.width * .32 && start.dy != end.dy) {
          // Pass between the rows before turning into the destination.
          final center = (start.dy + end.dy) / 2;
          line.cubicTo(
            start.dx + 65,
            start.dy,
            start.dx + 50,
            center,
            mid,
            center,
          );
          line.cubicTo(
            end.dx - 50,
            center,
            end.dx - 65,
            end.dy,
            end.dx,
            end.dy,
          );
        } else {
          line.cubicTo(mid, start.dy, mid, end.dy, end.dx, end.dy);
        }
        canvas.drawPath(
          line,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = color
            ..strokeWidth = active ? 2.4 : 1.3,
        );
        final path = line.computeMetrics().first;
        final tip = path.getTangentForOffset(path.length - 39)!;
        canvas.save();
        canvas.translate(tip.position.dx, tip.position.dy);
        canvas.rotate(tip.angle);
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..lineTo(-8, 4)
            ..lineTo(-8, -4)
            ..close(),
          Paint()..color = color,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_ResearchLines old) =>
      old.picked != picked || old.nodes != nodes;
}
