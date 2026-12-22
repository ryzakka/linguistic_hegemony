import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/campaign_save_storage.dart';
import '../data/initial_countries.dart';
import '../domain/commonwealth.dart';
import '../domain/language_family.dart';
import 'founding.dart';
import 'game_controller.dart';
import 'guide_encyclopedia_screen.dart';
import 'main_game_screen.dart';

import 'atlas_ui.dart';

class _C {
  const _C._();
  static const Color ink = Color(0xFF203447);
  static const Color primary = Color(0xFF397FA6);
  static const Color green = Color(0xFF3F9468);
  static const Color amber = Color(0xFFE9A93A);
  static const Color sea = Color(0xFF184852);
  static const Color land = Color(0xFFcab384);
}

Color _whiteA(double a) => Colors.white.withValues(alpha: a);
const List<IconData> _phonoIcons = [
  Icons.graphic_eq_rounded,
  Icons.record_voice_over_rounded,
  Icons.music_note_rounded,
];

IconData _familyIcon(LanguageFamily f) => switch (f) {
  LanguageFamily.austronesian => Icons.sailing_rounded,
  LanguageFamily.indoEuroWest => Icons.account_balance_rounded,
  LanguageFamily.indoEuroSlavic => Icons.ac_unit_rounded,
  LanguageFamily.indoEuroIranian => Icons.mosque_rounded,
  LanguageFamily.sinoTibetan => Icons.temple_buddhist_rounded,
  LanguageFamily.kraDaiAustro => Icons.rice_bowl_rounded,
  LanguageFamily.afroasiatic => Icons.wb_sunny_rounded,
  LanguageFamily.nigerCongo => Icons.forest_rounded,
  LanguageFamily.japonicKoreanic => Icons.local_florist_rounded,
  LanguageFamily.turkicUralic => Icons.terrain_rounded,
  LanguageFamily.dravidianConlang => Icons.spa_rounded,
};

const List<String> _gLatin = [
  'A',
  'B',
  'a',
  'g',
  'R',
  's',
  'K',
  'm',
  'Q',
  'e',
  'T',
  'n',
];
const List<String> _gHan = ['字', '語', '文', '書', '言', '話', '道', '心', '学', '国'];
const List<String> _gKana = ['あ', 'ア', 'か', 'サ', 'ん', 'ゆ', 'ヨ', 'る', 'キ', 'の'];
const List<String> _gHangul = [
  '한',
  '글',
  'ㅎ',
  'ㅂ',
  'ㅏ',
  '말',
  'ㄱ',
  'ㅁ',
  '소',
  '리',
];
const List<String> _gArab = ['ب', 'ع', 'ر', 'ن', 'ك', 'م', 'ل', 'س', 'ح', 'د'];
const List<String> _gDeva = ['अ', 'क', 'ह', 'म', 'त', 'ब', 'न', 'ज', 'स', 'र'];
const List<String> _gCyr = ['Ж', 'Я', 'Д', 'Ф', 'Ш', 'Б', 'Ц', 'Ю', 'Л', 'Щ'];
const List<String> _gGreek = ['Ω', 'Σ', 'Δ', 'Ψ', 'λ', 'π', 'Φ', 'θ', 'ξ', 'μ'];

const List<List<String>> _gSets = [
  _gLatin,
  _gHan,
  _gKana,
  _gArab,
  _gDeva,
  _gHangul,
  _gCyr,
  _gGreek,
];

List<String> _scriptGlyphs(String raw, int i) {
  final n = raw.toLowerCase();
  if (n.contains('logo') || n.contains('hanzi') || n.contains('character')) {
    return _gHan;
  }
  if (n.contains('abugida') || n.contains('devan') || n.contains('brahm')) {
    return _gDeva;
  }
  if (n.contains('syllab') || n.contains('kana')) return _gKana;
  if (n.contains('abjad') || n.contains('arab')) return _gArab;
  if (n.contains('featur') || n.contains('hangul')) return _gHangul;
  if (n.contains('cyril')) return _gCyr;
  if (n.contains('alphabet') || n.contains('phonemic') || n.contains('latin')) {
    return _gLatin;
  }
  return _gSets[i % _gSets.length];
}

enum _WaveKind { plain, dense, melodic, complex }

_WaveKind _waveKind(String raw, int i) {
  final n = raw.toLowerCase();
  final tonal =
      n.contains('tonal') &&
      !n.contains('nontonal') &&
      !n.contains('non_tonal') &&
      !n.contains('atonal');
  if (tonal || n.contains('melod') || n.contains('pitch')) {
    return _WaveKind.melodic;
  }
  if (n.contains('agglut')) return _WaveKind.dense;
  if (n.contains('fusion') ||
      n.contains('polysyn') ||
      n.contains('inflect') ||
      n.contains('cluster')) {
    return _WaveKind.complex;
  }
  if (n.contains('analytic') || n.contains('isolat')) return _WaveKind.plain;
  return _WaveKind.values[i % _WaveKind.values.length];
}

class GameSetupScreen extends ConsumerStatefulWidget {
  const GameSetupScreen({super.key});

  @override
  ConsumerState<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends ConsumerState<GameSetupScreen> {
  int _currentStep = 0;
  bool _busy = false;
  final _nameCtrl = TextEditingController(text: 'Neo-Nusantara');
  String _selectedDifficulty = 'Normal';
  LanguageDoctrine _selectedDoctrine = LanguageDoctrine.tradePidgin;
  WritingScript _selectedScript = WritingScript.phonemicAlphabet;
  PhonologyStyle _selectedPhonology = PhonologyStyle.analyticIsolating;
  LanguageFamily _selectedFamily = LanguageFamily.austronesian;
  Color _selectedColor = kPlayerColorPalette.first.$2;

  SavedCampaignSummary? _savedSummary;

  String _savedPlayer(SavedCampaignSummary summary) {
    final c = summary.rawPayload['commonwealth'];
    if (c is Map && c['life'] is Map && c['people'] is List) {
      final actor = c['life']['actor'];
      final people = c['people'] as List;
      if (actor is int &&
          actor >= 0 &&
          actor < people.length &&
          people[actor] is Map) {
        return people[actor]['name']?.toString() ?? summary.languageName;
      }
    }
    return summary.languageName;
  }

  @override
  void initState() {
    super.initState();
    _checkSavedGame();
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (mounted) unawaited(_MapGeo.warmUp());
    });
  }

  Future<void> _checkSavedGame() async {
    try {
      final summary = await CampaignSaveStorage.peekSavedCampaign();
      if (mounted) setState(() => _savedSummary = summary);
    } catch (_) {}
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _goToStep(int step) => setState(() => _currentStep = step);

  Commonwealth? _founders;

  Future<void> _openFounding() async {
    final result = await Navigator.of(context).push<Commonwealth>(
      MaterialPageRoute(builder: (_) => FoundingScreen(previous: _founders)),
    );
    if (mounted && result != null) {
      _founders = result;
      _goToStep(2);
    }
  }

  Future<void> _onStartPressed() async {
    if (_savedSummary == null) {
      _goToStep(1);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Theme(
        data: atlasTheme,
        child: AlertDialog(
          backgroundColor: night,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: brass, width: 1),
          ),
          title: const Text(
            'MULAI KAMPANYE BARU?',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
              color: ivory,
            ),
          ),
          content: Text(
            'Simpanan "${_savedPlayer(_savedSummary!)}" akan tertimpa ketika '
            'markas baru diresmikan. Gunakan LANJUTKAN bila ingin '
            'memainkan simpanan itu.',
            style: const TextStyle(fontSize: 13, height: 1.4, color: ivory),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('BATAL'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('MULAI BARU'),
            ),
          ],
        ),
      ),
    );
    if (ok == true && mounted) _goToStep(1);
  }

  void _launchCampaign() {
    if (_busy) return;
    _busy = true;
    final name = _nameCtrl.text.trim().isEmpty
        ? 'Neo-Nusantara'
        : _nameCtrl.text.trim();

    ref
        .read(gameControllerProvider.notifier)
        .prepareNewGroup(
          commonwealth: _founders!,
          languageName: name,
          family: _selectedFamily,
          doctrine: _selectedDoctrine,
          script: _selectedScript,
          phonology: _selectedPhonology,
          difficulty: _selectedDifficulty,
          playerColorValue: _selectedColor.toARGB32(),
        );

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const MainGameScreen(),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  Future<void> _resumeCampaign() async {
    if (_savedSummary == null || _busy) return;
    _busy = true;
    try {
      final restoredState = CampaignSaveStorage.reconstructGameState(
        _savedSummary!.rawPayload,
        initialCountries,
      );
      final techIds =
          ((_savedSummary!.rawPayload['unlockedTechIds'] as List<dynamic>?) ??
                  [])
              .cast<String>();
      final days =
          (_savedSummary!.rawPayload['daysElapsed'] as num?)?.toInt() ?? 0;
      final infM =
          ((_savedSummary!.rawPayload['infectedMilestones']
                      as List<dynamic>?) ??
                  [])
              .cast<String>();
      final fluM =
          ((_savedSummary!.rawPayload['fluencyMilestones'] as List<dynamic>?) ??
                  [])
              .cast<String>();
      final regEv =
          ((_savedSummary!.rawPayload['triggeredRegionalEvents']
                      as List<dynamic>?) ??
                  [])
              .cast<String>();

      ref
          .read(gameControllerProvider.notifier)
          .loadRestoredGame(restoredState, techIds, days, infM, fluM, regEv);

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainGameScreen()),
      );
    } catch (_) {
      _busy = false;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat simpanan kampanye.')),
      );
    }
  }

  void _showGuideDialog() {
    GuideEncyclopediaScreen.open(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentStep == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _goToStep(_currentStep - 1);
      },
      child: Scene(
        menu: _currentStep == 0,
        hall: _currentStep == 1,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: KeyedSubtree(
            key: ValueKey(_currentStep),
            child: switch (_currentStep) {
              0 => _menu(),
              1 => _difficulty(),
              _ => _language(),
            },
          ),
        ),
      ),
    );
  }

  Widget _menu() => LayoutBuilder(
    builder: (context, box) {
      final tall = box.maxHeight > box.maxWidth;
      final small = box.maxHeight < 560;
      final width = min(510.0, box.maxWidth * (tall ? .88 : .44));
      final saved = _savedSummary;
      return Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0x66edc685)),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: tall ? Alignment.center : const Alignment(-.78, 0),
            child: SizedBox(
              width: width,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 850),
                  tween: Tween(begin: 0, end: 1),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, child) => Opacity(
                    opacity: v,
                    child: Transform.translate(
                      offset: Offset(0, (1 - v) * 24),
                      child: child,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!small) ...[
                        Icon(
                          Icons.history_edu_outlined,
                          size: tall ? 46 : 58,
                          color: brass,
                        ),
                        const SizedBox(height: 8),
                      ],
                      Inlay(caption('Politik & Dinasti   •   1900')),
                      SizedBox(height: small ? 10 : 22),
                      for (final (i, title) in [
                        'THE AGE OF',
                        'AMBITION',
                      ].indexed)
                        FractionallySizedBox(
                          widthFactor: i == 0 ? .87 : 1,
                          child: FittedBox(
                            child: Text(
                              title,
                              style: display(70, i == 0 ? ivory : brass)
                                  .copyWith(
                                    letterSpacing: i == 0 ? 9 : 3,
                                    height: 1.02,
                                    shadows: const [
                                      Shadow(
                                        color: Colors.black87,
                                        offset: Offset(1, 4),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                            ),
                          ),
                        ),
                      SizedBox(height: small ? 16 : 36),
                      FractionallySizedBox(
                        widthFactor: .84,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (saved != null) ...[
                              OrderButton(
                                'Lanjutkan  ·  ${saved.currentDate.year}',
                                Icons.play_arrow,
                                _resumeCampaign,
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 4,
                                  bottom: 10,
                                ),
                                child: Text(
                                  '${_savedPlayer(saved)}   /   ${saved.difficulty}',
                                  style: const TextStyle(color: ivory),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                            OrderButton(
                              'Mulai kampanye',
                              Icons.flag_outlined,
                              _onStartPressed,
                              primary: saved == null,
                            ),
                            const SizedBox(height: 10),
                            OrderButton(
                              'Panduan & ensiklopedia',
                              Icons.menu_book,
                              _showGuideDialog,
                              primary: false,
                            ),
                            const SizedBox(height: 6),
                            TextButton(
                              onPressed: () => _more(context),
                              child: const Text(
                                'Permainan lainnya',
                                style: TextStyle(color: ivory),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );

  void _more(BuildContext ctx) => showDialog<void>(
    context: ctx,
    builder: (context) => Theme(
      data: atlasTheme,
      child: SimpleDialog(
        title: heading('Permainan lainnya', size: 20),
        children: [
          for (final game in _otherGames)
            ListTile(
              leading: Icon(Icons.sports_esports, color: game.color),
              title: Text(game.name),
              subtitle: Text(game.tagline),
              trailing: const Icon(Icons.open_in_new),
              onTap: () => _openExternal(ctx, game.url),
            ),
        ],
      ),
    ),
  );

  Widget _page(
    String title,
    Widget body,
    String action,
    VoidCallback proceed, {
    Widget? note,
  }) => Column(
    children: [
      RailBar(
        Row(
          children: [
            IconButton(
              tooltip: 'Kembali',
              onPressed: () => _goToStep(_currentStep - 1),
              icon: const Icon(Icons.arrow_back),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: display(18),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (MediaQuery.sizeOf(context).width > 540)
              caption('Kampanye   /   1900'),
          ],
        ),
      ),
      Expanded(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: body,
            ),
          ),
        ),
      ),
      RailBar(
        Row(
          children: [
            if (note != null && MediaQuery.sizeOf(context).width > 540)
              Expanded(
                child: Align(alignment: Alignment.centerLeft, child: note),
              )
            else
              const Spacer(),
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerRight,
                child: OrderButton(action, Icons.arrow_forward, proceed),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _difficulty() => _page(
    'Tingkat kesulitan',
    LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 790;
        final compact = MediaQuery.sizeOf(context).height < 540;
        return Column(
          children: [
            if (!compact && wide) ...[
              Text(
                'Ambang abad baru',
                style: display(40).copyWith(
                  shadows: const [Shadow(blurRadius: 16, color: Colors.black)],
                ),
              ),
              const SizedBox(height: 26),
            ],
            _LevelRow(
              wide: wide,
              children: [
                for (final level in _levels)
                  SizedBox(
                    width: wide ? (box.maxWidth - 28) / 3 : box.maxWidth,
                    child: Frame(
                      selected: _selectedDifficulty == level.name,
                      onTap: () =>
                          setState(() => _selectedDifficulty = level.name),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                level.icon,
                                size: wide ? 44 : 26,
                                color: level.accent,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: heading(
                                  level.name,
                                  size: wide ? 22 : 18,
                                ),
                              ),
                              Icon(
                                _selectedDifficulty == level.name
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: _selectedDifficulty == level.name
                                    ? brass
                                    : muted,
                                size: 20,
                              ),
                            ],
                          ),
                          if (wide || _selectedDifficulty == level.name) ...[
                            const SizedBox(height: 14),
                            caption(level.tagline),
                            const Divider(height: 26),
                            for (final (icon, text) in level.rules)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    Icon(icon, size: 18, color: brass),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        text,
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    ),
    'Ciptakan tokoh',
    _openFounding,
    note: caption('Pilihan   /   $_selectedDifficulty'),
  );

  int _chapter = 0;
  Widget _language() {
    final founder = _founders!;
    final options = [
      ('Identitas', _nameCtrl.text, Icons.flag),
      ('Doktrin', _selectedDoctrine.shortTag, Icons.balance),
      ('Aksara', _selectedScript.title, Icons.history_edu),
      ('Fonologi', _selectedPhonology.title, Icons.graphic_eq),
      ('Rumpun', _selectedFamily.displayName, Icons.public),
    ];
    final narrow = MediaQuery.sizeOf(context).width < 760;
    final index = Column(
      children: [
        if (!narrow) ...[
          Portrait(founder.player, 1900, size: 76),
          const SizedBox(height: 8),
          heading(founder.title, size: 19),
          const SizedBox(height: 12),
        ],
        for (final (i, row) in options.indexed)
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            selected: i == _chapter,
            selectedTileColor: const Color(0xff255047),
            title: caption(row.$1, color: i == _chapter ? brass : muted),
            subtitle: Text(
              row.$2,
              style: const TextStyle(color: ivory, fontSize: 15),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            leading: Icon(row.$3, color: i == 0 ? _selectedColor : brass),
            trailing: i == _chapter
                ? const Icon(Icons.check_circle, color: jade)
                : const ActionMark(),
            onTap: () => setState(() => _chapter = i),
          ),
      ],
    );
    final body = Frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (narrow)
            DropdownButton<int>(
              isExpanded: true,
              value: _chapter,
              items: [
                for (final (i, row) in options.indexed)
                  DropdownMenuItem(
                    value: i,
                    child: Text(
                      '${row.$1}   /   ${row.$2}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (i) => setState(() => _chapter = i!),
            ),
          heading(
            [
              'Identitas bahasa',
              'Jalan penyebaran',
              'Sistem tulisan',
              'Struktur bunyi',
              'Rumpun asal',
            ][_chapter],
            size: 23,
          ),
          const SizedBox(height: 16),
          switch (_chapter) {
            0 => _identity(),
            1 => _choices(
              LanguageDoctrine.values,
              _selectedDoctrine,
              (v) => _selectedDoctrine = v,
              (v) => v.icon,
              (v) => v.title,
              (v) => v.subtitle,
              (v) => _doctrineInfo(v.index),
            ),
            2 => _choices(
              WritingScript.values,
              _selectedScript,
              (v) => _selectedScript = v,
              (_) => Icons.edit,
              (v) => v.title,
              (v) => v.effectText,
              (v) => _scriptInfo(_scriptGlyphs(v.name, v.index)),
            ),
            3 => _choices(
              PhonologyStyle.values,
              _selectedPhonology,
              (v) => _selectedPhonology = v,
              (v) => _phonoIcons[v.index],
              (v) => v.title,
              (v) => v.effectText,
              (v) => _phonoInfo(_waveKind(v.name, v.index)),
            ),
            _ => _families(),
          },
          if (_chapter < 4)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => setState(() => _chapter++),
                icon: const Icon(Icons.chevron_right),
                label: Text('Atur ${options[_chapter + 1].$1.toLowerCase()}'),
              ),
            ),
        ],
      ),
    );
    return _page(
      'Bahasa gerakan',
      narrow
          ? body
          : Row(
              children: [
                SizedBox(width: 300, child: Frame(child: index)),
                const SizedBox(width: 16),
                Expanded(child: body),
              ],
            ),
      'Buka peta dunia',
      _launchCampaign,
      note: TextButton.icon(
        onPressed: _openFounding,
        icon: const Icon(Icons.groups),
        label: const Text('Tinjau tokoh & piagam'),
      ),
    );
  }

  Widget _identity() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: _nameCtrl,
        maxLength: 24,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          labelText: 'Nama bahasa',
          hintText: 'Neo-Nusantara',
        ),
      ),
      caption(kPlayerColorPalette.firstWhere((p) => p.$2 == _selectedColor).$1),
      const SizedBox(height: 12),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final (name, color) in kPlayerColorPalette)
            Tooltip(
              message: name,
              child: Material(
                color: color,
                shape: const CircleBorder(),
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shape: const CircleBorder(),
                    side: BorderSide(
                      color: color == _selectedColor ? ivory : rim,
                    ),
                  ),
                  onPressed: () => setState(() => _selectedColor = color),
                  icon: Icon(
                    Icons.check,
                    color: color == _selectedColor
                        ? Colors.white
                        : Colors.transparent,
                  ),
                ),
              ),
            ),
        ],
      ),
      const Divider(height: 32),
      const Text(
        'Bahasa adalah satu dari delapan sumber pengaruh politik. Gunakan setelan awal atau pilih bahasa perjuangan Anda. Setelah memilih markas, buka Politik untuk memulai karier.',
        style: TextStyle(color: muted, fontSize: 16),
      ),
    ],
  );

  Widget _choices<T>(
    List<T> choices,
    T selected,
    ValueChanged<T> change,
    IconData Function(T) icon,
    String Function(T) title,
    String Function(T) effect,
    String Function(T) lore,
  ) => Column(
    children: [
      for (final v in choices)
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          selected: selected == v,
          selectedTileColor: const Color(0xff214b46),
          leading: Icon(
            selected == v ? Icons.check_circle : Icons.radio_button_unchecked,
            color: selected == v ? jade : brass,
          ),
          title: Row(
            children: [
              Icon(icon(v), size: 18, color: brass),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title(v),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          subtitle: Text(
            effect(v),
            style: const TextStyle(color: muted, fontSize: 14),
          ),
          trailing: IconButton(
            tooltip: 'Baca uraian',
            icon: const Icon(Icons.info_outline),
            onPressed: () => _detail(title(v), lore(v)),
          ),
          onTap: () => setState(() => change(v)),
        ),
    ],
  );

  void _detail(String name, String description) => showDialog<void>(
    context: context,
    builder: (ctx) => Theme(
      data: atlasTheme,
      child: AlertDialog(
        title: heading(name, size: 19),
        content: SingleChildScrollView(child: Text(description)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    ),
  );

  Widget _families() => ValueListenableBuilder(
    valueListenable: _MapGeo.ready,
    builder: (_, ready, _) {
      final f = _selectedFamily;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButton<LanguageFamily>(
            isExpanded: true,
            value: f,
            items: [
              for (final v in LanguageFamily.values)
                DropdownMenuItem(
                  value: v,
                  child: Text(v.displayName, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => setState(() => _selectedFamily = v!),
          ),
          SizedBox(
            height: 200,
            child: _FamilyMapView(
              family: f,
              color: _selectedColor,
              selected: true,
            ),
          ),
          const SizedBox(height: 12),
          Text(f.traitsDescription),
          if (ready)
            Text(
              _MapGeo.namesFor(f).join(', '),
              style: const TextStyle(color: muted),
            ),
          TextButton.icon(
            onPressed: () => _detail(f.displayName, _familyInfo(f)),
            icon: Icon(_familyIcon(f)),
            label: const Text('Riwayat rumpun'),
          ),
        ],
      );
    },
  );
}

String _doctrineInfo(int i) {
  switch (i % 5) {
    case 0:
      return 'Doktrin pidgin dagang menyebarkan bahasa lewat pelabuhan dan pasar. '
          'Para pedagang mencampur kosakata dari banyak bangsa menjadi bahasa '
          'penghubung yang sederhana dan cepat dipelajari. Kehidupannya bergerak '
          'bersama kapal, kafilah, dan transaksi harian, sehingga bahasanya '
          'menyebar luas dan mudah berubah mengikuti siapa yang berdagang.';
    case 1:
      return 'Doktrin kesusastraan membangun wibawa bahasa lewat buku, kamus, '
          'dan naskah klasik. Para penulis, guru, dan juru bahasa membakukan '
          'ejaan serta menjaga karya besar agar tetap dibaca lintas generasi. '
          'Kehidupannya berpusat pada sekolah, perpustakaan, dan penerbit, '
          'sehingga penyebarannya lambat tetapi mengakar sangat dalam.';
    case 2:
      return 'Doktrin siaran massal menyebarkan bahasa lewat radio, televisi, '
          'lagu, dan hiburan populer. Para penyiar dan seniman membuat bahasa '
          'terdengar akrab di rumah, warung, dan jalanan. Kehidupannya riuh dan '
          'serba cepat: sebuah slogan atau lagu bisa mengubah cara bicara '
          'jutaan orang dalam hitungan minggu.';
    case 3:
      return 'Doktrin teknologi digital menanamkan bahasa ke papan ketik, mesin '
          'pencari, penerjemah otomatis, dan kecerdasan buatan. Para insinyur '
          'dan pengembang memastikan bahasa itu hadir di setiap layar. '
          'Kehidupannya berputar pada jaringan dan data, sehingga bahasa yang '
          'terwakili baik di dunia digital akan sulit tersingkir.';
    default:
      return 'Doktrin hukum resmi menetapkan bahasa melalui undang-undang, '
          'pengadilan, dan administrasi negara. Para pejabat mewajibkannya untuk '
          'dokumen resmi, kurikulum, dan layanan publik. Kehidupannya tertata '
          'dan berwibawa, tetapi bisa memicu perlawanan bila dirasakan sebagai '
          'paksaan oleh penutur bahasa lain.';
  }
}

/// Dipetakan lewat set glif yang sama dengan visual contoh paragraf.
String _scriptInfo(List<String> g) {
  if (identical(g, _gHan)) {
    return 'Aksara Han merupakan sistem logografik: satu karakter mewakili satu '
        'makna. Para pemakainya menghafal ribuan karakter, tetapi justru '
        'karena itulah penutur dialek yang saling tidak mengerti tetap bisa '
        'membaca tulisan yang sama. Kehidupan literasinya lekat dengan '
        'kesarjanaan, kaligrafi, dan ujian negara berabad-abad.';
  }
  if (identical(g, _gKana)) {
    return 'Kana merupakan aksara silabis: setiap tanda mewakili satu suku kata, '
        'terdiri dari hiragana dan katakana. Para pemakainya menulis dengan '
        'luwes dan sering memadukannya dengan karakter Han. Kehidupan tulisnya '
        'berkembang di lingkungan istana, tempat puisi dan catatan harian '
        'ditulis dengan huruf yang melengkung lembut.';
  }
  if (identical(g, _gHangul)) {
    return 'Hangul merupakan aksara fitural yang dirancang dengan sengaja pada '
        'abad ke-15; bentuk hurufnya meniru posisi lidah dan mulut saat bunyi '
        'diucapkan. Para pemakainya bisa mempelajarinya dalam hitungan hari, '
        'sehingga rakyat biasa pun mampu membaca dan menulis. Kehidupan '
        'literasinya melejit berkat sistem yang logis ini.';
  }
  if (identical(g, _gArab)) {
    return 'Aksara Arab merupakan abjad yang menuliskan konsonan dari kanan ke '
        'kiri, sedangkan vokal pendek biasanya hanya ditandai bila perlu. Para '
        'pemakainya mengembangkan kaligrafi yang indah, dari naskah suci hingga '
        'hiasan bangunan. Kehidupan tulisnya tersebar lewat perdagangan dan '
        'keilmuan, dan dipakai menulis bahasa Persia hingga Melayu (Jawi).';
  }
  if (identical(g, _gDeva)) {
    return 'Devanagari merupakan abugida: tiap huruf konsonan membawa vokal '
        'bawaan yang bisa diubah dengan tanda tambahan, dan semua huruf '
        'digantung pada satu garis horizontal. Para pemakainya mewarisi naskah '
        'suci dan sastra Sanskerta. Kehidupan tulisnya kini hidup dalam bahasa '
        'Hindi, Marathi, dan Nepali.';
  }
  if (identical(g, _gCyr)) {
    return 'Aksara Sirilik merupakan alfabet yang lahir pada abad ke-9 untuk '
        'menuliskan bahasa-bahasa Slavia, diturunkan dari huruf Yunani. Para '
        'pemakainya membawanya dari biara-biara tua ke seluruh Eropa Timur dan '
        'Asia Utara. Kehidupan literasinya menyatukan banyak bangsa, dari '
        'Bulgaria dan Serbia hingga Rusia.';
  }
  if (identical(g, _gGreek)) {
    return 'Aksara Yunani merupakan alfabet pertama yang menuliskan vokal secara '
        'penuh, dikembangkan dari abjad Fenisia. Para pemakainya mewariskan '
        'filsafat, matematika, dan sains kepada dunia. Kehidupan tulisnya '
        'masih terasa hingga kini, ketika huruf-hurufnya dipakai dalam rumus '
        'dan lambang ilmiah.';
  }
  return 'Aksara Latin merupakan alfabet fonemis yang tumbuh dari tulisan Romawi, '
      'dengan huruf yang melambangkan bunyi. Para pemakainya, dari pedagang '
      'hingga pencetak, menikmati sistem yang mudah dipelajari dan murah '
      'dicetak. Kehidupan literasinya meluas cepat lewat sekolah dan '
      'percetakan, hingga menjadi aksara paling banyak dipakai di dunia.';
}

String _phonoInfo(_WaveKind k) {
  switch (k) {
    case _WaveKind.plain:
      return 'Fonologi analitik-isolasi memakai kata-kata pendek yang tidak '
          'berubah bentuk; makna ditentukan oleh urutan kata dan partikel. '
          'Para penuturnya berbicara dengan ritme ringkas dan jelas. '
          'Kehidupan bahasanya ramah bagi pendatang, sehingga mudah dijadikan '
          'bahasa pergaulan antarbangsa.';
    case _WaveKind.dense:
      return 'Fonologi aglutinatif menyusun kata dengan menempelkan imbuhan '
          'berderet, masing-masing membawa satu makna. Para penuturnya '
          'terbiasa dengan kata panjang yang tertata rapi seperti rangkaian '
          'balok. Kehidupan bahasanya konsisten dan mudah diprediksi, tetapi '
          'butuh waktu bagi orang luar untuk menguasai semua imbuhannya.';
    case _WaveKind.melodic:
      return 'Fonologi tonal memakai naik-turunnya nada untuk membedakan makna '
          'kata yang bunyinya sama. Para penuturnya berbicara seperti '
          'bernyanyi, dan nada itu menjadi bagian dari identitas mereka. '
          'Kehidupan bahasanya kaya melodi, namun pendatang membutuhkan telinga '
          'terlatih agar tidak tertukar makna.';
    case _WaveKind.complex:
      return 'Fonologi kompleks membawa banyak makna dalam satu imbuhan '
          '(kasus, jumlah, kala) dan sering memuat gugus konsonan yang berat. '
          'Para penuturnya terbiasa dengan nuansa dan ketepatan makna. '
          'Kehidupan bahasanya kaya dan presisi, tetapi tata bahasanya sulit '
          'dikuasai orang luar sehingga terasa eksklusif.';
  }
}

String _familyInfo(LanguageFamily f) => switch (f) {
  LanguageFamily.austronesian =>
    'Rumpun Austronesia merupakan salah satu rumpun terluas di dunia, '
        'membentang dari Madagaskar hingga Pulau Paskah. Para penuturnya '
        'dikenal sebagai pelaut ulung yang menjelajah samudra dengan perahu '
        'bercadik. Kehidupan mereka berpusat pada laut, perdagangan '
        'antarpulau, dan pertanian di tanah tropis yang subur, sehingga '
        'bahasanya mudah menyebar lewat pelabuhan dan pasar.',
  LanguageFamily.indoEuroWest =>
    'Rumpun Indo-Eropa Barat mencakup bahasa Romawi, Germanik, dan Keltik '
        'yang tumbuh di Eropa Barat. Para penuturnya membangun kota dagang, '
        'universitas, dan kerajaan maritim yang membawa bahasanya ke seluruh '
        'dunia lewat pelayaran dan penjajahan. Kehidupan mereka ditopang '
        'perdagangan, tradisi tulis, dan percetakan, sehingga bahasanya kuat '
        'dalam ilmu pengetahuan dan diplomasi.',
  LanguageFamily.indoEuroSlavic =>
    'Rumpun Slavia merupakan bahasa-bahasa Eropa Timur dan Eurasia utara, '
        'dari Polandia hingga Rusia. Para penuturnya hidup di dataran luas '
        'dengan musim dingin yang keras, bertani, berburu, dan membangun kota '
        'benteng. Kehidupan mereka dibentuk oleh ketahanan menghadapi iklim '
        'dan invasi, dengan aksara Sirilik yang menyatukan banyak di antaranya.',
  LanguageFamily.indoEuroIranian =>
    'Rumpun Indo-Eropa Iran menaungi bahasa Persia, Kurdi, Pashto, dan Tajik '
        'di dataran tinggi Iran dan Asia Tengah. Para penuturnya mewarisi '
        'kekaisaran kuno, puisi yang agung, dan Jalur Sutra yang mempertemukan '
        'Timur dan Barat. Kehidupan mereka bertumpu pada perdagangan karavan, '
        'pertanian oasis, dan tradisi bersastra yang dijaga turun-temurun.',
  LanguageFamily.sinoTibetan =>
    'Rumpun Sino-Tibet merupakan rumpun dengan penutur terbanyak berkat '
        'bahasa Tionghoa, di samping bahasa Tibet dan Burma. Para penuturnya '
        'hidup dalam peradaban padi dan gandum yang sangat tua, dipersatukan '
        'oleh aksara Han walau lisannya beragam. Kehidupan mereka menjunjung '
        'keluarga, administrasi, dan kesarjanaan, dengan nada suara yang '
        'membedakan makna kata.',
  LanguageFamily.kraDaiAustro =>
    'Rumpun Kra-Dai dan Austroasiatik mencakup bahasa Asia Tenggara daratan '
        'seperti Thai, Lao, Khmer, dan Vietnam. Para penuturnya hidup di '
        'lembah sungai dan delta yang subur, menanam padi, dan mengatur '
        'pengairan sawah bersama. Kehidupan mereka dipengaruhi jalur dagang '
        'darat dan laut, kuil-kuil besar, serta bahasa bernada yang kaya melodi.',
  LanguageFamily.afroasiatic =>
    'Rumpun Afro-Asiatik merupakan salah satu rumpun tertua yang tercatat, '
        'mencakup bahasa Arab, Ibrani, Amharik, dan Berber. Para penuturnya '
        'hidup di gurun, oasis, dan lembah sungai Nil dengan tradisi kafilah, '
        'penggembalaan, dan keagamaan yang kuat. Akar kata berkonsonan tiga '
        'menjadi ciri khasnya, dan aksara abjad menjadi sarana ilmu selama '
        'ribuan tahun.',
  LanguageFamily.nigerCongo =>
    'Rumpun Niger-Kongo merupakan rumpun terbesar di Afrika dengan ribuan '
        'bahasa seperti Swahili, Yoruba, dan Zulu. Para penuturnya hidup di '
        'hutan, savana, dan pesisir, bertani, berdagang antarkerajaan, dan '
        'menyimpan sejarah lewat tradisi lisan. Kehidupan mereka erat dengan '
        'komunitas dan musik, dan banyak bahasanya memakai nada serta kelas '
        'kata benda yang khas.',
  LanguageFamily.japonicKoreanic =>
    'Rumpun Japonik dan Koreanik mencakup bahasa Jepang dan Korea di Asia '
        'Timur. Para penuturnya hidup di semenanjung dan kepulauan berbukit, '
        'dengan budaya padi, kerajinan, dan etiket sosial yang rinci. '
        'Kehidupan mereka tercermin dalam tingkat kesopanan yang tertanam di '
        'tata bahasa dan dalam tulisan khas: kana dan hangul.',
  LanguageFamily.turkicUralic =>
    'Rumpun Turkik dan Uralik membentang dari Anatolia dan stepa Asia Tengah '
        'hingga Finlandia dan Hongaria. Para penuturnya dahulu berkelana '
        'bersama kuda dan ternak di padang rumput, lalu mendirikan kekhanan '
        'dan kesultanan besar. Kehidupan mereka bertumpu pada penggembalaan '
        'dan perdagangan, dengan bahasa aglutinatif yang menderetkan imbuhan '
        'pada satu kata.',
  LanguageFamily.dravidianConlang =>
    'Rumpun Dravida merupakan bahasa India Selatan seperti Tamil, Telugu, '
        'Kannada, dan Malayalam, dengan sastra berusia lebih dari dua milenium. '
        'Para penuturnya hidup di pesisir dan dataran subur, bertani, berlayar '
        'dagang ke Asia Tenggara, dan membangun kuil megah. Dalam permainan ini '
        'rumpun tersebut juga mewakili bahasa rekaan (conlang), yang '
        'kehidupannya dirancang sendiri oleh penciptanya.',
};
const _otherGames = <({String name, String tagline, String url, Color color})>[
  (
    name: 'Sampahnya',
    tagline: 'Gim multipemain kost & sampah',
    url: 'https://sampahnya.vercel.app',
    color: _C.green,
  ),
  (
    name: 'Embun',
    tagline: 'Gim santai penuh ketenangan',
    url: 'https://embun.pages.dev',
    color: _C.amber,
  ),
];

Future<void> _openExternal(BuildContext context, String url) async {
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Tidak bisa membuka $url')));
  }
}

class _LevelRow extends StatelessWidget {
  final bool wide;
  final List<Widget> children;
  const _LevelRow({required this.wide, required this.children});
  @override
  Widget build(BuildContext context) => wide
      ? IntrinsicHeight(
          child: Row(
            spacing: 14,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        )
      : Column(spacing: 12, children: children);
}

class _Level {
  final String name;
  final String tagline;
  final IconData icon;
  final Color accent;

  final List<(IconData, String)> rules;
  const _Level({
    required this.name,
    required this.tagline,
    required this.icon,
    required this.accent,

    required this.rules,
  });
}

const List<_Level> _levels = [
  _Level(
    name: 'Santai',
    tagline: 'Dunia Kosmopolitan',
    icon: Icons.wb_sunny_rounded,
    accent: Color(0xFFE29A2E),

    rules: [
      (Icons.savings_rounded, 'Modal awal 24 CIP + hibah berkala'),
      (Icons.hourglass_bottom_rounded, 'Gelembung lama & hadiah besar'),
      (Icons.science_rounded, 'Teknologi 20% lebih murah'),
      (Icons.verified_user_rounded, 'Krisis nyaris tidak ada'),
    ],
  ),
  _Level(
    name: 'Normal',
    tagline: 'Geopolitik Realistis',
    icon: Icons.balance_rounded,
    accent: Color(0xFF8CDCC3),

    rules: [
      (Icons.savings_rounded, 'Modal awal 15 CIP, tekanan bertahap'),
      (Icons.bolt_rounded, 'Krisis acak sesekali'),
      (Icons.shield_rounded, 'Blok lawan menyerang saat Anda sudah dominan'),
    ],
  ),
  _Level(
    name: 'Puris Ekstrem',
    tagline: 'Nasionalisme Ketat',
    icon: Icons.local_fire_department_rounded,
    accent: Color(0xFFD9503F),

    rules: [
      (Icons.savings_rounded, 'Modal awal 10 CIP, pemasukan rendah'),
      (Icons.bolt_rounded, 'Krisis acak sering'),
      (Icons.shield_rounded, 'Serangan blok lawan keras sejak awal'),
      (Icons.gavel_rounded, 'Dewan berat sebelah'),
      (Icons.speed_rounded, 'Riset AI dipercepat'),
    ],
  ),
];
const double _kMapW = 2400;
const double _kMapH = 1200;

class _MapGeo {
  const _MapGeo._();

  static final ValueNotifier<bool> ready = ValueNotifier<bool>(false);
  static bool _started = false;

  static final Path land = Path();
  static final Map<LanguageFamily, Path> _famPaths = {};
  static final Map<LanguageFamily, List<String>> _names = {};
  static final Map<LanguageFamily, List<(String, Offset)>> _labels = {};
  static final Map<LanguageFamily, Rect> _views = {};
  static final Map<String, (TextPainter, TextPainter)> _tpCache = {};

  static const Rect world = Rect.fromLTWH(0, 0, _kMapW, _kMapH);

  static Offset _proj(num lat, num lon) => Offset(
    (lon.toDouble() + 180.0) / 360.0 * _kMapW,
    (90.0 - lat.toDouble()) / 180.0 * _kMapH,
  );

  static Future<void> warmUp() async {
    if (_started) return;
    _started = true;
    final sw = Stopwatch()..start();

    Future<void> yieldIfNeeded() async {
      if (sw.elapsedMilliseconds >= 6) {
        await Future<void>.delayed(const Duration(milliseconds: 2));
        sw.reset();
      }
    }

    try {
      for (final c in initialCountries) {
        final p = Path();
        for (final poly in c.polygons) {
          if (poly.isEmpty) continue;
          final sub = Path();
          bool first = true;
          for (final pt in poly) {
            final o = _proj(pt[0] as num, pt[1] as num);
            if (first) {
              sub.moveTo(o.dx, o.dy);
              first = false;
            } else {
              sub.lineTo(o.dx, o.dy);
            }
          }
          sub.close();
          p.addPath(sub, Offset.zero);
        }
        land.addPath(p, Offset.zero);

        final LanguageFamily fam = c.nativeFamily;
        _famPaths.putIfAbsent(fam, () => Path()).addPath(p, Offset.zero);
        final String name = c.name;
        _names.putIfAbsent(fam, () => []).add(name);
        _labels.putIfAbsent(fam, () => []).add((
          name,
          _proj(c.labelCoord[0] as num, c.labelCoord[1] as num),
        ));
        await yieldIfNeeded();
      }

      for (final f in LanguageFamily.values) {
        final path = _famPaths[f];
        if (path == null) {
          _views[f] = world;
          continue;
        }
        final b = path.getBounds();
        if (b.isEmpty || b.width > 1700) {
          _views[f] = world;
          continue;
        }
        var r = b.inflate(max(b.width, b.height) * 0.16 + 40);
        if (r.width < 640) {
          r = Rect.fromCenter(center: r.center, width: 640, height: r.height);
        }
        if (r.height < 320) {
          r = Rect.fromCenter(center: r.center, width: r.width, height: 320);
        }
        _views[f] = r;
        await yieldIfNeeded();
      }
    } catch (_) {
    } finally {
      ready.value = true;
    }
  }

  static Path? pathFor(LanguageFamily f) => _famPaths[f];
  static Rect viewFor(LanguageFamily f) => _views[f] ?? world;
  static List<String> namesFor(LanguageFamily f) => _names[f] ?? const [];
  static List<(String, Offset)> labelsFor(LanguageFamily f) =>
      _labels[f] ?? const [];

  static (TextPainter, TextPainter) text(String s) {
    return _tpCache.putIfAbsent(s, () {
      final outline = TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            fontFamily: 'SourceSans',
            fontSize: 12,
            fontWeight: FontWeight.w900,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.round
              ..strokeWidth = 3.2
              ..color = _whiteA(0.9),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final fill = TextPainter(
        text: TextSpan(
          text: s,
          style: const TextStyle(
            fontFamily: 'SourceSans',
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: _C.ink,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      return (outline, fill);
    });
  }
}

class _FamilyMapView extends StatelessWidget {
  final LanguageFamily family;
  final Color color;
  final bool selected;
  const _FamilyMapView({
    required this.family,
    required this.color,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    if (!_MapGeo.ready.value) {
      return const ColoredBox(
        color: _C.sea,
        child: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 3, color: _C.primary),
          ),
        ),
      );
    }
    return RepaintBoundary(
      child: TweenAnimationBuilder<Rect?>(
        tween: RectTween(
          end: selected ? _MapGeo.viewFor(family) : _MapGeo.world,
        ),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
        builder: (context, rect, _) => SizedBox.expand(
          child: CustomPaint(
            painter: _FamilyMapPainter(
              family: family,
              color: color,
              view: rect ?? _MapGeo.world,
              showLabels: selected,
            ),
          ),
        ),
      ),
    );
  }
}

class _FamilyMapPainter extends CustomPainter {
  final LanguageFamily family;
  final Color color;
  final Rect view;
  final bool showLabels;

  const _FamilyMapPainter({
    required this.family,
    required this.color,
    required this.view,
    required this.showLabels,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _C.sea);

    final s = max(size.width / view.width, size.height / view.height);
    final dx = (size.width - view.width * s) / 2 - view.left * s;
    final dy = (size.height - view.height * s) / 2 - view.top * s;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(dx, dy);
    canvas.scale(s);

    final grid = Paint()
      ..color = _whiteA(0.13)
      ..strokeWidth = 1.2 / s;
    for (double lon = -180; lon <= 180; lon += 30) {
      final x = (lon + 180) / 360 * _kMapW;
      canvas.drawLine(Offset(x, 0), Offset(x, _kMapH), grid);
    }
    for (double lat = -90; lat <= 90; lat += 30) {
      final y = (90 - lat) / 180 * _kMapH;
      canvas.drawLine(Offset(0, y), Offset(_kMapW, y), grid);
    }

    canvas.drawPath(_MapGeo.land, Paint()..color = _C.land);

    final fp = _MapGeo.pathFor(family);
    if (fp != null) {
      canvas.drawPath(fp, Paint()..color = color);
      canvas.drawPath(
        fp,
        Paint()
          ..color = _whiteA(0.9)
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 1.5 / s,
      );

      final labels = _MapGeo.labelsFor(family);
      if (showLabels && labels.length <= 16) {
        for (final (name, pos) in labels) {
          final (outline, fill) = _MapGeo.text(name);
          canvas.save();
          canvas.translate(pos.dx, pos.dy);
          canvas.scale(1 / s);
          final o = Offset(-fill.width / 2, -fill.height / 2);
          outline.paint(canvas, o);
          fill.paint(canvas, o);
          canvas.restore();
        }
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FamilyMapPainter old) =>
      old.family != family ||
      old.color != color ||
      old.view != view ||
      old.showLabels != showLabels;
}
