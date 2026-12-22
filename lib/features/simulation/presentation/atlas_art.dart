import 'package:flutter/material.dart';
import 'atlas_ui.dart';

/// All the illustrated instruments are decorative. Commands keep their own
/// tooltips and labels, including when an icon is shown without a caption.
enum AtlasObject {
  parliament,
  gavel,
  microscope,
  map,
  scroll,
  newspaper,
  compass,
  globe,
  pen,
}

class AtlasIcon extends StatelessWidget {
  final AtlasObject object;
  final double size;
  const AtlasIcon(this.object, {super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    // The original plate has uneven rows. Fit each crop without distorting it.
    const cuts = [0.0, 425.0, 789.0, 1254.0];
    final row = object.index ~/ 3;
    return SizedBox.square(
      dimension: size,
      child: FittedBox(
        child: SizedBox(
          width: 418,
          height: cuts[row + 1] - cuts[row],
          child: Stack(
            children: [
              Positioned(
                left: -(object.index % 3) * 418.0,
                top: -cuts[row],
                width: 1254,
                height: 1254,
                child: Image.asset(
                  'assets/atlas/instruments.webp',
                  excludeFromSemantics: true,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const railFinish = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xff234446), Color(0xff102d30), night],
);

/// A matching enamel bezel for city portraits, reports and the agenda.
class AtlasBezel extends StatelessWidget {
  final Widget child;
  final double size;
  final Color accent;
  const AtlasBezel({
    super.key,
    required this.child,
    this.size = 52,
    this.accent = brass,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: size,
    width: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [Color.lerp(pine, accent, .42)!, night, pine, night],
        stops: const [0, .85, .9, 1],
      ),
      border: Border.all(color: brass),
      boxShadow: const [
        BoxShadow(color: Colors.black45, offset: Offset(0, 2), blurRadius: 4),
      ],
    ),
    child: child,
  );
}
