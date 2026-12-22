import 'package:flutter/material.dart';
import 'atlas_ui.dart';

const String _kGameTitle1 = 'THE AGE OF';
const String _kGameTitle2 = 'AMBITION';
const String _kVersion = '1.2';
const String _kGenre = 'Politik • Dinasti • Sejarah alternatif';
const String _kEngine = 'Flutter & Riverpod';
const String _kDeveloper = ''; // isi nama pengembang bila ingin ditampilkan
const String _kContact = ''; // isi email / tautan bila ingin ditampilkan

sealed class _B {
  const _B();
}

class _P extends _B {
  final String t;
  const _P(this.t);
}

class _H extends _B {
  final String t;
  const _H(this.t);
}

class _L extends _B {
  final List<String> items;
  const _L(this.items);
}

class _T extends _B {
  final List<String> head;
  final List<List<String>> rows;
  const _T(this.head, this.rows);
}

class _N extends _B {
  final String t;
  final bool warn;
  const _N(this.t, {this.warn = false});
}

class _Chapter {
  final String kicker;
  final String title;
  final String subtitle;
  final IconData icon;

  final List<(IconData, String)> rows;
  final List<_B> body;
  const _Chapter({
    required this.kicker,
    required this.title,
    required this.subtitle,
    required this.icon,

    required this.rows,
    required this.body,
  });
}

enum _Cat {
  doktrin('Doktrin', Icons.flag_rounded),
  aksara('Aksara', Icons.edit_rounded),
  fonologi('Fonologi', Icons.graphic_eq_rounded),
  kesulitan('Kesulitan', Icons.local_fire_department_rounded),
  penutur('Penutur', Icons.groups_rounded),
  gelembung('Gelembung', Icons.bubble_chart_rounded),
  kekuatan('Kekuatan', Icons.bolt_rounded),
  teknologi('Teknologi', Icons.account_tree_rounded),
  jalur('Jalur', Icons.alt_route_rounded),
  hambatan('Hambatan', Icons.block_rounded),
  krisis('Krisis', Icons.warning_amber_rounded),
  operasi('Operasi', Icons.campaign_rounded),
  pesaing('Pesaing', Icons.public_rounded),
  pangkalan('Pangkalan', Icons.hub_rounded),
  dewan('Dewan', Icons.account_balance_rounded),
  landmark('Landmark', Icons.location_city_rounded),
  ai('Riset AI', Icons.smart_toy_rounded),
  istilah('Istilah', Icons.menu_book_rounded);

  const _Cat(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _Entry {
  final _Cat cat;
  final String title;
  final String tagline;
  final String body;
  final List<(String, String)> facts;
  final IconData? icon;
  const _Entry(
    this.cat,
    this.title,
    this.tagline, {
    this.body = '',
    this.facts = const [],
    this.icon,
  });

  IconData get iconOf => icon ?? cat.icon;
}

const List<_Chapter> _chapters = [
  _Chapter(
    kicker: 'BAB 1',
    title: 'Karier dan kekuasaan',
    subtitle: 'Mulai sebagai warga pada 1900',
    icon: Icons.how_to_vote,
    rows:[
      (Icons.person,'Tokoh yang kamu mainkan tetap sama setelah kalah pemilu.'),
      (Icons.savings_outlined,'Dua tindakan pribadi per tahun. Kas organisasi terpisah.'),
      (Icons.how_to_vote,'Buka Politik untuk melihat jadwal mandat wilayah.'),
      (Icons.account_tree,'Tentukan pewaris dewasa melalui Dinasti.'),
    ],
    body:[
      _H('Tahun pertama'),
      _P('Buka **Politik** atau tekan **P**. Daftar pemilihan atau ajukan delegasi, lalu galang dukungan. Buka **Sidang** untuk memilih usul pengurus. Setelah siap, jalankan waktu di peta.'),
      _P('Koin membiayai tindakan pribadi. Penghasilan berasal dari usaha dan jabatan. CIP membiayai riset, operasi dan diplomasi bahasa. Setiap Januari, kas pribadi bertambah dan dua tindakan baru tersedia.'),
      _H('Membaca kontrol'),
      _P('Ketuk kartu berpanah emas untuk membuka rincian. Di kantor, pilih **Masuk** untuk mengunjungi ruangan. Pilih **Tinjau** untuk memeriksa biaya dan dampak tindakan. Koin baru dipotong saat kamu menekan **Putuskan**.'),
      _P('Gembok menandai syarat yang belum terpenuhi. Di pohon teknologi, kamu tetap bisa memilih riset terkunci untuk membaca syaratnya.'),
      _P('Pita merah menunjukkan alasan jeda. Tekan **Spasi** atau **Lanjut** untuk menjalankan waktu. Atur frekuensi jeda di **Menu kampanye → Jeda otomatis**.'),
      _H('Merebut kursi'),
      _P('Pengaruh, reputasi, kohesi, kefasihan warga, kekuatan pesaing dan ketegangan wilayah menentukan proyeksi suara. Buka **Koalisi** untuk mengajak satu pengurus menjadi sekutu dengan kepercayaan minimal 55.'),
      _P('Menjelang penetapan mandat, tokoh lain meminta janji. Jawab sebelum akhir tahun. Jika setuju, capai pengaruh 55 di bidangnya sebelum mandat berikutnya. Janji yang dilanggar merusak kepercayaan dan reputasi.'),
      _L([
        '**25 dukungan** memberi mandat dewan. Jika gagal, kamu kembali ke oposisi dan bisa mendaftar lagi.',
        '**30 dukungan dan satu sekutu** membuka perundingan jabatan menteri. Kehilangan sekutu membahayakan jabatanmu.',
        'Periksa ambang dan jalur jabatan di **Negara**. Istana menilai militer, relasi dan legitimasi. Koloni bisa merundingkan otonomi.',
      ]),
      _H('Mengelola negara'),
      _P('Kas negara membiayai produksi, mobilisasi dan perluasan perwakilan. Pajak dapat menutup defisit dengan risiko kehilangan legitimasi. Perang dan blokade menekan penerimaan. Demobilisasi mengurangi kelelahan dan belanja.'),
      _P('Di monarki eksekutif, otokrasi atau republik elite, kumpulkan 60 dukungan termasuk koalisi, satu sekutu, 45 reputasi dan 20 kas negara untuk mengubah piagam. Pemilu diadakan empat tahun kemudian.'),
      _H('Faksi dan kabinet'),
      _P('Pilih **Politik → Faksi**. Temui pemimpin atau tunggu undangan, sepakati tuntutan, lalu lakukan tindakan yang diminta sebelum tenggat. Hanya ada satu janji faksi aktif. Kepercayaan di bawah 45 mengakhiri dukungan. Di bawah 25, mereka melawanmu.'),
      _P('Tiga partai berbagi sisa mandat. Kamu bisa bermitra dengan satu partai sekaligus. Di pemerintahan parlementer, 25 kursi pribadi dan 51 bersama mitra cukup untuk membentuk kabinet koalisi. Kehilangan mayoritas membahayakan kabinet pada Januari.'),
      _P('Reaksi kelompok dirinci sebelum kamu mengambil keputusan. Mogok dan penundaan investasi bisa menekan produksi. Dukungan perwira memudahkan mosi luar biasa dan elite kerajaan memengaruhi restu istana.'),
      _H('Mewariskan dinasti'),
      _P('Pilih pewaris di **Politik → Dinasti**. Tokoh yang lebih muda dan sudah berusia 18 tahun bisa dibimbing. Jika keluarga belum memiliki penerus dewasa, tersedia jalur penerus angkat.'),
      _P('Saat wafat atau pensiun mulai usia 55, pewaris menerima 70% koin dan sebagian reputasi serta jaringan. Ia harus memperoleh mandat politiknya sendiri.'),
      _N('**Ambisi** mencatat delapan pencapaian. Kamu bisa meneruskan kampanye setelah mencapai tujuan utama. Bahasa adalah satu dari delapan sumber pengaruh.'),
    ],
  ),
  _Chapter(
    kicker: 'BAB 2',
    title: 'Tingkat Penutur',
    subtitle: 'Dari belum terpapar hingga penutur asli',
    icon: Icons.groups_rounded,

    rows: [
      (
        Icons.person_outline_rounded,
        'Belum terpapar → Pemula (L2) → Fasih → Penutur asli (L1).',
      ),
      (
        Icons.check_circle_rounded,
        'Hanya Fasih dan Penutur asli yang dihitung untuk dominasi budaya.',
      ),
      (
        Icons.memory_rounded,
        'Pemula cepat lupa, jadi ubahlah mereka menjadi fasih.',
      ),
    ],
    body: [
      _P('Penduduk tiap negara dibagi menjadi empat kelompok.'),
      _T(
        ['Tingkat', 'Artinya', 'Dihitung untuk dominasi budaya?'],
        [
          ['Belum terpapar', 'Belum kenal bahasamu', 'Tidak'],
          ['Pemula (L2)', 'Baru kenal, cepat lupa', 'Tidak'],
          ['Fasih', 'Lancar berbicara', 'Ya'],
          ['Penutur asli (L1)', 'Dipakai di rumah, diwariskan ke anak', 'Ya'],
        ],
      ),
      _N(
        'Alurnya: **Belum terpapar → Pemula → Fasih → Penutur asli.** Jangan hanya mengejar jumlah orang yang “pernah dengar”. Yang menentukan dominasi bahasa adalah orang yang **fasih dan berbahasa ibu**.',
      ),
    ],
  ),
  _Chapter(
    kicker: 'BAB 3',
    title: 'Persiapan Kampanye',
    subtitle: 'Pendiri, piagam, dan bahasa',
    icon: Icons.tune_rounded,

    rows: [
      (Icons.speed_rounded, 'Kesulitan: Santai, Normal, atau Puris Ekstrem.'),
      (Icons.flag_rounded, 'Nama & doktrin: gaya dasar penyebaranmu.'),
      (Icons.translate_rounded, 'Aksara, fonologi, dan rumpun bahasa asal.'),
      (
        Icons.rocket_launch_rounded,
        'Tekan Buka peta dunia untuk memilih markas.',
      ),
    ],
    body: [
      _P(
        'Setelah menandatangani piagam, pilih kategori di panel kiri atau menu atas pada layar kecil. Kamu juga bisa langsung membuka peta.',
      ),
      _H('Langkah 1: Kesulitan'),
      _T(
        ['Level', 'Rasanya'],
        [
          [
            'Santai',
            'Dunia ramah. Krisis nyaris tidak ada, CIP melimpah, teknologi lebih murah. Cocok untuk belajar.',
          ],
          ['Normal', 'Tekanan datang bertahap seiring kamu tumbuh.'],
          [
            'Puris Ekstrem',
            'Warga sangat nasionalis, krisis sering, lawan menyerang keras sejak awal, AI ngebut. Untuk yang sudah mahir.',
          ],
        ],
      ),
      _H('Prolog • Lingkaran Lima'),
      _P(
        'Buat tokoh dengan latar keluarga, ideologi dan ambisi. Dirikan organisasi bersama empat rekan atau bergabung sebagai sekretaris. Untuk langsung meninjau susunan awal, gunakan **Isi cepat**. Piagam menentukan apakah ketua memimpin seumur hidup atau dipilih setiap lima tahun.',
      ),
      _P(
        'Sesudah memilih markas, buka **Sidang** di bilah bawah. Dukung satu program per periode. Buka profil pengurus untuk mediasi atau pencalonan. Di tab Keluarga, beri beasiswa kepada anggota usia 6–22 tahun. Kronik mencatat pergantian generasi.',
      ),
      _H('Langkah 2: Nama & Doktrin'),
      _P(
        'Beri nama dan pilih warna di bagian **Identitas**. Lalu pilih **doktrin**, yaitu gaya dasar penyebaranmu.',
      ),
      _T(
        ['Doktrin', 'Kekuatan', 'Kelemahan'],
        [
          [
            'Pidgin Niaga',
            'Cepat menular lewat pelabuhan, ancaman dunia naik lebih lambat',
            'Sulit menembus negara maju, rawan pecah dialek',
          ],
          [
            'Bahasa Kitab',
            'Penutur fasih tidak pernah lupa dan kebal pecah dialek',
            'Awal penyebaran lambat',
          ],
          [
            'Gelombang Pop',
            'Viral sangat cepat, banyak gelembung CIP',
            'Pemula cepat bosan bila tidak dibakukan',
          ],
          [
            'Teknokrat',
            'Menembus negara maju tanpa syarat, riset AI melambat',
            'Sulit tumbuh di negara kurang digital',
          ],
          [
            'Dekrit Imperial',
            'Modal awal besar, dekrit dan lobi lebih murah',
            'Dunia cepat waspada, efek teknologi menaikkan ancaman lebih besar',
          ],
        ],
      ),
      _N(
        '**Saran pemula:** Pidgin Niaga atau Gelombang Pop terasa paling mudah.',
      ),
      _H('Langkah 3: Sistem Aksara'),
      _L([
        '**Alfabet Fonemis**: mudah diketik dan cepat viral, tapi lebih rawan pecah dialek.',
        '**Abugida / Silabis**: seimbang antara daya tular dan prestise.',
        '**Logografis**: sangat berprestise dan tahan pecah dialek, tapi lebih lambat menular.',
      ]),
      _H('Langkah 4: Fonologi'),
      _L([
        '**Isolatif Non-Tonal**: daya tular tinggi, sedikit dominasi.',
        '**Aglutinatif Harmonis**: prestise naik, risiko dialek turun.',
        '**Tonal Melodis**: dominasi bahasa ibu kuat, daya tular sedikit turun.',
      ]),
      _H('Langkah 5: Rumpun Bahasa'),
      _P(
        'Pilih rumpun asalmu. Peta akan memperbesar wilayah rumpun itu. Makin dekat rumpunmu dengan bahasa setempat, makin mudah bahasamu diterima di sana.',
      ),
      _P('Setelah itu tekan **Buka peta dunia**.'),
    ],
  ),
  _Chapter(
    kicker: 'BAB 4',
    title: 'Mulai Bermain',
    subtitle: 'Titik mula, layar utama, dan waktu',
    icon: Icons.play_circle_rounded,

    rows: [
      (
        Icons.touch_app_rounded,
        'Gim mulai dalam keadaan belum berjalan. Ketuk satu negara sebagai Pusat.',
      ),
      (
        Icons.anchor_rounded,
        'Pilih negara dengan pelabuhan, bandara, dan banyak tetangga darat.',
      ),
      (
        Icons.pause_circle_rounded,
        'Jeda kapan saja untuk berpikir. Satu tick = 15 hari.',
      ),
    ],
    body: [
      _H('Memilih titik mula'),
      _P(
        'Gim dimulai dalam keadaan **belum berjalan**. Ketuk wilayah di peta atau cari namanya lewat tombol kaca pembesar. Pencarian juga mengenali sejumlah nama historis, termasuk Hindia Belanda. Konfirmasi dengan **Resmikan markas**. Itulah **Pusat** bahasamu dan pilihan ini tidak bisa diubah selama kampanye. Kamu mendapat lima penutur fasih, 120 pelajar dan 4 CIP dari kongres perdana. Waktu tetap dijeda sampai kamu menekan tombol putar atau memilih kecepatan.',
      ),
      _N(
        '**Tips:** pilih negara yang punya **pelabuhan dan bandara**, banyak tetangga darat, dan tidak terlalu nasionalis. Pulau terpencil tanpa tetangga akan sulit menyebar.',
      ),
      _H('Mengenal layar utama'),
      _T(
        ['Posisi', 'Isinya'],
        [
          [
            'Kiri atas',
            'Menu kampanye dan pilihan mode peta',
          ],
          [
            'Kanan atas',
            'Tanggal, kendali waktu dan arahan yang dapat diketuk',
          ],
          [
            'Bawah',
            'Politik, Sidang, Riset, Wilayah, Agenda dan Kabar',
          ],
        ],
      ),
      _L([
        'Buka **Sidang** untuk memilih satu dari dua program pengurus.',
        'Buka **Agenda** untuk melihat mandat, mengambil imbalan misi dan memeriksa wilayah yang siap menandatangani traktat.',
        'Buka **Menu kampanye** untuk melihat pengaruh dunia, peringkat dan dewan politik.',
      ]),
      _H('Kecepatan waktu'),
      _P(
        'Di komputer, gunakan **Spasi** untuk menjeda atau melanjutkan, **1**, **2**, atau **4** untuk mengatur kecepatan, **P** untuk politik, **T** untuk riset, **S** untuk sidang, **A** untuk agenda dan **F** untuk mencari wilayah. Setiap tick memajukan kalender 15 hari. Pakai tombol **jeda**, **1x**, atau **2x/4x**. Waktu dijeda saat kamu membaca laporan, agenda atau riset. Setelah ditutup, waktu kembali ke keadaan sebelumnya.',
      ),
      _H('Mode peta'),
      _L([
        '**Negara** menunjukkan penguasa dan wilayah administrasinya. Arsiran menandai wilayah dependensi. Buka legenda dengan ikon buku di kanan bawah.',
        'Pakai kaca pembesar untuk mencari wilayah dan memusatkan peta. Pilih wilayah untuk melihat status dan kemajuan gerakan kemerdekaan.',
        '**Sebaran** menunjukkan seberapa luas bahasamu dipakai.',
        '**Rumpun**: kedekatan rumpun bahasa.',
        '**Blok**: blok bahasa dunia (Inggris, Mandarin, dsb).',
        '**Purisme**: seberapa keras warga menolak.',
      ]),
    ],
  ),
  _Chapter(
    kicker: 'BAB 5',
    title: 'CIP: Mata Uang Kamu',
    subtitle: 'Cultural Influence Points',
    icon: Icons.bubble_chart_rounded,

    rows: [
      (
        Icons.touch_app_rounded,
        'Ketuk gelembung di peta, cara utama mendapat CIP.',
      ),
      (
        Icons.emoji_events_rounded,
        'Pencapaian negara dan kemenangan sidang juga memberi CIP.',
      ),
      (Icons.timer_rounded, 'Gelembung hilang sendiri, jadi ketuk cepat.'),
    ],
    body: [
      _P(
        '**CIP** (Cultural Influence Points) dipakai untuk hampir semuanya: teknologi, kampanye, sayap, landmark, lobi.',
      ),
      _H('Cara mendapatkannya'),
      _L([
        '**Gelembung di peta**: ketuk untuk mengambil CIP (cara utama).',
        '**Pencapaian negara**: negara baru yang terjangkau, ambang kefasihan tercapai, dan sebagainya.',
        '**Memenangkan sidang** di Dewan Politik.',
        'Pada level Santai, ada **hibah berkala**.',
      ]),
      _H('Arti warna gelembung'),
      _T(
        ['Gelembung', 'Artinya', 'Kalau diketuk'],
        [
          [
            'Kuning (tren)',
            'Kabar baik: jangkauan baru atau ambang tercapai',
            '+CIP',
          ],
          [
            'Merah (purisme)',
            'Gerakan penolak bahasa muncul',
            '+CIP dan purisme negara itu turun sedikit',
          ],
          [
            'Ungu (dialek)',
            'Dialek mulai bergeser',
            '+CIP dan risiko pecah dialek turun',
          ],
          ['Oranye (serangan lawan)', 'Blok bahasa lain menyerang', '+CIP'],
        ],
      ),
      _N(
        'Gelembung **hilang sendiri** setelah beberapa detik. Fitur **Kumpulkan misi kuning otomatis** di menu kampanye mengambil semua gelembung kuning otomatis, dengan hadiah sedikit lebih kecil. Gelembung merah, ungu, dan oranye bisa kamu ambil di peta atau di **Agenda**.',
      ),
    ],
  ),
  _Chapter(
    kicker: 'BAB 6',
    title: 'Tujuh indikator bahasa',
    subtitle: 'Mesin dari seluruh gim',
    icon: Icons.bolt_rounded,

    rows: [
      (Icons.bolt_rounded, 'Daya tarik mempercepat penyebaran bahasa.'),
      (
        Icons.workspace_premium_rounded,
        'Prestise: atap penyebaran dan syarat teknologi tinggi.',
      ),
      (
        Icons.home_rounded,
        'Niaga, pedagogi dan diplomasi membuka peluang baru.',
      ),
      (
        Icons.call_split_rounded,
        'Jaga risiko dialek dan gesekan tetap rendah.',
      ),
    ],
    body: [
      _P(
        'Pantau tujuh indikator di pohon teknologi sebelum mengesahkan kebijakan.',
      ),
      _T(
        ['Meter', 'Pengaruhnya', 'Baik bila'],
        [
          [
            'Daya tarik',
            'Kecepatan penyebaran ke wilayah dan penutur baru',
            'Tinggi',
          ],
          ['Niaga', 'Kegunaan dalam perdagangan dan syarat riset', 'Tinggi'],
          ['Pedagogi', 'Kapasitas pengajaran dan literasi', 'Tinggi'],
          ['Gesekan', 'Ancaman yang dirasakan negara lain', 'Rendah'],
          [
            'Prestise',
            'Atap penyebaran, daya tarik, dan syarat membuka teknologi tinggi',
            'Tinggi',
          ],
          [
            'Diplomasi',
            'Pengaruh bahasa dan laju asimilasi penutur asli',
            'Tinggi',
          ],
          [
            'Dialek',
            'Peluang bahasa pecah menjadi dialek liar di negara tertentu',
            'Rendah',
          ],
        ],
      ),
    ],
  ),
  _Chapter(
    kicker: 'BAB 7',
    title: 'Pohon Teknologi',
    subtitle: '4 tab, masing-masing 8 simpul',
    icon: Icons.account_tree_rounded,

    rows: [
      (Icons.touch_app_rounded, 'Ketuk Riset di bilah bawah atau tekan T.'),
      (
        Icons.lock_open_rounded,
        'Gembok terbuka menandakan semua prasyarat terpenuhi.',
      ),
      (
        Icons.undo_rounded,
        'Pencabutan mengembalikan separuh biaya dasar, dibulatkan.',
      ),
    ],
    body: [
      _P(
        'Ketuk **Riset** di bilah bawah atau tekan **T**. Pada layar kecil, cari saldo **CIP**. Setiap cabang memiliki delapan simpul.',
      ),
      _L([
        '**Linguistik**: aturan bahasa itu sendiri (ejaan, tata bahasa, kosakata).',
        '**Jaringan & media** membentang dari jalur kereta hingga siaran global.',
        '**Institusi** mencakup hukum maritim, bursa, pendidikan dan PBB.',
        '**Diplomasi** menghubungkan budaya melalui sastra, kota kembar dan sekolah diaspora.',
      ]),
      _H('Cara kerja'),
      _L([
        'Ketuk simpul untuk membaca rincian dan memeriksa CIP. Pada layar kecil, pilih nama teknologi dari daftar.',
        'Panah pada tujuh indikator memperlihatkan perubahan jika kamu mengesahkan atau mencabut kebijakan. Hijau berarti menguntungkan.',
        'Periksa **prasyarat** setiap simpul. Beberapa kebijakan memerlukan tingkat prestise, niaga, pedagogi atau diplomasi tertentu.',
        '**Biaya naik** setelah setiap pengesahan. Riset yang mendahului era menambah biaya 40%. Doktrin yang sesuai memberi diskon 25%.',
        'Tombol **Cabut** mengembalikan **separuh biaya dasar** setelah pembulatan dan membatalkan pengaruh teknologi. Syaratnya tidak ada teknologi lanjutan yang bergantung padanya, dan simpul terakhir (Piagam PBB) tidak bisa dicabut.',
        'Pilih nama prasyarat untuk langsung meninjau teknologi tersebut.',
      ]),
      _H('Teknologi kunci yang membuka akses'),
      _L([
        '**Komunitas daring** → membuka negara berfirewall (Tiongkok, Rusia, Iran, Kazakhstan).',
        '**Jurnal sains** dan **Regulasi AI** → membuka negara maju Tier-1 sekaligus memperlambat riset AI.',
        '**Bahasa ibu** → menurunkan boikot nasionalis.',
        '**Piagam PBB** → membuka atap adopsi 100% (kecuali negara sedang embargo).',
      ]),
      _N(
        '**Strategi umum:** mulai dari teknologi murah di tiap tab, lalu fokus pada jalur yang menyelesaikan masalahmu saat itu.',
      ),
    ],
  ),
  _Chapter(
    kicker: 'BAB 8',
    title: 'Cara Bahasa Menyebar',
    subtitle: 'Darat, laut, dan udara',
    icon: Icons.alt_route_rounded,

    rows: [
      (Icons.train_rounded, 'Darat (kereta): negara bertetangga.'),
      (
        Icons.directions_boat_rounded,
        'Laut (kapal): negara punya pelabuhan besar.',
      ),
      (
        Icons.flight_rounded,
        'Udara (pesawat): bandara besar dan prestise ≥ 18.',
      ),
    ],
    body: [
      _P(
        'Bahasamu menular lewat tiga jalur. Penyebaran digambarkan sebagai panah dan kendaraan di peta. Negara yang **terisolasi** (tanpa tetangga, pelabuhan, atau bandara) paling sulit dijangkau.',
      ),
      _T(
        ['Jalur', 'Syarat'],
        [
          ['Darat (kereta)', 'Negara bertetangga'],
          ['Laut (kapal)', 'Negara punya pelabuhan besar'],
          ['Udara (pesawat)', 'Negara punya bandara besar, prestise ≥ 18'],
        ],
      ),
      _H('Hambatan penyebaran'),
      _L([
        '**Firewall digital**: Tiongkok, Rusia, Iran, Kazakhstan butuh teknologi Komunitas daring dulu.',
        '**Ekonomi Tier-1** (negara sangat kaya seperti AS, Jerman, Jepang): atap adopsinya sangat rendah sampai kamu punya teknologi akses Tier-1 atau doktrin Teknokrat.',
        '**Embargo**: bila perbatasan tertutup, penyebaran nyaris berhenti.',
        '**Atap adopsi**: tiap negara punya batas maksimal. Naikkan dengan **prestise tinggi**, **keterbukaan budaya**, dan **landmark**.',
      ]),
    ],
  ),
  _Chapter(
    kicker: 'BAB 9',
    title: 'Reaksi Warga & Krisis',
    subtitle: 'Makin populer, makin keras penolakannya',
    icon: Icons.warning_amber_rounded,

    rows: [
      (
        Icons.account_balance_rounded,
        'Tiga tahap reaksi: debat, proteksi, darurat identitas.',
      ),
      (
        Icons.change_history_rounded,
        'Negara berkrisis ditandai belah ketupat merah di peta.',
      ),
      (
        Icons.medical_services_rounded,
        'Krisis mereda sendiri atau dipadamkan dengan 6 CIP.',
      ),
    ],
    body: [
      _P(
        'Makin banyak warga memakai bahasamu, makin keras reaksi penolakannya.',
      ),
      _T(
        ['Tahap', 'Kapan (Normal)', 'Yang terjadi'],
        [
          [
            '1. Debat Parlemen',
            'Adopsi sekitar 16%',
            'Politisi mulai bersuara, purisme naik',
          ],
          [
            '2. Proteksi & Kuota',
            'Adopsi sekitar 36%',
            'Pemerintah memajaki media asing, sebagian pemula hilang, bisa muncul krisis',
          ],
          [
            '3. Darurat Identitas',
            'Fasih sekitar 62%',
            'Muncul keputusan sulit',
          ],
        ],
      ),
      _H('Jenis krisis'),
      _L([
        '**Boikot Nasionalis**: pertumbuhan anjlok dan penutur terus berkurang.',
        '**Sensor Algoritma**: platform digital memblokir bahasamu.',
        '**Mutasi Pijin Liar**: bahasa melenceng cepat menjadi dialek terpisah.',
        '**Intervensi Blok Asing**: blok lawan mensubsidi kursus tandingan.',
        '**Pemberontakan Sekolah Bawah Tanah**: akibat pemaksaan yang kelewatan.',
      ]),
      _P(
        'Negara berkrisis ditandai **belah ketupat merah** di peta, dan muncul di **Agenda**. Ketuk nama wilayah untuk meninjau pilihanmu. Krisis berlangsung beberapa pekan lalu mereda sendiri, atau bisa dipadamkan dengan **4–6 CIP** dari laporan wilayah.',
      ),
      _H('Keputusan sulit'),
      _P(
        'Kadang gim berhenti sendiri dan menampilkan **kartu keputusan** dengan beberapa pilihan (huruf A, B, dst). Baca efek dan biaya CIP-nya dengan teliti.',
      ),
      _N(
        'Pilihan yang “gratis” biasanya punya harga tersembunyi, misalnya ancaman dunia naik atau boikot. Pilihan berlabel **+CIP** justru memberimu CIP, tetapi ada imbalannya (misalnya AI maju).',
        warn: true,
      ),
    ],
  ),
  _Chapter(
    kicker: 'BAB 10',
    title: 'Dasbor Negara',
    subtitle: 'Data dan operasi per negara',
    icon: Icons.dashboard_rounded,

    rows: [
      (
        Icons.donut_large_rounded,
        'Tab data: Penutur, Dinamika, Struktur, Sejarah, Lawan.',
      ),
      (
        Icons.campaign_rounded,
        'Tab Operasi menghabiskan CIP, satu kampanye per negara.',
      ),
      (Icons.gavel_rounded, 'Dekrit Paksa: obat keras, pakai sebentar saja.'),
    ],
    body: [
      _P(
        'Ketuk wilayah di peta lalu ketuk lagi atau pilih **Wilayah** di bilah bawah untuk membuka laporan.',
      ),
      _H('Tab data'),
      _L([
        '**Penutur**: diagram donat kelompok penutur.',
        '**Dinamika**: bilah paparan dan kefasihan (dengan penanda atap), tekanan pesaing, gejolak bawah tanah, purisme, dan divergensi kreol.',
        '**Struktur**: radar profil negara (digital, ekonomi, kohesi, keterbukaan, purisme, dominasi lawan).',
        '**Sejarah**: grafik perkembangan dunia. Sentuh grafik untuk melihat angka.',
        '**Lawan**: kartu Perebutan Bahasa, yaitu siapa yang unggul di negara itu.',
      ]),
      _H('Tab Operasi (menghabiskan CIP)'),
      _T(
        ['Operasi', 'Biaya', 'Durasi', 'Fungsinya'],
        [
          [
            'Ekspedisi Media',
            '8 CIP',
            '25 hari',
            'Mendorong penutur baru setiap hari secara damai',
          ],
          [
            'Diplomasi Parlemen',
            '10 CIP',
            '30 hari',
            'Menurunkan purisme dan gejolak, membuka embargo',
          ],
          [
            'Sertifikasi Baku',
            '7 CIP',
            '25 hari',
            'Mengubah pemula menjadi fasih, mencegah dialek liar',
          ],
          [
            'Gugatan Korpus AI',
            '15 CIP',
            '35 hari',
            'Memundurkan riset AI global 7%',
          ],
          [
            'Dekrit Asimilasi Paksa',
            '9 CIP',
            'Tanpa batas',
            'Penutur fasih melonjak menjadi penutur asli',
          ],
          [
            'Padamkan Krisis',
            '6 CIP',
            'Seketika',
            'Hanya muncul bila ada krisis',
          ],
        ],
      ),
      _P(
        'Satu negara hanya bisa menjalankan **satu kampanye** pada satu waktu.',
      ),
      _H('Peringatan tentang Dekrit Paksa'),
      _P('Dekrit membuat penutur asli melonjak dan atap adopsi jebol, tetapi:'),
      _L([
        '**Gejolak bawah tanah** terus naik. Kalau mencapai 100%, meletuslah **pemberontakan** yang menghancurkan banyak penutur dan menutup perbatasan.',
        '**Ancaman dunia** naik, prestise turun.',
        'Setelah dicabut ada **jeda sekitar 25 hari** sebelum bisa dipasang lagi.',
      ]),
      _N(
        'Pakai dekrit seperti obat keras: sebentar saja, lalu cabut sebelum gejolak penuh.',
        warn: true,
      ),
    ],
  ),
  _Chapter(
    kicker: 'BAB 11',
    title: 'Bahasa Pesaing',
    subtitle: 'Tujuh blok bahasa yang hidup',
    icon: Icons.public_rounded,

    rows: [
      (
        Icons.language_rounded,
        'Inggris, Mandarin, Spanyol-Portugis, Prancis, Arab, Rusia, dan bahasa lokal.',
      ),
      (
        Icons.shield_rounded,
        'Mereka menekan penuturmu dan menyerang balik bila ancaman dunia tinggi.',
      ),
      (
        Icons.emoji_events_rounded,
        'Cek posisimu lewat Peringkat bahasa di menu kampanye.',
      ),
    ],
    body: [
      _P(
        'Kamu tidak sendirian. Ada tujuh blok bahasa yang **hidup**: Inggris, Mandarin, Spanyol-Portugis, Prancis, Arab, Rusia, dan bahasa lokal. Mereka:',
      ),
      _L([
        '**Berkembang sendiri** dan bisa sedang **viral**.',
        '**Menyebar** ke tetangga, pelabuhan, dan bandara.',
        '**Punya pusat dan sayap** sendiri (ikon bintang dan hub di peta).',
        '**Menekan penuturmu** setiap hari di negara tempat mereka kuat.',
        '**Menyerang balik** bila ancaman dunia sudah tinggi (setelah masa tenang awal), dengan panah berwarna ungu atau warna blok.',
      ]),
      _P(
        'Kamu bisa melihat posisimu lewat **Peringkat bahasa** di menu kampanye. Ingat, peringkat hanya menghitung penutur **fasih dan asli**.',
      ),
      _H('Cara melawan'),
      _L([
        'Naikkan **kefasihan** di negara itu. Makin banyak warga fasih bahasamu, makin luruh bahasa lawan di sana.',
        '**Rebut pusat lawan**: bila kefasihan di negara pusat mereka mencapai ≥ 45%, pusat itu melemah.',
        'Jaga **ancaman dunia** tetap rendah. Itu pemicu serangan balik.',
      ]),
    ],
  ),
  _Chapter(
    kicker: 'BAB 12',
    title: 'Pangkalan: Pusat & Sayap',
    subtitle: 'Maksimal tiga sayap',
    icon: Icons.hub_rounded,

    rows: [
      (
        Icons.star_rounded,
        'Pusat: negara asal. Penyebaran dari sana lebih cepat.',
      ),
      (
        Icons.hub_rounded,
        'Sayap: pangkalan tambahan, maksimal 3, di kawasan jauh.',
      ),
      (
        Icons.pan_tool_rounded,
        'Tahan tombol sayap, seret ke negara hijau, lalu lepaskan.',
      ),
    ],
    body: [
      _L([
        '**Pusat** adalah negara asalmu. Penyebaran dari sana lebih cepat dan tekanan lawan lebih kecil.',
        '**Sayap** adalah pangkalan tambahan, maksimal **3**, yang memperkuat penyebaran di kawasan jauh.',
      ]),
      _H('Cara membangun sayap'),
      _P(
        '**Tahan** tombol sayap (ikon jaringan, kiri atas), tunggu cincinnya terisi, lalu **seret** ke negara sasaran. Negara akan menyala **hijau** (layak) atau **merah** (belum layak) beserta alasannya. **Lepaskan** di atas negara hijau untuk membangunnya. Ketuk sekali saja untuk melihat info singkat.',
      ),
      _H('Syarat negara sasaran'),
      _L([
        'Adopsi ≥ 75%, kefasihan ≥ 35%.',
        'Prestise global ≥ 30.',
        'Berada di kawasan makro yang **berbeda** dari pusat dan sayap lainnya.',
        'Tidak sedang krisis atau embargo.',
        'CIP cukup (biaya naik tiap sayap: 30, 45, 65).',
      ]),
      _N(
        '**Risiko:** warga setempat sedikit lebih nasionalis setelah sayap berdiri, ancaman dunia naik sedikit, dan ada biaya pemeliharaan berkala. Kalau adopsi di bawah 40%, sayap **runtuh** dan prestise turun 4.',
        warn: true,
      ),
    ],
  ),
  _Chapter(
    kicker: 'BAB 13',
    title: 'Dewan Politik Bangsa-Bangsa',
    subtitle: 'Sidang, P5, kaukus, dan landmark',
    icon: Icons.account_balance_rounded,

    rows: [
      (
        Icons.lock_open_rounded,
        'Terbuka tahun 1945, saat paparan dunia 12%, atau fasih ≥ 25% di 3 negara.',
      ),
      (
        Icons.how_to_vote_rounded,
        'Menang sidang: dapat CIP dan prestise. Kalah: sanksi.',
      ),
      (
        Icons.location_city_rounded,
        'Delapan landmark kawasan dengan efek besar.',
      ),
    ],
    body: [
      _P(
        'Buka **Dewan politik** di menu kampanye. Dewan tersedia mulai 1945 atau lebih awal bila paparan dunia mencapai 12% atau kefasihan mencapai 25% di masing-masing dari tiga wilayah.',
      ),
      _H('Empat tab'),
      _L([
        '**Sidang**: kursi parlemen dunia dan resolusi yang sedang dipungut suara. Hijau = sekutu, kuning = goyah, merah = oposisi.',
        '**Kursi P5**: lima adidaya pemegang veto. Dikuasai kefasihan atau dilobi.',
        '**Kaukus**: lobi negara satu per satu (**5 CIP**). Negara non-sekutu berubah jadi sekutu dan embargonya dibuka.',
        '**Landmark**: delapan bangunan kawasan.',
      ]),
      _P(
        'Saat hari pemungutan tiba, kamu **menang** bila jumlah sekutu cukup besar dibanding oposisi. Menang memberi **CIP dan prestise**, kalah berarti **sanksi** (penutur pemula di negara oposisi berkurang dan AI maju). **Jamuan Diplomasi** (12 CIP) menarik hingga 3 negara ke kubu sekutu dan menurunkan ancaman.',
      ),
      _H('Siapa yang menjadi sekutu?'),
      _L([
        'Negara menjadi **sekutu** bila **kefasihannya ≥ 38%** atau sudah **dilobi**.',
        'Negara menjadi **oposisi** bila sedang krisis, embargo, atau sangat nasionalis di tengah ancaman tinggi.',
      ]),
      _H('Landmark kawasan'),
      _T(
        ['Kawasan', 'Efek singkat'],
        [
          [
            'Asia Tenggara & Oseania',
            'Atap adopsi +25%, penutur tidak mudah lupa',
          ],
          ['Asia Timur', 'Menembus firewall, riset AI mundur 8%'],
          ['Timur Tengah & Afrika Utara', 'Purisme turun, boikot dicegah'],
          [
            'Afrika Sub-Sahara',
            'Pertumbuhan penutur berlipat, dialek liar diredam',
          ],
          ['Eropa Barat & Utara', 'Membuka atap negara maju Tier-1'],
          ['Benua Amerika', '+10 prestise, penutur asli lebih cepat'],
        ],
      ),
      _N(
        '**Syarat membangun:** rata-rata kefasihan di kawasan itu minimal **20%** dan CIP cukup (15 sampai 20).',
      ),
    ],
  ),
  _Chapter(
    kicker: 'BAB 14',
    title: 'Penerjemahan otomatis',
    subtitle: 'Tekanan budaya sejak 1985',
    icon: Icons.smart_toy_rounded,

    rows: [
      (
        Icons.trending_up_rounded,
        'Selalu naik, makin cepat bila ancaman dunia tinggi.',
      ),
      (
        Icons.science_rounded,
        'Perlambat dengan teknologi institusi dan doktrin Teknokrat.',
      ),
      (
        Icons.undo_rounded,
        'Mundurkan dengan Sabotase, sidang, dan landmark Asia Timur.',
      ),
    ],
    body: [
      _P(
        'Mulai 1985, lihat **Riset penerjemah AI** di menu kampanye. Riset makin cepat bila **ancaman dunia** tinggi. Pada 100%, pengaruh budaya turun 2 poin setiap tahun.',
      ),
      _H('Cara memperlambat atau memundurkannya'),
      _L([
        'Teknologi institusi (Jurnal Sains, Korpus AI).',
        '**Gugatan Korpus AI** (15 CIP, mundur 7%).',
        'Menang sidang di dewan (mundur 6%).',
        'Landmark Asia Timur (mundur 8%).',
        'Menolak tawaran data AI di keputusan sulit.',
        'Doktrin Teknokrat (lebih lambat).',
      ]),
      _H('Cara menjaga ancaman dunia tetap rendah'),
      _P(
        'Jangan terlalu sering memakai dekrit paksa, jangan buru-buru membangun banyak sayap, dan manfaatkan Diplomasi Parlemen serta Jamuan.',
      ),
    ],
  ),
  _Chapter(
    kicker: 'BAB 15',
    title: 'Strategi Langkah demi Langkah',
    subtitle: 'Fase awal, tengah, dan akhir',
    icon: Icons.stairs_rounded,

    rows: [
      (
        Icons.looks_one_rounded,
        'Awal: ketuk gelembung, buka teknologi murah, Ekspedisi Media.',
      ),
      (
        Icons.looks_two_rounded,
        'Tengah: Komunitas daring, jalur Institusi, sayap pertama, lobi dewan.',
      ),
      (Icons.looks_3_rounded, 'Akhir: rebut adidaya, landmark, Piagam PBB.'),
    ],
    body: [
      _H('Fase awal (bulan-bulan pertama)'),
      _L([
        'Pilih negara asal yang baik (pelabuhan, bandara, tetangga).',
        '**Ketuk gelembung** secepatnya. Tidak ada kegiatan lain yang lebih bernilai.',
        'Buka **teknologi murah** di tiap tab (mulai dari Kamus besar dan Jalur kereta).',
        'Gunakan **Ekspedisi Media** di negara tetangga yang terbuka.',
      ]),
      _H('Fase tengah'),
      _L([
        'Raih **Jaringan Fansub** untuk membuka Asia dan Rusia.',
        'Buka jalur **Institusi** untuk akses negara maju dan memperlambat AI.',
        'Bangun **sayap** pertama di kawasan lain.',
        'Setelah dewan terbuka, **lobi** negara goyah dan siapkan suara untuk sidang.',
        'Jaga prestise. Itu penentu atap dan teknologi tinggi.',
      ]),
      _H('Fase akhir'),
      _L([
        'Rebut adidaya satu per satu (target kefasihan ≥ 45%).',
        'Bangun **landmark** di kawasan yang rata-rata kefasihannya sudah ≥ 20%.',
        'Buka **Protokol Tunggal PBB** untuk menembus atap.',
        'Pantau bar AI. Bila terlalu tinggi, prioritaskan sabotase dan kemenangan sidang.',
      ]),
    ],
  ),
  _Chapter(
    kicker: 'BAB 16',
    title: 'Tips Cepat',
    subtitle: 'Kebiasaan pemain yang menang',
    icon: Icons.lightbulb_rounded,

    rows: [
      (Icons.pause_rounded, 'Jeda tidak menghabiskan apa-apa.'),
      (
        Icons.record_voice_over_rounded,
        'Kefasihan lebih penting daripada paparan.',
      ),
      (Icons.savings_rounded, 'Jangan menumpuk CIP.'),
      (
        Icons.medical_information_rounded,
        'Baca diagnosis di header dasbor negara.',
      ),
    ],
    body: [
      _L([
        '**Jeda tidak menghabiskan apa-apa.** Pakai sesering mungkin untuk berpikir.',
        '**Kefasihan lebih penting daripada paparan.** Pemula mudah lupa, jadi ubah mereka menjadi fasih lewat Sertifikasi Baku dan teknologi kefasihan.',
        '**Jangan menumpuk CIP.** CIP yang menganggur tidak menghasilkan apa-apa.',
        '**Lihat diagnosis di header dasbor negara.** Teks seperti “Mentok Atap Prestise” memberi tahu persis apa yang menahan negara itu.',
        'Buka **Kabar** untuk membaca berita terbaru beserta tanggalnya.',
        '**Satu masalah, satu solusi.** Boikot butuh Diplomasi Parlemen, dialek liar butuh Sertifikasi Baku, firewall butuh teknologi Komunitas daring.',
        '**Hati-hati dengan solusi “gratis”.** Dekrit paksa dan pilihan keputusan tanpa CIP biasanya mahal dalam bentuk lain.',
      ]),
    ],
  ),
  _Chapter(
    kicker: 'BAB 17',
    title: 'Menyimpan & Melanjutkan',
    subtitle: 'Auto-save tiap 5 tick',
    icon: Icons.save_rounded,

    rows: [
      (Icons.autorenew_rounded, 'Gim menyimpan otomatis tiap 5 tick.'),
      (
        Icons.home_rounded,
        'Tombol Menu utama menjeda dan menyimpan sebelum keluar.',
      ),
      (
        Icons.restore_rounded,
        'LANJUTKAN memuat simpanan terakhir dalam keadaan jeda.',
      ),
    ],
    body: [
      _L([
        'Gim **menyimpan otomatis tiap 5 tick**.',
        'Tombol **Simpan dan kembali ke menu** di menu kampanye menjeda gim dan menyimpannya sebelum keluar.',
        'Dari menu, tombol **LANJUTKAN** akan memuat simpanan terakhir. Gim mulai dalam keadaan jeda, tekan Play untuk melanjutkan.',
        'Memulai kampanye baru **menimpa** simpanan lama setelah kampanye baru berjalan, dan gim akan meminta konfirmasi lebih dulu.',
        'Kampanye berlanjut setelah pemilihan, suksesi dan pencapaian ambisi.',
      ]),
      _N('Selamat bermain, dan semoga bahasamu menjadi jembatan peradaban!'),
    ],
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
//  ISI ENSIKLOPEDIA (dari README.md)
// ─────────────────────────────────────────────────────────────────────────────

const List<_Entry> _entries = [
  // ── Doktrin ────────────────────────────────────────────────────────────────
  _Entry(
    _Cat.doktrin,
    'Pidgin Niaga',
    'Cepat menular lewat pelabuhan',
    icon: Icons.sailing_rounded,
    facts: [
      (
        'Kekuatan',
        'Cepat menular lewat pelabuhan, ancaman dunia naik lebih lambat',
      ),
      ('Kelemahan', 'Sulit menembus negara maju, rawan pecah dialek'),
    ],
    body: 'Salah satu doktrin yang disarankan untuk pemula.',
  ),
  _Entry(
    _Cat.doktrin,
    'Bahasa Kitab',
    'Penutur fasih tidak pernah lupa',
    icon: Icons.auto_stories_rounded,
    facts: [
      ('Kekuatan', 'Penutur fasih tidak pernah lupa dan kebal pecah dialek'),
      ('Kelemahan', 'Awal penyebaran lambat'),
    ],
  ),
  _Entry(
    _Cat.doktrin,
    'Gelombang Pop',
    'Viral sangat cepat',
    icon: Icons.music_note_rounded,
    facts: [
      ('Kekuatan', 'Viral sangat cepat, banyak gelembung CIP'),
      ('Kelemahan', 'Pemula cepat bosan bila tidak dibakukan'),
    ],
    body: 'Salah satu doktrin yang disarankan untuk pemula.',
  ),
  _Entry(
    _Cat.doktrin,
    'Teknokrat',
    'Menembus negara maju tanpa syarat',
    icon: Icons.memory_rounded,
    facts: [
      ('Kekuatan', 'Menembus negara maju tanpa syarat, riset AI melambat'),
      ('Kelemahan', 'Sulit tumbuh di negara kurang digital'),
    ],
  ),
  _Entry(
    _Cat.doktrin,
    'Dekrit Imperial',
    'Modal awal besar, dekrit murah',
    icon: Icons.gavel_rounded,
    facts: [
      ('Kekuatan', 'Modal awal besar, dekrit dan lobi lebih murah'),
      (
        'Kelemahan',
        'Dunia cepat waspada, efek teknologi menaikkan ancaman lebih besar',
      ),
    ],
  ),

  // ── Aksara ─────────────────────────────────────────────────────────────────
  _Entry(
    _Cat.aksara,
    'Alfabet Fonemis',
    'Mudah diketik, cepat viral',
    facts: [
      ('Kelebihan', 'Mudah diketik dan cepat viral'),
      ('Kekurangan', 'Lebih rawan pecah dialek'),
    ],
  ),
  _Entry(
    _Cat.aksara,
    'Abugida / Silabis',
    'Seimbang antara tular dan prestise',
    facts: [('Kelebihan', 'Seimbang antara daya tular dan prestise')],
  ),
  _Entry(
    _Cat.aksara,
    'Logografis',
    'Sangat berprestise, tahan dialek',
    facts: [
      ('Kelebihan', 'Sangat berprestise dan tahan pecah dialek'),
      ('Kekurangan', 'Lebih lambat menular'),
    ],
  ),

  // ── Fonologi ───────────────────────────────────────────────────────────────
  _Entry(
    _Cat.fonologi,
    'Isolatif Non-Tonal',
    'Daya tular tinggi',
    facts: [('Efek', 'Daya tular tinggi, sedikit dominasi')],
  ),
  _Entry(
    _Cat.fonologi,
    'Aglutinatif Harmonis',
    'Prestise naik, dialek turun',
    facts: [('Efek', 'Prestise naik, risiko dialek turun')],
  ),
  _Entry(
    _Cat.fonologi,
    'Tonal Melodis',
    'Dominasi bahasa ibu kuat',
    facts: [('Efek', 'Dominasi bahasa ibu kuat, daya tular sedikit turun')],
  ),

  // ── Kesulitan ──────────────────────────────────────────────────────────────
  _Entry(
    _Cat.kesulitan,
    'Santai',
    'Dunia Kosmopolitan',
    icon: Icons.wb_sunny_rounded,
    facts: [
      (
        'Rasanya',
        'Dunia ramah. Krisis nyaris tidak ada, CIP melimpah, teknologi lebih murah',
      ),
      ('Cocok untuk', 'Belajar'),
    ],
  ),
  _Entry(
    _Cat.kesulitan,
    'Normal',
    'Geopolitik Realistis',
    icon: Icons.balance_rounded,
    facts: [('Rasanya', 'Tekanan datang bertahap seiring kamu tumbuh')],
  ),
  _Entry(
    _Cat.kesulitan,
    'Puris Ekstrem',
    'Nasionalisme Ketat',
    icon: Icons.local_fire_department_rounded,
    facts: [
      (
        'Rasanya',
        'Warga sangat nasionalis, krisis sering, lawan menyerang keras sejak awal, AI ngebut',
      ),
      ('Cocok untuk', 'Pemain yang sudah mahir'),
    ],
  ),

  // ── Penutur ────────────────────────────────────────────────────────────────
  _Entry(
    _Cat.penutur,
    'Belum Terpapar',
    'Belum kenal bahasamu',
    icon: Icons.person_outline_rounded,
    facts: [('Dihitung untuk dominasi budaya?', 'Tidak')],
  ),
  _Entry(
    _Cat.penutur,
    'Pemula (L2)',
    'Baru kenal, cepat lupa',
    icon: Icons.person_rounded,
    facts: [('Dihitung untuk dominasi budaya?', 'Tidak')],
    body:
        'Ubah pemula menjadi fasih lewat Sertifikasi Baku dan teknologi kefasihan.',
  ),
  _Entry(
    _Cat.penutur,
    'Fasih',
    'Lancar berbicara',
    icon: Icons.record_voice_over_rounded,
    facts: [('Dihitung untuk dominasi budaya?', 'Ya')],
  ),
  _Entry(
    _Cat.penutur,
    'Penutur Asli (L1)',
    'Dipakai di rumah, diwariskan',
    icon: Icons.home_rounded,
    facts: [('Dihitung untuk dominasi budaya?', 'Ya')],
  ),

  // ── Gelembung ──────────────────────────────────────────────────────────────
  _Entry(
    _Cat.gelembung,
    'Gelembung Kuning',
    'Tren',
    icon: Icons.circle_rounded,
    facts: [
      ('Artinya', 'Kabar baik: jangkauan baru atau ambang tercapai'),
      ('Kalau diketuk', '+CIP'),
      (
        'Auto-collect',
        'Bisa diambil otomatis, dengan hadiah sedikit lebih kecil',
      ),
    ],
  ),
  _Entry(
    _Cat.gelembung,
    'Gelembung Merah',
    'Purisme',
    icon: Icons.circle_rounded,
    facts: [
      ('Artinya', 'Gerakan penolak bahasa muncul'),
      ('Kalau diketuk', '+CIP dan purisme negara itu turun sedikit'),
    ],
  ),
  _Entry(
    _Cat.gelembung,
    'Gelembung Ungu',
    'Dialek',
    icon: Icons.circle_rounded,
    facts: [
      ('Artinya', 'Dialek mulai bergeser'),
      ('Kalau diketuk', '+CIP dan risiko pecah dialek turun'),
    ],
  ),
  _Entry(
    _Cat.gelembung,
    'Gelembung Oranye',
    'Serangan lawan',
    icon: Icons.circle_rounded,
    facts: [
      ('Artinya', 'Blok bahasa lain menyerang'),
      ('Kalau diketuk', '+CIP'),
    ],
  ),
  _Entry(
    _Cat.gelembung,
    'Gelembung Hijau',
    'Titik mula',
    icon: Icons.circle_rounded,
    facts: [('Kalau diketuk', '+CIP')],
  ),

  // ── Kekuatan ───────────────────────────────────────────────────────────────
  _Entry(
    _Cat.kekuatan,
    'Daya Tular',
    'Seberapa cepat bahasa menular',
    icon: Icons.bolt_rounded,
    facts: [
      ('Pengaruh', 'Kecepatan menular ke negara baru dan orang baru'),
      ('Baik bila', 'Tinggi'),
    ],
  ),
  _Entry(
    _Cat.kekuatan,
    'Prestise',
    'Atap dan syarat teknologi tinggi',
    icon: Icons.workspace_premium_rounded,
    facts: [
      (
        'Pengaruh',
        'Atap penyebaran, daya tarik, dan syarat membuka teknologi tinggi',
      ),
      ('Baik bila', 'Tinggi'),
    ],
  ),
  _Entry(
    _Cat.kekuatan,
    'Dominasi L1',
    'Fasih menjadi penutur asli',
    icon: Icons.home_rounded,
    facts: [
      ('Pengaruh', 'Seberapa cepat penutur fasih menjadi penutur asli'),
      ('Baik bila', 'Tinggi'),
    ],
  ),
  _Entry(
    _Cat.kekuatan,
    'Risiko Kreol',
    'Peluang pecah jadi dialek liar',
    icon: Icons.call_split_rounded,
    facts: [
      (
        'Pengaruh',
        'Peluang bahasa pecah menjadi dialek liar di negara tertentu',
      ),
      ('Baik bila', 'Rendah'),
    ],
  ),

  // ── Teknologi ──────────────────────────────────────────────────────────────
  _Entry(
    _Cat.teknologi,
    'Tab Linguistik',
    '8 simpul aturan bahasa',
    icon: Icons.translate_rounded,
    body: 'Aturan bahasa itu sendiri: ejaan, tata bahasa, kosakata.',
  ),
  _Entry(
    _Cat.teknologi,
    'Tab Jaringan & media',
    '8 simpul penyebar budaya',
    icon: Icons.movie_rounded,
    body: 'Meme, musik, film, gim, komik.',
  ),
  _Entry(
    _Cat.teknologi,
    'Tab Institusi',
    '8 simpul lembaga dunia',
    icon: Icons.account_balance_rounded,
    body: 'Universitas, penerbangan, bank, sekolah, PBB.',
  ),
  _Entry(
    _Cat.teknologi,
    'Tab Diplomasi',
    '8 simpul budaya sehari-hari',
    icon: Icons.diversity_3_rounded,
    body: 'Sapaan egaliter, dongeng lokal, pariwisata, pernikahan campuran.',
  ),
  _Entry(
    _Cat.teknologi,
    'Komunitas daring',
    'Kunci negara berfirewall',
    icon: Icons.vpn_lock_rounded,
    facts: [('Membuka', 'Tiongkok, Rusia, Iran, Kazakhstan')],
  ),
  _Entry(
    _Cat.teknologi,
    'Jurnal sains',
    'Akses negara maju Tier-1',
    icon: Icons.science_rounded,
    facts: [
      ('Efek', 'Membuka negara maju Tier-1 sekaligus memperlambat riset AI'),
    ],
  ),
  _Entry(
    _Cat.teknologi,
    'Regulasi AI',
    'Akses Tier-1, AI melambat',
    icon: Icons.code_rounded,
    facts: [
      ('Efek', 'Membuka negara maju Tier-1 sekaligus memperlambat riset AI'),
    ],
  ),
  _Entry(
    _Cat.teknologi,
    'Bahasa ibu',
    'Meredam boikot nasionalis',
    icon: Icons.handshake_rounded,
    facts: [('Efek', 'Menurunkan boikot nasionalis')],
  ),
  _Entry(
    _Cat.teknologi,
    'Piagam PBB',
    'Simpul terakhir',
    icon: Icons.public_rounded,
    facts: [
      ('Efek', 'Membuka atap adopsi 100% (kecuali negara sedang embargo)'),
      ('Catatan', 'Tidak bisa dicabut'),
    ],
  ),

  // ── Jalur ──────────────────────────────────────────────────────────────────
  _Entry(
    _Cat.jalur,
    'Jalur Darat (Kereta)',
    'Menular ke tetangga',
    icon: Icons.train_rounded,
    facts: [('Syarat', 'Negara bertetangga')],
  ),
  _Entry(
    _Cat.jalur,
    'Jalur Laut (Kapal)',
    'Menular lewat pelabuhan',
    icon: Icons.directions_boat_rounded,
    facts: [('Syarat', 'Negara punya pelabuhan besar')],
  ),
  _Entry(
    _Cat.jalur,
    'Jalur Udara (Pesawat)',
    'Menular lewat bandara',
    icon: Icons.flight_rounded,
    facts: [('Syarat', 'Negara punya bandara besar, prestise ≥ 18')],
  ),

  // ── Hambatan ───────────────────────────────────────────────────────────────
  _Entry(
    _Cat.hambatan,
    'Firewall Digital',
    'Tiongkok, Rusia, Iran, Kazakhstan',
    icon: Icons.local_fire_department_rounded,
    facts: [('Solusi', 'Teknologi Komunitas daring')],
  ),
  _Entry(
    _Cat.hambatan,
    'Ekonomi Tier-1',
    'AS, Jerman, Jepang, dkk.',
    icon: Icons.attach_money_rounded,
    facts: [('Solusi', 'Teknologi akses Tier-1 atau doktrin Teknokrat')],
    body:
        'Atap adopsi negara sangat kaya sangat rendah sampai kamu punya akses khusus.',
  ),
  _Entry(
    _Cat.hambatan,
    'Embargo',
    'Perbatasan tertutup',
    icon: Icons.do_not_disturb_on_rounded,
    facts: [('Dampak', 'Penyebaran nyaris berhenti')],
    body: 'Bisa dibuka lewat Diplomasi Parlemen atau lobi di Kaukus.',
  ),
  _Entry(
    _Cat.hambatan,
    'Atap Adopsi',
    'Batas maksimal tiap negara',
    icon: Icons.vertical_align_top_rounded,
    facts: [
      ('Naikkan dengan', 'Prestise tinggi, keterbukaan budaya, dan landmark'),
    ],
  ),

  // ── Krisis ─────────────────────────────────────────────────────────────────
  _Entry(
    _Cat.krisis,
    'Tahap 1: Debat Parlemen',
    'Adopsi sekitar 16% (Normal)',
    icon: Icons.record_voice_over_rounded,
    body: 'Politisi mulai bersuara, purisme naik.',
  ),
  _Entry(
    _Cat.krisis,
    'Tahap 2: Proteksi & Kuota',
    'Adopsi sekitar 36% (Normal)',
    icon: Icons.shield_rounded,
    body:
        'Pemerintah memajaki media asing, sebagian pemula hilang, bisa muncul krisis.',
  ),
  _Entry(
    _Cat.krisis,
    'Tahap 3: Darurat Identitas',
    'Fasih sekitar 62% (Normal)',
    icon: Icons.priority_high_rounded,
    body:
        'Muncul keputusan sulit. Pilihan yang tampak gratis biasanya punya harga tersembunyi.',
  ),
  _Entry(
    _Cat.krisis,
    'Boikot Nasionalis',
    'Pertumbuhan anjlok',
    icon: Icons.block_rounded,
    facts: [
      ('Dampak', 'Pertumbuhan anjlok dan penutur terus berkurang'),
      ('Solusi', 'Diplomasi Parlemen, Piagam Koeksistensi'),
    ],
  ),
  _Entry(
    _Cat.krisis,
    'Sensor Algoritma',
    'Platform memblokir bahasamu',
    icon: Icons.filter_alt_off_rounded,
    facts: [('Dampak', 'Platform digital memblokir bahasamu')],
  ),
  _Entry(
    _Cat.krisis,
    'Mutasi Pijin Liar',
    'Pecah jadi dialek terpisah',
    icon: Icons.call_split_rounded,
    facts: [
      ('Dampak', 'Bahasa melenceng cepat menjadi dialek terpisah'),
      ('Solusi', 'Sertifikasi Baku'),
    ],
  ),
  _Entry(
    _Cat.krisis,
    'Intervensi Blok Asing',
    'Kursus tandingan bersubsidi',
    icon: Icons.flag_circle_rounded,
    facts: [('Dampak', 'Blok lawan mensubsidi kursus tandingan')],
  ),
  _Entry(
    _Cat.krisis,
    'Pemberontakan Sekolah Bawah Tanah',
    'Akibat pemaksaan berlebihan',
    icon: Icons.school_rounded,
    facts: [
      ('Penyebab', 'Dekrit Asimilasi Paksa dibiarkan terlalu lama'),
      ('Dampak', 'Menghancurkan banyak penutur dan menutup perbatasan'),
    ],
  ),

  // ── Operasi ────────────────────────────────────────────────────────────────
  _Entry(
    _Cat.operasi,
    'Ekspedisi Media',
    '8 CIP • 25 hari',
    icon: Icons.movie_filter_rounded,
    facts: [('Fungsi', 'Mendorong penutur baru setiap hari secara damai')],
  ),
  _Entry(
    _Cat.operasi,
    'Diplomasi Parlemen',
    '10 CIP • 30 hari',
    icon: Icons.account_balance_rounded,
    facts: [('Fungsi', 'Menurunkan purisme dan gejolak, membuka embargo')],
  ),
  _Entry(
    _Cat.operasi,
    'Sertifikasi Baku',
    '7 CIP • 25 hari',
    icon: Icons.verified_rounded,
    facts: [('Fungsi', 'Mengubah pemula menjadi fasih, mencegah dialek liar')],
  ),
  _Entry(
    _Cat.operasi,
    'Gugatan Korpus AI',
    '15 CIP • 35 hari',
    icon: Icons.dns_rounded,
    facts: [('Fungsi', 'Memundurkan riset AI global 7%')],
  ),
  _Entry(
    _Cat.operasi,
    'Dekrit Asimilasi Paksa',
    '9 CIP • tanpa batas',
    icon: Icons.gavel_rounded,
    facts: [
      (
        'Fungsi',
        'Penutur fasih melonjak menjadi penutur asli, atap adopsi jebol',
      ),
      (
        'Risiko',
        'Gejolak bawah tanah naik (100% = pemberontakan), ancaman dunia naik, prestise turun',
      ),
      ('Jeda', 'Sekitar 25 hari setelah dicabut sebelum bisa dipasang lagi'),
    ],
    body:
        'Pakai seperti obat keras: sebentar saja, lalu cabut sebelum gejolak penuh.',
  ),
  _Entry(
    _Cat.operasi,
    'Padamkan Krisis',
    '6 CIP • seketika',
    icon: Icons.fire_extinguisher_rounded,
    facts: [('Catatan', 'Hanya muncul bila ada krisis di negara itu')],
  ),

  // ── Pesaing ────────────────────────────────────────────────────────────────
  _Entry(
    _Cat.pesaing,
    'Tujuh Blok Bahasa',
    'Inggris, Mandarin, dan kawan-kawan',
    icon: Icons.language_rounded,
    facts: [
      (
        'Blok',
        'Inggris, Mandarin, Spanyol-Portugis, Prancis, Arab, Rusia, bahasa lokal',
      ),
      (
        'Perilaku',
        'Berkembang sendiri, bisa viral, menyebar ke tetangga, pelabuhan, dan bandara',
      ),
      (
        'Pangkalan',
        'Punya pusat dan sayap sendiri (ikon bintang dan hub di peta)',
      ),
    ],
  ),
  _Entry(
    _Cat.pesaing,
    'Serangan Balik',
    'Dipicu ancaman dunia tinggi',
    icon: Icons.shield_rounded,
    facts: [
      ('Pemicu', 'Ancaman dunia tinggi, setelah masa tenang awal'),
      ('Tanda', 'Panah berwarna ungu atau warna blok'),
    ],
  ),
  _Entry(
    _Cat.pesaing,
    'Cara Melawan',
    'Fasih, rebut pusat, jaga ancaman',
    icon: Icons.sports_martial_arts_rounded,
    facts: [
      ('Kefasihan', 'Makin banyak warga fasih, makin luruh bahasa lawan'),
      ('Rebut pusat', 'Kefasihan ≥ 45% di negara pusat lawan melemahkannya'),
      ('Ancaman dunia', 'Jaga tetap rendah'),
    ],
  ),

  // ── Pangkalan ──────────────────────────────────────────────────────────────
  _Entry(
    _Cat.pangkalan,
    'Pusat',
    'Negara asal bahasamu',
    icon: Icons.star_rounded,
    facts: [
      ('Efek', 'Penyebaran dari sana lebih cepat, tekanan lawan lebih kecil'),
      ('Catatan', 'Tidak bisa diubah selama kampanye'),
    ],
  ),
  _Entry(
    _Cat.pangkalan,
    'Sayap',
    'Pangkalan tambahan, maksimal 3',
    icon: Icons.hub_rounded,
    facts: [
      ('Biaya', '30, 45, 65 CIP (naik tiap sayap)'),
      (
        'Syarat',
        'Adopsi ≥ 75%, fasih ≥ 35%, prestise ≥ 30, kawasan makro berbeda, tidak krisis/embargo',
      ),
      (
        'Risiko',
        'Warga lebih nasionalis, ancaman dunia naik, biaya pemeliharaan. Adopsi < 40% membuat sayap runtuh dan prestise turun 4',
      ),
    ],
  ),

  // ── Dewan ──────────────────────────────────────────────────────────────────
  _Entry(
    _Cat.dewan,
    'Pintu Dewan',
    'Terbuka otomatis',
    icon: Icons.lock_open_rounded,
    facts: [('Syarat', '1945, paparan dunia 12%, atau fasih ≥ 25% di 3 wilayah')],
  ),
  _Entry(
    _Cat.dewan,
    'Sidang',
    'Kursi parlemen dan resolusi',
    icon: Icons.how_to_vote_rounded,
    facts: [
      ('Warna kursi', 'Hijau = sekutu, kuning = goyah, merah = oposisi'),
      ('Menang', 'CIP dan prestise'),
      ('Kalah', 'Sanksi: pemula di negara oposisi berkurang dan AI maju'),
      (
        'Jamuan Diplomasi',
        '12 CIP: menarik hingga 3 negara ke kubu sekutu dan menurunkan ancaman',
      ),
    ],
  ),
  _Entry(
    _Cat.dewan,
    'Kursi P5',
    'Lima adidaya pemegang veto',
    icon: Icons.chair_rounded,
    body:
        'Dikuasai kefasihan atau dilobi. AS, Tiongkok, Inggris, Prancis, dan Rusia.',
  ),
  _Entry(
    _Cat.dewan,
    'Kaukus',
    'Lobi negara satu per satu',
    icon: Icons.groups_rounded,
    facts: [
      ('Biaya', '5 CIP per negara'),
      ('Efek', 'Negara non-sekutu berubah jadi sekutu dan embargonya dibuka'),
    ],
  ),
  _Entry(
    _Cat.dewan,
    'Sekutu & Oposisi',
    'Siapa memihak siapa',
    icon: Icons.balance_rounded,
    facts: [
      ('Sekutu', 'Kefasihan ≥ 38% atau sudah dilobi'),
      (
        'Oposisi',
        'Sedang krisis, embargo, atau sangat nasionalis di tengah ancaman tinggi',
      ),
    ],
  ),

  // ── Landmark ───────────────────────────────────────────────────────────────
  _Entry(
    _Cat.landmark,
    'Landmark: Asia Tenggara & Oseania',
    'Atap adopsi +25%',
    facts: [('Efek', 'Atap adopsi +25%, penutur tidak mudah lupa')],
  ),
  _Entry(
    _Cat.landmark,
    'Landmark: Asia Timur',
    'Menembus firewall',
    facts: [('Efek', 'Menembus firewall, riset AI mundur 8%')],
  ),
  _Entry(
    _Cat.landmark,
    'Landmark: Timur Tengah & Afrika Utara',
    'Purisme turun',
    facts: [('Efek', 'Purisme turun, boikot dicegah')],
  ),
  _Entry(
    _Cat.landmark,
    'Landmark: Afrika Sub-Sahara',
    'Pertumbuhan berlipat',
    facts: [('Efek', 'Pertumbuhan penutur berlipat, dialek liar diredam')],
  ),
  _Entry(
    _Cat.landmark,
    'Landmark: Eropa Barat & Utara',
    'Membuka atap Tier-1',
    facts: [('Efek', 'Membuka atap negara maju Tier-1')],
  ),
  _Entry(
    _Cat.landmark,
    'Landmark: Benua Amerika',
    '+10 prestise',
    facts: [('Efek', '+10 prestise, penutur asli lebih cepat')],
    body:
        'Syarat membangun landmark: rata-rata kefasihan kawasan minimal 20% dan CIP cukup (15 sampai 20). Ada delapan kawasan, masing-masing punya satu landmark.',
  ),

  // ── Riset AI ───────────────────────────────────────────────────────────────
  _Entry(
    _Cat.ai,
    'Riset AI Penerjemah',
    'Pada 100%, pengaruh budaya berkurang 2 poin per tahun.',
    facts: [
      ('Sifat', 'Selalu naik, makin cepat bila ancaman dunia tinggi'),
      ('Tanda bahaya', 'Buka menu kampanye untuk memantau kemajuan'),
    ],
  ),
  _Entry(
    _Cat.ai,
    'Memperlambat & Memundurkan AI',
    'Enam cara',
    icon: Icons.undo_rounded,
    facts: [
      ('Teknologi', 'Jurnal Sains dan Korpus AI'),
      ('Gugatan Korpus AI', '15 CIP, mundur 7%'),
      ('Menang sidang', 'Mundur 6%'),
      ('Landmark Asia Timur', 'Mundur 8%'),
      ('Keputusan sulit', 'Tolak tawaran data AI'),
      ('Doktrin', 'Teknokrat (lebih lambat)'),
    ],
  ),
  _Entry(
    _Cat.ai,
    'Ancaman Dunia',
    'Pemicu serangan balik dan AI ngebut',
    icon: Icons.public_rounded,
    body:
        'Jaga tetap rendah: jangan terlalu sering memakai dekrit paksa, jangan buru-buru membangun banyak sayap, dan manfaatkan Diplomasi Parlemen serta Jamuan.',
  ),

  // ── Istilah ────────────────────────────────────────────────────────────────
  _Entry(
    _Cat.istilah,
    'CIP',
    'Cultural Influence Points',
    body: 'Poin pengaruh budaya, mata uang gim.',
  ),
  _Entry(
    _Cat.istilah,
    'L1 / L2',
    'Bahasa ibu / bahasa kedua',
    body:
        'L1 adalah bahasa ibu (penutur asli), L2 adalah bahasa kedua (pemula).',
  ),
  _Entry(
    _Cat.istilah,
    'Kreol',
    'Bahasa pecah jadi dialek baru',
    body:
        'Bahasa pecah menjadi dialek baru yang terpisah. Pantau Risiko Kreol agar tetap rendah.',
  ),
  _Entry(
    _Cat.istilah,
    'Purisme',
    'Keinginan mempertahankan bahasa lokal',
    body:
        'Keinginan warga mempertahankan bahasa lokal. Makin tinggi purisme, makin keras penolakan.',
  ),
  _Entry(
    _Cat.istilah,
    'Embargo',
    'Perbatasan tertutup',
    body: 'Perbatasan tertutup sehingga penyebaran terhambat.',
  ),
  _Entry(
    _Cat.istilah,
    'Atap Adopsi',
    'Batas maksimal penutur',
    body: 'Batas maksimal persentase penutur di suatu negara.',
  ),
  _Entry(
    _Cat.istilah,
    'Tier-1',
    'Ekonomi sangat besar',
    body:
        'Negara dengan ekonomi sangat besar, misalnya AS, Jerman, dan Jepang.',
  ),
  _Entry(
    _Cat.istilah,
    'P5',
    'Lima adidaya pemegang veto',
    body: 'AS, Tiongkok, Inggris, Prancis, dan Rusia.',
  ),
  _Entry(
    _Cat.istilah,
    'Hub / Pusat',
    'Pangkalan utama sebuah bahasa',
    body:
        'Pangkalan utama sebuah bahasa. Pusat sebuah bahasa bisa dilemahkan bila kefasihan di sana ≥ 45%.',
  ),
];

class GuideEncyclopediaScreen extends StatefulWidget {
  /// 0 = Panduan, 1 = Ensiklopedia, 2 = Tentang.
  final int initialTab;
  const GuideEncyclopediaScreen({super.key, this.initialTab = 0});

  static Future<void> open(BuildContext context, {int tab = 0}) {
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => GuideEncyclopediaScreen(initialTab: tab),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  State<GuideEncyclopediaScreen> createState() =>
      _GuideEncyclopediaScreenState();
}

class _GuideEncyclopediaScreenState extends State<GuideEncyclopediaScreen> {
  static const List<(IconData, String, String)> _features = [
    (
      Icons.translate_rounded,
      'Rancang bahasa',
      'Pilih doktrin, aksara, fonologi, dan rumpun. Pilihanmu tampil di peta dan memberi efek sepanjang permainan.',
    ),
    (
      Icons.public_rounded,
      'Peta Dunia Hidup',
      'Bahasa menular lewat darat, laut, dan udara, memicu reaksi warga dan krisis di tiap negara.',
    ),
    (
      Icons.account_tree_rounded,
      'Pohon Teknologi',
      'Empat tab dengan 32 simpul yang membentuk strategi penyebaranmu.',
    ),
    (
      Icons.groups_rounded,
      'Bahasa Pesaing',
      'Tujuh blok bahasa yang berkembang sendiri, menekan penuturmu, dan menyerang balik.',
    ),
    (
      Icons.account_balance_rounded,
      'Dewan Politik',
      'Sidang, kaukus, kursi P5, dan landmark kawasan untuk merebut dukungan dunia.',
    ),
    (
      Icons.smart_toy_rounded,
      'Balapan Melawan AI',
      'Riset AI penerjemah terus naik. Selesaikan misimu sebelum bahasamu kehilangan alasan untuk dipelajari.',
    ),
  ];

  static const List<(int, String, IconData)> _stats = [
    (5, 'Doktrin', Icons.flag_rounded),
    (3, 'Aksara', Icons.edit_rounded),
    (3, 'Fonologi', Icons.graphic_eq_rounded),
    (11, 'Rumpun', Icons.account_tree_rounded),
    (32, 'Simpul teknologi', Icons.science_rounded),
    (7, 'Blok bahasa', Icons.language_rounded),
    (5, 'Adidaya P5', Icons.gavel_rounded),
    (8, 'Landmark', Icons.location_city_rounded),
  ];

  late int page = widget.initialTab.clamp(0, 2);
  int chapter = 0;
  _Cat? category;
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 790;
    return Scene(
      child: Column(
        children: [
          RailBar(
            Row(
              children: [
                IconButton(
                  tooltip: 'Kembali',
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
                const SizedBox(width: 8),
                Expanded(child: heading('Perpustakaan', size: 19)),
                if (!narrow) caption('Politik dan Dinasti    /    1900'),
              ],
            ),
          ),
          AtlasTabs(
            items: const [
              (Icons.menu_book, 'Panduan'),
              (Icons.auto_stories, 'Ensiklopedia'),
              (Icons.info_outline, 'Tentang'),
            ],
            selected: page,
            onSelect: (i) => setState(() => page = i),
          ),
          Expanded(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                padding: EdgeInsets.all(narrow ? 6 : 18),
                child: switch (page) {
                  0 => _manual(narrow),
                  1 => _encyclopedia(narrow),
                  _ => _about(),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _manual(bool narrow) {
    final ch = _chapters[chapter];
    final contents = Frame(
      padding: EdgeInsets.zero,
      child: ListView(
        key: ValueKey(chapter),
        padding: const EdgeInsets.all(16),
        children: [
          if (!narrow)
            Engraving(switch (chapter) {
              6 || 7 || 11 => 1,
              9 || 12 => 2,
              8 || 10 || 14 => 3,
              _ => 0,
            }, height: 120),
          const SizedBox(height: 10),
          caption('${ch.kicker}    /    ${ch.subtitle}'),
          const SizedBox(height: 6),
          heading(ch.title, size: narrow ? 19 : 26),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Ringkasan bab'),
            children: [
              for (final (icon, text) in ch.rows)
                ListTile(
                  leading: Icon(icon, color: brass),
                  title: Text(text),
                ),
            ],
          ),
          for (final block in ch.body)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _block(block),
            ),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: chapter == 0
                    ? null
                    : () => setState(() => chapter--),
                child: const Text('Sebelumnya'),
              ),
              TextButton(
                onPressed: chapter == _chapters.length - 1
                    ? null
                    : () => setState(() => chapter++),
                child: const Text('Berikutnya'),
              ),
            ],
          ),
        ],
      ),
    );
    if (narrow) {
      return Column(
        children: [
          Material(
            color: night,
            child: DropdownButton<int>(
              isExpanded: true,
              value: chapter,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              onChanged: (i) => setState(() => chapter = i!),
              items: [
                for (final (i, item) in _chapters.indexed)
                  DropdownMenuItem(
                    value: i,
                    child: Text(
                      '${i + 1}    ${item.title}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: contents),
        ],
      );
    }
    return Row(
      children: [
        SizedBox(
          width: 304,
          child: Frame(
            padding: const EdgeInsets.all(5),
            child: ListView(
              children: [
                for (final (i, item) in _chapters.indexed)
                  ListTile(
                    selected: i == chapter,
                    selectedTileColor: const Color(0xff244a44),
                    leading: Icon(item.icon, size: 21),
                    title: Text(
                      '${i + 1}.  ${item.title}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () => setState(() => chapter = i),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: contents),
      ],
    );
  }

  Widget _text(String raw) {
    final parts = raw.split('**');
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, part) in parts.indexed)
            TextSpan(
              text: part,
              style: i.isOdd
                  ? const TextStyle(color: brass, fontWeight: FontWeight.bold)
                  : null,
            ),
        ],
      ),
      style: const TextStyle(fontSize: 16, height: 1.38, color: ivory),
    );
  }

  Widget _block(_B b) => switch (b) {
    _P() => _text(b.t),
    _H() => heading(b.t, size: 18, color: brass),
    _N() => Container(
      color: b.warn ? const Color(0xff532f28) : pine,
      padding: const EdgeInsets.all(12),
      child: _text(b.t),
    ),
    _L() => Column(
      spacing: 10,
      children: [
        for (final item in b.items)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 5, right: 8),
                child: Icon(Icons.diamond_outlined, size: 13, color: brass),
              ),
              Expanded(child: _text(item)),
            ],
          ),
      ],
    ),
    _T() => Table(
      border: TableBorder.all(color: rim, width: .6),
      children: [
        for (final (i, cells) in [b.head, ...b.rows].indexed)
          TableRow(
            decoration: BoxDecoration(
              color: i == 0
                  ? const Color(0xff2a5149)
                  : i.isOdd
                  ? night
                  : pine,
            ),
            children: [
              for (final cell in cells)
                Padding(padding: const EdgeInsets.all(8), child: _text(cell)),
            ],
          ),
      ],
    ),
  };

  Widget _encyclopedia(bool narrow) {
    final query = search.text.trim().toLowerCase();
    final found = _entries
        .where(
          (item) =>
              (category == null || category == item.cat) &&
              '${item.title} ${item.cat.label} ${item.tagline} ${item.body} ${item.facts}'
                  .toLowerCase()
                  .contains(query),
        )
        .toList();
    return Frame(
      padding: EdgeInsets.all(narrow ? 8 : 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Cari istilah',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            onPressed: () => setState(search.clear),
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: DropdownButton<_Cat?>(
                  isExpanded: true,
                  value: category,
                  hint: const Text('Semua'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Semua')),
                    for (final cat in _Cat.values)
                      DropdownMenuItem(
                        value: cat,
                        child: Text(cat.label, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (value) => setState(() => category = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: found.isEmpty
                ? const Center(child: Text('Istilah tidak ditemukan.'))
                : ListView.builder(
                    key: ValueKey((category, query)),
                    itemCount: found.length,
                    itemBuilder: (_, i) {
                      final e = found[i];
                      return ExpansionTile(
                        leading: Icon(e.iconOf, color: brass),
                        title: Text(
                          e.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('${e.cat.label}   ·   ${e.tagline}'),
                        childrenPadding: const EdgeInsets.all(14),
                        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                        backgroundColor: night,
                        children: [
                          if (e.body.isNotEmpty) _text(e.body),
                          for (final (key, value) in e.facts)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: _text('**$key**    $value'),
                            ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _about() => Frame(
    child: ListView(
      children: [
        const Engraving(3, height: 150),
        const SizedBox(height: 16),
        heading('$_kGameTitle1 $_kGameTitle2'),
        caption('$_kGenre   •   $_kEngine   •   v$_kVersion'),
        if (_kDeveloper.isNotEmpty) const Text(_kDeveloper),
        if (_kContact.isNotEmpty) const Text(_kContact),
        const Divider(height: 28),
        _text(
          'Tahun 1900. Lima pendiri mengikat janji untuk menyebarkan satu bahasa. Pilih sekutu, pertahankan kepercayaan pengurus, dan siapkan generasi penerus.',
        ),
        for (final (icon, title, body) in _features)
          ListTile(
            leading: Icon(icon, color: brass),
            title: Text(title),
            subtitle: Text(body),
          ),
        const Divider(height: 26),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          children: [
            for (final (n, title, icon) in _stats)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: brass, size: 18),
                  Text('   $n  $title'),
                ],
              ),
          ],
        ),
        const SizedBox(height: 20),
        _text(
          'Simpanan otomatis tersimpan di perangkat ini. Huruf Cinzel dan Source Sans 3 digunakan berdasarkan SIL Open Font License.',
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: 'The Age of Ambition',
            ),
            child: const Text('Lisensi perangkat lunak'),
          ),
        ),
      ],
    ),
  );
}
