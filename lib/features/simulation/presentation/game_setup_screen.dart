import 'dart:async';
import 'dart:math';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/campaign_save_storage.dart';
import '../data/initial_countries.dart';
import '../domain/language_family.dart';
import 'game_controller.dart';
import 'guide_encyclopedia_screen.dart';
import 'main_game_screen.dart';

class _C {
  const _C._();
  static const Color bg = Color(0xFFF6F8FA);
  static const Color ink = Color(0xFF203447);
  static const Color inkSoft = Color(0xFF687B8B);
  static const Color primary = Color(0xFF397FA6);
  static const Color primaryDeep = Color(0xFF2D6688);
  static const Color green = Color(0xFF3F9468);
  static const Color amber = Color(0xFFE9A93A);
  static const Color sea = Color(0xFFDCEEF8);
  static const Color land = Color(0xFFEFE9D8);
}

const int _kTotalSteps = 6;

Color _tone(Color c) => Color.lerp(c, _C.ink, 0.38)!;
Color _inkA(double a) => _C.ink.withValues(alpha: a);
Color _whiteA(double a) => Colors.white.withValues(alpha: a);
Color _tint(Color c, double t) => Color.lerp(Colors.white, c, t)!;

class _Theme {
  final Color a;
  final Color b;
  final Color accent;
  const _Theme(this.a, this.b, this.accent);
}

const List<_Theme> _themes = [
  _Theme(Color(0xFFEAF6FC), Color(0xFFC9E6F4), Color(0xFF2B8DBF)),
  _Theme(Color(0xFFF0EDFB), Color(0xFFD8D3F3), Color(0xFF6E5FC9)),
  _Theme(Color(0xFFFCEFF4), Color(0xFFF3D3E0), Color(0xFFC95C86)),
  _Theme(Color(0xFFEBF7EF), Color(0xFFCBE8D6), Color(0xFF3F9468)),
  _Theme(Color(0xFFFCEEF8), Color(0xFFEFD0E6), Color(0xFFB4559A)),
  _Theme(Color(0xFFFDF0EA), Color(0xFFF5D6C6), Color(0xFFD0673F)),
  _Theme(Color(0xFFE9F7F6), Color(0xFFC6E8E4), Color(0xFF1F9A8E)),
  _Theme(Color(0xFFFEF6E6), Color(0xFFF8E2B8), Color(0xFFCF8A1E)),
];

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

class _DragAnywhere extends MaterialScrollBehavior {
  const _DragAnywhere();
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}

double _pageDelta(PageController c, int i, int fallback) {
  double p = fallback.toDouble();
  if (c.hasClients && c.position.haveDimensions) p = c.page ?? p;
  return p - i;
}

KeyEventResult _arrowKeys(KeyEvent e, VoidCallback left, VoidCallback right) {
  if (e is! KeyDownEvent) return KeyEventResult.ignored;
  if (e.logicalKey == LogicalKeyboardKey.arrowLeft ||
      e.logicalKey == LogicalKeyboardKey.arrowUp) {
    left();
    return KeyEventResult.handled;
  }
  if (e.logicalKey == LogicalKeyboardKey.arrowRight ||
      e.logicalKey == LogicalKeyboardKey.arrowDown) {
    right();
    return KeyEventResult.handled;
  }
  return KeyEventResult.ignored;
}

const List<String> _gLatin = ['A', 'B', 'a', 'g', 'R', 's', 'K', 'm', 'Q', 'e', 'T', 'n'];
const List<String> _gHan = ['字', '語', '文', '書', '言', '話', '道', '心', '学', '国'];
const List<String> _gKana = ['あ', 'ア', 'か', 'サ', 'ん', 'ゆ', 'ヨ', 'る', 'キ', 'の'];
const List<String> _gHangul = ['한', '글', 'ㅎ', 'ㅂ', 'ㅏ', '말', 'ㄱ', 'ㅁ', '소', '리'];
const List<String> _gArab = ['ب', 'ع', 'ر', 'ن', 'ك', 'م', 'ل', 'س', 'ح', 'د'];
const List<String> _gDeva = ['अ', 'क', 'ह', 'म', 'त', 'ब', 'न', 'ज', 'स', 'र'];
const List<String> _gCyr = ['Ж', 'Я', 'Д', 'Ф', 'Ш', 'Б', 'Ц', 'Ю', 'Л', 'Щ'];
const List<String> _gGreek = ['Ω', 'Σ', 'Δ', 'Ψ', 'λ', 'π', 'Φ', 'θ', 'ξ', 'μ'];

const List<List<String>> _gSets = [
  _gLatin, _gHan, _gKana, _gArab, _gDeva, _gHangul, _gCyr, _gGreek,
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
  final tonal = n.contains('tonal') &&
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

class _GameSetupScreenState extends ConsumerState<GameSetupScreen>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  bool _busy = false;

  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  final _nameCtrl = TextEditingController(text: 'Neo-Nusantara');
  String _selectedDifficulty = 'Normal';
  LanguageDoctrine _selectedDoctrine = LanguageDoctrine.tradePidgin;
  WritingScript _selectedScript = WritingScript.phonemicAlphabet;
  PhonologyStyle _selectedPhonology = PhonologyStyle.analyticIsolating;
  LanguageFamily _selectedFamily = LanguageFamily.austronesian;
  Color _selectedColor = kPlayerColorPalette.first.$2;

  SavedCampaignSummary? _savedSummary;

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
    _anim.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  void _goToStep(int step) => setState(() => _currentStep = step);

  Future<void> _onStartPressed() async {
    if (_savedSummary == null) {
      _goToStep(1);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _C.primary, width: 2),
        ),
        title: const Text(
          'MULAI KAMPANYE BARU?',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
            color: _C.ink,
          ),
        ),
        content: Text(
          'Simpanan "${_savedSummary!.languageName}" akan tertimpa begitu '
              'kampanye baru berjalan beberapa hari. Gunakan LANJUTKAN bila ingin '
              'memainkan simpanan itu.',
          style: const TextStyle(fontSize: 13, height: 1.4, color: _C.ink),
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
    );
    if (ok == true && mounted) _goToStep(1);
  }

  void _launchCampaign() {
    if (_busy) return;
    _busy = true;
    final name = _nameCtrl.text.trim().isEmpty
        ? 'Neo-Nusantara'
        : _nameCtrl.text.trim();

    ref.read(gameControllerProvider.notifier).prepareNewGroup(
      languageName: name,
      family: _selectedFamily,
      doctrine: _selectedDoctrine,
      script: _selectedScript,
      phonology: _selectedPhonology,
      difficulty: _selectedDifficulty,
      playerColorValue: _selectedColor.toARGB32(),
    );

    final doctrines = LanguageDoctrine.values;
    final scripts = WritingScript.values;
    final phonos = PhonologyStyle.values;
    final diffIdx = max(0, _levels.indexWhere((l) => l.name == _selectedDifficulty));

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => _IntroScreen(
          languageName: name,
          family: _selectedFamily,
          doctrineIndex: doctrines.indexOf(_selectedDoctrine),
          difficultyIndex: diffIdx,
          color: _selectedColor,
          glyphs: _scriptGlyphs(
              _selectedScript.name, scripts.indexOf(_selectedScript)),
          waveKind: _waveKind(
              _selectedPhonology.name, phonos.indexOf(_selectedPhonology)),
          doctrineTitle: _selectedDoctrine.title,
        ),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 400),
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
      final infM = ((_savedSummary!.rawPayload['infectedMilestones']
      as List<dynamic>?) ??
          [])
          .cast<String>();
      final fluM = ((_savedSummary!.rawPayload['fluencyMilestones']
      as List<dynamic>?) ??
          [])
          .cast<String>();
      final regEv = ((_savedSummary!.rawPayload['triggeredRegionalEvents']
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _C.bg,
        resizeToAvoidBottomInset: false,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOut,
          transitionBuilder: (child, animation) =>
              FadeTransition(opacity: animation, child: child),
          layoutBuilder: (current, previous) => Stack(
            fit: StackFit.expand,
            children: [...previous, if (current != null) current],
          ),
          child: _buildStepContent(),
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 1:
        return _DifficultyStep(
          key: const ValueKey('step_1'),
          anim: _anim,
          selected: _selectedDifficulty,
          onSelected: (v) => _selectedDifficulty = v,
          onBack: () => _goToStep(0),
          onNext: () => _goToStep(2),
        );
      case 2:
        return _IdentityStep(
          key: const ValueKey('step_2'),
          anim: _anim,
          controller: _nameCtrl,
          color: _selectedColor,
          onColor: (c) => setState(() => _selectedColor = c),
          onBack: () => _goToStep(1),
          onNext: () => _goToStep(3),
        );
      case 3:
        final docs = LanguageDoctrine.values;
        return _CarouselStep(
          key: const ValueKey('step_3'),
          anim: _anim,
          step: 3,
          stepLabel: 'DOKTRIN BAHASA',
          title: 'PILIH DOKTRIN',
          count: docs.length,
          selected: docs.indexOf(_selectedDoctrine),
          accentOf: (_) => _selectedColor,
          onSelected: (i) => _selectedDoctrine = docs[i],
          onBack: () => _goToStep(2),
          onNext: () => _goToStep(4),
          nextLabel: 'LANJUT: AKSARA',
          cardBuilder: (context, i, sel, anim) {
            return _InfoCard(
              accent: _selectedColor,
              selected: sel,
              kicker: 'PILIHAN ${i + 1} / ${docs.length}',
              title: docs[i].title,
              art: _ArtPane(
                bg: _tint(_selectedColor, 0.30),
                painter: _DoctrineArtPainter(i, _selectedColor, anim),
              ),
              rows: [(docs[i].icon, docs[i].subtitle)],
              infoTitle: 'TENTANG DOKTRIN INI',
              info: _doctrineInfo(i),
            );
          },
        );
      case 4:
        final scr = WritingScript.values;
        return _CarouselStep(
          key: const ValueKey('step_4'),
          anim: _anim,
          step: 4,
          stepLabel: 'CONLANG STUDIO',
          title: 'SISTEM AKSARA',
          count: scr.length,
          selected: scr.indexOf(_selectedScript),
          accentOf: (i) => _themes[(i + 2) % _themes.length].accent,
          onSelected: (i) => _selectedScript = scr[i],
          onBack: () => _goToStep(3),
          onNext: () => _goToStep(5),
          nextLabel: 'LANJUT: FONOLOGI',
          glyphsOf: (i) => _scriptGlyphs(scr[i].name, i),
          cardBuilder: (context, i, sel, anim) {
            final th = _themes[(i + 2) % _themes.length];
            final glyphs = _scriptGlyphs(scr[i].name, i);
            return _InfoCard(
              accent: th.accent,
              selected: sel,
              kicker: 'PILIHAN ${i + 1} / ${scr.length}  •  GLIF PETA [${scr[i].badgeGlyph}]',
              title: scr[i].title,
              art: _ArtPane(
                bg: th.b,
                painter: _ScriptArtPainter(glyphs, th.accent, anim),
                centerFactor: 0.86,
                center: _ScriptSample(glyphs: glyphs, accent: th.accent),
              ),
              rows: [(Icons.edit_rounded, scr[i].effectText)],
              infoTitle: 'TENTANG AKSARA INI',
              info: _scriptInfo(glyphs),
            );
          },
        );
      case 5:
        final pho = PhonologyStyle.values;
        return _CarouselStep(
          key: const ValueKey('step_5'),
          anim: _anim,
          step: 5,
          stepLabel: 'CONLANG STUDIO',
          title: 'STRUKTUR FONOLOGI',
          count: pho.length,
          selected: pho.indexOf(_selectedPhonology),
          accentOf: (i) => _themes[(i + 4) % _themes.length].accent,
          onSelected: (i) => _selectedPhonology = pho[i],
          onBack: () => _goToStep(4),
          onNext: () => _goToStep(6),
          nextLabel: 'LANJUT: RUMPUN',
          cardBuilder: (context, i, sel, anim) {
            final th = _themes[(i + 4) % _themes.length];
            return _InfoCard(
              accent: th.accent,
              selected: sel,
              kicker: 'PILIHAN ${i + 1} / ${pho.length}  •  GELOMBANG [${pho[i].waveBadge}]',
              title: pho[i].title,
              art: _ArtPane(
                bg: th.b,
                painter:
                _WavePainter(_waveKind(pho[i].name, i), th.accent, anim),
                centerFactor: 0.4,
                center: _Medal(
                  accent: th.accent,
                  icon: _phonoIcons[i % _phonoIcons.length],
                ),
              ),
              rows: [(Icons.graphic_eq_rounded, pho[i].effectText)],
              infoTitle: 'TENTANG FONOLOGI INI',
              info: _phonoInfo(_waveKind(pho[i].name, i)),
            );
          },
        );
      case 6:
        final fams = LanguageFamily.values;
        final colorName = kPlayerColorPalette
            .firstWhere((e) => e.$2 == _selectedColor,
            orElse: () => kPlayerColorPalette.first)
            .$1;
        final langName = _nameCtrl.text.trim().isEmpty
            ? 'Neo-Nusantara'
            : _nameCtrl.text.trim();
        return ValueListenableBuilder<bool>(
          key: const ValueKey('step_6'),
          valueListenable: _MapGeo.ready,
          builder: (context, ready, _) => _CarouselStep(
            anim: _anim,
            step: 6,
            stepLabel: 'RUMPUN TIPOLOGI',
            title: 'PILIH RUMPUN ASAL',
            count: fams.length,
            selected: fams.indexOf(_selectedFamily),
            accentOf: (_) => _selectedColor,
            onSelected: (i) => _selectedFamily = fams[i],
            onBack: () => _goToStep(5),
            onNext: _launchCampaign,
            nextLabel: 'MASUK KE PETA DUNIA',
            isFinal: true,
            topTrailing: _SummaryChip(
              accent: _selectedColor,
              items: [
                'Nama: $langName',
                'Warna: $colorName',
                'Kesulitan: $_selectedDifficulty',
                'Doktrin: ${_selectedDoctrine.title}',
                'Aksara: ${_selectedScript.title} [${_selectedScript.badgeGlyph}]',
                'Fonologi: ${_selectedPhonology.title} [${_selectedPhonology.waveBadge}]',
              ],
            ),
            cardBuilder: (context, i, sel, anim) {
              final f = fams[i];
              final names = _MapGeo.namesFor(f);
              final shownNames = names.take(6).join(', ');
              return _InfoCard(
                accent: _selectedColor,
                selected: sel,
                kicker: 'RUMPUN ${i + 1} / ${fams.length}',
                title: f.displayName,
                art: _FamilyMapView(
                  family: f,
                  color: _selectedColor,
                  selected: sel,
                ),
                rows: [
                  (
                  Icons.public_rounded,
                  !ready
                      ? 'Memuat peta…'
                      : names.isEmpty
                      ? 'Tanpa wilayah asal'
                      : '${names.length} negara asal'
                  ),
                  if (shownNames.isNotEmpty)
                    (
                    Icons.flag_rounded,
                    names.length > 6
                        ? '$shownNames, +${names.length - 6} lainnya'
                        : shownNames
                    ),
                  (_familyIcon(f), f.traitsDescription),
                ],
                infoTitle: 'TENTANG RUMPUN INI',
                info: _familyInfo(f),
              );
            },
          ),
        );
      default:
        return _MenuScreen(
          key: const ValueKey('step_0'),
          anim: _anim,
          savedName: _savedSummary?.languageName,
          onStart: _onStartPressed,
          onResume: _resumeCampaign,
          onGuide: _showGuideDialog,
        );
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  KOMPONEN PEMILIH WARNA & IDENTITAS
// ─────────────────────────────────────────────────────────────────────────────

/// Baris bulatan warna langsung di dalam kartu Tahap 2 agar mudah diketuk.
class _InlineColorSelector extends StatelessWidget {
  final Color selected;
  final ValueChanged<Color> onSelected;

  const _InlineColorSelector({
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final activeName = kPlayerColorPalette
        .firstWhere((e) => e.$2 == selected,
        orElse: () => kPlayerColorPalette.first)
        .$1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'WARNA HEGEMONI PETA: ${activeName.toUpperCase()}',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
            color: _tone(selected),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (name, color) in kPlayerColorPalette)
              Tooltip(
                message: name,
                child: GestureDetector(
                  onTap: () => onSelected(color),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: color == selected ? 32 : 26,
                    height: color == selected ? 32 : 26,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: color == selected ? _C.ink : Colors.white,
                        width: color == selected ? 3 : 2,
                      ),
                    ),
                    child: color == selected
                        ? const Icon(Icons.check_rounded,
                        size: 16, color: Colors.white)
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Dialog untuk mengubah nama bahasa.
Future<void> _editNameDialog(
    BuildContext context, TextEditingController controller, Color accent) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: accent, width: 2),
      ),
      title: const Text(
        'NAMA BAHASA',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          color: _C.ink,
        ),
      ),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: 24,
        cursorColor: accent,
        style: const TextStyle(
            fontSize: 16, fontWeight: FontWeight.w900, color: _C.ink),
        decoration: const InputDecoration(hintText: 'Neo-Nusantara'),
        onSubmitted: (_) => Navigator.of(ctx).pop(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('SIMPAN'),
        ),
      ],
    ),
  );
}

/// Kotak nama yang diketuk untuk mengubah nama (membuka dialog).
class _NameTile extends StatelessWidget {
  final String name;
  final TextEditingController controller;
  final Color accent;
  const _NameTile(
      {required this.name, required this.controller, required this.accent});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _editNameDialog(context, controller, accent),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: 0.5), width: 2),
        ),
        child: Row(
          children: [
            Icon(Icons.edit_note_rounded, color: _tone(accent), size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'NAMA BAHASA  •  KETUK UNTUK UBAH',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.1,
                      color: _tone(accent),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: _C.ink,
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

class _SummaryChip extends StatelessWidget {
  final List<String> items;
  final Color accent;
  const _SummaryChip({required this.items, this.accent = _C.primary});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: accent, width: 2),
          ),
          title: const Text(
            'RINGKASAN PILIHAN',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              color: _C.ink,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final s in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(Icons.check_rounded, size: 16, color: accent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(s,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: _C.ink)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('TUTUP'),
            ),
          ],
        ),
      ),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _inkA(0.14), width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.checklist_rounded, color: accent, size: 18),
            const SizedBox(width: 6),
            const Text('RINGKASAN',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color: _C.ink)),
          ],
        ),
      ),
    );
  }
}

class _FlatButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color? color;
  final Color foreground;
  final VoidCallback onTap;
  final double height;
  final double? width;
  final double fontSize;
  final bool iconAfter;

  const _FlatButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.color,
    this.foreground = Colors.white,
    this.height = 52,
    this.width,
    this.fontSize = 13,
    this.iconAfter = false,
  });

  @override
  State<_FlatButton> createState() => _FlatButtonState();
}

class _FlatButtonState extends State<_FlatButton> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final filled = widget.color != null;
    final icon = Icon(widget.icon, size: 22, color: widget.foreground);
    final label = Text(
      widget.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: widget.fontSize,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.9,
        color: widget.foreground,
      ),
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.97 : (_hover ? 1.02 : 1.0),
          duration: const Duration(milliseconds: 120),
          child: Container(
            width: widget.width,
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: BoxDecoration(
              color: filled ? widget.color : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: filled ? null : Border.all(color: _inkA(0.16), width: 2),
            ),
            child: Row(
              mainAxisSize:
              widget.width == null ? MainAxisSize.min : MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!widget.iconAfter) ...[icon, const SizedBox(width: 10)],
                Flexible(child: label),
                if (widget.iconAfter) ...[const SizedBox(width: 10), icon],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  final int count;
  final int index;
  final Color accent;
  const _Dots({required this.count, required this.index, required this.accent});

  @override
  Widget build(BuildContext context) {
    if (count > 12) {
      return Text(
        '${index + 1} / $count',
        style: const TextStyle(
          color: _C.ink,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 26 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == index ? accent : _inkA(0.18),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  final int step;
  final String stepLabel;
  final String title;
  final VoidCallback onBack;
  final Color accent;
  final Widget? trailing;

  const _TopBar({
    required this.step,
    required this.stepLabel,
    required this.title,
    required this.onBack,
    required this.accent,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 520;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              InkWell(
                onTap: onBack,
                borderRadius: BorderRadius.circular(14),
                splashColor: _C.primary.withValues(alpha: 0.15),
                highlightColor: Colors.transparent,
                child: Container(
                  height: 38,
                  padding: EdgeInsets.symmetric(horizontal: narrow ? 10 : 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _inkA(0.14), width: 2),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_back_rounded,
                          color: _C.ink, size: 18),
                      if (!narrow) ...[
                        const SizedBox(width: 6),
                        const Text('KEMBALI',
                            style: TextStyle(
                                color: _C.ink,
                                fontWeight: FontWeight.w800,
                                fontSize: 11)),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TAHAP $step DARI $_kTotalSteps  •  $stepLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: _tone(accent),
                      ),
                    ),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                        color: _C.ink,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (int i = 1; i <= _kTotalSteps; i++) ...[
                if (i > 1) const SizedBox(width: 6),
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 3,
                    decoration: BoxDecoration(
                      color: i <= step ? accent : _inkA(0.12),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int count;
  final int index;
  final VoidCallback onNext;
  final String nextLabel;
  final bool isFinal;
  final Color accent;

  const _BottomBar({
    required this.onNext,
    required this.nextLabel,
    required this.accent,
    this.count = 0,
    this.index = 0,
    this.isFinal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: SizedBox(
        height: 42,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (count > 0)
              Center(child: _Dots(count: count, index: index, accent: accent)),
            Align(
              alignment: Alignment.centerRight,
              child: _FlatButton(
                label: nextLabel,
                icon: isFinal
                    ? Icons.rocket_launch_rounded
                    : Icons.arrow_forward_rounded,
                iconAfter: true,
                color:
                isFinal ? accent : Color.lerp(accent, _C.ink, 0.18)!,
                fontSize: 12,
                height: 42,
                onTap: onNext,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Medal extends StatelessWidget {
  final Color accent;
  final IconData? icon;
  final String? text;
  final double size;
  const _Medal({required this.accent, this.icon, this.text, this.size = 92});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: accent,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
      ),
      child: icon != null
          ? Icon(icon, size: size * 0.46, color: Colors.white)
          : Text(
        text ?? '',
        style: TextStyle(
          fontSize: size * 0.5,
          height: 1.0,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Panel seni tanpa kotak: hanya cahaya lembut di belakang objek.
class _ArtPane extends StatelessWidget {
  final Color bg;
  final CustomPainter painter;
  final Widget? center;
  final double centerFactor;
  const _ArtPane({
    required this.bg,
    required this.painter,
    this.center,
    this.centerFactor = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.25, 0.0),
                radius: 0.85,
                colors: [bg, bg.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
        RepaintBoundary(
          child: SizedBox.expand(child: CustomPaint(painter: painter)),
        ),
        if (center != null)
          Center(
            child: FractionallySizedBox(
              widthFactor: centerFactor,
              heightFactor: centerFactor,
              child: FittedBox(fit: BoxFit.contain, child: center),
            ),
          ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Color accent;
  final bool selected;
  final Widget art;
  final String kicker;
  final String title;
  final String? subtitle;
  final Widget? extra;
  final List<(IconData, String)> rows;
  final String? infoTitle;
  final String? info;

  const _InfoCard({
    required this.accent,
    required this.selected,
    required this.art,
    required this.kicker,
    required this.title,
    required this.rows,
    this.subtitle,
    this.extra,
    this.infoTitle,
    this.info,
  });

  void _showInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: accent, width: 2),
        ),
        title: Row(
          children: [
            Icon(Icons.auto_stories_rounded, color: accent, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                infoTitle ?? 'INFORMASI',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                  color: _C.ink,
                ),
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            child: Text(
              info ?? '',
              style: const TextStyle(
                fontSize: 14,
                height: 1.55,
                fontWeight: FontWeight.w600,
                color: _C.ink,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('TUTUP'),
          ),
        ],
      ),
    );
  }

  Widget _infoBlock(BuildContext context, bool inline) {
    if (inline) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        decoration: BoxDecoration(
          color: _whiteA(0.72),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: 0.4), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.auto_stories_rounded, size: 15, color: _tone(accent)),
                const SizedBox(width: 6),
                Text(
                  infoTitle ?? 'INFORMASI',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    color: _tone(accent),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              info ?? '',
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.5,
                fontWeight: FontWeight.w600,
                color: _C.ink,
              ),
            ),
          ],
        ),
      );
    }
    return InkWell(
      onTap: () => _showInfo(context),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: 0.5), width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_stories_rounded, size: 17, color: _tone(accent)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'BACA INFORMASI',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.9,
                  color: _tone(accent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _text(BuildContext context, double w, bool wide, double h) {
    return SizedBox(
      width: w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _tint(accent, 0.16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              kicker,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.6,
                color: _tone(accent),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: wide ? 36 : 24,
              height: 1.08,
              fontWeight: FontWeight.w900,
              color: _C.ink,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: wide ? 17 : 14,
                fontWeight: FontWeight.w700,
                color: _tone(accent),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            width: 72,
            height: 4,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          if (extra != null) ...[const SizedBox(height: 14), extra!],
          const SizedBox(height: 16),
          for (final (icon, text) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: _tint(accent, 0.16),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, size: 17, color: _tone(accent)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        text,
                        style: TextStyle(
                          fontSize: wide ? 15 : 13,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                          color: _C.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (info != null) ...[
            const SizedBox(height: 2),
            _infoBlock(context, wide && h >= 520),
          ],
        ],
      ),
    );
  }

  Widget _fadeEdges(Widget child, {required bool horizontal}) {
    const clear = Color(0x00FFFFFF);
    const solid = Color(0xFFFFFFFF);
    final masked = ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => LinearGradient(
        begin: horizontal ? Alignment.centerLeft : Alignment.topCenter,
        end: horizontal ? Alignment.centerRight : Alignment.bottomCenter,
        colors: horizontal
            ? const [clear, solid]
            : const [clear, solid, solid, clear],
        stops: horizontal
            ? const [0.0, 0.5]
            : const [0.0, 0.08, 0.6, 1.0],
      ).createShader(r),
      child: child,
    );
    if (!horizontal) return masked;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [clear, solid, solid, clear],
        stops: [0.0, 0.06, 0.94, 1.0],
      ).createShader(r),
      child: masked,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 720;
        Widget textBox(Alignment al, bool w) => LayoutBuilder(
          builder: (context, cc) => FittedBox(
            fit: BoxFit.scaleDown,
            alignment: al,
            child: _text(context, cc.maxWidth, w, cc.maxHeight),
          ),
        );
        if (wide) {
          return Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: c.maxWidth * 0.64,
                child: _fadeEdges(art, horizontal: true),
              ),
              Positioned(
                left: 36,
                top: 6,
                bottom: 10,
                width: c.maxWidth * 0.42,
                child: textBox(Alignment.centerLeft, true),
              ),
            ],
          );
        }
        final artH = c.maxHeight * 0.5;
        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: artH,
              child: _fadeEdges(art, horizontal: false),
            ),
            Positioned(
              left: 18,
              right: 40,
              top: artH - 6,
              bottom: 8,
              child: textBox(Alignment.topLeft, false),
            ),
          ],
        );
      },
    );
  }
}

/// Glif raksasa berlapis yang makin transparan ke kiri.
class _GiantGlyph extends StatelessWidget {
  final String text;
  final Color accent;
  const _GiantGlyph({required this.text, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        for (int k = 3; k >= 0; k--)
          Transform.translate(
            offset: Offset(-38.0 * k, 0),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 240,
                height: 1.0,
                fontWeight: FontWeight.w900,
                color: k == 0 ? accent : accent.withValues(alpha: 0.24 / k),
              ),
            ),
          ),
      ],
    );
  }
}

/// level 0 = rapi & polos, 1 = lebih bagus, 2 = rusak & mendung.
class _BeachBoatPainter extends CustomPainter {
  final int level;
  final Color accent;
  final Animation<double> t;
  _BeachBoatPainter(this.level, this.accent, this.t) : super(repaint: t);

  void _cloud(Canvas c, Offset o, double s, Color col) {
    final p = Paint()..color = col;
    c.drawCircle(o + Offset(-s * 0.6, 0), s * 0.45, p);
    c.drawCircle(o + Offset(0, -s * 0.3), s * 0.6, p);
    c.drawCircle(o + Offset(s * 0.6, 0), s * 0.45, p);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: o + Offset(0, s * 0.1), width: s * 1.9, height: s * 0.7),
        Radius.circular(s * 0.35),
      ),
      p,
    );
  }

  void _sun(Canvas c, Offset o, double r, Color col, double a) {
    final ray = Paint()
      ..color = col.withValues(alpha: a * 0.6)
      ..strokeWidth = r * 0.18
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final ang = i * 2 * pi / 12 + t.value * 2 * pi;
      final d = Offset(cos(ang), sin(ang));
      c.drawLine(o + d * (r * 1.35), o + d * (r * 1.75), ray);
    }
    c.drawCircle(o, r, Paint()..color = col.withValues(alpha: a));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final u = min(w * 0.5, h * 0.62);
    const sunCol = Color(0xFFFFC94D);

    // Langit
    if (level == 0) {
      _sun(canvas, Offset(w * 0.28, h * 0.22), u * 0.2, sunCol, 1.0);
      _cloud(canvas, Offset(w * 0.68, h * 0.18), u * 0.22,
          Colors.white.withValues(alpha: 0.9));
    } else if (level == 1) {
      _sun(canvas, Offset(w * 0.22, h * 0.20), u * 0.14, sunCol, 1.0);
      _cloud(canvas, Offset(w * 0.62, h * 0.20), u * 0.20,
          Colors.white.withValues(alpha: 0.85));
      _cloud(canvas, Offset(w * 0.86, h * 0.32), u * 0.12,
          Colors.white.withValues(alpha: 0.7));
    } else {
      _sun(canvas, Offset(w * 0.25, h * 0.22), u * 0.13, accent, 0.5);
      _cloud(canvas, Offset(w * 0.52, h * 0.16), u * 0.30,
          const Color(0xFF7C8794).withValues(alpha: 0.75));
      _cloud(canvas, Offset(w * 0.82, h * 0.28), u * 0.24,
          const Color(0xFF66707C).withValues(alpha: 0.7));
    }

    // Laut
    const seaCols = [Color(0xFF9AD8F0), Color(0xFF6BBCE0), Color(0xFF7A93A5)];
    canvas.drawRect(
      Rect.fromLTRB(0, h * 0.50, w, h * 0.74),
      Paint()..color = seaCols[level],
    );
    final wave = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 3; i++) {
      final path = Path();
      final y0 = h * (0.54 + 0.045 * i);
      for (double x = 0; x <= w; x += 12) {
        final y = y0 + 4 * sin(x * 0.02 + 2 * pi * t.value * (6 + 2 * i));
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(path, wave);
    }

    // Pantai
    final sand = Path()
      ..moveTo(0, h * 0.68)
      ..quadraticBezierTo(w * 0.5, h * 0.60, w, h * 0.69)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      sand,
      Paint()
        ..color =
        level == 2 ? const Color(0xFFD9C093) : const Color(0xFFF2DFB4),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.68)
        ..quadraticBezierTo(w * 0.5, h * 0.60, w, h * 0.69),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    // Bara (hanya level 2)
    if (level == 2) {
      final e = Paint();
      for (int i = 0; i < 12; i++) {
        final yy = (i * 0.37 + t.value * (2 + i % 3)) % 1.0;
        final pos = Offset(
          (i * 0.083 + 0.04) * w + sin(2 * pi * (t.value * 3 + i)) * 8,
          h * 0.8 * (1 - yy) + h * 0.1,
        );
        e.color = accent.withValues(alpha: (1 - yy) * 0.6);
        canvas.drawCircle(pos, 2.5, e);
      }
    }

    // Kapal kertas
    final sc = u * 0.5;
    canvas.save();
    canvas.translate(w * 0.56, h * 0.76);
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(0, sc * 0.55), width: sc * 2.0, height: sc * 0.22),
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );
    canvas.rotate(level == 2 ? -0.16 : (level == 1 ? 0.0 : 0.03));
    canvas.scale(sc);

    final paper =
    level == 2 ? const Color(0xFFEFE6D0) : const Color(0xFFF8FBFD);
    final paperShade =
    level == 2 ? const Color(0xFFD9CDB0) : const Color(0xFFE2EBF1);
    final fill = Paint();
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.025
      ..strokeJoin = StrokeJoin.round
      ..color = accent.withValues(alpha: 0.55);

    final sailL = Path()
      ..moveTo(-0.9, 0)
      ..lineTo(0, -1.15)
      ..lineTo(0, 0)
      ..close();
    final sailR = level == 2
        ? (Path()
      ..moveTo(0, -1.15)
      ..lineTo(0.25, -0.8)
      ..lineTo(0.35, -0.95)
      ..lineTo(0.55, -0.5)
      ..lineTo(0.7, -0.6)
      ..lineTo(0.9, 0)
      ..lineTo(0, 0)
      ..close())
        : (Path()
      ..moveTo(0, -1.15)
      ..lineTo(0.9, 0)
      ..lineTo(0, 0)
      ..close());
    final hull = level == 2
        ? (Path()
      ..moveTo(-1, 0)
      ..lineTo(1, 0)
      ..lineTo(0.66, 0.5)
      ..lineTo(0.4, 0.42)
      ..lineTo(0.2, 0.52)
      ..lineTo(-0.66, 0.5)
      ..close())
        : (Path()
      ..moveTo(-1, 0)
      ..lineTo(1, 0)
      ..lineTo(0.66, 0.5)
      ..lineTo(-0.66, 0.5)
      ..close());

    fill.color = paper;
    canvas.drawPath(sailL, fill);
    fill.color = paperShade;
    canvas.drawPath(sailR, fill);
    fill.color = paper;
    canvas.drawPath(hull, fill);
    canvas.drawPath(sailL, edge);
    canvas.drawPath(sailR, edge);
    canvas.drawPath(hull, edge);

    if (level == 1) {
      // garis warna di lambung, lipatan layar, dan bendera
      fill.color = accent.withValues(alpha: 0.85);
      canvas.drawPath(
        Path()
          ..moveTo(-0.94, 0.12)
          ..lineTo(0.94, 0.12)
          ..lineTo(0.86, 0.26)
          ..lineTo(-0.86, 0.26)
          ..close(),
        fill,
      );
      final fold = Paint()
        ..color = accent.withValues(alpha: 0.35)
        ..strokeWidth = 0.02;
      canvas.drawLine(const Offset(0, -1.15), const Offset(-0.45, 0), fold);
      canvas.drawLine(const Offset(0, -1.15), const Offset(0.45, 0), fold);
      canvas.drawLine(
        const Offset(0, -1.15),
        const Offset(0, -1.4),
        Paint()
          ..color = _C.ink
          ..strokeWidth = 0.03,
      );
      fill.color = _C.amber;
      canvas.drawPath(
        Path()
          ..moveTo(0, -1.4)
          ..lineTo(0.28, -1.32)
          ..lineTo(0, -1.24)
          ..close(),
        fill,
      );
    }

    if (level == 2) {
      final crease = Paint()
        ..color = _C.ink.withValues(alpha: 0.3)
        ..strokeWidth = 0.02
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(0, -1.15), const Offset(-0.5, 0), crease);
      canvas.drawLine(
          const Offset(-0.6, 0.05), const Offset(-0.3, 0.4), crease);
      fill.color = const Color(0xFF8B7355).withValues(alpha: 0.35);
      canvas.drawOval(
          Rect.fromCenter(
              center: const Offset(0.35, 0.22), width: 0.5, height: 0.24),
          fill);
      fill.color = const Color(0xFF6B5A44).withValues(alpha: 0.6);
      canvas.drawCircle(const Offset(-0.35, -0.35), 0.09, fill);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BeachBoatPainter old) =>
      old.level != level || old.accent != accent;
}

/// Ilustrasi per doktrin (urutan indeks: 0 pelabuhan dagang, 1 buku & pena,
/// 2 menara siaran, 3 chip teknologi, 4 palu hakim & dokumen hukum).
class _DoctrineArtPainter extends CustomPainter {
  final int kind;
  final Color accent;
  final Animation<double> t;
  _DoctrineArtPainter(this.kind, this.accent, this.t) : super(repaint: t);

  static const List<List<Offset>> _traces = [
    [Offset(-22, -14), Offset(-34, -14), Offset(-34, -30), Offset(-46, -30)],
    [Offset(-22, 0), Offset(-48, 0)],
    [Offset(-22, 14), Offset(-34, 14), Offset(-34, 30), Offset(-44, 30)],
    [Offset(22, -14), Offset(34, -14), Offset(34, -32), Offset(46, -32)],
    [Offset(22, 0), Offset(48, 0)],
    [Offset(22, 14), Offset(36, 14), Offset(36, 28), Offset(46, 28)],
    [Offset(-8, -22), Offset(-8, -36), Offset(-20, -44)],
    [Offset(8, -22), Offset(8, -36), Offset(20, -44)],
    [Offset(-8, 22), Offset(-8, 36), Offset(-20, 44)],
    [Offset(8, 22), Offset(8, 36), Offset(20, 44)],
  ];

  Color get _deep => Color.lerp(accent, _C.ink, 0.35)!;

  Paint _fill(Color c) => Paint()..color = c;
  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _label(Canvas c, String s, Offset o, double size, Color col) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: size,
          height: 1.0,
          fontWeight: FontWeight.w900,
          color: col,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, o - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  Offset _along(List<Offset> p, double f) {
    double total = 0;
    for (int i = 0; i < p.length - 1; i++) {
      total += (p[i + 1] - p[i]).distance;
    }
    double d = f * total;
    for (int i = 0; i < p.length - 1; i++) {
      final seg = (p[i + 1] - p[i]).distance;
      if (d <= seg) {
        return Offset.lerp(p[i], p[i + 1], seg == 0 ? 0 : d / seg)!;
      }
      d -= seg;
    }
    return p.last;
  }

  Path get _haloPath =>
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 50));

  @override
  void paint(Canvas canvas, Size size) {
    final k = min(size.width * 0.9, size.height * 1.1) / 130;
    canvas.save();
    canvas.translate(size.width * 0.62, size.height * 0.5);
    canvas.scale(k);

    canvas.drawCircle(
        Offset.zero, 54, _fill(_tint(accent, 0.22).withValues(alpha: 0.6)));
    canvas.drawCircle(Offset.zero, 40, _fill(_whiteA(0.35)));

    switch (kind % 5) {
      case 0:
        _harbor(canvas);
      case 1:
        _book(canvas);
      case 2:
        _tower(canvas);
      case 3:
        _chip(canvas);
      default:
        _court(canvas);
    }
    canvas.restore();
  }

  // ── 0. Pelabuhan dagang: kapal layar + gelembung bahasa campuran ──────────
  void _bubble(Canvas c, Offset o, String s) {
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(center: o, width: 20, height: 17),
      const Radius.circular(6),
    );
    final tail = Path()
      ..moveTo(o.dx - 3, o.dy + 8)
      ..lineTo(o.dx - 6, o.dy + 13)
      ..lineTo(o.dx + 3, o.dy + 8)
      ..close();
    c.drawPath(tail, _fill(Colors.white));
    c.drawRRect(r, _fill(Colors.white));
    c.drawRRect(r, _stroke(accent.withValues(alpha: 0.6), 1.2));
    _label(c, s, o, 11, _deep);
  }

  void _harbor(Canvas c) {
    final tt = t.value;
    const sun = Color(0xFFFFC94D);
    const sunPos = Offset(-30, -32);
    c.drawCircle(sunPos, 9, _fill(sun));
    final sunRay = _stroke(sun.withValues(alpha: 0.6), 1.6);
    for (int i = 0; i < 10; i++) {
      final a = i * 2 * pi / 10 + tt * 2 * pi;
      final d = Offset(cos(a), sin(a));
      c.drawLine(sunPos + d * 12.5, sunPos + d * 16.5, sunRay);
    }

    c.save();
    c.clipPath(_haloPath);
    c.drawRect(const Rect.fromLTRB(-52, 14, 52, 52), _fill(_tint(accent, 0.55)));
    c.restore();

    // kapal
    final bob = sin(2 * pi * tt * 6) * 1.6;
    final tilt = sin(2 * pi * tt * 4) * 0.04;
    c.save();
    c.translate(0, 12 + bob);
    c.rotate(tilt);
    final hull = Path()
      ..moveTo(-32, 0)
      ..lineTo(32, 0)
      ..lineTo(23, 14)
      ..lineTo(-23, 14)
      ..close();
    c.drawPath(hull, _fill(_deep));
    c.drawRect(const Rect.fromLTRB(-30, 3, 30, 6), _fill(_C.amber));
    final sailL = Path()
      ..moveTo(0, -44)
      ..lineTo(0, -3)
      ..lineTo(-26, -3)
      ..close();
    final sailR = Path()
      ..moveTo(0, -40)
      ..lineTo(0, -3)
      ..lineTo(20, -3)
      ..close();
    c.drawPath(sailL, _fill(Colors.white));
    c.drawPath(sailR, _fill(_tint(accent, 0.35)));
    c.drawPath(sailL, _stroke(accent.withValues(alpha: 0.6), 1));
    c.drawPath(sailR, _stroke(accent.withValues(alpha: 0.6), 1));
    c.drawLine(const Offset(0, 0), const Offset(0, -46), _stroke(_C.ink, 2.2));
    c.drawPath(
      Path()
        ..moveTo(0, -46)
        ..lineTo(11, -43)
        ..lineTo(0, -40)
        ..close(),
      _fill(_C.amber),
    );
    for (int i = 0; i < 3; i++) {
      final r = Rect.fromLTWH(-26.0 + i * 10, -6 - (i == 1 ? 5 : 0), 8, i == 1 ? 11 : 6);
      c.drawRect(r, _fill(const Color(0xFFD9A25B)));
      c.drawRect(r, _stroke(const Color(0xFF8B6B4A), 0.9));
    }
    c.restore();

    // ombak depan
    c.save();
    c.clipPath(_haloPath);
    for (int i = 0; i < 3; i++) {
      final p = Path();
      final y0 = 24.0 + i * 8;
      for (double x = -52; x <= 52; x += 4) {
        final y = y0 + 1.6 * sin(x * 0.18 + 2 * pi * tt * (5 + i));
        x == -52 ? p.moveTo(x, y) : p.lineTo(x, y);
      }
      c.drawPath(p, _stroke(Colors.white.withValues(alpha: 0.7), 1.6));
    }
    c.restore();

    // gelembung bahasa
    const bubbles = [
      ('A', Offset(-40, -6), 0.0),
      ('字', Offset(38, -26), 0.33),
      ('ب', Offset(-18, -52), 0.66),
    ];
    for (final (s, pos, ph) in bubbles) {
      final fl = sin(2 * pi * (tt * 5 + ph)) * 2.5;
      _bubble(c, pos + Offset(0, fl), s);
    }
  }

  // ── 1. Buku terbuka + pena bulu + huruf melayang ──────────────────────────
  Path _page(double s) => Path()
    ..moveTo(0, -16)
    ..quadraticBezierTo(s * 18, -26, s * 38, -22)
    ..lineTo(s * 38, 14)
    ..quadraticBezierTo(s * 18, 10, 0, 20)
    ..close();

  void _book(Canvas c) {
    final tt = t.value;
    c.drawOval(
      Rect.fromCenter(center: const Offset(0, 32), width: 96, height: 10),
      _fill(Colors.black.withValues(alpha: 0.12)),
    );

    c.save();
    c.translate(0, 3);
    c.scale(1.1, 1.12);
    c.drawPath(_page(-1), _fill(_deep));
    c.drawPath(_page(1), _fill(_deep));
    c.restore();

    c.drawPath(_page(-1), _fill(Colors.white));
    c.drawPath(_page(1), _fill(const Color(0xFFF3F7FA)));
    c.drawPath(_page(-1), _stroke(accent.withValues(alpha: 0.5), 1));
    c.drawPath(_page(1), _stroke(accent.withValues(alpha: 0.5), 1));
    c.drawLine(const Offset(0, -16), const Offset(0, 20),
        _stroke(accent.withValues(alpha: 0.5), 1.4));

    final ln = _stroke(accent.withValues(alpha: 0.35), 1.3);
    for (final s in const [-1.0, 1.0]) {
      for (int i = 0; i < 5; i++) {
        final y = -12 + i * 6.2;
        c.drawLine(
          Offset(s * 33, y - 2.5),
          Offset(s * (i == 4 ? 16 : 6), y + 1.5),
          ln,
        );
      }
    }
    c.drawPath(
      Path()
        ..moveTo(-2.5, 19)
        ..lineTo(2.5, 19)
        ..lineTo(2.5, 36)
        ..lineTo(0, 32)
        ..lineTo(-2.5, 36)
        ..close(),
      _fill(_C.amber),
    );

    // pena bulu
    c.save();
    c.translate(32, 24);
    c.rotate(0.6);
    final feather = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-12, -22, -3, -46)
      ..quadraticBezierTo(12, -24, 0, 0)
      ..close();
    c.drawPath(feather, _fill(Colors.white));
    c.drawPath(feather, _stroke(accent.withValues(alpha: 0.7), 1.2));
    final barb = _stroke(accent.withValues(alpha: 0.35), 1);
    for (int i = 0; i < 3; i++) {
      final y = -10.0 - i * 10;
      c.drawLine(Offset(-1.5, y), Offset(-7 + i * 1.5, y - 5), barb);
      c.drawLine(Offset(-1.5, y), Offset(5 - i * 1.5, y - 5), barb);
    }
    c.drawLine(const Offset(0, 2), const Offset(-3, -44), _stroke(_C.amber, 1.6));
    c.drawPath(
      Path()
        ..moveTo(-1.5, 2)
        ..lineTo(1.5, 2)
        ..lineTo(0, 8)
        ..close(),
      _fill(_C.ink),
    );
    c.restore();

    // huruf melayang
    const letters = ['A', 'あ', 'Ж', 'ب'];
    for (int i = 0; i < 4; i++) {
      final ph = (tt * 3 + i / 4) % 1.0;
      final pos = Offset(-26.0 + i * 16 + sin(2 * pi * (tt * 3 + i)) * 3,
          -12 - 38 * ph);
      _label(c, letters[i], pos, 13, accent.withValues(alpha: sin(pi * ph) * 0.85));
    }
  }

  // ── 2. Menara siaran dengan gelombang sinyal ──────────────────────────────
  double _hx(double y) => 12 * (y + 20) / 56;

  void _house(Canvas c, double x, double y, double w, double h) {
    c.drawRect(Rect.fromLTWH(x, y, w, h), _fill(Colors.white));
    c.drawPath(
      Path()
        ..moveTo(x - 2, y)
        ..lineTo(x + w / 2, y - 7)
        ..lineTo(x + w + 2, y)
        ..close(),
      _fill(_deep),
    );
    c.drawRect(Rect.fromLTWH(x + w / 2 - 1.5, y + h - 5, 3, 5),
        _fill(accent.withValues(alpha: 0.6)));
  }

  void _tower(Canvas c) {
    final tt = t.value;
    c.save();
    c.clipPath(_haloPath);
    c.drawOval(
      Rect.fromCenter(center: const Offset(0, 46), width: 130, height: 38),
      _fill(_tint(accent, 0.5)),
    );
    c.restore();
    _house(c, -42, 28, 12, 10);
    _house(c, 30, 26, 14, 12);

    final leg = _stroke(_deep, 2.6);
    c.drawLine(Offset(-_hx(36), 36), const Offset(0, -20), leg);
    c.drawLine(Offset(_hx(36), 36), const Offset(0, -20), leg);
    const ys = [-20.0, -6.0, 8.0, 22.0, 36.0];
    final brace = _stroke(_deep.withValues(alpha: 0.8), 1.4);
    for (int i = 1; i < ys.length; i++) {
      c.drawLine(Offset(-_hx(ys[i]), ys[i]), Offset(_hx(ys[i]), ys[i]), brace);
      if (i < ys.length - 1) {
        final a = i.isEven ? -1.0 : 1.0;
        c.drawLine(Offset(a * _hx(ys[i]), ys[i]),
            Offset(-a * _hx(ys[i + 1]), ys[i + 1]), brace);
      }
    }
    c.drawCircle(const Offset(0, -24), 4, _fill(_C.amber));

    c.save();
    c.clipPath(Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: 54)));
    for (int k = 0; k < 3; k++) {
      final ph = (tt * 4 + k / 3) % 1.0;
      c.drawCircle(const Offset(0, -24), 8 + 42 * ph,
          _stroke(accent.withValues(alpha: (1 - ph) * 0.75), 2.2));
    }
    c.restore();

    // lencana ON AIR
    final pulse = 0.55 + 0.45 * sin(2 * pi * tt * 6);
    final badge = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(30, -40), width: 34, height: 13),
      const Radius.circular(6),
    );
    c.drawRRect(badge, _fill(_deep));
    c.drawCircle(const Offset(20.5, -40), 2.2,
        _fill(const Color(0xFFFF6B5A).withValues(alpha: pulse)));
    _label(c, 'ON AIR', const Offset(33, -40), 6.5, Colors.white);
  }

  // ── 3. Chip teknologi dengan jalur sirkuit berdenyut ─────────────────────
  void _chip(Canvas c) {
    final tt = t.value;
    c.drawCircle(Offset.zero, 36 + 3 * sin(2 * pi * tt * 3),
        _fill(accent.withValues(alpha: 0.16)));

    final line = _stroke(accent.withValues(alpha: 0.5), 1.7);
    for (final tr in _traces) {
      final p = Path()..moveTo(tr.first.dx, tr.first.dy);
      for (final o in tr.skip(1)) {
        p.lineTo(o.dx, o.dy);
      }
      c.drawPath(p, line);
      c.drawCircle(tr.last, 2.6, _fill(Colors.white));
      c.drawCircle(tr.last, 2.6, _stroke(accent, 1.2));
    }
    for (int i = 0; i < _traces.length; i++) {
      final ph = (tt * 3 + i * 0.13) % 1.0;
      c.drawCircle(_along(_traces[i], ph), 2.2, _fill(_C.amber));
    }

    final body = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-22, -22, 22, 22),
      const Radius.circular(6),
    );
    c.drawRRect(body, _fill(_deep));
    c.drawRRect(body, _stroke(_whiteA(0.85), 1.6));
    final die = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-14, -14, 14, 14),
      const Radius.circular(4),
    );
    c.drawRRect(die, _fill(accent));
    _label(c, 'AI', Offset.zero, 13, Colors.white);
    c.drawCircle(const Offset(-18, -18), 1.5, _fill(Colors.white));
  }

  // ── 4. Dokumen hukum + palu hakim ─────────────────────────────────────────
  void _court(Canvas c) {
    final tt = t.value;

    c.save();
    c.translate(-14, -4);
    c.rotate(-0.12);
    final doc = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-24, -34, 24, 30),
      const Radius.circular(4),
    );
    c.drawRRect(doc, _fill(Colors.white));
    c.drawRRect(doc, _stroke(accent.withValues(alpha: 0.5), 1.2));
    _label(c, '§', const Offset(0, -24), 18, accent);
    final ln = _stroke(accent.withValues(alpha: 0.35), 1.3);
    for (int i = 0; i < 5; i++) {
      c.drawLine(Offset(-16, -12 + i * 7.0),
          Offset(i == 4 ? 4 : 16, -12 + i * 7.0), ln);
    }
    c.drawPath(
      Path()
        ..moveTo(10, 26)
        ..lineTo(6, 38)
        ..lineTo(11, 35)
        ..lineTo(14, 39)
        ..lineTo(15, 26)
        ..close(),
      _fill(_deep),
    );
    c.drawCircle(const Offset(12, 22), 8, _fill(_C.amber));
    c.drawCircle(const Offset(12, 22), 5, _stroke(_whiteA(0.8), 1.2));
    c.restore();

    // alas palu
    final slab = RRect.fromRectAndRadius(
      const Rect.fromLTRB(4, 12, 56, 20),
      const Radius.circular(3),
    );
    final base = RRect.fromRectAndRadius(
      const Rect.fromLTRB(8, 20, 52, 31),
      const Radius.circular(3),
    );
    c.drawRRect(base, _fill(_deep));
    c.drawRRect(slab, _fill(_tint(accent, 0.55)));
    c.drawRRect(slab, _stroke(_deep, 1.2));

    // palu
    final lift = sin(2 * pi * tt * 3).abs();
    c.save();
    c.translate(30, 4 - 10 * lift);
    c.rotate(-0.55 + 0.25 * lift);
    final handle = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-3, 4, 3, 50),
      const Radius.circular(3),
    );
    c.drawRRect(handle, _fill(const Color(0xFFB07A3E)));
    final head = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-19, -8, 19, 8),
      const Radius.circular(4),
    );
    c.drawRRect(head, _fill(_C.amber));
    c.drawRRect(head, _stroke(const Color(0xFF8B6B4A), 1.2));
    c.drawRect(const Rect.fromLTRB(-13, -8, -10, 8),
        _fill(const Color(0xFF8B6B4A)));
    c.drawRect(const Rect.fromLTRB(10, -8, 13, 8),
        _fill(const Color(0xFF8B6B4A)));
    c.restore();

    if (lift < 0.18) {
      final f = (0.18 - lift) / 0.18;
      c.drawCircle(const Offset(30, 12), 6 + (1 - f) * 18,
          _stroke(accent.withValues(alpha: f * 0.7), 2));
    }
  }

  @override
  bool shouldRepaint(covariant _DoctrineArtPainter old) =>
      old.kind != kind || old.accent != accent;
}

String _scriptParagraph(List<String> g) {
  if (identical(g, _gHan)) {
    return '語言是連結人心的橋樑。每一個文字都承載著悠久的歷史，也記錄著一個文明的記憶。';
  }
  if (identical(g, _gKana)) {
    return 'ことばは人と人をつなぐ橋です。ひとつひとつの文字には、長い歴史と記憶がこめられています。';
  }
  if (identical(g, _gHangul)) {
    return '말은 사람과 사람을 잇는 다리입니다. 글자 하나하나에는 오랜 역사와 기억이 담겨 있습니다.';
  }
  if (identical(g, _gArab)) {
    return 'اللغة جسر يربط بين الشعوب، وكل حرف يحمل ذاكرة حضارة عريقة.';
  }
  if (identical(g, _gDeva)) {
    return 'भाषा लोगों को जोड़ने वाला पुल है। हर अक्षर अपने भीतर सदियों का इतिहास और स्मृति समेटे हुए है।';
  }
  if (identical(g, _gCyr)) {
    return 'Язык — это мост между народами. Каждая буква хранит историю и память целой эпохи.';
  }
  if (identical(g, _gGreek)) {
    return 'Η γλώσσα είναι γέφυρα ανάμεσα στους λαούς. Κάθε γράμμα κρατά τη μνήμη μιας εποχής.';
  }
  return 'Bahasa adalah jembatan antarbangsa. Setiap huruf membawa sejarah dan ingatan sebuah peradaban.';
}

/// Kartu "halaman naskah" berisi contoh paragraf dalam aksara terpilih,
/// dengan glif raksasa memudar di belakangnya.
class _ScriptSample extends StatelessWidget {
  final List<String> glyphs;
  final Color accent;
  const _ScriptSample({required this.glyphs, required this.accent});

  Widget _bar(double f, double alpha) => FractionallySizedBox(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: f,
    child: Container(
      height: 7,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: alpha),
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final rtl = identical(glyphs, _gArab);
    return SizedBox(
      width: 440,
      height: 340,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -10,
            top: -20,
            child: Opacity(
              opacity: 0.4,
              child: _GiantGlyph(text: glyphs.first, accent: accent),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Transform.rotate(
              angle: 0.04,
              child: Container(
                width: 320,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: accent.withValues(alpha: 0.45), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: _inkA(0.14),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Directionality(
                  textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              glyphs.first,
                              style: const TextStyle(
                                fontSize: 30,
                                height: 1.0,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _bar(0.9, 0.35),
                                const SizedBox(height: 10),
                                _bar(0.55, 0.2),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _scriptParagraph(glyphs),
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          fontWeight: FontWeight.w600,
                          color: _C.ink,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _bar(1.0, 0.16),
                      const SizedBox(height: 8),
                      _bar(0.8, 0.16),
                      const SizedBox(height: 8),
                      _bar(0.5, 0.16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TEKS INFORMASI (ensiklopedia singkat) UNTUK TAHAP 3-6
// ─────────────────────────────────────────────────────────────────────────────

/// Urutan indeks mengikuti LanguageDoctrine.values:
/// 0 pidgin dagang, 1 kesusastraan, 2 siaran massal, 3 teknologi, 4 hukum.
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

class _FlatBackdrop extends StatelessWidget {
  final Color accent;
  final List<String> glyphs;
  final bool bright;
  const _FlatBackdrop({
    required this.accent,
    required this.glyphs,
    this.bright = false,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: accent),
      duration: const Duration(milliseconds: 350),
      builder: (context, col, _) {
        final a = col ?? accent;
        final pattern = RepaintBoundary(
          child: SizedBox.expand(
            child: CustomPaint(painter: _GlyphPatternPainter(accent, glyphs)),
          ),
        );
        if (!bright) {
          return ColoredBox(color: Color.lerp(_C.bg, a, 0.09)!, child: pattern);
        }
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_tint(a, 0.05), _tint(a, 0.16), _tint(a, 0.36)],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: pattern,
        );
      },
    );
  }
}

class _VDots extends StatelessWidget {
  final int count;
  final int index;
  final Color accent;
  final bool arrows;
  final ValueChanged<int> onTap;
  const _VDots({
    required this.count,
    required this.index,
    required this.accent,
    required this.arrows,
    required this.onTap,
  });

  Widget _mini(IconData icon, VoidCallback? cb) => AnimatedOpacity(
    opacity: cb == null ? 0.3 : 1,
    duration: const Duration(milliseconds: 200),
    child: Material(
      color: Colors.white,
      shape: CircleBorder(side: BorderSide(color: _inkA(0.14), width: 2)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: cb,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, size: 20, color: _C.ink),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (arrows) ...[
          _mini(Icons.keyboard_arrow_up_rounded,
              index > 0 ? () => onTap(index - 1) : null),
          const SizedBox(height: 6),
        ],
        for (int i = 0; i < count; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onTap(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                width: 8,
                height: i == index ? 26 : 8,
                decoration: BoxDecoration(
                  color: i == index ? accent : _inkA(0.18),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        if (arrows) ...[
          const SizedBox(height: 6),
          _mini(Icons.keyboard_arrow_down_rounded,
              index < count - 1 ? () => onTap(index + 1) : null),
        ],
      ],
    );
  }
}

class _CarouselStep extends StatefulWidget {
  final Animation<double> anim;
  final int step;
  final String stepLabel;
  final String title;
  final int count;
  final int selected;
  final Color Function(int) accentOf;
  final List<String> Function(int)? glyphsOf;
  final Widget Function(
      BuildContext context, int index, bool selected, Animation<double> anim)
  cardBuilder;
  final ValueChanged<int> onSelected;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final String nextLabel;
  final bool isFinal;
  final Widget? topTrailing;

  const _CarouselStep({
    super.key,
    required this.anim,
    required this.step,
    required this.stepLabel,
    required this.title,
    required this.count,
    required this.selected,
    required this.accentOf,
    required this.cardBuilder,
    required this.onSelected,
    required this.onBack,
    required this.onNext,
    required this.nextLabel,
    this.glyphsOf,
    this.isFinal = false,
    this.topTrailing,
  });

  @override
  State<_CarouselStep> createState() => _CarouselStepState();
}

class _CarouselStepState extends State<_CarouselStep> {
  late int _index = widget.selected.clamp(0, widget.count - 1);
  late final PageController _pc = PageController(initialPage: _index);

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _go(int i) {
    if (i < 0 || i >= widget.count) return;
    _pc.animateToPage(i,
        duration: const Duration(milliseconds: 460),
        curve: Curves.easeInOutCubic);
  }

  Widget _page(int i) {
    return AnimatedBuilder(
      animation: _pc,
      builder: (context, _) {
        final d = _pageDelta(_pc, i, _index);
        final ad = d.abs().clamp(0.0, 1.0);
        return Opacity(
          opacity: (1 - ad * 1.2).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, -d * 50),
            child: Transform.scale(
              scale: 1 - 0.05 * ad,
              child: widget.cardBuilder(
                context,
                i,
                i == _index,
                i == _index
                    ? widget.anim
                    : const AlwaysStoppedAnimation<double>(0.0),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.count;
    final accent = widget.accentOf(_index);
    final glyphs = widget.glyphsOf?.call(_index) ?? _Glyphs.chars;

    return Focus(
      autofocus: true,
      onKeyEvent: (_, e) =>
          _arrowKeys(e, () => _go(_index - 1), () => _go(_index + 1)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _FlatBackdrop(accent: accent, glyphs: glyphs, bright: true),
          SafeArea(
            child: Column(
              children: [
                _TopBar(
                  step: widget.step,
                  stepLabel: widget.stepLabel,
                  title: widget.title,
                  onBack: widget.onBack,
                  accent: accent,
                  trailing: widget.topTrailing,
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) => Stack(
                      fit: StackFit.expand,
                      children: [
                        ScrollConfiguration(
                          behavior: const _DragAnywhere(),
                          child: PageView.builder(
                            scrollDirection: Axis.vertical,
                            controller: _pc,
                            itemCount: n,
                            onPageChanged: (i) {
                              setState(() => _index = i);
                              widget.onSelected(i);
                            },
                            itemBuilder: (_, i) => _page(i),
                          ),
                        ),
                        Positioned(
                          right: 4,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _VDots(
                                count: n,
                                index: _index,
                                accent: accent,
                                arrows: c.maxHeight >= 420,
                                onTap: _go,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _BottomBar(
                  onNext: widget.onNext,
                  nextLabel: widget.nextLabel,
                  isFinal: widget.isFinal,
                  accent: accent,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuScreen extends StatelessWidget {
  final Animation<double> anim;
  final String? savedName;
  final VoidCallback onStart;
  final VoidCallback onResume;
  final VoidCallback onGuide;

  const _MenuScreen({
    super.key,
    required this.anim,
    required this.savedName,
    required this.onStart,
    required this.onResume,
    required this.onGuide,
  });

  Widget _title(bool wide) {
    final size = wide ? 60.0 : 36.0;
    Widget line(String s, Color c) => Text(
      s,
      style: TextStyle(
        fontSize: size,
        height: 1.0,
        fontWeight: FontWeight.w900,
        letterSpacing: wide ? 6 : 3,
        color: c,
      ),
    );
    return Column(
      crossAxisAlignment:
      wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        line('LINGUISTIC', _C.ink),
        const SizedBox(height: 2),
        line('HEGEMONY', _C.primary),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const _FlatBackdrop(accent: _C.primary, glyphs: _Glyphs.chars),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 760;
              final btnW = wide ? 330.0 : 280.0;
              final left = FittedBox(
                fit: BoxFit.scaleDown,
                alignment: wide ? Alignment.centerLeft : Alignment.center,
                child: Column(
                  crossAxisAlignment:
                  wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _title(wide),
                    const SizedBox(height: 18),
                    Container(
                      width: 96,
                      height: 5,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: _C.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'A  Ω  Ж  あ  字  한  ب  अ  1.2',
                      style: TextStyle(
                        fontSize: 20,
                        letterSpacing: 4,
                        color: _C.primary.withValues(alpha: 0.55),
                      ),
                    ),
                    SizedBox(height: wide ? 40 : 32),
                    if (savedName != null) ...[
                      _FlatButton(
                        width: btnW,
                        height: 50,
                        icon: Icons.restore_rounded,
                        label: 'LANJUTKAN ($savedName)',
                        fontSize: 12,
                        color: _C.amber,
                        foreground: _C.ink,
                        onTap: onResume,
                      ),
                      const SizedBox(height: 14),
                    ],
                    _FlatButton(
                      width: btnW,
                      height: 58,
                      icon: Icons.play_arrow_rounded,
                      label: 'MULAI KAMPANYE',
                      fontSize: 15,
                      color: _C.green,
                      onTap: onStart,
                    ),
                    const SizedBox(height: 14),
                    _FlatButton(
                      width: btnW,
                      height: 46,
                      icon: Icons.info_outline_rounded,
                      label: 'PANDUAN & ENSIKLOPEDIA',
                      fontSize: 12,
                      foreground: _C.ink,
                      onTap: onGuide,
                    ),
                    const SizedBox(height: 14),
                    _MoreGamesButton(width: btnW),
                  ],
                ),
              );

              final globe = ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const RepaintBoundary(
                        child: CustomPaint(painter: _GlobeBasePainter()),
                      ),
                      RepaintBoundary(
                        child: CustomPaint(painter: _GlobeLivePainter(anim)),
                      ),
                    ],
                  ),
                ),
              );

              if (wide) {
                return Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 56, vertical: 28),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Align(
                            alignment: Alignment.centerLeft, child: left),
                      ),
                      const SizedBox(width: 24),
                      Expanded(flex: 4, child: Center(child: globe)),
                    ],
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(32, 20, 32, 28),
                child: Column(
                  children: [
                    Expanded(flex: 4, child: Center(child: globe)),
                    const SizedBox(height: 16),
                    Expanded(flex: 6, child: Center(child: left)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Gim lain buatan kami, ditampilkan di tombol "More Games".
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
  url: 'https://biarembun.vercel.app',
  color: _C.amber,
  ),
];

Future<void> _openExternal(BuildContext context, String url) async {
  var ok = false;
  try {
    ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {}
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tidak bisa membuka $url')),
    );
  }
}

/// Tombol "More Games" di bawah tombol panduan. Tanpa ikon: hanya lencana
/// angka jumlah gim lain + teks. Ketika diketuk muncul pop up daftar gim.
class _MoreGamesButton extends StatefulWidget {
  final double width;
  const _MoreGamesButton({required this.width});

  @override
  State<_MoreGamesButton> createState() => _MoreGamesButtonState();
}

class _MoreGamesButtonState extends State<_MoreGamesButton> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: () => _showMoreGames(context),
        child: AnimatedScale(
          scale: _down ? 0.97 : (_hover ? 1.02 : 1.0),
          duration: const Duration(milliseconds: 120),
          child: Container(
            width: widget.width,
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _inkA(0.16), width: 2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(9),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_C.amber, Color(0xFFD98F1E)],
                    ),
                  ),
                  child: Text(
                    '${_otherGames.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Flexible(
                  child: Text(
                    'PERMAINAN LAINNYA',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.9,
                      color: _C.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _showMoreGames(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: _inkA(0.10), width: 2),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 14, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'PERMAINAN LAINNYA DARI KAMI',
                      style: TextStyle(
                        color: _C.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: Icon(Icons.close_rounded,
                        color: _inkA(0.55), size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (var i = 0; i < _otherGames.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _MoreGameRow(index: i + 1, game: _otherGames[i]),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _MoreGameRow extends StatelessWidget {
  final int index;
  final ({String name, String tagline, String url, Color color}) game;
  const _MoreGameRow({required this.index, required this.game});

  @override
  Widget build(BuildContext context) {
    final c = game.color;
    return Material(
      color: _tint(c, 0.10),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openExternal(context, game.url),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.withValues(alpha: 0.35), width: 2),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: c,
                ),
                child: Text(
                  index.toString().padLeft(2, '0'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.name,
                      style: const TextStyle(
                        color: _C.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      game.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _C.inkSoft,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: _inkA(0.45)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Glyphs {
  const _Glyphs._();
  static const List<String> chars = [
    'A', 'Ω', 'Ж', 'ß', 'ñ', 'ç', 'あ', '字', '한', 'ب', 'अ', 'Ø', 'ł', 'ж',
  ];

  static const int _buckets = 6;
  static const double _maxAlpha = 0.25;
  static final Map<(String, int, int), TextPainter> _cache = {};

  static TextPainter _get(String ch, Color color, int bucket) {
    final key = (ch, color.toARGB32(), bucket);
    final hit = _cache[key];
    if (hit != null) return hit;
    if (_cache.length > 400) {
      for (final tp in _cache.values) {
        tp.dispose();
      }
      _cache.clear();
    }
    final tp = TextPainter(
      text: TextSpan(
        text: ch,
        style: TextStyle(
          fontSize: 44,
          fontWeight: FontWeight.w700,
          color: color.withValues(alpha: bucket / _buckets * _maxAlpha),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    return _cache[key] = tp;
  }

  static void draw(Canvas c, String ch, Offset pos, double scale, double rot,
      double alpha, Color color) {
    final b = (alpha / _maxAlpha * _buckets).round().clamp(0, _buckets);
    if (b == 0) return;
    final tp = _get(ch, color, b);
    c.save();
    c.translate(pos.dx, pos.dy);
    c.rotate(rot);
    c.scale(scale);
    tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
    c.restore();
  }
}

class _GlyphPatternPainter extends CustomPainter {
  final Color color;
  final List<String> glyphs;
  const _GlyphPatternPainter(this.color, this.glyphs);

  @override
  void paint(Canvas canvas, Size size) {
    if (glyphs.isEmpty) return;
    const cell = 120.0;
    final cols = (size.width / cell).ceil() + 1;
    final rows = (size.height / cell).ceil() + 1;
    final r = Random(9);
    int k = 0;
    for (int y = 0; y < rows; y++) {
      for (int x = 0; x < cols; x++) {
        final jx = (r.nextDouble() - 0.5) * 50;
        final jy = (r.nextDouble() - 0.5) * 50;
        final s = 0.8 + r.nextDouble() * 0.9;
        final rot = (r.nextDouble() - 0.5) * 0.6;
        if ((x + y) % 2 == 0) {
          k++;
          continue;
        }
        _Glyphs.draw(
          canvas,
          glyphs[k % glyphs.length],
          Offset(x * cell + cell / 2 + jx, y * cell + cell / 2 + jy),
          s,
          rot,
          0.09,
          color,
        );
        k++;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPatternPainter old) =>
      old.color != color || !identical(old.glyphs, glyphs);
}

class _GlobeBasePainter extends CustomPainter {
  const _GlobeBasePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = min(size.width, size.height) / 2 * 0.9;
    canvas.drawCircle(
        c, r * 1.12, Paint()..color = _C.primary.withValues(alpha: 0.10));
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF8CC6E6));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = _C.primaryDeep.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _GlobeBasePainter old) => false;
}

class _GlobeLivePainter extends CustomPainter {
  final Animation<double> t;
  _GlobeLivePainter(this.t) : super(repaint: t);

  static final List<(double, double, double)> _pts = [
    for (final c in initialCountries)
      (
      sin((c.labelCoord[0] as num).toDouble() * pi / 180),
      cos((c.labelCoord[0] as num).toDouble() * pi / 180),
      (c.labelCoord[1] as num).toDouble() * pi / 180,
      ),
  ];
  static final List<(double, double)> _lat10 = [
    for (int d = -90; d <= 90; d += 10) (sin(d * pi / 180), cos(d * pi / 180)),
  ];

  static const double _tilt = 0.38;
  static final double _cosT = cos(_tilt);
  static final double _sinT = sin(_tilt);

  static (double, double, double) _proj(
      double sinLat, double cosLat, double lon, double rot) {
    final l = lon + rot;
    final x0 = cosLat * sin(l);
    final z0 = cosLat * cos(l);
    final y = sinLat * _cosT - z0 * _sinT;
    final z = sinLat * _sinT + z0 * _cosT;
    return (x0, y, z);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = min(size.width, size.height) / 2 * 0.9;
    final rot = t.value * 2 * pi;

    final path = Path();
    for (int k = 0; k < 12; k++) {
      final lon = k * pi / 6;
      bool vis = false;
      for (final (sl, cl) in _lat10) {
        final (x, y, z) = _proj(sl, cl, lon, rot);
        if (z > 0) {
          final ox = c.dx + r * x, oy = c.dy - r * y;
          vis ? path.lineTo(ox, oy) : path.moveTo(ox, oy);
          vis = true;
        } else {
          vis = false;
        }
      }
    }
    for (final latDeg in const [-60, -30, 0, 30, 60]) {
      final sl = sin(latDeg * pi / 180), cl = cos(latDeg * pi / 180);
      bool vis = false;
      for (int d = 0; d <= 360; d += 10) {
        final (x, y, z) = _proj(sl, cl, d * pi / 180, rot);
        if (z > 0) {
          final ox = c.dx + r * x, oy = c.dy - r * y;
          vis ? path.lineTo(ox, oy) : path.moveTo(ox, oy);
          vis = true;
        } else {
          vis = false;
        }
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = _whiteA(0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final ring = Paint();
    final core = Paint();
    for (final (sl, cl, lon) in _pts) {
      final (x, y, z) = _proj(sl, cl, lon, rot);
      if (z <= 0.04) continue;
      final o = Offset(c.dx + r * x, c.dy - r * y);
      ring.color = Colors.white.withValues(alpha: 0.9 * z);
      canvas.drawCircle(o, 3.6 * (0.5 + z), ring);
      core.color = _C.amber.withValues(alpha: 0.5 + 0.5 * z);
      canvas.drawCircle(o, 2.2 * (0.5 + z), core);
    }
  }

  @override
  bool shouldRepaint(covariant _GlobeLivePainter old) => false;
}

class _ScriptArtPainter extends CustomPainter {
  final List<String> chars;
  final Color color;
  final Animation<double> t;
  _ScriptArtPainter(this.chars, this.color, this.t) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    if (chars.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final bob = sin(2 * pi * t.value * 2) * 5;
    final s = (size.height / 44 * 0.95).clamp(1.5, 9.0).toDouble();
    _Glyphs.draw(canvas, chars[1 % chars.length],
        Offset(-size.width * 0.02, size.height * 0.30 + bob), s, -0.15, 0.25, color);
    _Glyphs.draw(canvas, chars[2 % chars.length],
        Offset(size.width * 1.02, size.height * 0.72 - bob), s, 0.15, 0.25, color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ScriptArtPainter old) =>
      old.color != color || !identical(old.chars, chars);
}

class _WavePainter extends CustomPainter {
  final _WaveKind kind;
  final Color color;
  final Animation<double> t;
  _WavePainter(this.kind, this.color, this.t) : super(repaint: t);

  double _f(double x, double ph, double lane) {
    final p = ph + lane;
    switch (kind) {
      case _WaveKind.plain:
        return sin(2 * pi * (x * 2 + p));
      case _WaveKind.dense:
        return 0.6 * sin(2 * pi * (x * 9 + p * 2)) +
            0.4 * sin(2 * pi * (x * 14 - p * 3));
      case _WaveKind.melodic:
        final env = 0.65 + 0.35 * sin(2 * pi * (x * 1.1 + p));
        return env * sin(2 * pi * (x * 2.2 + p) + 2.4 * sin(2 * pi * (x * 0.9 - p)));
      case _WaveKind.complex:
        return 0.5 * sin(2 * pi * (x * 3 + p)) +
            0.3 * sin(2 * pi * (x * 7 - p * 2)) +
            0.2 * sin(2 * pi * (x * 13 + p * 3));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height * 0.5;
    final amp = size.height * 0.2;
    final ph = t.value * 3;

    canvas.drawLine(
      Offset(0, mid),
      Offset(size.width, mid),
      Paint()
        ..color = color.withValues(alpha: 0.18)
        ..strokeWidth = 1.5,
    );

    final bars = switch (kind) {
      _WaveKind.plain => 26,
      _WaveKind.dense => 60,
      _WaveKind.melodic => 34,
      _WaveKind.complex => 48,
    };
    final bar = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..strokeWidth = size.width / bars * 0.45
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < bars; i++) {
      final x = (i + 0.5) / bars;
      final h = amp * 0.85 * _f(x, ph, 0).abs();
      final dx = x * size.width;
      canvas.drawLine(Offset(dx, mid - h), Offset(dx, mid + h), bar);
    }

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    const alphas = [0.9, 0.45, 0.25];
    for (int lane = 0; lane < 3; lane++) {
      final path = Path();
      for (double x = 0; x <= size.width; x += 4) {
        final y = mid + amp * _f(x / size.width, ph, lane * 0.07);
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      line.color = color.withValues(alpha: alphas[lane]);
      canvas.drawPath(path, line);
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) =>
      old.kind != kind || old.color != color;
}

class _Level {
  final String name;
  final String tagline;
  final IconData icon;
  final Color accent;
  final int threat;
  final List<(IconData, String)> rules;
  const _Level({
    required this.name,
    required this.tagline,
    required this.icon,
    required this.accent,
    required this.threat,
    required this.rules,
  });
}

const List<_Level> _levels = [
  _Level(
    name: 'Santai',
    tagline: 'Dunia Kosmopolitan',
    icon: Icons.wb_sunny_rounded,
    accent: Color(0xFFE29A2E),
    threat: 1,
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
    accent: Color(0xFF2B8DBF),
    threat: 2,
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
    threat: 3,
    rules: [
      (Icons.savings_rounded, 'Modal awal 10 CIP, CIP seret'),
      (Icons.bolt_rounded, 'Krisis acak sering'),
      (Icons.shield_rounded, 'Serangan blok lawan keras sejak awal'),
      (Icons.gavel_rounded, 'Dewan berat sebelah'),
      (Icons.speed_rounded, 'AI ngebut'),
    ],
  ),
];

class _DifficultyStep extends StatelessWidget {
  final Animation<double> anim;
  final String selected;
  final ValueChanged<String> onSelected;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const _DifficultyStep({
    super.key,
    required this.anim,
    required this.selected,
    required this.onSelected,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return _CarouselStep(
      anim: anim,
      step: 1,
      stepLabel: 'SKENARIO',
      title: 'PILIH KESULITAN',
      count: _levels.length,
      selected: max(0, _levels.indexWhere((l) => l.name == selected)),
      accentOf: (i) => _levels[i].accent,
      onSelected: (i) => onSelected(_levels[i].name),
      onBack: onBack,
      onNext: onNext,
      nextLabel: 'LANJUT: IDENTITAS',
      cardBuilder: (context, i, sel, a) {
        final l = _levels[i];
        return _InfoCard(
          accent: l.accent,
          selected: sel,
          kicker: 'TINGKAT ${i + 1} / ${_levels.length}',
          title: l.name.toUpperCase(),
          subtitle: l.tagline,
          extra: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ANCAMAN',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  color: _inkA(0.6),
                ),
              ),
              const SizedBox(width: 8),
              for (int k = 0; k < 3; k++)
                Icon(
                  Icons.local_fire_department_rounded,
                  size: 24,
                  color: k < l.threat ? l.accent : _inkA(0.15),
                ),
            ],
          ),
          art: _ArtPane(
            bg: _tint(l.accent, 0.45),
            painter: _BeachBoatPainter(i, l.accent, a),
          ),
          rows: l.rules,
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TAHAP 2: IDENTITAS (NAMA & WARNA)
// ─────────────────────────────────────────────────────────────────────────────

class _IdentityStep extends StatelessWidget {
  final Animation<double> anim;
  final TextEditingController controller;
  final Color color;
  final ValueChanged<Color> onColor;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const _IdentityStep({
    super.key,
    required this.anim,
    required this.controller,
    required this.color,
    required this.onColor,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final colorName = kPlayerColorPalette
        .firstWhere((e) => e.$2 == color, orElse: () => kPlayerColorPalette.first)
        .$1;
    return Stack(
      fit: StackFit.expand,
      children: [
        _FlatBackdrop(accent: color, glyphs: _Glyphs.chars, bright: true),
        SafeArea(
          child: Column(
            children: [
              _TopBar(
                step: 2,
                stepLabel: 'IDENTITAS',
                title: 'NAMA & WARNA',
                onBack: onBack,
                accent: color,
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) {
                    final name = controller.text.trim().isEmpty
                        ? 'Neo-Nusantara'
                        : controller.text.trim();
                    return _InfoCard(
                      accent: color,
                      selected: true,
                      kicker: 'LAHIRKAN BAHASA ANDA',
                      title: name,
                      subtitle: 'Warna hegemoni: $colorName',
                      extra: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _NameTile(
                              name: name, controller: controller, accent: color),
                          const SizedBox(height: 14),
                          _InlineColorSelector(
                              selected: color, onSelected: onColor),
                        ],
                      ),
                      art: _ArtPane(
                        bg: _tint(color, 0.30),
                        painter: _IdentityArtPainter(name, color, anim),
                      ),
                      rows: const [
                        (Icons.map_rounded,
                        'Warna ini mewarnai setiap wilayah yang Anda kuasai di peta dunia.'),
                        (Icons.badge_rounded,
                        'Nama tampil di peta, laporan, dan layar pembuka kampanye.'),
                      ],
                      infoTitle: 'TENTANG IDENTITAS',
                      info:
                      'Nama dan warna adalah wajah pertama bahasa Anda. Di peta, '
                          'wilayah yang sudah menuturkan bahasa Anda akan menyala dengan '
                          'warna pilihan ini, sehingga mudah dibedakan dari bahasa rival. '
                          'Pilih warna yang kontras dengan lautan dan daratan agar '
                          'perkembangan hegemoni Anda terbaca sekilas.',
                    );
                  },
                ),
              ),
              _BottomBar(
                onNext: onNext,
                nextLabel: 'LANJUT: DOKTRIN',
                accent: color,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bendera berkibar berwarna pilihan + inisial nama + huruf aksara melayang.
class _IdentityArtPainter extends CustomPainter {
  final String name;
  final Color accent;
  final Animation<double> t;
  _IdentityArtPainter(this.name, this.accent, this.t) : super(repaint: t);

  Color get _deep => Color.lerp(accent, _C.ink, 0.35)!;

  @override
  void paint(Canvas canvas, Size size) {
    final k = min(size.width * 0.9, size.height * 1.1) / 130;
    canvas.save();
    canvas.translate(size.width * 0.62, size.height * 0.5);
    canvas.scale(k);

    canvas.drawCircle(
        Offset.zero, 54, _pFill(_tint(accent, 0.22).withValues(alpha: 0.6)));
    canvas.drawCircle(Offset.zero, 40, _pFill(_whiteA(0.35)));

    final tt = t.value;

    // bayangan & tiang
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-24, 52), width: 30, height: 7),
      _pFill(Colors.black.withValues(alpha: 0.12)),
    );
    canvas.drawLine(
        const Offset(-24, -50), const Offset(-24, 52), _pStroke(_C.ink, 3));
    canvas.drawCircle(const Offset(-24, -53), 3.8, _pFill(_C.amber));

    // kain bendera berkibar
    const n = 14;
    const x0 = -24.0, fw = 62.0, fh = 42.0, top = -48.0;
    double wave(int i) {
      final f = i / n;
      return 3.6 * f * sin(2 * pi * (tt * 12 - f * 1.2));
    }

    final cloth = Path()..moveTo(x0, top);
    for (int i = 1; i <= n; i++) {
      cloth.lineTo(x0 + fw * i / n, top + wave(i));
    }
    for (int i = n; i >= 0; i--) {
      cloth.lineTo(x0 + fw * i / n, top + fh + wave(i));
    }
    cloth.close();
    canvas.drawPath(cloth, _pFill(accent));

    // pita bawah lebih gelap
    final band = Path()..moveTo(x0, top + fh * 0.72);
    for (int i = 1; i <= n; i++) {
      band.lineTo(x0 + fw * i / n, top + fh * 0.72 + wave(i));
    }
    for (int i = n; i >= 0; i--) {
      band.lineTo(x0 + fw * i / n, top + fh + wave(i));
    }
    band.close();
    canvas.drawPath(band, _pFill(_deep.withValues(alpha: 0.45)));
    canvas.drawPath(cloth, _pStroke(_whiteA(0.85), 1.2));

    final initial = name.isEmpty
        ? '?'
        : String.fromCharCode(name.runes.first).toUpperCase();
    _pText(canvas, initial, Offset(x0 + fw * 0.5, top + fh * 0.4 + wave(7)), 24,
        Colors.white);

    // huruf melayang
    const letters = ['A', 'あ', 'Ж', 'ب'];
    for (int i = 0; i < 4; i++) {
      final ph = (tt * 3 + i / 4) % 1.0;
      final pos =
      Offset(12.0 + i * 11 + sin(2 * pi * (tt * 3 + i)) * 3, 44 - 60 * ph);
      _pText(canvas, letters[i], pos, 13,
          accent.withValues(alpha: sin(pi * ph) * 0.85));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IdentityArtPainter old) =>
      old.name != name || old.accent != accent;
}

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
        final String name = c.name as String;
        _names.putIfAbsent(fam, () => []).add(name);
        _labels.putIfAbsent(fam, () => []).add(
          (name, _proj(c.labelCoord[0] as num, c.labelCoord[1] as num)),
        );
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
        tween: RectTween(end: selected ? _MapGeo.viewFor(family) : _MapGeo.world),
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
      ..color = _whiteA(0.7)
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

// ─────────────────────────────────────────────────────────────────────────────
//  ANIMASI PEMBUKA (setelah semua pilihan dikunci)
//  Adegan utama mengikuti doktrin; cuaca mengikuti kesulitan; gerak ombak
//  mengikuti fonologi; huruf melayang mengikuti aksara; penutup zoom ke rumpun.
// ─────────────────────────────────────────────────────────────────────────────

double _seg(double t, double a, double b) =>
    ((t - a) / (b - a)).clamp(0.0, 1.0).toDouble();

double _easeOut(double x) =>
    1 - pow(1 - x.clamp(0.0, 1.0).toDouble(), 3).toDouble();

double _easeInOut(double x) {
  final v = x.clamp(0.0, 1.0).toDouble();
  return v < 0.5 ? 4 * v * v * v : 1 - pow(-2 * v + 2, 3).toDouble() / 2;
}

Paint _pFill(Color c) => Paint()..color = c;

Paint _pStroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void _pText(Canvas c, String s, Offset o, double size, Color col) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(
        fontSize: size,
        height: 1.0,
        fontWeight: FontWeight.w900,
        color: col,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(c, o - Offset(tp.width / 2, tp.height / 2));
  tp.dispose();
}

Offset _polyAt(List<Offset> p, double f) {
  double total = 0;
  for (int i = 0; i < p.length - 1; i++) {
    total += (p[i + 1] - p[i]).distance;
  }
  double d = f.clamp(0.0, 1.0).toDouble() * total;
  for (int i = 0; i < p.length - 1; i++) {
    final seg = (p[i + 1] - p[i]).distance;
    if (d <= seg) {
      return Offset.lerp(p[i], p[i + 1], seg == 0 ? 0 : d / seg)!;
    }
    d -= seg;
  }
  return p.last;
}

Path _polyPartial(List<Offset> p, double f) {
  double total = 0;
  for (int i = 0; i < p.length - 1; i++) {
    total += (p[i + 1] - p[i]).distance;
  }
  double d = f.clamp(0.0, 1.0).toDouble() * total;
  final path = Path()..moveTo(p.first.dx, p.first.dy);
  for (int i = 0; i < p.length - 1; i++) {
    final seg = (p[i + 1] - p[i]).distance;
    if (d >= seg) {
      path.lineTo(p[i + 1].dx, p[i + 1].dy);
      d -= seg;
    } else {
      final e = Offset.lerp(p[i], p[i + 1], seg == 0 ? 0 : d / seg)!;
      path.lineTo(e.dx, e.dy);
      break;
    }
  }
  return path;
}

double _introWave(_WaveKind k, double x, double ph, int layer) {
  switch (k) {
    case _WaveKind.plain:
      return 5 * sin(x * 0.008 + ph + layer);
    case _WaveKind.dense:
      return 3 * sin(x * 0.03 + ph * 2 + layer) + 2 * sin(x * 0.05 - ph * 3);
    case _WaveKind.melodic:
      return 8 * sin(x * 0.010 + ph + 1.8 * sin(x * 0.004 - ph) + layer);
    case _WaveKind.complex:
      return 4 * sin(x * 0.012 + ph) +
          3 * sin(x * 0.027 - ph * 2 + layer) +
          2 * sin(x * 0.06 + ph * 3);
  }
}

Path _introWavePath(Size z, double baseY, int layer, double ph, _WaveKind k) {
  final p = Path()..moveTo(0, z.height);
  for (double x = 0; x <= z.width + 8; x += 8) {
    p.lineTo(x, baseY + _introWave(k, x, ph, layer));
  }
  p.lineTo(z.width + 8, z.height);
  p.close();
  return p;
}

class _IntroScreen extends StatefulWidget {
  final String languageName;
  final LanguageFamily family;
  final int doctrineIndex;
  final int difficultyIndex;
  final Color color;
  final List<String> glyphs;
  final _WaveKind waveKind;
  final String doctrineTitle;

  const _IntroScreen({
    required this.languageName,
    required this.family,
    required this.doctrineIndex,
    required this.difficultyIndex,
    required this.color,
    required this.glyphs,
    required this.waveKind,
    required this.doctrineTitle,
  });

  @override
  State<_IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<_IntroScreen>
    with SingleTickerProviderStateMixin {
  bool _done = false;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 9500),
  )..addStatusListener((st) {
    if (st == AnimationStatus.completed) _finish();
  });

  @override
  void initState() {
    super.initState();
    unawaited(_MapGeo.warmUp());
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => const MainGameScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final diff = widget.difficultyIndex.clamp(0, 2);
    const bases = [Color(0xFFA8E0F8), Color(0xFF9CC8E0), Color(0xFF8C9AA8)];
    final base = bases[diff];
    final skyTop = Color.lerp(base, widget.color, 0.22)!;
    final skyBottom = Color.lerp(base, Colors.white, 0.75)!;
    final deep = Color.lerp(widget.color, _C.ink, 0.35)!;

    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final sceneT = _seg(t, 0.0, 0.58);
            final sceneOp = 1 - _seg(t, 0.50, 0.64);
            final mapOp = _seg(t, 0.50, 0.66);
            final mapT = _seg(t, 0.58, 0.88);
            final cardOp = _seg(t, 0.80, 0.92);
            final startFade = 1 - _seg(t, 0.0, 0.05);

            return Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [skyTop, skyBottom],
                    ),
                  ),
                ),
                if (sceneOp > 0) ...[
                  Opacity(
                    opacity: sceneOp,
                    child: SizedBox.expand(
                      child: CustomPaint(
                        painter: _IntroSkyPainter(
                          diff: diff,
                          accent: widget.color,
                          glyphs: widget.glyphs,
                          t: t,
                        ),
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: sceneOp,
                    child: SizedBox.expand(
                      child: CustomPaint(
                        painter: _IntroScenePainter(
                          kind: widget.doctrineIndex,
                          accent: widget.color,
                          wave: widget.waveKind,
                          s: sceneT,
                          t: t,
                        ),
                      ),
                    ),
                  ),
                ],
                if (mapOp > 0)
                  Opacity(
                    opacity: mapOp,
                    child: SizedBox.expand(
                      child: CustomPaint(
                        painter: _IntroMapPainter(
                          family: widget.family,
                          color: widget.color,
                          mt: mapT,
                          t: t,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Opacity(
                    opacity: cardOp,
                    child: Transform.translate(
                      offset: Offset(0, (1 - cardOp) * 24),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(24, 56, 24, 30),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0),
                              Colors.white.withValues(alpha: 0.93),
                            ],
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'BAHASA BARU LAHIR',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2.4,
                                color: deep,
                              ),
                            ),
                            const SizedBox(height: 6),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                widget.languageName.toUpperCase(),
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 40,
                                  height: 1.1,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                  color: _C.ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Rumpun ${widget.family.displayName}  •  ${widget.doctrineTitle}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: deep,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final g in widget.glyphs.take(6))
                                  Container(
                                    width: 36,
                                    height: 36,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: widget.color,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      g,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        height: 1.0,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        'KETUK UNTUK MELEWATI',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: _C.ink.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                  ),
                ),
                if (startFade > 0)
                  IgnorePointer(
                    child: ColoredBox(
                      color: Colors.white.withValues(alpha: startFade),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Langit: cuaca sesuai kesulitan + huruf aksara melayang.
class _IntroSkyPainter extends CustomPainter {
  final int diff;
  final Color accent;
  final List<String> glyphs;
  final double t;
  const _IntroSkyPainter({
    required this.diff,
    required this.accent,
    required this.glyphs,
    required this.t,
  });

  void _cloud(Canvas c, Offset o, double s, Color col) {
    final p = _pFill(col);
    c.drawCircle(o + Offset(-s * 0.6, 0), s * 0.45, p);
    c.drawCircle(o + Offset(0, -s * 0.3), s * 0.6, p);
    c.drawCircle(o + Offset(s * 0.6, 0), s * 0.45, p);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: o + Offset(0, s * 0.1), width: s * 1.9, height: s * 0.7),
        Radius.circular(s * 0.35),
      ),
      p,
    );
  }

  void _sun(Canvas c, Offset o, double r, double a) {
    const col = Color(0xFFFFC94D);
    final ray = _pStroke(col.withValues(alpha: a * 0.6), r * 0.16);
    for (int i = 0; i < 12; i++) {
      final ang = i * 2 * pi / 12 + t * 2 * pi;
      final d = Offset(cos(ang), sin(ang));
      c.drawLine(o + d * (r * 1.35), o + d * (r * 1.75), ray);
    }
    c.drawCircle(o, r, _pFill(col.withValues(alpha: a)));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final deep = Color.lerp(accent, _C.ink, 0.35)!;

    if (glyphs.isNotEmpty) {
      for (int i = 0; i < 9; i++) {
        final fx = (i * 0.137 + 1.0 - t * (0.35 + (i % 3) * 0.12)) % 1.2 - 0.1;
        final y = h * (0.08 + 0.3 * ((i * 0.61) % 1.0));
        _Glyphs.draw(
          canvas,
          glyphs[i % glyphs.length],
          Offset(fx * w, y),
          1.2 + (i % 4) * 0.4,
          sin(t * 4 + i) * 0.2,
          0.25,
          deep,
        );
      }
    }

    if (diff == 0) {
      _sun(canvas, Offset(w * 0.2, h * 0.2), h * 0.08, 1.0);
      for (int i = 0; i < 3; i++) {
        final cx = ((i * 0.37 + 1.0 - t * 0.25 * (0.7 + 0.2 * i)) % 1.3 - 0.15) * w;
        _cloud(canvas, Offset(cx, h * (0.14 + 0.1 * i)), h * 0.07,
            Colors.white.withValues(alpha: 0.9));
      }
    } else if (diff == 1) {
      _sun(canvas, Offset(w * 0.25, h * 0.18), h * 0.055, 0.85);
      for (int i = 0; i < 5; i++) {
        final cx = ((i * 0.23 + 1.0 - t * 0.3 * (0.7 + 0.15 * i)) % 1.3 - 0.15) * w;
        _cloud(canvas, Offset(cx, h * (0.1 + 0.07 * (i % 3))), h * 0.08,
            Colors.white.withValues(alpha: 0.85));
      }
    } else {
      for (int i = 0; i < 5; i++) {
        final cx = ((i * 0.23 + 1.0 - t * 0.4 * (0.7 + 0.15 * i)) % 1.3 - 0.15) * w;
        _cloud(canvas, Offset(cx, h * (0.1 + 0.07 * (i % 3))), h * 0.1,
            const Color(0xFF5E6874).withValues(alpha: 0.85));
      }
      final ember = _pFill(Colors.white);
      for (int i = 0; i < 30; i++) {
        final yy = ((i * 0.173) + t * (0.3 + (i % 3) * 0.1)) % 1.0;
        final x = ((i * 0.37) % 1.0) * w + sin(t * 8 + i) * 10;
        ember.color = _C.amber.withValues(alpha: (1 - yy) * 0.7);
        canvas.drawCircle(Offset(x, h * (1 - yy)), 1.5 + (i % 3), ember);
      }
      if (sin(2 * pi * t * 7) > 0.985) {
        canvas.drawRect(
            Offset.zero & size, _pFill(Colors.white.withValues(alpha: 0.3)));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _IntroSkyPainter old) => true;
}

/// Adegan utama per doktrin, bergerak dari kanan ke kiri.
class _IntroScenePainter extends CustomPainter {
  final int kind;
  final Color accent;
  final _WaveKind wave;
  final double s;
  final double t;
  const _IntroScenePainter({
    required this.kind,
    required this.accent,
    required this.wave,
    required this.s,
    required this.t,
  });

  Color get _deep => Color.lerp(accent, _C.ink, 0.35)!;

  @override
  void paint(Canvas canvas, Size size) {
    switch (kind % 5) {
      case 0:
        _harbor(canvas, size);
      case 1:
        _library(canvas, size);
      case 2:
        _broadcast(canvas, size);
      case 3:
        _tech(canvas, size);
      default:
        _law(canvas, size);
    }
  }

  // ── 0. Kapal dagang melintasi laut menuju pelabuhan ──────────────────────
  void _bubble(Canvas c, Offset o, String s) {
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(center: o, width: 20, height: 17),
      const Radius.circular(6),
    );
    final tail = Path()
      ..moveTo(o.dx - 3, o.dy + 8)
      ..lineTo(o.dx - 6, o.dy + 13)
      ..lineTo(o.dx + 3, o.dy + 8)
      ..close();
    c.drawPath(tail, _pFill(Colors.white));
    c.drawRRect(r, _pFill(Colors.white));
    c.drawRRect(r, _pStroke(accent.withValues(alpha: 0.6), 1.2));
    _pText(c, s, o, 11, _deep);
  }

  void _harbor(Canvas c, Size z) {
    final w = z.width, h = z.height;
    final hor = h * 0.6;
    final ph = t * 2 * pi * 8;
    final base = Color.lerp(const Color(0xFF6BBCE0), accent, 0.3)!;
    c.drawRect(Rect.fromLTRB(0, hor, w, h), _pFill(base.withValues(alpha: 0.5)));

    final ha = _seg(s, 0.45, 0.85);
    if (ha > 0) {
      c.save();
      c.translate(0, (1 - _easeOut(ha)) * 30);
      c.drawRect(Rect.fromLTWH(0, hor - 2, w * 0.28, h * 0.012),
          _pFill(const Color(0xFF8B6B4A).withValues(alpha: ha)));
      c.drawRect(Rect.fromLTWH(w * 0.07, hor - h * 0.2, w * 0.025, h * 0.2),
          _pFill(Colors.white.withValues(alpha: ha)));
      c.drawRect(Rect.fromLTWH(w * 0.07, hor - h * 0.15, w * 0.025, h * 0.035),
          _pFill(const Color(0xFFD9503F).withValues(alpha: ha)));
      c.drawCircle(Offset(w * 0.0825, hor - h * 0.215), h * 0.016,
          _pFill(_C.amber.withValues(alpha: ha)));
      for (int i = 0; i < 4; i++) {
        final x = w * (0.115 + i * 0.045);
        final hh = h * (0.05 + 0.015 * (i % 2));
        c.drawRect(Rect.fromLTWH(x, hor - hh, w * 0.034, hh),
            _pFill(Colors.white.withValues(alpha: ha)));
        c.drawPath(
          Path()
            ..moveTo(x - w * 0.004, hor - hh)
            ..lineTo(x + w * 0.017, hor - hh - h * 0.025)
            ..lineTo(x + w * 0.038, hor - hh)
            ..close(),
          _pFill(_deep.withValues(alpha: ha)),
        );
      }
      c.restore();
    }

    for (int l = 0; l < 3; l++) {
      c.drawPath(
        _introWavePath(z, hor + h * (0.03 + 0.04 * l), l, ph, wave),
        _pFill(Color.lerp(base, _C.ink, 0.06 * l)!.withValues(alpha: 0.75)),
      );
    }

    // kapal
    final sc = h / 150;
    final sx = w * (1.15 - 0.8 * s);
    final bob = sin(ph * 0.6) * 3 * sc;
    c.save();
    c.translate(sx, hor + h * 0.09 + bob);
    c.rotate(sin(ph * 0.4) * 0.04);
    c.scale(sc);
    final hull = Path()
      ..moveTo(-32, 0)
      ..lineTo(32, 0)
      ..lineTo(23, 14)
      ..lineTo(-23, 14)
      ..close();
    c.drawPath(hull, _pFill(_deep));
    c.drawRect(const Rect.fromLTRB(-30, 3, 30, 6), _pFill(_C.amber));
    final sailL = Path()
      ..moveTo(0, -44)
      ..lineTo(0, -3)
      ..lineTo(-26, -3)
      ..close();
    final sailR = Path()
      ..moveTo(0, -40)
      ..lineTo(0, -3)
      ..lineTo(20, -3)
      ..close();
    c.drawPath(sailL, _pFill(Colors.white));
    c.drawPath(sailR, _pFill(_tint(accent, 0.35)));
    c.drawPath(sailL, _pStroke(accent.withValues(alpha: 0.6), 1));
    c.drawPath(sailR, _pStroke(accent.withValues(alpha: 0.6), 1));
    c.drawLine(const Offset(0, 0), const Offset(0, -46), _pStroke(_C.ink, 2.2));
    c.drawPath(
      Path()
        ..moveTo(0, -46)
        ..lineTo(11, -43)
        ..lineTo(0, -40)
        ..close(),
      _pFill(accent),
    );
    for (int i = 0; i < 3; i++) {
      final r = Rect.fromLTWH(
          -26.0 + i * 10, -6 - (i == 1 ? 5 : 0), 8, i == 1 ? 11 : 6);
      c.drawRect(r, _pFill(const Color(0xFFD9A25B)));
      c.drawRect(r, _pStroke(const Color(0xFF8B6B4A), 0.9));
    }
    const bubbles = [
      ('A', Offset(-50, -40), 0.0),
      ('字', Offset(38, -54), 0.33),
      ('ب', Offset(-8, -68), 0.66),
    ];
    for (final (txt, pos, p0) in bubbles) {
      _bubble(c, pos + Offset(0, sin(2 * pi * (t * 12 + p0)) * 3), txt);
    }
    c.restore();

    c.drawPath(
      _introWavePath(z, hor + h * 0.17, 3, ph, wave),
      _pFill(Color.lerp(base, _C.ink, 0.2)!.withValues(alpha: 0.85)),
    );
  }

  // ── 1. Halaman beterbangan, buku terbuka, pena menulis ───────────────────
  Path _pg(double sg) => Path()
    ..moveTo(0, -16)
    ..quadraticBezierTo(sg * 18, -26, sg * 38, -22)
    ..lineTo(sg * 38, 14)
    ..quadraticBezierTo(sg * 18, 10, 0, 20)
    ..close();

  void _library(Canvas c, Size z) {
    final w = z.width, h = z.height;
    final hor = h * 0.68;
    for (int l = 0; l < 2; l++) {
      final p = Path()..moveTo(0, h);
      for (double x = 0; x <= w + 10; x += 10) {
        p.lineTo(
          x,
          hor + l * h * 0.05 -
              h * 0.05 * sin(x / w * pi * (1.2 + l * 0.6) + l * 1.7 - s * 1.5),
        );
      }
      p.lineTo(w + 10, h);
      p.close();
      c.drawPath(p, _pFill(_tint(accent, 0.5 - 0.15 * l)));
    }

    for (int i = 0; i < 18; i++) {
      final x = w * (1.2 + i * 0.06 - s * 1.7);
      if (x < -80 || x > w + 80) continue;
      final y = h * (0.1 + 0.55 * ((i * 0.37) % 1.0)) + sin(s * 12 + i) * 14;
      final k = h / 300 * (0.8 + (i % 3) * 0.3);
      c.save();
      c.translate(x, y);
      c.rotate(s * 5 + i * 0.7);
      c.scale(k);
      final r = RRect.fromRectAndRadius(
        const Rect.fromLTRB(-20, -27, 20, 27),
        const Radius.circular(4),
      );
      c.drawRRect(r, _pFill(Colors.white.withValues(alpha: 0.92)));
      c.drawRRect(r, _pStroke(accent.withValues(alpha: 0.5), 1.5));
      for (int j = 0; j < 3; j++) {
        c.drawLine(Offset(-12, -12 + j * 10.0), Offset(12 - j * 4.0, -12 + j * 10.0),
            _pStroke(accent.withValues(alpha: 0.4), 1.6));
      }
      c.restore();
    }

    final bk = _easeOut(_seg(s, 0.12, 0.45));
    if (bk <= 0) return;
    c.save();
    c.translate(w * 0.42, hor - h * 0.02);
    c.scale(h / 190 * bk);
    c.drawOval(
      Rect.fromCenter(center: const Offset(0, 32), width: 96, height: 10),
      _pFill(Colors.black.withValues(alpha: 0.12)),
    );
    c.save();
    c.translate(0, 3);
    c.scale(1.1, 1.12);
    c.drawPath(_pg(-1), _pFill(_deep));
    c.drawPath(_pg(1), _pFill(_deep));
    c.restore();
    c.drawPath(_pg(-1), _pFill(Colors.white));
    c.drawPath(_pg(1), _pFill(const Color(0xFFF3F7FA)));
    c.drawPath(_pg(-1), _pStroke(accent.withValues(alpha: 0.5), 1));
    c.drawPath(_pg(1), _pStroke(accent.withValues(alpha: 0.5), 1));
    c.drawLine(const Offset(0, -16), const Offset(0, 20),
        _pStroke(accent.withValues(alpha: 0.5), 1.4));

    final prog = 10 * _seg(s, 0.4, 0.85);
    Offset tip = const Offset(-30, -14);
    final ln = _pStroke(accent.withValues(alpha: 0.6), 1.6);
    for (int k = 0; k < 10; k++) {
      final f = (prog - k).clamp(0.0, 1.0).toDouble();
      if (f <= 0) break;
      final sg = k < 5 ? -1.0 : 1.0;
      final i = k % 5;
      final y = -12 + i * 6.2;
      final a = Offset(sg * 33, y - 2.5);
      final b = Offset(sg * (i == 4 ? 16 : 6), y + 1.5);
      final e = Offset.lerp(a, b, f)!;
      c.drawLine(a, e, ln);
      tip = e;
    }

    c.save();
    c.translate(tip.dx, tip.dy);
    c.rotate(0.6);
    final feather = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-12, -22, -3, -46)
      ..quadraticBezierTo(12, -24, 0, 0)
      ..close();
    c.drawPath(feather, _pFill(Colors.white));
    c.drawPath(feather, _pStroke(accent.withValues(alpha: 0.7), 1.2));
    c.drawLine(const Offset(0, 2), const Offset(-3, -44), _pStroke(_C.amber, 1.6));
    c.restore();
    c.restore();
  }

  // ── 2. Menara siaran dan gelombang sinyal ────────────────────────────────
  void _hill(Canvas c, Size z, double base, double amp, double freq,
      double shift, Color col) {
    final p = Path()..moveTo(0, z.height);
    for (double x = 0; x <= z.width + 10; x += 10) {
      p.lineTo(x, base - amp * sin(x / z.width * pi * freq + shift));
    }
    p.lineTo(z.width + 10, z.height);
    p.close();
    c.drawPath(p, _pFill(col));
  }

  void _broadcast(Canvas c, Size z) {
    final w = z.width, h = z.height;
    final hor = h * 0.7;
    _hill(c, z, hor - h * 0.04, h * 0.05, 2.0, -s * 3, _tint(accent, 0.35));
    _hill(c, z, hor + h * 0.05, h * 0.04, 3.0, -s * 6, _tint(accent, 0.5));

    for (int i = 0; i < 7; i++) {
      final x = ((i * 0.17 + 1.0 - s * 0.6) % 1.2 - 0.1) * w;
      final y = hor + h * 0.07 + (i % 2) * h * 0.04;
      final hw = h * 0.07;
      c.drawRect(Rect.fromLTWH(x, y, hw, hw * 0.75), _pFill(Colors.white));
      c.drawPath(
        Path()
          ..moveTo(x - hw * 0.1, y)
          ..lineTo(x + hw / 2, y - hw * 0.45)
          ..lineTo(x + hw * 1.1, y)
          ..close(),
        _pFill(_deep),
      );
    }

    final e = _easeOut(_seg(s, 0.0, 0.4));
    final ht = h * 0.56 * e;
    final cx = w * 0.56;
    final baseY = hor + h * 0.04;
    final bh = ht * 0.2;
    final apex = Offset(cx, baseY - ht);
    final leg = _pStroke(_deep, max(3.0, h * 0.008));
    c.drawLine(Offset(cx - bh, baseY), apex, leg);
    c.drawLine(Offset(cx + bh, baseY), apex, leg);
    final br = _pStroke(_deep.withValues(alpha: 0.8), max(1.5, h * 0.004));
    for (int i = 1; i <= 4; i++) {
      final f = i / 4.0;
      final y = apex.dy + f * ht;
      final hw = f * bh;
      c.drawLine(Offset(cx - hw, y), Offset(cx + hw, y), br);
      if (i < 4) {
        final f2 = (i + 1) / 4.0;
        final y2 = apex.dy + f2 * ht;
        final hw2 = f2 * bh;
        final a = i.isEven ? -1.0 : 1.0;
        c.drawLine(Offset(cx + a * hw, y), Offset(cx - a * hw2, y2), br);
      }
    }
    c.drawCircle(apex, max(4.0, h * 0.012), _pFill(_C.amber));

    final ra = _seg(s, 0.3, 0.4);
    if (ra > 0) {
      for (int i = 0; i < 4; i++) {
        final ph = (s * 4 + i / 4.0) % 1.0;
        c.drawCircle(apex, ph * w * 0.85,
            _pStroke(accent.withValues(alpha: (1 - ph) * 0.55 * ra), 3));
      }
    }
  }

  // ── 3. Jalur sirkuit mengalir ke chip ────────────────────────────────────
  void _tech(Canvas c, Size z) {
    final w = z.width, h = z.height;
    final grid = _pStroke(accent.withValues(alpha: 0.1), 1);
    final off = -(s * 120) % 60;
    for (double x = off; x < w; x += 60) {
      c.drawLine(Offset(x, 0), Offset(x, h), grid);
    }
    for (double y = 0; y < h; y += 60) {
      c.drawLine(Offset(0, y), Offset(w, y), grid);
    }

    final cx = w * 0.42, cy = h * 0.52;
    final cs = h * 0.30;
    final chipR = cx + cs / 2;
    final f = _easeOut(_seg(s, 0.05, 0.55));
    for (int i = 0; i < 7; i++) {
      final y0 = h * (0.2 + 0.1 * i);
      final pinY = cy + (i - 3) * cs * 0.12;
      final j = (i % 3) * w * 0.03;
      final pts = [
        Offset(w * 1.04, y0),
        Offset(w * 0.8 - j, y0),
        Offset(w * 0.72 - j, pinY),
        Offset(chipR, pinY),
      ];
      c.drawPath(_polyPartial(pts, f), _pStroke(accent.withValues(alpha: 0.55), 2.4));
      if (f > 0.05) {
        final pk = ((s * 3 + i * 0.17) % 1.0) * f;
        c.drawCircle(_polyAt(pts, pk), 4, _pFill(_C.amber));
      }
    }

    final ap = _easeOut(_seg(s, 0.4, 0.7));
    if (ap <= 0) return;
    final pulse = 0.5 + 0.5 * sin(2 * pi * t * 10);
    c.drawCircle(Offset(cx, cy), cs * (0.7 + 0.1 * pulse) * ap,
        _pFill(accent.withValues(alpha: 0.16)));
    final half = cs / 2 * ap;
    final pin = _pStroke(_deep.withValues(alpha: 0.8), 3);
    for (int i = 0; i < 4; i++) {
      final o = (i - 1.5) * cs * 0.2 * ap;
      c.drawLine(Offset(cx - half - 8, cy + o), Offset(cx - half, cy + o), pin);
      c.drawLine(Offset(cx + half, cy + o), Offset(cx + half + 8, cy + o), pin);
      c.drawLine(Offset(cx + o, cy - half - 8), Offset(cx + o, cy - half), pin);
      c.drawLine(Offset(cx + o, cy + half), Offset(cx + o, cy + half + 8), pin);
    }
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: half * 2, height: half * 2),
      Radius.circular(cs * 0.08),
    );
    c.drawRRect(body, _pFill(_deep));
    c.drawRRect(body, _pStroke(_whiteA(0.85), 2.4));
    final die = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: half * 1.3, height: half * 1.3),
      Radius.circular(cs * 0.05),
    );
    c.drawRRect(die, _pFill(accent));
    _pText(c, 'AI', Offset(cx, cy), cs * 0.28 * ap, Colors.white);
  }

  // ── 4. Dokumen hukum, stempel, palu hakim ────────────────────────────────
  void _law(Canvas c, Size z) {
    final w = z.width, h = z.height;
    final hor = h * 0.76;

    for (int i = 0; i < 5; i++) {
      final x = ((i * 0.25 + 1.0 - s * 0.3) % 1.3 - 0.15) * w;
      c.drawRect(
        Rect.fromLTRB(x, hor - h * 0.5, x + h * 0.07, hor),
        _pFill(_tint(accent, 0.3).withValues(alpha: 0.7)),
      );
    }
    c.drawRect(Rect.fromLTRB(0, hor, w, h), _pFill(_tint(accent, 0.4)));
    for (int i = 0; i < 4; i++) {
      final y = hor + i * (h - hor) / 4;
      c.drawLine(Offset(0, y), Offset(w, y), _pStroke(_whiteA(0.6), 2));
    }

    // dokumen
    final de = _easeOut(_seg(s, 0.0, 0.4));
    final dw = h * 0.38, dh = h * 0.5;
    final dx = w * 1.25 + (w * 0.36 - w * 1.25) * de;
    c.save();
    c.translate(dx, h * 0.42);
    c.rotate(-0.05 + (1 - de) * 0.3);
    final doc = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: dw, height: dh),
      const Radius.circular(8),
    );
    c.drawRRect(doc, _pFill(Colors.white));
    c.drawRRect(doc, _pStroke(accent.withValues(alpha: 0.6), 2));
    _pText(c, '§', Offset(0, -dh * 0.34), dh * 0.16, accent);
    for (int i = 0; i < 6; i++) {
      c.drawLine(
        Offset(-dw * 0.36, -dh * 0.18 + i * dh * 0.1),
        Offset(i == 5 ? 0 : dw * 0.36, -dh * 0.18 + i * dh * 0.1),
        _pStroke(accent.withValues(alpha: 0.4), 2),
      );
    }
    final se = _seg(s, 0.42, 0.5);
    if (se > 0) {
      final dy = -(1 - se) * (1 - se) * h * 0.3;
      c.drawCircle(Offset(dw * 0.22, dh * 0.3 + dy), dh * 0.09,
          _pFill(_C.amber.withValues(alpha: se)));
      c.drawCircle(Offset(dw * 0.22, dh * 0.3 + dy), dh * 0.06,
          _pStroke(_whiteA(0.8 * se), 2));
    }
    c.restore();

    // palu & alas
    final ga = _seg(s, 0.45, 0.55);
    final sc = h / 130;
    final bx = w * 0.74, by = h * 0.72;
    final slab = RRect.fromRectAndRadius(
      Rect.fromLTWH(bx - sc * 28, by, sc * 56, sc * 8),
      Radius.circular(sc * 3),
    );
    final bse = RRect.fromRectAndRadius(
      Rect.fromLTWH(bx - sc * 24, by + sc * 8, sc * 48, sc * 11),
      Radius.circular(sc * 3),
    );
    c.drawRRect(bse, _pFill(_deep));
    c.drawRRect(slab, _pFill(_tint(accent, 0.55)));
    c.drawRRect(slab, _pStroke(_deep, 2));

    const strikes = [0.62, 0.78];
    double lift = 1.0;
    for (int i = 0; i < strikes.length; i++) {
      final l = ((s - strikes[i]).abs() / 0.07).clamp(0.0, 1.0).toDouble();
      if (i == strikes.length - 1 && s > strikes[i]) {
        lift = 0;
      } else {
        lift = min(lift, l);
      }
    }
    if (ga > 0) {
      c.save();
      c.translate(bx, by - 17 * sc - lift * sc * 22 + (1 - ga) * -h * 0.3);
      c.rotate(-0.55 + 0.3 * lift);
      c.scale(sc);
      final handle = RRect.fromRectAndRadius(
        const Rect.fromLTRB(-3, 4, 3, 50),
        const Radius.circular(3),
      );
      c.drawRRect(handle, _pFill(const Color(0xFFB07A3E)));
      final head = RRect.fromRectAndRadius(
        const Rect.fromLTRB(-19, -8, 19, 8),
        const Radius.circular(4),
      );
      c.drawRRect(head, _pFill(_C.amber));
      c.drawRRect(head, _pStroke(const Color(0xFF8B6B4A), 1.2));
      c.drawRect(const Rect.fromLTRB(-13, -8, -10, 8), _pFill(const Color(0xFF8B6B4A)));
      c.drawRect(const Rect.fromLTRB(10, -8, 13, 8), _pFill(const Color(0xFF8B6B4A)));
      c.restore();
    }

    for (final ts in strikes) {
      if (s < ts) continue;
      final tau = (s - ts) / 0.2;
      if (tau >= 1) continue;
      c.drawCircle(Offset(bx, by), tau * w * 0.9,
          _pStroke(accent.withValues(alpha: (1 - tau) * 0.6), 4));
    }
  }

  @override
  bool shouldRepaint(covariant _IntroScenePainter old) => true;
}

/// Penutup: kamera turun dari peta dunia ke wilayah rumpun asal.
class _IntroMapPainter extends CustomPainter {
  final LanguageFamily family;
  final Color color;
  final double mt;
  final double t;
  const _IntroMapPainter({
    required this.family,
    required this.color,
    required this.mt,
    required this.t,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!_MapGeo.ready.value) {
      canvas.drawRect(Offset.zero & size, _pFill(_C.sea));
      return;
    }
    final e = _easeInOut(mt);
    final view = Rect.lerp(_MapGeo.world, _MapGeo.viewFor(family), e)!;
    _FamilyMapPainter(
      family: family,
      color: color,
      view: view,
      showLabels: mt > 0.85,
    ).paint(canvas, size);

    final s = max(size.width / view.width, size.height / view.height);
    final dx = (size.width - view.width * s) / 2 - view.left * s;
    final dy = (size.height - view.height * s) / 2 - view.top * s;
    final labels = _MapGeo.labelsFor(family);
    if (labels.length > 40) return;
    for (final (name, pos) in labels) {
      final o = Offset(pos.dx * s + dx, pos.dy * s + dy);
      for (int k = 0; k < 2; k++) {
        final ph = (t * 3 + k * 0.5 + name.length * 0.07) % 1.0;
        canvas.drawCircle(o, 6 + 34 * ph,
            _pStroke(color.withValues(alpha: (1 - ph) * 0.8), 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _IntroMapPainter old) => true;
}