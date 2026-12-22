import 'package:flutter/material.dart';
import '../domain/commonwealth.dart';
import 'atlas_ui.dart';

/// The three-column sheets are read left to right. The circular trim removes
/// the space around the brass rim without sampling a neighbouring tile.
class _RoundTile extends StatelessWidget {
  final String sheet;
  final int index;
  final double size;
  const _RoundTile(this.sheet, this.index, this.size);

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: Stack(
          children: [
            Positioned(
              left: -(index % 3) * size,
              top: -(index ~/ 3) * size,
              width: size * 3,
              height: size * 3,
              child: Image.asset(
                'assets/atlas/$sheet.webp',
                excludeFromSemantics: true,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FactionSeal extends StatelessWidget {
  final Bloc bloc;
  final double size;
  const FactionSeal(this.bloc, {super.key, this.size = 32});

  @override
  Widget build(BuildContext context) =>
      _RoundTile('factions', bloc.index, size);
}

/// The ninth tile depicts a signed order, used for decisions without a power.
class PowerSeal extends StatelessWidget {
  final Power? power;
  const PowerSeal(this.power, {super.key});

  @override
  Widget build(BuildContext context) =>
      _RoundTile('powers', power?.index ?? 8, 36);
}

class LeaderPortrait extends StatelessWidget {
  final BlocLeader leader;
  final double size;
  const LeaderPortrait(this.leader, {super.key, this.size = 86});

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: night,
          border: Border.all(color: brass),
          shape: BoxShape.circle,
        ),
        child: _RoundTile(
          leader.portraitSet == 0 ? 'leaders' : 'leaders_east',
          leader.bloc.index,
          size - 8,
        ),
      ),
      Positioned(
        right: 0,
        bottom: 0,
        child: FactionSeal(leader.bloc, size: size * .42),
      ),
    ],
  );
}

enum PoliticalScene { debate, pact, cabinet, dynasty }

/// Keep the painting on the right and let longer titles grow vertically.
class PoliticalBanner extends StatelessWidget {
  final PoliticalScene scene;
  final String title;
  final String? subtitle;
  const PoliticalBanner(this.scene, this.title, {super.key, this.subtitle});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < 450;
      final height = compact ? 98.0 : 128.0;
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: night,
          borderRadius: BorderRadius.circular(5),
        ),
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: rim),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: height * 2.08,
                  child: Engraving(
                    scene.index,
                    height: double.infinity,
                    sheet: 'politics',
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    stops: [
                      0,
                      (1 - height * 2.08 / box.maxWidth).clamp(.2, .85),
                      1,
                    ],
                    colors: const [pine, night, Colors.transparent],
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  14,
                  12,
                  box.maxWidth * (compact ? .22 : .37),
                  12,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (subtitle != null) ...[
                      caption(subtitle!),
                      const SizedBox(height: 4),
                    ],
                    heading(title, size: compact ? 20 : 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
