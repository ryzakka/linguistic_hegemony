import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show ValueListenable, listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../simulation/domain/country.dart';
import '../../simulation/domain/game_state.dart';
import '../../simulation/domain/language_family.dart';
import '../domain/map_event.dart';
import '../../simulation/domain/regional_politics.dart';
import '../../simulation/presentation/atlas_ui.dart'
    show Frame, atlasFallbacks, brass, ivory, pine, night, rim;
import '../../simulation/presentation/atlas_art.dart';
import '../domain/atlas.dart';
import '../domain/landmarks.dart';
import 'political_map.dart';
import 'map_miniatures.dart';
import 'sea_router.dart';
import 'world_map_controller.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  WIDGET PETA DUNIA
// ─────────────────────────────────────────────────────────────────────────────

class WorldMapView extends StatefulWidget {
  final WorldPolitics world;
  final int year;
  final List<Country> countries;
  final LanguageFamily playerFamily;
  final Color playerColor;
  final WritingScript writingScript;
  final PhonologyStyle phonologyStyle;
  final LanguageDoctrine doctrine;
  final bool landUnlocked;
  final bool seaUnlocked;
  final bool airUnlocked;
  final List<MapBubble> bubbles;
  final List<TransmissionArc> arcs;
  final MapColorMode colorMode;
  final String? selectedCountryId;
  final bool isSelectingOrigin;
  final ValueChanged<String>? onBubbleTap;
  final ValueChanged<Country>? onCountryTap;
  final List<BaseMarker> baseMarkers;
  final WorldMapController? mapController;
  final VoidCallback? onSearch, onClear, onLegend;
  final ValueChanged<Country>? onInspect;

  const WorldMapView({
    super.key,
    this.world = const WorldPolitics(),
    this.year = 1900,
    required this.countries,
    required this.playerFamily,
    this.playerColor = const Color(0xFF00ADB5),
    this.writingScript = WritingScript.phonemicAlphabet,
    this.phonologyStyle = PhonologyStyle.analyticIsolating,
    this.doctrine = LanguageDoctrine.tradePidgin,
    this.landUnlocked = false,
    this.seaUnlocked = false,
    this.airUnlocked = false,
    required this.bubbles,
    required this.arcs,
    required this.colorMode,
    this.selectedCountryId,
    this.isSelectingOrigin = false,
    this.onBubbleTap,
    this.onCountryTap,
    this.baseMarkers = const [],
    this.mapController,
    this.onSearch,
    this.onLegend,
    this.onClear,
    this.onInspect,
  });

  static const double mapWidth = 2400;
  static const double mapHeight = 1200;

  static Offset latLonToOffset(double lat, double lon) {
    final x = ((lon + 180.0) / 360.0) * mapWidth;
    final y = ((90.0 - lat) / 180.0) * mapHeight;
    return Offset(x, y);
  }

  @override
  State<WorldMapView> createState() => _WorldMapViewState();
}

class _WorldMapViewState extends State<WorldMapView>
    with TickerProviderStateMixin {
  final _hover = ValueNotifier<String?>(null);
  Size? _viewport;
  AtlasDetail _detail = AtlasDetail.cities;
  List<AtlasPin> _pins = const [];

  Country? _pinAt(Offset point) {
    // At world scale a miniature may cover several neighbours. Preserve
    // territorial hit testing there, but keep offshore pieces reachable.
    for (final pin in _pins) {
      if (pin.bounds.contains(point)) {
        if (_currentZoom < .8) return _countryAtScene(point) ?? pin.country;
        return pin.country;
      }
    }
    return null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final viewport = MediaQuery.sizeOf(context);
    if (_viewport != null && viewport != _viewport) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fitMapToScreen());
    }
    _viewport = viewport;
  }

  static const double _labelZoomThreshold = 1.15;

  final TransformationController _transformController =
      TransformationController();
  final Map<String, Path> _countryPaths = {};
  final Map<String, Rect> _countryBounds = {};
  late final Ticker _clock = createTicker(_onClockTick);
  final ValueNotifier<int> _routeTick = ValueNotifier<int>(0);
  final ValueNotifier<double> _bubbleT = ValueNotifier<double>(0);
  final ValueNotifier<double> _bubbleScale = ValueNotifier<double>(1);
  Duration _lastFrame = Duration.zero;
  bool _routesActive = false;
  bool _bubblesActive = false;
  static const int _bubbleLoopMs = 2400;

  int _pathsVersion = 0;
  // Rasterise the static chart once. InteractiveViewer otherwise replays
  // tens of thousands of coastline segments on every gesture or bubble.
  ui.Image? _chart;
  int? _chartSignature;
  Path _landUnion = Path()..fillType = PathFillType.evenOdd;
  double _currentZoom = 1.0;
  SeaRouter? _seaRouter;
  int _routerToken = 0;
  final _RouteTracker _tracker = _RouteTracker();

  @override
  void initState() {
    super.initState();
    _compileGeoPaths();
    _transformController.addListener(_onZoomChanged);
    widget.mapController?.attach(_countryAtGlobal, _focus);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fitMapToScreen());
  }

  @override
  void didUpdateWidget(covariant WorldMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mapController != widget.mapController) {
      oldWidget.mapController?.detach(_countryAtGlobal);
      widget.mapController?.attach(_countryAtGlobal, _focus);
    }
    if (oldWidget.countries.length != widget.countries.length) {
      _compileGeoPaths();
    }
  }

  void _onClockTick(Duration elapsed) {
    if ((elapsed - _lastFrame).inMilliseconds < 33) return;
    _lastFrame = elapsed;
    if (_routesActive) _routeTick.value++;
    if (_bubblesActive) {
      _bubbleT.value = (elapsed.inMilliseconds % _bubbleLoopMs) / _bubbleLoopMs;
    }
  }

  void _syncClock() {
    _routesActive = widget.arcs.isNotEmpty || !_tracker.isEmpty;
    _bubblesActive = widget.bubbles.isNotEmpty;
    final need = _routesActive || _bubblesActive;
    if (need && !_clock.isActive) {
      _clock.start();
    } else if (!need && _clock.isActive) {
      _clock.stop();
    }
  }

  int _countrySignature() {
    var h = Object.hash(
      widget.countries.length,
      widget.world,
      widget.year,
      widget.playerColor,
      widget.writingScript,
      widget.landUnlocked,
      widget.seaUnlocked,
      widget.airUnlocked,
    );
    for (final c in widget.countries) {
      h = Object.hash(
        h,
        (c.adoptionRatio * 100).round(),
        (c.deepFluencyRatio * 100).round(),
        (c.linguisticPride * 100).round(),
        c.officialStatus,
        c.totalSpeakers > 0,
        c.hasCrisis,
        c.isBorderClosed,
      );
    }
    return h;
  }

  void _onZoomChanged() {
    final z = _transformController.value.getMaxScaleOnAxis();
    final bs = (1 / z).clamp(0.2, 3.2).toDouble();
    if ((bs - _bubbleScale.value).abs() / _bubbleScale.value > 0.04) {
      _bubbleScale.value = bs;
    }
    final scale = z;
    if ((scale - _currentZoom).abs() > _currentZoom * .14) {
      setState(() => _currentZoom = scale);
    }
  }

  @override
  void dispose() {
    widget.mapController?.detach(_countryAtGlobal);
    _transformController.removeListener(_onZoomChanged);
    _clock.dispose();
    _routeTick.dispose();
    _bubbleT.dispose();
    _bubbleScale.dispose();
    _transformController.dispose();
    _chart?.dispose();
    _hover.dispose();
    super.dispose();
  }

  void _fitMapToScreen() {
    if (!mounted) return;
    final size = context.size!;

    final z = max(.12, min(size.width / 2400, (size.height - 32) / 950));
    _move(const Offset(1200, 548), z);
  }

  void _move(Offset center, double z) {
    final size = context.size!;
    _hover.value = null;
    _transformController.value = Matrix4.identity()
      ..translateByDouble(
        size.width / 2 - center.dx * z,
        size.height / 2 - center.dy * z,
        0,
        1,
      )
      ..scaleByDouble(z, z, z, 1);
    if (_currentZoom != z) setState(() => _currentZoom = z);
  }

  void _focus(Country c, {bool city = false}) {
    final landmark = landmarks[c.id];
    if (city && landmark != null) {
      setState(() => _detail = AtlasDetail.cities);
      _move(WorldMapView.latLonToOffset(landmark.lat, landmark.lon), 3.4);
      return;
    }
    final point = WorldMapView.latLonToOffset(
      c.labelCoord.first,
      c.labelCoord.last,
    );
    final bounds = _countryBounds[c.id]!;
    final level =
        (context.size!.shortestSide / max(bounds.height, bounds.width) * .58)
            .clamp(.85, 5.5);
    _move(point, level);
  }

  void _zoom(double factor) {
    final center = _transformController.toScene(
      context.size!.center(Offset.zero),
    );
    _move(
      center,
      (_transformController.value.getMaxScaleOnAxis() * factor).clamp(.12, 6.5),
    );
  }

  void _compileGeoPaths() {
    _countryPaths.clear();
    _countryBounds.clear();
    for (final country in widget.countries) {
      final combinedPath = Path()..fillType = PathFillType.evenOdd;
      for (final poly in country.polygons) {
        if (poly.isEmpty) continue;
        final subPath = Path();
        final firstPt = WorldMapView.latLonToOffset(poly[0][0], poly[0][1]);
        subPath.moveTo(firstPt.dx, firstPt.dy);

        for (int i = 1; i < poly.length; i++) {
          final pt = WorldMapView.latLonToOffset(poly[i][0], poly[i][1]);
          subPath.lineTo(pt.dx, pt.dy);
        }
        subPath.close();
        combinedPath.addPath(subPath, Offset.zero);
      }
      _countryPaths[country.id] = combinedPath;
      _countryBounds[country.id] = combinedPath.getBounds();
    }
    _buildSeaRouter();
    _landUnion = Path()..fillType = PathFillType.evenOdd;
    for (final path in _countryPaths.values) {
      _landUnion.addPath(path, Offset.zero);
    }
    _pathsVersion++;
  }

  Future<void> _buildSeaRouter() async {
    final token = ++_routerToken;
    final router = await SeaRouter.build(
      _countryPaths.values.toList(),
      mapWidth: WorldMapView.mapWidth,
      mapHeight: WorldMapView.mapHeight,
    );
    if (!mounted || token != _routerToken || router == null) return;
    setState(() => _seaRouter = router);
  }

  Country? _countryAtScene(Offset scenePoint) {
    for (final country in widget.countries) {
      final bounds = _countryBounds[country.id];
      if (bounds != null && !bounds.contains(scenePoint)) continue;
      final path = _countryPaths[country.id];
      if (path != null && path.contains(scenePoint)) {
        return country;
      }
    }

    Country? nearest;
    double minDistance = min(17.0, 8 / _currentZoom);
    for (final country in widget.countries) {
      final center = WorldMapView.latLonToOffset(
        country.labelCoord[0],
        country.labelCoord[1],
      );
      final dist = (center - scenePoint).distance;
      if (dist < minDistance) {
        minDistance = dist;
        nearest = country;
      }
    }
    return nearest;
  }

  Country? _countryAtGlobal(Offset globalPosition) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    final local = box.globalToLocal(globalPosition);
    return _countryAtScene(_transformController.toScene(local));
  }

  void _handleCanvasTap(TapUpDetails details) {
    final scenePoint = _transformController.toScene(details.localPosition);
    final country = _pinAt(scenePoint) ?? _countryAtScene(scenePoint);
    if (country != null) {
      widget.onCountryTap?.call(country);
    } else {
      widget.onClear?.call();
    }
  }

  List<({BaseMarker marker, Offset pos})> _layoutMarkers() {
    final byCountry = <String, List<BaseMarker>>{};
    for (final m in widget.baseMarkers) {
      byCountry.putIfAbsent(m.countryId, () => []).add(m);
    }
    final out = <({BaseMarker marker, Offset pos})>[];
    byCountry.forEach((_, list) {
      for (int i = 0; i < list.length; i++) {
        final base = WorldMapView.latLonToOffset(list[i].lat, list[i].lon);
        final shift = (i - (list.length - 1) / 2) * 30.0;
        out.add((marker: list[i], pos: base + Offset(shift, 20)));
      }
    });
    return out;
  }

  Widget _bubbleAt(MapBubble bubble, double scale) {
    final pos = WorldMapView.latLonToOffset(bubble.lat, bubble.lon);
    const box = _CleanMapPinBubbleState.box;
    return Positioned(
      key: ValueKey('bubble_${bubble.id}'),
      left: pos.dx - box / 2,
      top: pos.dy - box / 2,
      width: box,
      height: box,
      child: Transform.scale(
        scale: scale,
        child: _CleanMapPinBubble(
          bubble: bubble,
          playerColor: widget.playerColor,
          phonologyStyle: widget.phonologyStyle,
          clock: _bubbleT,
          onTap: () => widget.onBubbleTap?.call(bubble.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _tracker.sync(widget.arcs);
    _syncClock();
    final sig = _countrySignature();

    final view = MediaQuery.sizeOf(context);

    final compact = view.height < 490;
    final political = widget.colorMode == MapColorMode.political;
    final bases =
        widget.isSelectingOrigin || (political && _detail == AtlasDetail.forces)
        ? const <({BaseMarker marker, Offset pos})>[]
        : _layoutMarkers();
    final reserved = [
      for (final entry in bases)
        Rect.fromCenter(
          center: entry.pos,
          width: (_currentZoom > 2.9 ? 116 : 28) / _currentZoom,
          height: 38 / _currentZoom,
        ),
      for (final bubble in widget.bubbles)
        Rect.fromCenter(
          center: WorldMapView.latLonToOffset(bubble.lat, bubble.lon),
          width: 44 / _currentZoom,
          height: 44 / _currentZoom,
        ),
    ];
    _pins = !political
        ? const []
        : layoutMiniatures(
            countries: widget.countries,
            world: widget.world,
            year: widget.year,
            zoom: _currentZoom,
            detail: _detail,
            selected: widget.selectedCountryId,
            project: WorldMapView.latLonToOffset,
            reserved: reserved,
          );
    final clearances = [...reserved, for (final p in _pins) p.bounds];
    _StaticLandPainter painter(_LandLayer layer) => _StaticLandPainter(
      layer: layer,
      world: widget.world,
      year: widget.year,
      zoom: _currentZoom,
      signature: sig,
      clearances: clearances,
      pathsVersion: _pathsVersion,
      land: _landUnion,
      countries: widget.countries,
      playerFamily: widget.playerFamily,
      playerColor: widget.playerColor,
      writingScript: widget.writingScript,
      landUnlocked: widget.landUnlocked,
      seaUnlocked: widget.seaUnlocked,
      airUnlocked: widget.airUnlocked,
      countryPaths: _countryPaths,
      countryBounds: _countryBounds,
      colorMode: widget.colorMode,
      selectedCountryId: widget.selectedCountryId,
      isZoomedIn: _currentZoom >= _labelZoomThreshold,
    );
    final plateKey = Object.hash(
      _pathsVersion,
      political,
      political
          ? Object.hashAll(
              widget.countries.map((c) => widget.world.sovereign(c.id)),
            )
          : null,
    );
    if (_chartSignature != plateKey) {
      const extent = Size(WorldMapView.mapWidth, WorldMapView.mapHeight);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(1.5);
      painter(_LandLayer.base).paint(canvas, extent);
      if (political) {
        painter(_LandLayer.fills).paint(canvas, extent);
        painter(_LandLayer.relief).paint(canvas, extent);
      }
      final picture = recorder.endRecording();
      _chart?.dispose();
      _chart = picture.toImageSync(
        (extent.width * 1.5).round(),
        (extent.height * 1.5).round(),
      );
      picture.dispose();
      _chartSignature = plateKey;
    }
    Widget control(IconData icon, String hint, VoidCallback? callback) =>
        IconButton(
          tooltip: hint,
          icon: switch (icon) {
            Icons.public => const AtlasIcon(AtlasObject.globe, size: 24),
            Icons.menu_book_outlined => const AtlasIcon(
              AtlasObject.map,
              size: 24,
            ),
            _ => Icon(icon, size: 20, color: brass),
          },
          onPressed: callback,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 36, height: 36),
          visualDensity: VisualDensity.compact,
        );
    return Stack(
      fit: StackFit.expand,
      children: [
        MouseRegion(
          onExit: (_) => _hover.value = null,
          onHover: (e) => _hover.value =
              (_pinAt(_transformController.toScene(e.localPosition)) ??
                      _countryAtGlobal(e.position))
                  ?.id,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: _MapPalette.oceanEdge,
              image: DecorationImage(
                image: AssetImage('assets/atlas/cartographer.webp'),
                alignment: Alignment(-.55, 0),
                fit: BoxFit.cover,
              ),
            ),
            child: GestureDetector(
              onTapUp: _handleCanvasTap,
              child: InteractiveViewer(
                transformationController: _transformController,
                boundaryMargin: const EdgeInsets.all(2600),
                minScale: 0.12,
                maxScale: 6.5,
                constrained: false,
                child: SizedBox(
                  width: WorldMapView.mapWidth,
                  height: WorldMapView.mapHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xe600080a),
                                offset: Offset(1, 5),
                                blurRadius: 14,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: RawImage(
                          image: _chart,
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.medium,
                        ),
                      ),
                      if (!political)
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: painter(_LandLayer.fills),
                            ),
                          ),
                        ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Image.asset(
                            'assets/atlas/terrain.webp',
                            fit: BoxFit.fill,
                            opacity: const AlwaysStoppedAnimation(.16),
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: painter(_LandLayer.overlay),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ValueListenableBuilder<String?>(
                            valueListenable: _hover,
                            builder: (_, id, child) =>
                                id == null || _countryPaths[id] == null
                                ? const SizedBox.shrink()
                                : CustomPaint(
                                    painter: _HoverPainter(
                                      zoom: _currentZoom,
                                      path: _countryPaths[id]!,
                                      color: brass,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      if (widget.mapController != null)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: ValueListenableBuilder<WingHover?>(
                              valueListenable: widget.mapController!.wingHover,
                              builder: (_, hover, __) {
                                final path = hover == null
                                    ? null
                                    : _countryPaths[hover.countryId];
                                if (hover == null || path == null) {
                                  return const SizedBox.shrink();
                                }
                                return CustomPaint(
                                  painter: _HoverPainter(
                                    zoom: _currentZoom,
                                    path: path,
                                    color: hover.ok
                                        ? widget.playerColor
                                        : const Color(0xFFE53935),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      if (widget.arcs.isNotEmpty || !_tracker.isEmpty)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _ActiveRoutesPainter(
                                tracker: _tracker,
                                repaint: _routeTick,
                                seaRouter: _seaRouter,
                                playerColor: widget.playerColor,
                                phonologyStyle: widget.phonologyStyle,
                                doctrine: widget.doctrine,
                              ),
                            ),
                          ),
                        ),
                      for (final pin in _pins)
                        Positioned.fromRect(
                          key: ValueKey('atlas-${pin.country.id}'),
                          rect: pin.bounds,
                          child: IgnorePointer(
                            child: MiniatureMarker(pin, _currentZoom),
                          ),
                        ),
                      for (final entry in bases)
                        Positioned(
                          left: entry.pos.dx - 110,
                          top: entry.pos.dy - 15,
                          width: 220,
                          child: IgnorePointer(
                            child: Transform.scale(
                              alignment: const Alignment(0, -.38),
                              scale: (.86 / _currentZoom).clamp(.12, 1.16),
                              child: _BaseMarkerPin(
                                marker: entry.marker,
                                showLabel:
                                    _currentZoom > 2.9 ||
                                    (_currentZoom > 1.15 &&
                                        entry.marker.countryId ==
                                            widget.selectedCountryId),
                              ),
                            ),
                          ),
                        ),
                      if (widget.bubbles.isNotEmpty)
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: ValueListenableBuilder<double>(
                              valueListenable: _bubbleScale,
                              builder: (context, scale, _) => Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  for (final bubble in widget.bubbles)
                                    _bubbleAt(bubble, scale),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 9,
          bottom: 70,
          child: Frame(
            padding: const EdgeInsets.all(2),
            child: Flex(
              direction: compact ? Axis.horizontal : Axis.vertical,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.onSearch != null)
                  control(Icons.search, 'Cari wilayah', widget.onSearch),
                if (political)
                  control(
                    Icons.menu_book_outlined,
                    'Legenda politik',
                    widget.onLegend ??
                        () async {
                          final choice = await showPoliticalKey(
                            context,
                            widget.world,
                            countries: widget.countries,
                            year: widget.year,
                          );
                          if (choice != null && mounted) {
                            _focus(choice, city: true);
                          }
                        },
                  ),
                if (political)
                  AtlasDetailButton(
                    _detail,
                    (value) => setState(() {
                      _hover.value = null;
                      _detail = value;
                    }),
                  ),
                control(Icons.add, 'Perbesar', () => _zoom(1.5)),
                control(Icons.remove, 'Perkecil', () => _zoom(1 / 1.5)),
                control(Icons.public, 'Seluruh dunia', _fitMapToScreen),
              ],
            ),
          ),
        ),
        Positioned(
          left: 10,
          bottom: 70,
          width: min(340.0, max(0.0, view.width - (compact ? 248 : 72))),
          child: ValueListenableBuilder<String?>(
            valueListenable: _hover,
            builder: (_, id, child) {
              final active = id ?? widget.selectedCountryId;
              if (active == null || (compact && view.width < 480)) {
                return const SizedBox.shrink();
              }
              final c = widget.countries
                  .where((c) => c.id == active)
                  .firstOrNull;
              if (c == null) return const SizedBox.shrink();
              return MapReadout(
                detail: political ? _detail : AtlasDetail.borders,
                country: c,
                world: widget.world,
                year: widget.year,
                open: widget.isSelectingOrigin || id != null || widget.onInspect == null
                    ? null
                    : () => widget.onInspect?.call(c),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  PALET WARNA & UTILITAS
// ─────────────────────────────────────────────────────────────────────────────

class _MapPalette {
  const _MapPalette._();

  static const Color oceanTop = Color(0xFF143C40);
  static const Color oceanMid = Color(0xFF23605F);
  static const Color oceanBottom = Color(0xFF102D34);
  static const Color oceanDeep = Color(0xFF071C26);
  static const Color oceanEdge = Color(0xFF0A242B);
  static const Color shallow = Color(0xFFA4D8C8);

  static const Color ice = Color(0xFFD6D6C8);
  static const Color desert = Color(0xFFDAB77C);
  static const Color boreal = Color(0xFF8C986F);
  static const Color temperate = Color(0xFF9EAC70);
  static const Color tropical = Color(0xFF708C60);
  static const Color savanna = Color(0xFFBCAD66);

  static const Set<String> iceIds = {'GRL'};
  static const Set<String> desertIds = {
    'EGY',
    'SDN',
    'SAU',
    'IRQ',
    'YEM',
    'MAR',
    'DZA',
    'IRN',
    'PAK',
    'KAZ',
    'AFG',
    'AUS',
  };
  static const Set<String> borealIds = {'CAN', 'RUS', 'NOR', 'FIN'};

  static const Color closedBorder = Color(0xFFB43828);
  static const Color selectedBorder = Color(0xFFFFDA85);

  static const Color crisis = Color(0xFFD32F2F);
  static const Color airport = Color(0xFF0288D1);
  static const Color seaport = Color(0xFF00897B);
  static const Color landport = Color(0xFFF59E0B);
  static const Color lockedBadge = Color(0xFF475569);
  static const Color labelActive = Color(0xFFFFDA85);

  static const Color routeRival = Color(0xFFD500F9);
}

final Map<String, TextPainter> _glyphCache = {};

TextPainter _iconGlyph(IconData icon, double fontSize) {
  final key = '${icon.fontFamily}-${icon.codePoint}-$fontSize';
  return _glyphCache.putIfAbsent(key, () {
    return TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: fontSize,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  });
}

void _drawIconDisc(
  Canvas canvas,
  Offset pos, {
  required double radius,
  required Color color,
  required IconData icon,
  required double iconSize,
  required double borderWidth,
  bool dimmed = false,
}) {
  canvas.drawCircle(
    pos.translate(0, 1.4),
    radius + 0.6,
    Paint()..color = Colors.black.withValues(alpha: dimmed ? 0.14 : 0.28),
  );
  canvas.drawCircle(
    pos,
    radius,
    Paint()..color = dimmed ? color.withValues(alpha: 0.55) : color,
  );
  canvas.drawCircle(
    pos,
    radius,
    Paint()
      ..color = Colors.white.withValues(alpha: dimmed ? 0.45 : 1.0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth,
  );

  final tp = _iconGlyph(icon, iconSize);
  tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
}

// ─────────────────────────────────────────────────────────────────────────────
//  PAINTER DARATAN (STATIS)
// ─────────────────────────────────────────────────────────────────────────────

enum _LandLayer { base, fills, relief, overlay }

class _StaticLandPainter extends CustomPainter {
  final _LandLayer layer;
  final List<Rect> clearances;
  final int signature;
  final int pathsVersion;
  final Path land;
  final WorldPolitics world;
  final int year;
  final List<Country> countries;
  final LanguageFamily playerFamily;
  final Color playerColor;
  final WritingScript writingScript;
  final bool landUnlocked;
  final bool seaUnlocked;
  final bool airUnlocked;
  final Map<String, Path> countryPaths;
  final Map<String, Rect> countryBounds;
  final MapColorMode colorMode;
  final String? selectedCountryId;
  final bool isZoomedIn;
  final double zoom;

  _StaticLandPainter({
    required this.layer,
    required this.clearances,
    required this.world,
    required this.year,
    required this.zoom,
    required this.signature,
    required this.pathsVersion,
    required this.land,
    required this.countries,
    required this.playerFamily,
    required this.playerColor,
    required this.writingScript,
    required this.landUnlocked,
    required this.seaUnlocked,
    required this.airUnlocked,
    required this.countryPaths,
    required this.countryBounds,
    required this.colorMode,
    this.selectedCountryId,
    required this.isZoomedIn,
  });

  Color _getNaturalBiomeColor(Country c) {
    if (_MapPalette.iceIds.contains(c.id)) return _MapPalette.ice;

    final lat = c.labelCoord[0].abs();
    Color base;
    if (_MapPalette.desertIds.contains(c.id)) {
      base = _MapPalette.desert;
    } else if (_MapPalette.borealIds.contains(c.id)) {
      base = _MapPalette.boreal;
    } else if (lat >= 55) {
      base = Color.lerp(_MapPalette.temperate, _MapPalette.boreal, 0.6)!;
    } else if (lat < 14) {
      base = _MapPalette.tropical;
    } else if (lat < 26) {
      base = Color.lerp(_MapPalette.tropical, _MapPalette.savanna, 0.55)!;
    } else {
      base = _MapPalette.temperate;
    }

    final h = (c.id.hashCode & 0xFF) / 255.0;
    return Color.lerp(
      base,
      h > 0.5 ? Colors.white : Colors.black,
      (h - 0.5).abs() * 0.10,
    )!;
  }

  Color _getFamilyColor(LanguageFamily family) {
    switch (family) {
      case LanguageFamily.austronesian:
        return const Color(0xFF00ACC1);
      case LanguageFamily.indoEuroWest:
        return const Color(0xFF5C6BC0);
      case LanguageFamily.indoEuroSlavic:
        return const Color(0xFF8E24AA);
      case LanguageFamily.indoEuroIranian:
        return const Color(0xFFFF7043);
      case LanguageFamily.sinoTibetan:
        return const Color(0xFFEF5350);
      case LanguageFamily.kraDaiAustro:
        return const Color(0xFF26A69A);
      case LanguageFamily.afroasiatic:
        return const Color(0xFFFFCA28);
      case LanguageFamily.nigerCongo:
        return const Color(0xFF66BB6A);
      case LanguageFamily.japonicKoreanic:
        return const Color(0xFFEC407A);
      case LanguageFamily.turkicUralic:
        return const Color(0xFF29B6F6);
      case LanguageFamily.dravidianConlang:
        return const Color(0xFF00E676);
    }
  }

  Color _getBlocColor(LinguaFrancaBloc bloc) {
    switch (bloc) {
      case LinguaFrancaBloc.anglophone:
        return const Color(0xFF29B6F6);
      case LinguaFrancaBloc.sinophone:
        return const Color(0xFFEF5350);
      case LinguaFrancaBloc.hispanophone:
        return const Color(0xFFFFB300);
      case LinguaFrancaBloc.francophone:
        return const Color(0xFF5C6BC0);
      case LinguaFrancaBloc.arabophone:
        return const Color(0xFF26A69A);
      case LinguaFrancaBloc.russophone:
        return const Color(0xFFAB47BC);
      case LinguaFrancaBloc.indigenous:
        return const Color(0xFF66BB6A);
    }
  }

  Color _computeCountryFill(Country country) {
    switch (colorMode) {
      case MapColorMode.political:
        return politicalTint(world, country.id);
      case MapColorMode.hegemony:
        final baseBiome = _getNaturalBiomeColor(country);
        if (country.totalSpeakers == 0) return baseBiome;
        return Color.lerp(
          baseBiome,
          playerColor,
          (country.adoptionRatio * 0.88).clamp(0.0, 1.0),
        )!;
      case MapColorMode.languageFamily:
        final nativeColor = _getFamilyColor(country.nativeFamily);
        return Color.lerp(
          nativeColor,
          playerColor,
          (country.deepFluencyRatio * 1.4).clamp(0.0, 1.0),
        )!;
      case MapColorMode.regionalBloc:
        final blocColor = _getBlocColor(country.regionalBloc);
        return Color.lerp(
          blocColor,
          playerColor,
          (country.deepFluencyRatio * 1.3).clamp(0.0, 1.0),
        )!;
      case MapColorMode.resistance:
        return Color.lerp(
          const Color(0xFF66BB6A),
          const Color(0xFFE53935),
          country.linguisticPride,
        )!;
    }
  }

  Path get _land => land;

  @override
  void paint(Canvas canvas, Size size) {
    switch (layer) {
      case _LandLayer.base:
        _paintOcean(canvas, size);
        _paintGraticule(canvas, size);
        _paintAtlas(canvas);
        _paintLandBase(canvas);
      case _LandLayer.fills:
        _paintCountries(canvas);
      case _LandLayer.relief:
        _paintLandRelief(canvas);

      case _LandLayer.overlay:
        if (colorMode == MapColorMode.political && zoom > 1) {
          _paintFineBorders(canvas);
        }
        _paintHighlightedBorders(canvas);
        _paintMarkersAndLabels(canvas);
        _paintFrame(canvas, size);
    }
  }

  void _paintAtlas(Canvas canvas) {
    for (final (label, lat, lon) in const [
      ('PASIFIK', -14.0, -126.0),
      ('ATLANTIK', 22.0, -41.0),
      ('HINDIA', -26.0, 76.0),
    ]) {
      final p = WorldMapView.latLonToOffset(lat, lon);
      final text = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            fontFamily: 'Cinzel',
            fontSize: 23,
            letterSpacing: 6,
            color: Color(0x99ffe6ae),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, p - Offset(text.width / 2, 0));
      text.dispose();
    }
    canvas.save();
    final point = WorldMapView.latLonToOffset(-44, -141);
    canvas.translate(point.dx, point.dy);
    final pen = Paint()
      ..color = const Color(0x99ebcb90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final radius in [52.0, 60.0, 63.0]) {
      canvas.drawCircle(Offset.zero, radius, pen);
    }
    for (var i = 0; i < 8; i++) {
      final r = i.isEven ? 82.0 : 44.0;
      canvas.drawPath(
        Path()
          ..moveTo(-10, -10)
          ..lineTo(0, -r)
          ..lineTo(10, -10),
        pen,
      );
      canvas.drawPath(
        Path()
          ..lineTo(0, -r)
          ..lineTo(10, -10)
          ..close(),
        Paint()..color = pen.color,
      );
      canvas.rotate(pi / 4);
    }
    canvas.restore();
  }

  void _paintOcean(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _MapPalette.oceanTop,
            _MapPalette.oceanMid,
            _MapPalette.oceanBottom,
          ],
          stops: [0.0, 0.5, 1.0],
        ).createShader(rect),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, 0.05),
          radius: 0.95,
          colors: [
            _MapPalette.oceanDeep.withValues(alpha: 0.38),
            Colors.transparent,
          ],
        ).createShader(rect),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.6, -0.75),
          radius: 0.85,
          colors: [Colors.white.withValues(alpha: 0.11), Colors.transparent],
        ).createShader(rect),
    );

    _paintWaves(canvas, size);

    final northH = size.height * 0.055;
    final northRect = Rect.fromLTWH(0, 0, size.width, northH);
    canvas.drawRect(
      northRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.36), Colors.transparent],
        ).createShader(northRect),
    );
    final southH = size.height * 0.09;
    final southRect = Rect.fromLTWH(
      0,
      size.height - southH,
      size.width,
      southH,
    );
    canvas.drawRect(
      southRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Colors.white.withValues(alpha: 0.40), Colors.transparent],
        ).createShader(southRect),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 1.25,
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.30)],
          stops: const [0.6, 1.0],
        ).createShader(rect),
    );
  }

  void _paintWaves(Canvas canvas, Size size) {
    final rng = Random(7);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.1;
    for (int i = 0; i < 520; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final len = 12 + rng.nextDouble() * 26;
      paint.color = Colors.white.withValues(
        alpha: 0.025 + rng.nextDouble() * 0.05,
      );
      final p = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + len * 0.25, y - 2.6, x + len * 0.5, y)
        ..quadraticBezierTo(x + len * 0.75, y + 2.6, x + len, y);
      canvas.drawPath(p, paint);
    }
  }

  void _paintGraticule(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1.0;
    final equatorPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = 1.4;

    for (double lon = -180; lon <= 180; lon += 30) {
      canvas.drawLine(
        WorldMapView.latLonToOffset(90, lon),
        WorldMapView.latLonToOffset(-90, lon),
        gridPaint,
      );
    }
    for (double lat = -60; lat <= 60; lat += 30) {
      canvas.drawLine(
        WorldMapView.latLonToOffset(lat, -180),
        WorldMapView.latLonToOffset(lat, 180),
        lat == 0 ? equatorPaint : gridPaint,
      );
    }

    final special = Paint()
      ..color = Colors.white.withValues(alpha: 0.075)
      ..strokeWidth = 1.0;
    for (final lat in const [23.44, -23.44, 66.56, -66.56]) {
      final a = WorldMapView.latLonToOffset(lat, -180);
      final b = WorldMapView.latLonToOffset(lat, 180);
      for (double x = a.dx; x < b.dx; x += 22) {
        canvas.drawLine(
          Offset(x, a.dy),
          Offset(min(x + 9, b.dx), a.dy),
          special,
        );
      }
    }

    for (double lon = -150; lon <= 150; lon += 30) {
      final p = WorldMapView.latLonToOffset(0, lon);
      final txt = lon == 0
          ? '0°'
          : '${lon.abs().toInt()}°${lon < 0 ? 'W' : 'E'}';
      _tick(canvas, txt, Offset(p.dx + 4, 12));
    }
    for (double lat = -60; lat <= 60; lat += 30) {
      final p = WorldMapView.latLonToOffset(lat, -180);
      final txt = lat == 0
          ? '0°'
          : '${lat.abs().toInt()}°${lat > 0 ? 'N' : 'S'}';
      _tick(canvas, txt, Offset(14, p.dy - 11));
    }
  }

  void _tick(Canvas canvas, String text, Offset at) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        // TextPainter does not inherit the theme. Use the local degree glyph.
        style: const TextStyle(
          fontFamily: 'SourceSans',
          fontSize: 8.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: Color(0x61ffffff),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at);
  }

  void _paintLandBase(Canvas canvas) {
    final land = _land;

    canvas.save();
    canvas.translate(2.5, 4);
    canvas.drawPath(
      land,
      Paint()..color = Colors.black.withValues(alpha: 0.20),
    );
    canvas.drawPath(
      land,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 7,
    );
    canvas.restore();

    for (final (double w, double a) in const [(10.0, 0.1), (4.0, 0.55)]) {
      canvas.drawPath(
        land,
        Paint()
          ..color = _MapPalette.shallow.withValues(alpha: a)
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = w,
      );
    }
  }

  void _paintLandRelief(Canvas canvas) {
    canvas.save();
    canvas.clipPath(_land);

    for (final (double w, double a) in const [
      (12.0, 0.05),
      (7.0, 0.06),
      (3.0, 0.07),
    ]) {
      canvas.drawPath(
        _land,
        Paint()
          ..color = Colors.black.withValues(alpha: a)
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = w,
      );
    }

    canvas.save();
    canvas.translate(1.3, 1.7);
    canvas.drawPath(
      _land,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.26)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 1.5,
    );
    canvas.restore();

    canvas.restore();
  }

  void _paintFrame(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = Paint()..style = PaintingStyle.stroke;
    final unit = (1 / zoom).clamp(.5, 4.0);
    for (final (inset, width, color) in const [
      (3.0, 6.0, night),
      (1.0, 1.4, brass),
      (4.5, .85, brass),
      (7.0, .6, rim),
    ]) {
      canvas.drawRect(
        rect.deflate(inset * unit),
        stroke
          ..color = color
          ..strokeWidth = width * unit,
      );
    }
    final tick = Paint()
      ..color = brass
      ..strokeWidth = unit;
    for (int i = 1; i < 72; i++) {
      final x = size.width * i / 72;
      final y = size.height * i / 36;
      final length = (i % 6 == 0 ? 8 : 4) * unit;
      for (final sign in [1, -1]) {
        final start = (sign == 1 ? 0 : size.height) + sign * unit;
        canvas.drawLine(
          Offset(x, start),
          Offset(x, start + sign * length),
          tick,
        );
        if (i < 36) {
          final edge = (sign == 1 ? 0 : size.width) + sign * unit;
          canvas.drawLine(
            Offset(edge, y),
            Offset(edge + sign * length, y),
            tick,
          );
        }
      }
    }
  }

  void _drawScriptParticle(Canvas canvas, Offset pt, Paint paint) {
    switch (writingScript) {
      case WritingScript.phonemicAlphabet:
        canvas.drawCircle(pt, 2.8, paint);
        break;
      case WritingScript.abugidaSyllabary:
        final d = Path()
          ..moveTo(pt.dx, pt.dy - 3.4)
          ..lineTo(pt.dx + 3.4, pt.dy)
          ..lineTo(pt.dx, pt.dy + 3.4)
          ..lineTo(pt.dx - 3.4, pt.dy)
          ..close();
        canvas.drawPath(d, paint);
        break;
      case WritingScript.logographic:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: pt, width: 5.2, height: 5.2),
            const Radius.circular(1.0),
          ),
          paint,
        );
        break;
    }
  }

  void _paintCountries(Canvas canvas) {
    final borderPaint = Paint()
      ..color = const Color(0xd02a211c)
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.0;

    final brightDot = Color.lerp(playerColor, Colors.white, 0.35)!;

    for (final country in countries) {
      final path = countryPaths[country.id];
      if (path == null) continue;
      final bounds = countryBounds[country.id];

      canvas.drawPath(
        path,
        Paint()
          ..color = _computeCountryFill(country)
          ..style = PaintingStyle.fill,
      );

      if (bounds != null && !bounds.isEmpty) {
        canvas.drawPath(
          path,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.12),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.10),
              ],
            ).createShader(bounds),
        );
      }

      if (colorMode == MapColorMode.political &&
          bounds != null &&
          world.administered(country.id)) {
        canvas.save();
        canvas.clipPath(path);
        final ink = Paint()
          ..color = const Color(0x44fff0cb)
          ..strokeWidth = 1.05;
        for (double x = bounds.left - bounds.height; x < bounds.right; x += 9) {
          canvas.drawLine(
            Offset(x, bounds.bottom),
            Offset(x + bounds.height, bounds.top),
            ink,
          );
        }
        canvas.restore();
      }
      final division = atlas1900[country.id]?.divisionOf != null;
      borderPaint
        ..strokeWidth = division
            ? .48
            : colorMode == MapColorMode.political
            ? .76
            : 1.5
        ..color = division ? const Color(0x66382b20) : const Color(0xe6382b20);
      canvas.drawPath(path, borderPaint);

      if (country.totalSpeakers > 0 &&
          colorMode == MapColorMode.hegemony &&
          bounds != null) {
        final dotCount = (country.adoptionRatio * 35).clamp(2, 35).toInt();
        final seededRng = Random(country.id.hashCode);

        canvas.save();
        canvas.clipPath(path);
        final dotPaint = Paint()..color = brightDot.withValues(alpha: 0.85);

        for (int i = 0; i < dotCount; i++) {
          final dx = bounds.left + seededRng.nextDouble() * bounds.width;
          final dy = bounds.top + seededRng.nextDouble() * bounds.height;
          _drawScriptParticle(canvas, Offset(dx, dy), dotPaint);
        }
        canvas.restore();
      }
    }
  }

  // Re-ink the cached atlas at screen resolution. A thin paper-coloured
  // keyline keeps the borders distinct from the topographic relief.
  void _paintFineBorders(Canvas canvas) {
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    for (final entry in countryPaths.entries) {
      final division = atlas1900[entry.key]?.divisionOf != null;
      if (!division) {
        canvas.drawPath(
          entry.value,
          outline
            ..color = const Color(0x99ffe5b0)
            ..strokeWidth = 2.4 / zoom,
        );
      }
      canvas.drawPath(
        entry.value,
        outline
          ..color = division ? const Color(0x993a3126) : const Color(0xff483424)
          ..strokeWidth = (division ? .8 : 1.25) / zoom,
      );
    }
  }

  void _paintHighlightedBorders(Canvas canvas) {
    for (final country in countries) {
      final path = countryPaths[country.id];
      if (path == null) continue;

      if (country.isBorderClosed || world.of(country.id).conflict(year)) {
        canvas.drawPath(
          path,
          Paint()
            ..color = _MapPalette.closedBorder.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = (5 / zoom).clamp(.6, 6.5)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.5 / zoom),
        );
        canvas.drawPath(
          path,
          Paint()
            ..color = _MapPalette.closedBorder
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = (1.8 / zoom).clamp(.3, 3.0),
        );
      }
    }

    for (final country in countries) {
      if (country.id != selectedCountryId) continue;
      final path = countryPaths[country.id];
      if (path == null) continue;

      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xcf4f3317)
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = (4.7 / zoom).clamp(.7, 6.5),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = country.isBorderClosed
              ? _MapPalette.closedBorder
              : _MapPalette.selectedBorder
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = (2.6 / zoom).clamp(.4, 3.6),
      );
    }
  }

  void _paintMarkersAndLabels(Canvas canvas) {
    if (colorMode == MapColorMode.political) {
      drawPoliticalLabels(
        canvas,
        countries,
        zoom,
        world,
        selectedCountryId,
        WorldMapView.latLonToOffset,
        clearances,
      );
    }
    for (final country in countries) {
      final anchor = WorldMapView.latLonToOffset(
        country.labelCoord[0],
        country.labelCoord[1],
      );

      if (country.hasCrisis) _drawCrisisMarker(canvas, anchor);
      if (colorMode == MapColorMode.political) continue;
      if (!isZoomedIn &&
          country.id != selectedCountryId &&
          country.totalSpeakers == 0) {
        continue;
      }
      if (zoom > 2 || country.id == selectedCountryId) {
        _drawTransitBadges(canvas, anchor, country);
      }
      _drawLabel(canvas, anchor, country);
    }
  }

  void _drawCrisisMarker(Canvas canvas, Offset anchor) {
    final diamond = Path()
      ..moveTo(anchor.dx, anchor.dy - 24)
      ..lineTo(anchor.dx + 9, anchor.dy - 15)
      ..lineTo(anchor.dx, anchor.dy - 6)
      ..lineTo(anchor.dx - 9, anchor.dy - 15)
      ..close();

    canvas.drawPath(
      diamond,
      Paint()
        ..color = _MapPalette.crisis.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(diamond, Paint()..color = _MapPalette.crisis);
    canvas.drawPath(
      diamond,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 1.4,
    );

    final tp = _iconGlyph(Icons.priority_high_rounded, 11);
    tp.paint(
      canvas,
      Offset(anchor.dx - tp.width / 2, anchor.dy - 15 - tp.height / 2),
    );
  }

  /// Menggambar lencana stasiun/pelabuhan/bandara. Bila simpul teknologinya
  /// di Tech Tree belum dibuka, lencana tampak redup/terkunci.
  void _drawTransitBadges(Canvas canvas, Offset anchor, Country country) {
    final closed = country.isBorderClosed;

    void badge(Offset pos, IconData icon, Color unlockedColor, bool unlocked) {
      final color = closed
          ? _MapPalette.crisis
          : (unlocked ? unlockedColor : _MapPalette.lockedBadge);
      _drawIconDisc(
        canvas,
        pos,
        radius: 7.5,
        color: color,
        icon: icon,
        iconSize: 9.5,
        borderWidth: 1.3,
        dimmed: !unlocked && !closed,
      );
    }

    if (country.hasMajorAirport && country.hasMajorSeaport) {
      badge(
        Offset(anchor.dx - 8.5, anchor.dy - 2),
        Icons.flight_rounded,
        _MapPalette.airport,
        airUnlocked,
      );
      badge(
        Offset(anchor.dx + 8.5, anchor.dy - 2),
        Icons.directions_boat_rounded,
        _MapPalette.seaport,
        seaUnlocked,
      );
    } else if (country.hasMajorAirport) {
      badge(
        Offset(anchor.dx, anchor.dy - 2),
        Icons.flight_rounded,
        _MapPalette.airport,
        airUnlocked,
      );
    } else if (country.hasMajorSeaport) {
      badge(
        Offset(anchor.dx, anchor.dy - 2),
        Icons.directions_boat_rounded,
        _MapPalette.seaport,
        seaUnlocked,
      );
    } else {
      badge(
        Offset(anchor.dx, anchor.dy - 2),
        Icons.train_rounded,
        _MapPalette.landport,
        landUnlocked,
      );
    }
  }

  static final Map<String, (TextPainter, TextPainter)> _labelCache = {};

  void _drawLabel(Canvas canvas, Offset anchor, Country country) {
    final ratioPct = (country.adoptionRatio * 100);
    final displayTitle = isZoomedIn ? country.name : country.id;
    final statusTag = switch (country.officialStatus) {
      OfficialLanguageStatus.unrecognized => '',
      OfficialLanguageStatus.commercialAccess => '[N] ',
      OfficialLanguageStatus.electiveCurriculum =>
        '[${writingScript.badgeGlyph}·K] ',
      OfficialLanguageStatus.coOfficialState =>
        '[★${writingScript.badgeGlyph}] ',
    };
    final labelText = ratioPct >= 0.5
        ? '$statusTag$displayTitle (${ratioPct.toStringAsFixed(0)}%)'
        : '$statusTag$displayTitle';

    final fontSize = isZoomedIn ? 11.0 : 13.0;
    final active = country.totalSpeakers > 0;
    final isCoOfficial =
        country.officialStatus == OfficialLanguageStatus.coOfficialState;
    final key = '$labelText|$fontSize|$active|$isCoOfficial';

    var pair = _labelCache[key];
    if (pair == null) {
      if (_labelCache.length > 1200) _labelCache.clear();
      final outline = TextPainter(
        text: TextSpan(
          text: labelText,
          style: TextStyle(
            fontFamily: 'SourceSans',
            fontFamilyFallback: atlasFallbacks,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.round
              ..strokeWidth = 2.6
              ..color = Colors.black.withValues(alpha: 0.65),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final fill = TextPainter(
        text: TextSpan(
          text: labelText,
          style: TextStyle(
            fontFamily: 'SourceSans',
            fontFamilyFallback: atlasFallbacks,
            color: isCoOfficial
                ? const Color(0xFF69F0AE)
                : (active ? _MapPalette.labelActive : Colors.white),
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      pair = (outline, fill);
      _labelCache[key] = pair;
    }

    final pos = Offset(anchor.dx - pair.$2.width / 2, anchor.dy + 8);
    pair.$1.paint(canvas, pos);
    pair.$2.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _StaticLandPainter old) {
    if (old.pathsVersion != pathsVersion) return true;
    switch (layer) {
      case _LandLayer.base:
      case _LandLayer.relief:
        return false;
      case _LandLayer.fills:
        return old.signature != signature ||
            old.colorMode != colorMode ||
            old.playerFamily != playerFamily ||
            old.playerColor != playerColor ||
            old.writingScript != writingScript;
      case _LandLayer.overlay:
        return !listEquals(old.clearances, clearances) ||
            old.signature != signature ||
            old.colorMode != colorMode ||
            old.selectedCountryId != selectedCountryId ||
            old.zoom != zoom ||
            old.writingScript != writingScript ||
            old.landUnlocked != landUnlocked ||
            old.seaUnlocked != seaUnlocked ||
            old.airUnlocked != airUnlocked;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  PAINTER RUTE TRANSMISI (ANIMASI)
// ─────────────────────────────────────────────────────────────────────────────

class _Craft {
  final List<Path> body;
  final List<Path> accents;
  const _Craft(this.body, this.accents);
}

class _RouteGeom {
  final Path path;
  final Offset start;
  final Offset end;
  final double shift;
  final ui.PathMetric _metric;
  final double length;

  _RouteGeom._(this.path, this.start, this.end, this.shift, this._metric)
    : length = _metric.length;

  static _RouteGeom? make(
    Path path,
    Offset start,
    Offset end, {
    double shift = 0,
  }) {
    final it = path.computeMetrics().iterator;
    if (!it.moveNext()) return null;
    final m = it.current;
    if (m.length < 1) return null;
    return _RouteGeom._(path, start, end, shift, m);
  }

  ui.Tangent _at(double t) =>
      _metric.getTangentForOffset((t.clamp(0.0, 1.0) * length).toDouble()) ??
      ui.Tangent(start, const Offset(1, 0));

  Offset pointAt(double t) => _at(t).position;

  double angleAt(double t) {
    final v = _at(t).vector;
    return atan2(v.dy, v.dx);
  }
}

class _TrackedArc {
  TransmissionArc arc;
  final double startedAt;
  bool live = true;
  double? endAt;
  _RouteGeom? geom;
  SeaRouter? geomRouter;
  _TrackedArc(this.arc, this.startedAt);
}

class _RouteTracker {
  final Stopwatch _sw = Stopwatch()..start();
  final Map<String, _TrackedArc> items = {};

  double get now => _sw.elapsedMicroseconds / 1e6;

  bool get isEmpty => items.isEmpty;

  static String keyOf(TransmissionArc a) =>
      '${a.fromLat},${a.fromLon}>${a.toLat},${a.toLon}'
      '|${a.routeType}|${a.isRivalCounter}|${a.rivalColor}';

  void sync(List<TransmissionArc> arcs) {
    for (final it in items.values) {
      it.live = false;
    }
    for (final a in arcs) {
      final k = keyOf(a);
      final ex = items[k];
      if (ex != null) {
        ex.arc = a;
        ex.live = true;
        ex.endAt = null;
      } else {
        items[k] = _TrackedArc(a, now);
      }
    }
  }
}

class _ActiveRoutesPainter extends CustomPainter {
  final _RouteTracker tracker;
  final SeaRouter? seaRouter;
  final Color playerColor;
  final PhonologyStyle phonologyStyle;
  final LanguageDoctrine doctrine;

  _ActiveRoutesPainter({
    required this.tracker,
    required Listenable repaint,
    this.seaRouter,
    required this.playerColor,
    required this.phonologyStyle,
    required this.doctrine,
  }) : super(repaint: repaint);

  static const double airSpeed = 240;
  static const double landSpeed = 100;
  static const double seaSpeed = 55;
  static const double counterSpeedFactor = 1.25;
  static const double arrivalPause = 0.9;

  double _speedFor(TransmissionArc arc) {
    double base = arc.routeType == RouteType.air
        ? airSpeed
        : (arc.routeType == RouteType.sea ? seaSpeed : landSpeed);
    if (!arc.isRivalCounter && arc.rivalColor == null) {
      if (doctrine == LanguageDoctrine.tradePidgin &&
          arc.routeType == RouteType.sea) {
        base *= 1.25;
      } else if (phonologyStyle == PhonologyStyle.harmonicAgglutinative &&
          arc.routeType == RouteType.land) {
        base *= 1.25;
      }
    }
    return arc.isRivalCounter ? base * counterSpeedFactor : base;
  }

  static final _Craft _plane = _Craft(
    [
      Path()
        ..moveTo(3, -1.8)
        ..lineTo(-3, -11.5)
        ..lineTo(-6, -11.5)
        ..lineTo(-4, -1.8)
        ..close(),
      Path()
        ..moveTo(3, 1.8)
        ..lineTo(-3, 11.5)
        ..lineTo(-6, 11.5)
        ..lineTo(-4, 1.8)
        ..close(),
      Path()
        ..moveTo(-7.5, -1)
        ..lineTo(-11, -5)
        ..lineTo(-12.8, -5)
        ..lineTo(-10, -0.8)
        ..close(),
      Path()
        ..moveTo(-7.5, 1)
        ..lineTo(-11, 5)
        ..lineTo(-12.8, 5)
        ..lineTo(-10, 0.8)
        ..close(),
      Path()
        ..moveTo(12, 0)
        ..cubicTo(9, -2.4, -6, -2.2, -10, -0.8)
        ..lineTo(-10, 0.8)
        ..cubicTo(-6, 2.2, 9, 2.4, 12, 0)
        ..close(),
    ],
    [
      Path()..addOval(
        Rect.fromCenter(center: const Offset(7, 0), width: 4, height: 2.4),
      ),
      Path()..addOval(
        Rect.fromCenter(center: const Offset(-1, -6), width: 3.2, height: 2),
      ),
      Path()..addOval(
        Rect.fromCenter(center: const Offset(-1, 6), width: 3.2, height: 2),
      ),
    ],
  );

  static final _Craft _ship = _Craft(
    [
      Path()
        ..moveTo(13, 0)
        ..quadraticBezierTo(9, -5.5, -1, -5.5)
        ..lineTo(-10, -5.5)
        ..lineTo(-10, 5.5)
        ..lineTo(-1, 5.5)
        ..quadraticBezierTo(9, 5.5, 13, 0)
        ..close(),
      Path()..addRRect(
        RRect.fromLTRBR(-8, -3.2, 2, 3.2, const Radius.circular(1.5)),
      ),
    ],
    [
      Path()..addOval(
        Rect.fromCenter(center: const Offset(-3, 0), width: 3.8, height: 3.8),
      ),
      Path()..addRect(const Rect.fromLTRB(5, -0.6, 9, 0.6)),
    ],
  );

  static final _Craft _loco = _Craft(
    [
      Path()
        ..moveTo(-9, -3.6)
        ..lineTo(7, -3.6)
        ..lineTo(11.5, -1.6)
        ..lineTo(11.5, 1.6)
        ..lineTo(7, 3.6)
        ..lineTo(-9, 3.6)
        ..close(),
    ],
    [
      Path()..addRect(const Rect.fromLTRB(4.2, -2.3, 7.6, 2.3)),
      Path()..addOval(
        Rect.fromCenter(center: const Offset(10.4, 0), width: 1.8, height: 1.8),
      ),
    ],
  );

  static final _Craft _car = _Craft(
    [
      Path()..addRRect(
        RRect.fromLTRBR(-6.5, -3.2, 6.5, 3.2, const Radius.circular(1.6)),
      ),
    ],
    [
      Path()..addRect(const Rect.fromLTRB(-4.5, -1.2, -1.5, 1.2)),
      Path()..addRect(const Rect.fromLTRB(1.5, -1.2, 4.5, 1.2)),
    ],
  );

  static Path _dashed(Path src, double dash, double gap, double phase) {
    final out = Path();
    final period = dash + gap;
    for (final m in src.computeMetrics()) {
      for (double d = (phase % period) - period; d < m.length; d += period) {
        final s = d.clamp(0.0, m.length).toDouble();
        final e = (d + dash).clamp(0.0, m.length).toDouble();
        if (e > s) out.addPath(m.extractPath(s, e), Offset.zero);
      }
    }
    return out;
  }

  static double _smooth(double x) {
    final c = x < 0 ? 0.0 : (x > 1 ? 1.0 : x);
    return c * c * (3 - 2 * c);
  }

  static double _bank(_RouteGeom g, double t) {
    final d = 14.0 / g.length;
    final a1 = g.angleAt(t - d);
    final a2 = g.angleAt(t + d);
    var diff = a2 - a1;
    while (diff > pi) {
      diff -= 2 * pi;
    }
    while (diff < -pi) {
      diff += 2 * pi;
    }
    return diff;
  }

  _RouteGeom? _buildGeom(TransmissionArc arc) {
    final start = WorldMapView.latLonToOffset(arc.fromLat, arc.fromLon);
    final end = WorldMapView.latLonToOffset(arc.toLat, arc.toLon);
    final isAir = arc.routeType == RouteType.air;
    final isSea = arc.routeType == RouteType.sea;

    final router = seaRouter;
    if (isSea && router != null) {
      final pts = router.route(start, end);
      if (pts != null && pts.length >= 2) {
        final p = Path()..moveTo(pts.first.dx, pts.first.dy);
        double minX = pts.first.dx;
        double maxX = pts.first.dx;
        for (int i = 1; i < pts.length; i++) {
          p.lineTo(pts[i].dx, pts[i].dy);
          minX = min(minX, pts[i].dx);
          maxX = max(maxX, pts[i].dx);
        }
        double shift = 0;
        if (maxX > WorldMapView.mapWidth) {
          shift = -WorldMapView.mapWidth;
        } else if (minX < 0) {
          shift = WorldMapView.mapWidth;
        }
        return _RouteGeom.make(p, pts.first, pts.last, shift: shift);
      }
    }

    final control = Offset(
      (start.dx + end.dx) / 2,
      ((start.dy + end.dy) / 2) - (isAir ? 65 : (isSea ? -35 : 20)),
    );
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    return _RouteGeom.make(path, start, end);
  }

  static void _inFrame(
    Canvas canvas,
    Offset pos,
    double angle,
    double scale,
    double scaleY,
    VoidCallback body,
  ) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);
    canvas.scale(scale, scale * scaleY);
    body();
    canvas.restore();
  }

  static void _drawCraft(
    Canvas canvas,
    _Craft craft,
    Offset pos,
    double angle, {
    required double scale,
    double scaleY = 1.0,
    required Color fill,
    required Color stroke,
    required Color accent,
    Offset shadow = Offset.zero,
  }) {
    if (shadow != Offset.zero) {
      canvas.save();
      canvas.translate(pos.dx + shadow.dx, pos.dy + shadow.dy);
      canvas.rotate(angle);
      canvas.scale(scale, scale * scaleY);
      final sp = Paint()..color = Colors.black.withValues(alpha: 0.26);
      for (final p in craft.body) {
        canvas.drawPath(p, sp);
      }
      canvas.restore();
    }

    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);
    canvas.scale(scale, scale * scaleY);
    final fillPaint = Paint()..color = fill;
    final strokePaint = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.2;
    for (final p in craft.body) {
      canvas.drawPath(p, fillPaint);
      canvas.drawPath(p, strokePaint);
    }
    final accentPaint = Paint()..color = accent;
    for (final p in craft.accents) {
      canvas.drawPath(p, accentPaint);
    }
    canvas.restore();
  }

  static void _drawWake(Canvas canvas, Offset pos, double angle, double now) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);
    final a = 0.35 + 0.15 * sin(now * 4);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6;
    for (final s in const [-1.0, 1.0]) {
      line.color = Colors.white.withValues(alpha: a);
      canvas.drawLine(Offset(-10, s * 4), Offset(-26, s * 10), line);
      line.color = Colors.white.withValues(alpha: a * 0.45);
      canvas.drawLine(Offset(-10, s * 4), Offset(-34, s * 14), line);
    }
    final ph = (now * 1.6) % 1.0;
    for (int k = 0; k < 5; k++) {
      final f = (k + ph) / 5;
      canvas.drawCircle(
        Offset(-11 - 24 * f, 0),
        2.6 * (1 - f) + 0.4,
        Paint()..color = Colors.white.withValues(alpha: 0.55 * (1 - f)),
      );
    }
    canvas.restore();
  }

  static void _drawSmoke(
    Canvas canvas, {
    required Offset origin,
    required double now,
    required double drift,
    required double maxR,
  }) {
    for (int k = 0; k < 4; k++) {
      final f = (now * 0.8 + k / 4) % 1.0;
      canvas.drawCircle(
        Offset(origin.dx - drift * f, origin.dy + 2.4 * sin(f * 6 + k)),
        1.4 + maxR * f,
        Paint()
          ..color = const Color(0xFFECEFF1).withValues(alpha: 0.5 * (1 - f)),
      );
    }
  }

  static void _drawArrowHead(Canvas canvas, Offset tip, double angle, Color c) {
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(angle);
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(-12, -6.5)
      ..lineTo(-8.5, 0)
      ..lineTo(-12, 6.5)
      ..close();
    canvas.drawPath(p, Paint()..color = c);
    canvas.drawPath(
      p,
      Paint()
        ..color = const Color(0xFF111111)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 1.1,
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final now = tracker.now;
    final finished = <String>[];

    for (final entry in tracker.items.entries) {
      final tr = entry.value;

      var geom = tr.geom;
      if (geom == null || tr.geomRouter != seaRouter) {
        geom = _buildGeom(tr.arc);
        tr.geom = geom;
        tr.geomRouter = seaRouter;
      }
      if (geom == null) {
        if (!tr.live) finished.add(entry.key);
        continue;
      }

      final elapsed = now - tr.startedAt;

      if (!tr.live) {
        final cycle = geom.length / _speedFor(tr.arc) + arrivalPause;
        tr.endAt ??= tr.startedAt + ((elapsed / cycle).floor() + 1) * cycle;
        if (now >= tr.endAt!) {
          finished.add(entry.key);
          continue;
        }
      }

      if (geom.shift != 0) {
        canvas.save();
        canvas.translate(geom.shift, 0);
        _paintArc(canvas, tr.arc, geom, elapsed, now);
        canvas.restore();
      }
      _paintArc(canvas, tr.arc, geom, elapsed, now);
    }

    for (final k in finished) {
      tracker.items.remove(k);
    }
  }

  void _paintArc(
    Canvas canvas,
    TransmissionArc arc,
    _RouteGeom g,
    double elapsed,
    double now,
  ) {
    final start = g.start;
    final end = g.end;
    final arcPath = g.path;
    final isAir = arc.routeType == RouteType.air;
    final isSea = arc.routeType == RouteType.sea;
    final isLand = !isAir && !isSea;
    final isCounter = arc.isRivalCounter;
    final isRival = isCounter || arc.rivalColor != null;

    final pulse = (now % 2.4) / 2.4;

    final travel = g.length / _speedFor(arc);
    final local = elapsed % (travel + arrivalPause);
    final moving = local < travel;
    final t = moving ? local / travel : 1.0;
    final after = moving ? -1.0 : (local - travel) / arrivalPause;
    final before = (moving && local < 0.7) ? local / 0.7 : -1.0;

    final Color routeColor;
    if (arc.rivalColor != null) {
      routeColor = arc.rivalColor!;
    } else if (isCounter) {
      routeColor = _MapPalette.routeRival;
    } else {
      routeColor = playerColor;
    }

    if (isLand) {
      canvas.drawPath(
        _dashed(arcPath, 1.5, 5.5, 0),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.30)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = 7.0,
      );
    }

    canvas.drawPath(
      arcPath,
      Paint()
        ..color = routeColor.withValues(alpha: isRival ? 0.34 : 0.30)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = isRival ? 8.5 : 7.0,
    );

    if (isRival) {
      canvas.drawPath(
        _dashed(arcPath, 11, 7, pulse * 54),
        Paint()
          ..color = routeColor.withValues(alpha: 0.95)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = 2.8,
      );
    } else {
      canvas.drawPath(
        arcPath,
        Paint()
          ..color = routeColor.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 1.8,
      );
      final (double dashLen, double gapLen) = switch (phonologyStyle) {
        PhonologyStyle.analyticIsolating => (3.0, 14.0),
        PhonologyStyle.harmonicAgglutinative => (6.5, 7.5),
        PhonologyStyle.tonalMelodic => (2.5, 9.0),
      };
      canvas.drawPath(
        _dashed(arcPath, dashLen, gapLen, pulse * 34),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.88)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.2,
      );
    }

    if (isRival) {
      canvas.drawCircle(start, 5.2, Paint()..color = const Color(0xFF111111));
      canvas.drawCircle(
        start,
        5.2,
        Paint()
          ..color = routeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    } else {
      canvas.drawCircle(start, 3.6, Paint()..color = routeColor);
      canvas.drawCircle(
        start,
        3.6,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    if (before >= 0) {
      canvas.drawCircle(
        start,
        4 + 18 * before,
        Paint()
          ..color = routeColor.withValues(alpha: (1 - before) * 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4 * (1 - before) + 0.6,
      );
    }

    if (isRival) {
      for (final phase in [pulse, (pulse + 0.5) % 1.0]) {
        canvas.drawCircle(
          end,
          6 + 16 * phase,
          Paint()
            ..color = routeColor.withValues(alpha: (1 - phase) * 0.7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
      }
      final cross = Paint()
        ..color = routeColor.withValues(alpha: 0.9)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      canvas.save();
      canvas.translate(end.dx, end.dy);
      canvas.rotate(now * 0.9);
      canvas.drawLine(const Offset(-11, 0), const Offset(-5, 0), cross);
      canvas.drawLine(const Offset(5, 0), const Offset(11, 0), cross);
      canvas.drawLine(const Offset(0, -11), const Offset(0, -5), cross);
      canvas.drawLine(const Offset(0, 5), const Offset(0, 11), cross);
      canvas.restore();
      _drawArrowHead(canvas, end, g.angleAt(1.0), routeColor);
    } else {
      canvas.drawCircle(
        end,
        5 + 11 * pulse,
        Paint()
          ..color = routeColor.withValues(alpha: (1 - pulse) * 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }

    if (after >= 0) {
      final fade = 1 - after;
      canvas.drawCircle(
        end,
        6 + 30 * after,
        Paint()
          ..color = routeColor.withValues(alpha: fade * 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2 * fade + 0.8,
      );
      if (isRival) {
        canvas.drawCircle(
          end,
          8 + 12 * after,
          Paint()..color = routeColor.withValues(alpha: fade * 0.35),
        );
      }
      final ray = Paint()
        ..color = (isRival ? routeColor : Colors.white).withValues(alpha: fade)
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.0;
      for (int i = 0; i < 8; i++) {
        final a = i * pi / 4 + (isRival ? pi / 8 : 0);
        final r0 = 8 + 18 * after;
        final r1 = r0 + 5 * fade + 1;
        canvas.drawLine(
          end + Offset(cos(a) * r0, sin(a) * r0),
          end + Offset(cos(a) * r1, sin(a) * r1),
          ray,
        );
      }
    }

    final fill = isRival ? routeColor : Colors.white;
    final stroke = isRival ? const Color(0xFF111111) : routeColor;
    final accent = isRival ? Colors.white : routeColor;

    if (!moving) return;

    final pos = g.pointAt(t);
    final angle = g.angleAt(t);

    final dist = t * g.length;
    final env = min(
      _smooth(dist / 45),
      _smooth((g.length - dist) / 45),
    ).toDouble();

    if (isRival) {
      canvas.drawCircle(
        pos,
        11 + 8 * pulse,
        Paint()
          ..color = routeColor.withValues(alpha: (1 - pulse) * 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    } else if (phonologyStyle == PhonologyStyle.tonalMelodic) {
      canvas.drawCircle(
        pos,
        8 + 10 * pulse,
        Paint()
          ..color = routeColor.withValues(alpha: (1 - pulse) * 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    if (isAir) {
      for (int k = 1; k <= 9; k++) {
        final tt = t - k * 9.0 / g.length;
        if (tt < 0) break;
        canvas.drawCircle(
          g.pointAt(tt),
          2.6 - k * 0.2,
          Paint()..color = Colors.white.withValues(alpha: 0.55 - k * 0.055),
        );
      }
      final alt = sin(pi * t);
      final roll = cos((_bank(g, t) * 2.2).clamp(-1.0, 1.0).toDouble());
      final scale = (1.0 + 0.35 * alt) * (0.55 + 0.45 * env);
      _drawCraft(
        canvas,
        _plane,
        pos,
        angle,
        scale: scale,
        scaleY: roll,
        fill: fill,
        stroke: stroke,
        accent: accent,
        shadow: Offset(3 + 9 * alt, 5 + 11 * alt),
      );
      _inFrame(canvas, pos, angle, scale, roll, () {
        final flick = 0.6 + 0.4 * sin(now * 34);
        canvas.drawCircle(
          const Offset(-14.4, 0),
          3.6 * flick,
          Paint()..color = const Color(0xFFFFB74D).withValues(alpha: 0.28),
        );
        canvas.drawCircle(
          const Offset(-13.6, 0),
          1.6 * flick + 0.4,
          Paint()
            ..color = const Color(0xFFFFE0B2).withValues(alpha: 0.9 * flick),
        );
        if (sin(now * 7) > 0.2) {
          canvas.drawCircle(
            const Offset(-4.8, -11.5),
            1.5,
            Paint()..color = const Color(0xFFFF5252),
          );
          canvas.drawCircle(
            const Offset(-4.8, 11.5),
            1.5,
            Paint()..color = const Color(0xFF69F0AE),
          );
        }
      });
    } else if (isSea) {
      canvas.drawCircle(
        pos,
        9 + 15 * pulse,
        Paint()
          ..color = Colors.white.withValues(alpha: (1 - pulse) * 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      _drawWake(canvas, pos, angle, now);
      final scale = (1.05 + 0.03 * sin(now * 3.2)) * (0.6 + 0.4 * env);
      final roll = 1.0 - 0.07 * sin(now * 2.3);
      final heading = angle + 0.04 * sin(now * 2.1);
      _drawCraft(
        canvas,
        _ship,
        pos,
        heading,
        scale: scale,
        scaleY: roll,
        fill: fill,
        stroke: stroke,
        accent: accent,
        shadow: const Offset(1.5, 2.5),
      );
      _inFrame(canvas, pos, heading, scale, roll, () {
        final bow = Paint()
          ..color = Colors.white.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.4;
        canvas.drawLine(const Offset(12.5, -1.5), const Offset(7.5, -6.8), bow);
        canvas.drawLine(const Offset(12.5, 1.5), const Offset(7.5, 6.8), bow);
        _drawSmoke(
          canvas,
          origin: const Offset(-3, 0),
          now: now,
          drift: 16,
          maxR: 3.2,
        );
      });
    } else {
      final carScale = 0.6 + 0.4 * env;
      final dt = 15.0 / g.length;
      for (int k = 3; k >= 1; k--) {
        final tt = t - k * dt;
        if (tt < 0) continue;
        _drawCraft(
          canvas,
          _car,
          g.pointAt(tt),
          g.angleAt(tt) + 0.03 * sin(now * 6 + k * 1.3),
          scale: carScale,
          fill: fill,
          stroke: stroke,
          accent: accent,
          shadow: const Offset(1.2, 2.2),
        );
      }
      final locoScale = 1.05 * carScale;
      _drawCraft(
        canvas,
        _loco,
        pos,
        angle,
        scale: locoScale,
        fill: fill,
        stroke: stroke,
        accent: accent,
        shadow: const Offset(1.2, 2.2),
      );
      _inFrame(canvas, pos, angle, locoScale, 1.0, () {
        final beamColor = isRival ? routeColor : const Color(0xFFFFF59D);
        final beam = Path()
          ..moveTo(11.5, 0)
          ..lineTo(33, -8)
          ..lineTo(33, 8)
          ..close();
        canvas.drawPath(
          beam,
          Paint()
            ..shader = LinearGradient(
              colors: [
                beamColor.withValues(alpha: 0.42 + 0.08 * sin(now * 9)),
                Colors.transparent,
              ],
            ).createShader(const Rect.fromLTWH(11, -9, 22, 18)),
        );
        _drawSmoke(
          canvas,
          origin: const Offset(2, 0),
          now: now,
          drift: 18,
          maxR: 2.6,
        );
      });
    }

    if (isCounter) {
      _drawIconDisc(
        canvas,
        pos.translate(0, -19 + 2.2 * sin(now * 6)),
        radius: 7.5,
        color: routeColor,
        icon: Icons.shield_rounded,
        iconSize: 9.5,
        borderWidth: 1.4,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ActiveRoutesPainter oldDelegate) =>
      oldDelegate.tracker != tracker ||
      oldDelegate.seaRouter != seaRouter ||
      oldDelegate.playerColor != playerColor ||
      oldDelegate.phonologyStyle != phonologyStyle ||
      oldDelegate.doctrine != doctrine;
}

// ─────────────────────────────────────────────────────────────────────────────
//  BUBBLE PENANDA PETA
// ─────────────────────────────────────────────────────────────────────────────

class _CleanMapPinBubble extends StatefulWidget {
  final MapBubble bubble;
  final Color playerColor;
  final PhonologyStyle phonologyStyle;
  final ValueListenable<double> clock;
  final VoidCallback? onTap;

  const _CleanMapPinBubble({
    required this.bubble,
    required this.playerColor,
    required this.phonologyStyle,
    required this.clock,
    this.onTap,
  });

  @override
  State<_CleanMapPinBubble> createState() => _CleanMapPinBubbleState();
}

class _CleanMapPinBubbleState extends State<_CleanMapPinBubble>
    with SingleTickerProviderStateMixin {
  static const double box = 112;
  static const double _core = 46;
  static const double _hit = 84;

  late final AnimationController _spawn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..forward();
  late final Animation<double> _pop = CurvedAnimation(
    parent: _spawn,
    curve: Curves.elasticOut,
  );

  late final double _phase = (widget.bubble.id.hashCode.abs() % 100) / 100;
  bool _down = false;

  @override
  void dispose() {
    _spawn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon) = switch (widget.bubble.type) {
      BubbleType.purism => (const Color(0xffa23b28), Icons.gavel_rounded),
      BubbleType.dialectWarning => (
        const Color(0xff70436b),
        Icons.menu_book_rounded,
      ),
      BubbleType.rivalBacklash => (
        const Color(0xffac5429),
        Icons.shield_rounded,
      ),
      BubbleType.origin => (widget.playerColor, Icons.flag_rounded),
      BubbleType.trend => (
        const Color(0xFF00897B),
        widget.phonologyStyle == PhonologyStyle.tonalMelodic
            ? Icons.music_note_rounded
            : Icons.handshake_rounded,
      ),
    };

    final core = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: SizedBox(
        width: box,
        height: _hit,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: _down ? 0.86 : 1.0,
              duration: const Duration(milliseconds: 90),
              child: Container(
                width: _core,
                height: _core,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.3, -0.45),
                    colors: [Color.lerp(color, pine, .34)!, night],
                  ),
                  border: Border.all(color: brass, width: 2.0),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.55),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                    const BoxShadow(
                      color: Colors.black38,
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(icon, size: 22, color: ivory),
              ),
            ),
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: night,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: color.withValues(alpha: 0.8),
                  width: 1.2,
                ),
              ),
              child: Text(
                '${widget.bubble.headline} +${widget.bubble.rewardCIP}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return ScaleTransition(
      scale: _pop,
      child: AnimatedBuilder(
        animation: widget.clock,
        child: core,
        builder: (context, coreChild) {
          final t = (widget.clock.value + _phase) % 1.0;
          final a = t * 2 * pi;
          return Transform.translate(
            offset: Offset(0, -3.5 * sin(a)),
            child: Center(child: coreChild),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SOROTAN NEGARA SASARAN & PENANDA PANGKALAN
// ─────────────────────────────────────────────────────────────────────────────

class _HoverPainter extends CustomPainter {
  final Path path;
  final Color color;
  final double zoom;
  const _HoverPainter({
    required this.path,
    required this.color,
    required this.zoom,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.30));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (2.5 / zoom).clamp(.4, 4.0)
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _HoverPainter old) =>
      old.path != path || old.color != color || old.zoom != zoom;
}

class _BaseMarkerPin extends StatelessWidget {
  final BaseMarker marker;
  final bool showLabel;
  const _BaseMarkerPin({required this.marker, required this.showLabel});

  @override
  Widget build(BuildContext context) {
    final m = marker;
    final isPlayer =
        m.kind == BaseMarkerKind.playerHub ||
        m.kind == BaseMarkerKind.playerWing;
    final isHub =
        m.kind == BaseMarkerKind.playerHub || m.kind == BaseMarkerKind.rivalHub;
    final isLandmark = m.kind == BaseMarkerKind.landmark;
    final icon = isLandmark
        ? Icons.account_balance_rounded
        : (isHub ? Icons.star_rounded : Icons.hub_rounded);
    final size = isHub ? 30.0 : (isLandmark ? 27.0 : 24.0);

    return Opacity(
      opacity: m.dimmed ? 0.5 : 1.0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: isPlayer ? Color.lerp(m.color, night, .42) : pine,
              shape: isLandmark ? BoxShape.rectangle : BoxShape.circle,
              borderRadius: isLandmark ? BorderRadius.circular(8) : null,
              border: Border.all(color: isPlayer ? ivory : brass, width: 2.6),
              boxShadow: const [
                BoxShadow(color: Colors.black45, blurRadius: 5),
              ],
            ),
            child: Icon(
              icon,
              size: size * 0.58,
              color: isPlayer ? ivory : brass,
            ),
          ),
          if (showLabel)
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
              decoration: BoxDecoration(
                color: const Color(0xee132e30),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                m.label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: ivory,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
