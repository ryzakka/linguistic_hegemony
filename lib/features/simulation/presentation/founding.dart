import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../domain/commonwealth.dart';

import 'atlas_ui.dart';

class Portrait extends StatelessWidget {
  final Citizen person;
  final int year;
  final double size;
  const Portrait(this.person, this.year, {super.key, this.size = 68});
  @override
  Widget build(BuildContext context) {
    final seed = person.portrait;
    final age = person.age(year);
    final original = seed < 4 || (seed >= 10 && seed < 22);
    final index = original
        ? (seed < 4 ? seed : seed - 6)
        : seed < 10
        ? seed - 4
        : age < 16
        ? 12 + seed % 4
        : 6 + seed % 6;
    final diameter = size - 6;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: night,
        boxShadow: const [BoxShadow(blurRadius: 7, color: Colors.black45)],
        border: Border.all(color: person.alive ? brass : muted),
      ),
      child: ClipOval(
        child: OverflowBox(
          minWidth: 4 * diameter,
          maxWidth: 4 * diameter,
          minHeight: 4 * diameter,
          maxHeight: 4 * diameter,
          alignment: Alignment(
            (index % 4) * 2 / 3 - 1,
            (index ~/ 4) * 2 / 3 - 1,
          ),
          child: Image.asset(
            'assets/atlas/${original ? 'portraits' : 'generations'}.webp',
            fit: BoxFit.fill,
            width: 4 * diameter,
            height: 4 * diameter,
            color: !person.alive
                ? Colors.grey
                : age >= 60
                ? const Color(0x668e8172)
                : null,
            colorBlendMode: BlendMode.saturation,
            errorBuilder: (_, _, _) => const ColoredBox(color: pine),
          ),
        ),
      ),
    );
  }
}

class FoundingScreen extends StatefulWidget {
  final Commonwealth? previous;
  const FoundingScreen({super.key, this.previous});
  @override
  State<FoundingScreen> createState() => _FoundingScreenState();
}

class _FoundingScreenState extends State<FoundingScreen> {
  int step = 0;
  late final old = widget.previous;
  late final name = TextEditingController(
    text: old?.player.name ?? 'Arya Wiratama',
  );
  late final society = TextEditingController(
    text: old?.title ?? 'Liga Nusantara',
  );
  late int age = old?.player.age(1900) ?? 36,
      face = old?.player.portrait ?? 0,
      trait = old?.player.trait ?? 0;
  late Discipline field = old?.player.study ?? Discipline.language;
  late bool joining = old != null && old!.life.actor != old!.leader.id;
  String get existingName => const [
    'Balai Bahasa Rakyat',
    'Partai Kemajuan',
    'Persatuan Pelajar',
    'Firma Samudra',
    'Serikat Pekerja',
    'Majelis Bakti',
    'Harian Merdeka',
    'Front Pembebasan',
  ][movement.index];
  List<int> get incumbents => [
    for (final n in [0, 3, 5, 7]) (movement.index + n) % candidates.length,
  ];
  late Origin origin = old?.life.origin ?? Origin.teachers;
  late Movement movement = old?.life.movement ?? Movement.party;
  late Creed creed = old?.life.creed ?? Creed.reform;
  late Ambition ambition = old?.life.ambition ?? Ambition.nation;
  late Charter charter = old?.charter ?? Charter.congress;
  late final hires = <int>[
    if (old != null)
      for (final p in old!.people.skip(1)) p.portrait - 10,
  ];
  late final seed = old?.seed ?? math.Random().nextInt(1000000);
  @override
  void dispose() {
    name.dispose();
    society.dispose();
    super.dispose();
  }

  Commonwealth draft() => Commonwealth.found(
    name: name.text,
    title: joining ? existingName : society.text,
    joinExisting: joining,
    study: field,
    trait: trait,
    age: age,
    portrait: face,
    charter: charter,
    origin: origin,
    movement: movement,
    creed: creed,
    ambition: ambition,
    hires: joining
        ? incumbents
        : hires.length == 4
        ? hires
        : const [4, 1, 0, 2],
    seed: seed,
  );
  void next() {
    if (step == 2) {
      Navigator.pop(context, draft());
      return;
    }
    setState(() => step = joining ? 2 : step + 1);
  }

  @override
  Widget build(BuildContext context) {
    final ready =
        name.text.trim().isNotEmpty &&
        (joining || society.text.trim().isNotEmpty) &&
        (step != 1 || hires.length == 4);
    final narrow = MediaQuery.sizeOf(context).width < 760;
    final tiny = MediaQuery.sizeOf(context).width < 490;
    return Scene(
      hall: step > 0,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            Container(
              color: night,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Kembali',
                    icon: const Icon(Icons.arrow_back, color: ivory),
                    onPressed: () => step > 0
                        ? setState(() => step = joining ? 0 : step - 1)
                        : Navigator.pop(context),
                  ),
                  if (!narrow) ...[
                    caption('Prolog   /   1900', color: brass),
                    const SizedBox(width: 24),
                  ],
                  for (final (i, t) in [
                    'Tokoh',
                    joining ? 'Pengurus' : 'Rekan',
                    'Piagam',
                  ].indexed)
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          tiny ? t : '${i + 1}  $t',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: i == step ? brass : muted,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  if (step < 2)
                    TextButton(
                      onPressed: () {
                        if (name.text.trim().isEmpty) {
                          name.text = 'Arya Wiratama';
                        }
                        if (society.text.trim().isEmpty) {
                          society.text = 'Liga Nusantara';
                        }
                        setState(() {
                          for (final i in [4, 1, 0, 2, 5, 3, 6, 7]) {
                            if (hires.length < 4 && !hires.contains(i)) {
                              hires.add(i);
                            }
                          }
                          step = 2;
                        });
                      },
                      child: const Text(
                        'Isi cepat',
                        style: TextStyle(color: ivory),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: SingleChildScrollView(
                    key: ValueKey(step),
                    padding: EdgeInsets.all(narrow ? 8 : 24),
                    child: Frame(
                      padding: EdgeInsets.all(narrow ? 12 : 26),
                      child: switch (step) {
                        0 => identity(narrow),
                        1 => recruit(),
                        _ => sign(),
                      },
                    ),
                  ),
                ),
              ),
            ),
            RailBar(
              Row(
                children: [
                  if (!tiny)
                    Expanded(
                      child: caption(
                        [
                          '1 Januari 1900',
                          '${hires.length} / 4 rekan dipilih',
                          '5 pengurus  ·  Sidang organisasi',
                        ][step],
                      ),
                    )
                  else
                    const Spacer(),
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: OrderButton(
                        [
                          joining ? 'Tinjau pengurus' : 'Pilih rekan',
                          'Tinjau piagam',
                          joining ? 'Bergabung' : 'Tandatangani piagam',
                        ][step],
                        step == 2 ? Icons.draw : Icons.arrow_forward,
                        ready ? next : null,
                      ),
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

  Widget choice<T>(
    String label,
    T value,
    List<T> options,
    String Function(T) text,
    ValueChanged<T> onSelect,
  ) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final item in options)
          DropdownMenuItem(
            value: item,
            child: Text(text(item), overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (next) {
        if (next != null) setState(() => onSelect(next));
      },
    ),
  );

  Widget identity(bool narrow) {
    final person = Citizen(
      id: 0,
      name: name.text,
      born: 1900 - age,
      experience: math.min(16, (age - 20) ~/ 2),
      portrait: face,
      trait: trait,
      study: field,
    );
    final portrait = Column(
      children: [
        caption('Potret   ${face + 1} / 10'),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Portrait(
            person,
            1900,
            key: ValueKey(face),
            size: narrow ? 114 : 194,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Potret sebelumnya',
              onPressed: () => setState(() => face = (face + 9) % 10),
              icon: const Icon(Icons.chevron_left),
            ),
            Flexible(
              child: FittedBox(child: Text('Ganti potret', style: display(13))),
            ),
            IconButton(
              tooltip: 'Potret berikutnya',
              onPressed: () => setState(() => face = (face + 1) % 10),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        Text('$age tahun', style: display(16, brass)),
        Slider(
          min: 22,
          max: 70,
          divisions: 48,
          value: age.toDouble(),
          onChanged: (v) => setState(() => age = v.round()),
        ),
        Text(
          'Lahir ${1900 - age}   ·   Pengalaman +${person.experience}',
          style: const TextStyle(color: muted),
        ),
      ],
    );
    final bio = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        caption('Latar kehidupan', color: brass),
        const SizedBox(height: 6),
        heading('Bentuk tokoh Anda', size: narrow ? 21 : 30),
        const SizedBox(height: 18),
        Row(
          children: [
            for (final c in [name, if (!joining) society])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: TextField(
                    controller: c,
                    maxLength: 32,
                    decoration: InputDecoration(
                      isDense: true,
                      border: const OutlineInputBorder(),
                      labelText: c == name ? 'Nama tokoh' : 'Organisasi',
                      counterText: '',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: [
            ChoiceChip(
              label: const Text('Dirikan organisasi'),
              selected: !joining,
              onSelected: (_) => setState(() => joining = false),
            ),
            ChoiceChip(
              label: const Text('Gabung sebagai sekretaris'),
              selected: joining,
              onSelected: (_) => setState(() => joining = true),
            ),
          ],
        ),
        if (joining)
          Text(
            'Anda bergabung dengan $existingName. Ketua dipilih setiap lima tahun.',
            style: const TextStyle(color: jade),
          ),
        choice(
          'Asal keluarga',
          origin,
          Origin.values,
          (o) => '${o.label} • ${o.capital} koin • ${o.power.label} +10',
          (v) => origin = v,
        ),
        choice(
          'Ideologi',
          creed,
          Creed.values,
          (v) => '${v.label} • ${v.power.label} +10',
          (v) => creed = v,
        ),
        choice(
          'Kendaraan politik',
          movement,
          Movement.values,
          (v) => '${v.label} • ${v.power.label} +10',
          (v) => movement = v,
        ),
        choice(
          'Ambisi utama',
          ambition,
          Ambition.values,
          (v) => v.label,
          (v) => ambition = v,
        ),
        const SizedBox(height: 8),
        Text(ambition.goal, style: const TextStyle(color: jade)),
        const SizedBox(height: 18),
        caption('Profesi  /  ${field.label} ${person.skill(field.index)}'),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final d in Discipline.values)
              ChoiceChip(
                label: Text(d.job),
                selected: field == d,
                onSelected: (_) => setState(() => field = d),
              ),
          ],
        ),
        const SizedBox(height: 12),
        caption('Sifat utama'),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final (i, t) in traits.indexed)
              ChoiceChip(
                label: Text(t),
                selected: trait == i,
                onSelected: (_) => setState(() => trait = i),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(traitNotes[trait], style: const TextStyle(color: muted)),
      ],
    );
    return MediaQuery.sizeOf(context).width < 560
        ? Column(children: [portrait, const SizedBox(height: 18), bio])
        : Row(
            children: [
              Expanded(flex: 3, child: portrait),
              SizedBox(width: narrow ? 16 : 42),
              Expanded(flex: 7, child: bio),
            ],
          );
  }

  Widget recruit() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      caption('Empat kursi  /  ${society.text}', color: brass),
      const SizedBox(height: 6),
      heading(
        hires.length == 4
            ? 'Lingkaran Lima lengkap'
            : 'Pilih ${offices[hires.length + 1]}',
      ),
      const SizedBox(height: 6),
      const Text(
        'Pilih sesuai urutan jabatan. Ketuk rekan terpilih untuk melepasnya dan menggeser urutan.',
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 16,
        runSpacing: 6,
        children: [
          for (final (i, label) in offices.skip(1).indexed)
            Text(
              '${i + 1}  $label   ${i < hires.length ? candidates[hires[i]].$1 : "—"}',
              style: TextStyle(
                color: i < hires.length
                    ? jade
                    : i == hires.length
                    ? brass
                    : muted,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
      const SizedBox(height: 14),
      LayoutBuilder(
        builder: (context, box) {
          final cols = box.maxWidth > 875
              ? 3
              : box.maxWidth > 485
              ? 2
              : 1;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (i, r) in candidates.indexed)
                SizedBox(
                  width: (box.maxWidth - (cols - 1) * 10) / cols,
                  child: candidate(i, r),
                ),
            ],
          );
        },
      ),
    ],
  );
  Widget candidate(int i, (String, int, int, int) r) {
    final selected = hires.contains(i);
    final d = Discipline.values[r.$3];
    final p = Citizen(
      id: i,
      name: r.$1,
      born: 1900 - r.$2,
      portrait: i + 10,
      experience: math.min(16, (r.$2 - 20) ~/ 2),
      trait: r.$4,
      study: d,
    );
    final seat = selected ? hires.indexOf(i) + 1 : hires.length + 1;
    final bonus = switch (seat) {
      2 => '+${p.skill(3) ~/ 20} CIP',
      3 => '+${p.skill(0) ~/ 20} pedagogi',
      4 => '+${p.skill(4) ~/ 20} daya tarik',
      _ => d.cause,
    };
    return Material(
      color: selected
          ? const Color(0xff28554c)
          : hires.length == 4
          ? night
          : pine,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5),
        side: BorderSide(
          color: selected
              ? brass
              : hires.length == 4
              ? rim
              : actionRim,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(5),
        onTap: !selected && hires.length == 4
            ? null
            : () {
                setState(() {
                  if (!hires.remove(i)) hires.add(i);
                });
              },
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Row(
            children: [
              Portrait(p, 1900, size: 58),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selected
                          ? '✓  ${offices[hires.indexOf(i) + 1]}'
                          : '${d.job}   /   ${r.$2} th',
                      style: TextStyle(
                        color: selected ? jade : brass,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      p.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: ivory,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${traits[p.trait]}  ·  $bonus',
                      style: const TextStyle(color: muted, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              if (selected)
                const Tooltip(
                  message: 'Lepas rekan',
                  child: ActionMark(icon: Icons.remove),
                )
              else if (hires.length == 4)
                const Icon(
                  Icons.lock_outline,
                  color: muted,
                  size: 20,
                  semanticLabel: 'Semua kursi terisi',
                )
              else
                const Tooltip(
                  message: 'Rekrut',
                  child: ActionMark(icon: Icons.add),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget sign() {
    final c = draft();
    return Column(
      children: [
        const Icon(Icons.history_edu, size: 40, color: brass),
        const SizedBox(height: 6),
        caption(
          joining
              ? 'Pengurus aktif     •     1900'
              : 'Piagam pendirian     •     1900',
          color: brass,
        ),
        const SizedBox(height: 6),
        heading(c.title, size: 30),
        Text(
          '${movement.label}   ·   ${creed.label}   ·   ${origin.capital} koin pribadi',
          textAlign: TextAlign.center,
          style: const TextStyle(color: jade),
        ),
        Text(
          'Ambisi   •   ${ambition.label}',
          style: const TextStyle(color: brass),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            for (final (i, p) in c.delegates.indexed)
              SizedBox(
                width: MediaQuery.sizeOf(context).width < 930 ? 120 : 153,
                child: Column(
                  children: [
                    Portrait(p, 1900, size: 94),
                    const SizedBox(height: 6),
                    Text(
                      p.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ivory,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      offices[i],
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: brass, fontSize: 13),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Bendahara +${c.capital} CIP   •   Akademi +${c.tuitionBonus} pedagogi   •   Ekspansi +${c.outreach} daya tarik',
          textAlign: TextAlign.center,
        ),
        const Divider(height: 32),
        caption('Masa jabatan ketua'),
        Wrap(
          spacing: 10,
          children: [
            for (final v in joining ? [Charter.congress] : Charter.values)
              ChoiceChip(
                selected: c.charter == v,
                onSelected: (_) => setState(() => charter = v),
                label: Text(
                  v == Charter.congress
                      ? 'Pemilihan lima tahunan'
                      : 'Pendiri seumur hidup',
                ),
              ),
          ],
        ),
        Text(
          c.lifetime
              ? 'Setelah pendiri wafat, pengurus memilih ketua setiap lima tahun.'
              : 'Keahlian, kesehatan, kepercayaan, dan dukungan menentukan suksesi.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

const traitNotes = [
  'Kehilangan 15 kepercayaan jika usulnya ditolak.',
  'Menerima kekalahan sidang dengan kehilangan 9 kepercayaan.',
  'Mendapat tambahan 10 poin dalam pemilihan.',
  'Hanya kehilangan 4 kepercayaan ketika kalah sidang.',
  'Mendapat tambahan 4 poin pada setiap keahlian.',
  'Hanya kehilangan 2 kepercayaan ketika kalah sidang.',
];
