import 'package:flutter/material.dart';

// Include the badges and language specimens in custom painters as well as Text.
const atlasFallbacks = ['SourceSans', 'AtlasSymbols', 'AtlasHan'];

const night = Color(0xff09191c);
const pine = Color(0xff132e30);
const brass = Color(0xffe6bd78);
const ivory = Color(0xfffff0ce);
const muted = Color(0xffb9cdc6);
const rim = Color(0xff796948);
const jade = Color(0xff85dbb6);
const coral = Color(0xffffa88b);

TextStyle display(double size, [Color color = ivory]) => TextStyle(
  fontFamily: 'Cinzel',
  fontFamilyFallback: atlasFallbacks,
  fontSize: size,
  height: 1.18,
  fontWeight: FontWeight.w700,
  color: color,
);
Widget heading(String text, {double size = 25, Color color = ivory}) =>
    Text(text, style: display(size, color));
Widget caption(String text, {Color color = brass}) => Text(
  text.toUpperCase(),
  style: TextStyle(
    color: color,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.6,
  ),
);

final atlasTheme = ThemeData(
  brightness: Brightness.dark,
  fontFamily: 'SourceSans',
  fontFamilyFallback: atlasFallbacks,
  scaffoldBackgroundColor: night,
  colorScheme: const ColorScheme.dark(
    primary: brass,
    onPrimary: night,
    secondary: jade,
    surface: pine,
    onSurface: ivory,
    onSurfaceVariant: muted,
    outline: rim,
  ),
  dividerColor: rim,
  hoverColor: const Color(0x28ffe6ab),
  focusColor: const Color(0x47ffe6ab),
  highlightColor: const Color(0x33000a0e),
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(
      foregroundColor: brass,
      backgroundColor: const Color(0xff203e3e),
      side: const BorderSide(color: rim),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      backgroundColor: const Color(0xff203e3e),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      side: const BorderSide(color: rim),
    ),
  ),
  iconTheme: const IconThemeData(color: brass),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      shape: BeveledRectangleBorder(borderRadius: BorderRadius.circular(5)),
      textStyle: const TextStyle(
        fontFamily: 'SourceSans',
        fontSize: 15,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: night,
    selectedColor: const Color(0xff24544d),
    labelStyle: const TextStyle(color: ivory, fontSize: 15),
    checkmarkColor: brass,
    side: WidgetStateBorderSide.resolveWith(
      (states) => BorderSide(
        color: states.contains(WidgetState.selected) ? brass : rim,
      ),
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
  ),
  inputDecorationTheme: const InputDecorationTheme(
    filled: true,
    fillColor: night,
    border: OutlineInputBorder(),
    labelStyle: TextStyle(color: brass),
  ),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: brass,
    contentTextStyle: TextStyle(color: night, fontWeight: FontWeight.bold),
  ),
);

class Scene extends StatelessWidget {
  final Widget child;
  final bool hall, menu;
  const Scene({
    super.key,
    required this.child,
    this.hall = false,
    this.menu = false,
  });
  @override
  Widget build(BuildContext context) {
    final tall = MediaQuery.orientationOf(context) == Orientation.portrait;
    return Theme(
      data: atlasTheme,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/atlas/${hall ? "hall" : "study"}.webp',
              fit: BoxFit.cover,
              alignment: tall && menu
                  ? const Alignment(.55, 0)
                  : Alignment.center,
              errorBuilder: (_, _, _) => const ColoredBox(color: night),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: menu && !tall
                      ? Alignment.centerLeft
                      : Alignment.topCenter,
                  end: menu && !tall
                      ? Alignment.centerRight
                      : Alignment.bottomCenter,
                  stops: const [0, .38, 1],
                  colors: menu
                      ? (tall
                            ? const [
                                Color(0x66061317),
                                Color(0x91061317),
                                Color(0xee041318),
                              ]
                            : const [
                                Color(0xb3021015),
                                Color(0x57031215),
                                Colors.transparent,
                              ])
                      : const [
                          Color(0x48000c12),
                          Color(0x81020f12),
                          Color(0xdd020c10),
                        ],
                ),
              ),
            ),
            SafeArea(child: child),
          ],
        ),
      ),
    );
  }
}

class Frame extends StatelessWidget {
  final Widget child;
  final bool selected;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  const Frame({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.selected = false,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final active = onTap != null;
    final content = Padding(padding: padding, child: child);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: selected
              ? const [Color(0xff346456), Color(0xff18453e)]
              : active
              ? const [Color(0xff25494a), Color(0xff153436)]
              : const [Color(0xf5112b2f), Color(0xf708191e)],
        ),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: selected
              ? brass
              : active
              ? actionRim
              : const Color(0xff425455),
          width: selected ? 2 : 1,
        ),
        boxShadow: active
            ? const [
                BoxShadow(
                  color: Colors.black45,
                  offset: Offset(0, 3),
                  blurRadius: 4,
                ),
              ]
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: active
            ? Semantics(
                button: true,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(5),
                  child: content,
                ),
              )
            : content,
      ),
    );
  }
}

const actionRim = Color(0xffbb975e);

/// A signpost inside the target. The entire surface handles the tap.
class ActionMark extends StatelessWidget {
  final String? label;
  final IconData icon;
  const ActionMark({super.key, this.label, this.icon = Icons.chevron_right});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: brass,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Padding(
      padding: EdgeInsets.fromLTRB(label == null ? 2 : 7, 2, 2, 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null)
            Text(
              label!,
              style: const TextStyle(
                color: night,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          Icon(icon, size: 18, color: night),
        ],
      ),
    ),
  );
}

class OrderButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary;
  const OrderButton(
    this.label,
    this.icon,
    this.onTap, {
    super.key,
    this.primary = true,
  });
  @override
  Widget build(BuildContext context) {
    final fg = primary ? night : ivory;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Opacity(
        opacity: onTap == null ? .65 : 1,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: primary
                    ? const [Color(0xffffe0a4), Color(0xffce9446)]
                    : const [Color(0xf2224243), Color(0xf00b2025)],
              ),
              shadows: const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
              shape: BeveledRectangleBorder(
                borderRadius: BorderRadius.circular(7),
                side: BorderSide(color: primary ? ivory : brass),
              ),
            ),
            child: InkWell(
              onTap: onTap,
              hoverColor: const Color(0x33ffefa9),
              highlightColor: Colors.black26,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      onTap == null ? Icons.lock_outline : icon,
                      color: primary ? night : brass,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: fg,
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                          letterSpacing: .7,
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
    );
  }
}

class Inlay extends StatelessWidget {
  final Widget center;
  const Inlay(this.center, {super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Expanded(child: Divider(color: rim)),
      diamond,
      Flexible(flex: 3, fit: FlexFit.loose, child: center),
      diamond,
      const Expanded(child: Divider(color: rim)),
    ],
  );
  Widget get diamond => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Transform.rotate(
      angle: .7854,
      child: Container(width: 7, height: 7, color: brass),
    ),
  );
}

class RailBar extends StatelessWidget {
  final Widget child;
  const RailBar(this.child, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Color(0xf609191c),
      border: Border.symmetric(horizontal: BorderSide(color: rim)),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    child: child,
  );
}

/// Shared navigation for the archives, research and cabinet reports.
class AtlasTabs extends StatelessWidget {
  final List<(IconData, String)> items;
  final int selected;
  final ValueChanged<int> onSelect;
  const AtlasTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
  });
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) {
      final wrap =
          box.maxWidth / items.length < 60 &&
          MediaQuery.sizeOf(context).height >= 520;
      final columns = wrap ? (items.length / 2).ceil() : items.length;
      final compact = box.maxWidth / columns < 155;
      return Material(
        color: night,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int start = 0; start < items.length; start += columns)
              Row(
                children: [
                  for (
                    var i = start;
                    i < items.length && i < start + columns;
                    i++
                  )
                    Expanded(child: _tab(i, compact)),
                ],
              ),
          ],
        ),
      );
    },
  );

  Widget _tab(int i, bool compact) {
    final current = i == selected;
    final (icon, title) = items[i];
    return Semantics(
      selected: current,
      button: true,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: current ? brass : pine,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: current ? ivory : rim),
            borderRadius: BorderRadius.circular(5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onSelect(i),
            child: Container(
              height: compact ? 50 : 44,
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Flex(
                  direction: compact ? Axis.vertical : Axis.horizontal,
                  mainAxisSize: MainAxisSize.min,
                  spacing: compact ? 2 : 9,
                  children: [
                    Icon(icon, size: 19, color: current ? night : brass),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: compact ? 14 : 16,
                        color: current ? night : ivory,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Each landscape sheet contains four scenes in reading order.
class Engraving extends StatelessWidget {
  final int index;
  final double height;
  final String sheet;
  final double aspectRatio;
  const Engraving(
    this.index, {
    super.key,
    required this.height,
    this.sheet = 'academy',
    this.aspectRatio = 16 / 9,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: ClipRect(
      child: LayoutBuilder(
        builder: (_, box) {
          final w = box.maxWidth, h = box.maxHeight;
          final halfW = w > h * aspectRatio ? w : h * aspectRatio;
          final halfH = halfW / aspectRatio;
          return Stack(
            children: [
              Positioned(
                left: (w - halfW) / 2 - (index % 2) * halfW,
                top: (h - halfH) / 2 - (index ~/ 2) * halfH,
                width: halfW * 2,
                height: halfH * 2,
                child: Image.asset(
                  'assets/atlas/$sheet.webp',
                  excludeFromSemantics: true,
                  fit: BoxFit.fill,
                  errorBuilder: (_, _, _) => const ColoredBox(color: pine),
                ),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Color(0x5509191c)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

/// Fit dense charts on desktop. On a short screen keep their text readable
/// and allow the full report to scroll vertically.
class AtlasReport extends StatelessWidget {
  final double width, height;
  final Widget child;
  const AtlasReport({
    super.key,
    required this.width,
    required this.height,
    required this.child,
  });
  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    insetPadding: const EdgeInsets.all(10),
    child: LayoutBuilder(
      builder: (_, box) {
        final maxScale = (box.maxWidth / width).clamp(.1, 1.22);
        final scale = (box.maxHeight / height)
            .clamp(.86, 1.22)
            .clamp(.1, maxScale);
        return SizedBox(
          width: width * scale,
          child: SingleChildScrollView(
            child: SizedBox(
              height: height * scale,
              child: FittedBox(
                child: SizedBox(
                  width: width,
                  height: height,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: brass),
                      borderRadius: BorderRadius.circular(5),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xff1b3939), night],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
