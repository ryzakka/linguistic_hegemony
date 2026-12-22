# The Age of Ambition

Simulasi politik dan dinasti sejak 1 Januari 1900. Bangun karier, pilih sekutu dan pertahankan pengaruh keluarga selama beberapa generasi. Bahasa adalah satu dari delapan instrumen kekuasaan.

**[Panduan kampanye dan contoh pembukaan 1900–1905](docs/perjalanan-politik.md)**

## 1. Perjalanan politik

Buka **Politik** atau tekan **P** untuk mencalonkan diri, memeriksa proyeksi 100 kursi, dan mencari sekutu. Setiap Januari tersedia dua tindakan pribadi. Gunakan koin untuk karier pribadi dan CIP untuk kegiatan organisasi.

Raih 25 dukungan untuk masuk dewan. Buka **Politik → Negara** untuk memeriksa konstitusi, pejabat, pajak, produksi dan kesiapan militer. Ambang jabatan dan jadwal mandat bergantung pada pemerintahan wilayah. Jabatan ketua organisasi dipilih terpisah. Bila kehilangan kekuasaan, kamu tetap mengendalikan orang yang sama dan dapat kembali melalui oposisi. Saat wafat atau pensiun, kendali beralih ke penerus yang membawa sebagian harta dan pengaruh tanpa mewarisi jabatan publik.

Pilih satu dari delapan ambisi. Kemajuan dinasti, kemerdekaan, ekonomi, reformasi, perebutan kekuasaan, politik di balik layar, kepemimpinan internasional, dan dominasi budaya memberi jalur pencapaian berbeda. Kampanye tetap berjalan setelah suatu tujuan tercapai.

### Tokoh dan warisan keluarga

Di **Politik → Koalisi**, ikuti siapa yang menggalang pendukung dan siapa yang berseberangan. Buka **Intrik** untuk membaca motif orang dalam sebelum bertindak. Di **Dinasti**, pilih pasangan, periksa pendapatan aset dan tinjau janji yang akan diwarisi penerus.

[Panduan keluarga dan suksesi](docs/perjalanan-politik.md#aliansi-keluarga) · [Uji keseimbangan dan prioritas desain](docs/simulasi-tokoh.md)

### Kantor pribadi

Masuk melalui **Politik → Karier**. Buka lukisan ruang sidang untuk menggalang suara, temui menteri di kabinet, periksa suksesi kerajaan di istana, atau rundingkan traktat dengan utusan asing. Ketuk potret pemimpin faksi untuk membaca ingatannya dan menyelidiki rahasia pribadinya.

[Contoh petisi 78 suara dan panduan ruang kekuasaan](docs/perjalanan-politik.md#kantor-pribadi-dan-ruang-kekuasaan)

### Intrik dan perebutan kekuasaan

Pilih **Politik → Intrik** untuk menggagalkan persekongkolan, mendirikan partai, menantang ketua, menanggapi skandal atau menggugat kabinet. Ketika peta berhenti karena laporan intrik, periksa siapa yang mendekati pengurusmu sebelum memasuki Januari.

[Panduan intrik dan contoh kembali dari oposisi](docs/perjalanan-politik.md#intrik-dan-perebutan-kekuasaan)

### Politik internal

Buka **Politik → Faksi** untuk menemui pemimpin partai, bangsawan, industrialis, serikat buruh, perwira, pemuka agama dan elite kerajaan. Perhatikan tuntutan dan reaksi mereka sebelum mengesahkan kebijakan. Di pemerintahan parlementer, kursi satu partai mitra dapat mengubah posisi minoritas menjadi pemerintahan koalisi.

[Panduan perundingan, janji, dan kabinet koalisi](docs/perjalanan-politik.md#politik-internal-dan-faksi)

### Pemerintahan tahun 1900

Pemilu AS dalam kampanye pertama kali berlangsung pada 1904. Di Kekaisaran Jerman, dukungan Reichstag perlu disertai restu istana. Di Rusia, tokoh menghadapi audiensi istana. Di Hindia Belanda, mandat delegasi membuka negosiasi otonomi.

Lihat [panduan konstitusi, ekonomi dan pertahanan](docs/perjalanan-politik.md#konstitusi-dan-kekuasaan). Saat meninjau wilayah lain di peta, buka **Data → Negara**. Profil awal 166 wilayah tersimpan di [institutions_1900.dart](lib/features/simulation/domain/institutions_1900.dart). Wilayah internal memakai konstitusi dan anggaran induknya.

### Pengaruh bahasa

Ambisi budaya dapat dicapai dengan pengaruh budaya 70 dan delapan traktat. Jalur lain adalah kefasihan 65% dunia, atau 40% dengan sedikitnya empat pusat adidaya yang masing-masing mencapai kefasihan 45%. Saat penerjemahan otomatis mencapai 100%, pengaruh budaya turun 2 poin per tahun.

## 2. Memahami Tingkat Penutur

Penduduk tiap negara dibagi menjadi empat kelompok:

| Tingkat | Artinya | Dihitung untuk dominasi bahasa? |
|---|---|---|
| **Belum terpapar** | Belum kenal bahasamu | Tidak |
| **Pemula** (L2) | Baru kenal, cepat lupa | Tidak |
| **Fasih** | Lancar berbicara | **Ya** |
| **Penutur asli** (L1) | Dipakai di rumah, diwariskan ke anak | **Ya** |

Alurnya: **Belum terpapar → Pemula → Fasih → Penutur asli.**

Jadi jangan hanya mengejar jumlah orang yang "pernah dengar". Yang menentukan dominasi bahasa adalah orang yang **fasih dan berbahasa ibu**.

---

## 3. Persiapan Kampanye

Mulai dari kesulitan, lalu bentuk organisasi dan rancang bahasamu. Di layar **Bahasa gerakan**, pilih kategori di panel kiri atau menu atas pada layar kecil. Kamu bisa langsung membuka peta dengan pengaturan awal.

### Langkah 1: Kesulitan

| Level | Rasanya |
|---|---|
| **Santai** | Dunia ramah. Krisis nyaris tidak ada, CIP melimpah, teknologi lebih murah. Cocok untuk belajar. |
| **Normal** | Tekanan datang bertahap seiring kamu tumbuh. |
| **Puris Ekstrem** | Warga sangat nasionalis, krisis sering, lawan menyerang keras sejak awal, AI ngebut. Untuk yang sudah mahir. |

### Prolog Lingkaran Lima

Pilih keluarga, ideologi dan ambisi. Kamu dapat bergabung sebagai sekretaris atau mendirikan organisasi sendiri. Untuk mendirikan organisasi, beri nama tokoh dan organisasi. Tentukan usia, profesi, dan sifat. Pilih empat rekan dari dua belas kandidat. Urutan pilihan menetapkan sekretaris, bendahara, kepala akademi, dan kepala ekspansi. Tiga jabatan terakhir memberi bonus awal CIP, pedagogi, dan daya tarik sesuai kemampuan. **Isi cepat** melengkapi kursi yang kosong.

Pada piagam, pilih pemilihan setiap lima tahun atau mandat pendiri seumur hidup. Sesudah pendiri wafat, pemilihan berlangsung tiap lima tahun. Identitas tokoh pemain mengikuti jalur pewarisan keluarga.

### Langkah 2: Nama & Doktrin

Beri nama dan pilih warna di bagian **Identitas**. Lalu pilih **doktrin**, yaitu gaya dasar penyebaranmu:

| Doktrin | Kekuatan | Kelemahan |
|---|---|---|
| **Pidgin Niaga** | Cepat menular lewat pelabuhan, ancaman dunia naik lebih lambat | Sulit menembus negara maju, rawan pecah dialek |
| **Bahasa Kitab** | Penutur fasih tidak pernah lupa dan kebal pecah dialek | Awal penyebaran lambat |
| **Gelombang Pop** | Viral sangat cepat, banyak gelembung CIP | Pemula cepat bosan bila tidak dibakukan |
| **Teknokrat** | Menembus negara maju tanpa syarat, riset AI melambat | Sulit tumbuh di negara kurang digital |
| **Dekrit Imperial** | Modal awal besar, dekrit dan lobi lebih murah | Dunia cepat waspada, efek teknologi menaikkan ancaman lebih besar |

**Saran pemula:** Pidgin Niaga atau Gelombang Pop terasa paling mudah.

### Langkah 3: Sistem Aksara

- **Alfabet Fonemis**: mudah diketik dan cepat viral, tapi lebih rawan pecah dialek.
- **Abugida / Silabis**: seimbang antara daya tular dan prestise.
- **Logografis**: sangat berprestise dan tahan pecah dialek, tapi lebih lambat menular.

### Langkah 4: Fonologi

- **Isolatif Non-Tonal**: daya tular tinggi, sedikit dominasi.
- **Aglutinatif Harmonis**: prestise naik, risiko dialek turun.
- **Tonal Melodis**: dominasi bahasa ibu kuat, daya tular sedikit turun.

### Langkah 5: Rumpun Bahasa

Pilih rumpun asalmu. Peta akan memperbesar wilayah rumpun itu. Makin dekat rumpunmu dengan bahasa setempat, makin mudah bahasamu diterima di sana.

Setelah itu tekan **Buka peta dunia**.

---

## 4. Mulai Bermain

### Memilih titik mula

Gim dimulai dalam keadaan **belum berjalan**. Ketuk wilayah di peta atau cari namanya lewat tombol kaca pembesar. Pencarian juga mengenali sejumlah nama historis, termasuk Hindia Belanda. Konfirmasi dengan **Resmikan markas**. Itulah **Pusat** bahasamu dan pilihan ini tidak bisa diubah selama kampanye. Markas memiliki lima penutur fasih dan 120 pelajar. Kongres perdana langsung menambah 4 CIP. Waktu tetap dijeda sampai kamu memilih kecepatan atau menekan tombol putar. Simpanan sebelumnya tertimpa ketika markas diresmikan.

**Tips memilih negara awal:** negara yang punya **pelabuhan dan bandara**, banyak tetangga darat, dan tidak terlalu nasionalis. Pulau terpencil tanpa tetangga akan sulit menyebar.

### Tokoh & Dinasti

Setelah markas berdiri, ketuk **Sidang** di bilah bawah untuk membuka organisasi. Simulasi dijeda selama layar ini terbuka.

- **Sidang** menawarkan dua usul per periode. Agenda terpilih memengaruhi pembelajaran, penyebaran, dialek, penghasilan, atau biaya traktat. Di awal periode kamu bisa menjanjikan 4 CIP kepada pihak yang kalah. Tepati sebelum tenggat dua tahun untuk meningkatkan kepercayaan dan kohesi.
- **Pengurus** memperlihatkan dukungan sementara. Ketuk tokoh untuk melihat riwayat dan relasinya. Mediasi sekali setahun atau dukung kandidat sebelum pemilihan. Pengurus selain ketua bisa mundur jika kepercayaannya di bawah 30 saat pergantian tahun.
- **Keluarga** memuat lima silsilah. Ketuk anak usia 6–22 tahun untuk mendanai beasiswa dan mendapatkan mentor. Skor penerus dipengaruhi keahlian, pengalaman, dan kepercayaan. Keluarga pendiri tidak otomatis mewarisi jabatan.
- **Negara** membuka jalur komunitas otonom mulai 1940. Dibutuhkan tiga generasi, kohesi 70%, kefasihan markas 35%, serta kebebasan dari krisis, konflik, embargo, dan asimilasi paksa. Setelah lima tahun, referendum dengan lebih dari 50% dukungan membuka pemerintahan republik dan anggaran sekolah. Jika masih terjajah, wilayah induk markas akan memperoleh pengakuan kedaulatan di peta.
- **Dunia** menampilkan kebijakan pendidikan dan ketegangan wilayah. Sejumlah wilayah memiliki latar historis 1900 dan proses kemerdekaan alternatif. Peta, populasi, dan pengelompokan wilayah tetap menggunakan data dasar gim.
- **Kronik** mencatat peristiwa keluarga, janji, suksesi, dan pergantian pemerintahan.

### Mengenal layar utama

| Posisi | Isinya |
|---|---|
| **Kiri atas** | Menu kampanye, identitas bahasa dan mode peta |
| **Kanan atas** | Kalender, jeda, kecepatan dan kartu arahan yang dapat diringkas |
| **Bawah** | Politik, Sidang, Riset, Wilayah, Agenda dan Kabar |

Ketuk seluruh kartu berpanah emas untuk membuka rincian. Kartu **Masuk** membuka ruangan. Untuk tindakan politik, **Tinjau** memperlihatkan biaya dan dampaknya sebelum kamu menekan **Putuskan**. Kartu informasi tanpa tombol atau panah bisa langsung dibaca. Gembok menunjukkan syarat yang belum terpenuhi. Riset terkunci tetap bisa diperiksa.

Pada awal permainan, buka **Politik** untuk mendaftar pemilihan atau mengajukan delegasi. Ketuk **Sidang** untuk mendengar usul pengurus. Buka **Riset** untuk mempelajari jalur kereta. Bila markas berada di pulau tanpa tetangga darat, lanjutkan ke armada niaga untuk menghubungkan dua pelabuhan besar.

Buka **Agenda** untuk memeriksa mandat, menanggapi krisis dan mengambil imbalan misi. Daftar diplomasi menyarankan hingga enam wilayah yang memenuhi syarat. Ketuk salah satunya untuk memeriksa tawaran. CIP baru dipotong setelah kamu mengesahkan traktat.

Buka **Menu kampanye** untuk memeriksa pengaruh dunia, peringkat bahasa, dewan politik, panduan dan pengumpulan misi otomatis.

### Kecepatan waktu

Saat muncul pita merah tua di peta, baca alasan jeda dan tekan **Lanjut** untuk kembali ke kecepatan sebelumnya. Buka **Menu kampanye → Jeda otomatis** untuk memilih **Peristiwa penting** (bawaan), **Hanya dilema** atau **Semua kabar politik**. [Lihat aturan jeda](docs/perjalanan-politik.md#mengatur-jeda-waktu).

Setiap langkah simulasi memajukan kalender 15 hari. Di layar kecil, ketuk angka kecepatan untuk berganti antara 1×, 2× dan 4×. Laporan, sidang, riset dan agenda menjeda waktu selama dibaca. Saat ditutup, simulasi kembali ke keadaan sebelumnya.

| Tombol | Tindakan |
|---|---|
| Spasi | Jeda atau lanjutkan |
| 1, 2, 4 | Jalankan waktu dengan kecepatan yang dipilih |
| P | Buka politik dan dinasti |
| S, T | Buka sidang atau pohon teknologi |
| A, F | Buka agenda atau cari wilayah |

### Mode peta

Peta politik dimulai pada **1 Januari 1900**. Pilih salah satu dari **166 wilayah simulasi** untuk melihat statusnya. Gunakan kaca pembesar di kanan bawah untuk mencari wilayah dan ikon buku untuk membaca legenda. Tombol + dan − mengubah skala dan ikon globe di sampingnya mengembalikan tampilan dunia.

Warna menandai penguasa. Arsiran menandai wilayah dependensi, termasuk protektorat dan pendudukan militer. Kemerdekaan mengubah warna serta nama wilayah jika berlaku. Konflik ditandai merah. Batas dan status di pedalaman atau wilayah sengketa merupakan perkiraan. Beberapa wilayah dikelompokkan, misalnya negara kepangeranan di India. Populasi, teknologi, hak suara dewan dan parameter ekonomi mengikuti aturan simulasi gim. [Sumber dan batasan peta](tool/README.md).

Pemilih di kiri atas juga menyediakan empat tampilan bahasa.

- **Sebaran** menunjukkan seberapa luas bahasamu dipakai.
- **Rumpun**: kedekatan rumpun bahasa.
- **Blok**: blok bahasa dunia (Inggris, Mandarin, dsb).
- **Purisme**: seberapa keras warga menolak.

---

## 5. CIP: Mata Uang Kamu

**CIP** (Cultural Influence Points) dipakai untuk hampir semuanya: teknologi, kampanye, sayap, landmark, lobi.

Cara mendapatkannya:

1. **Gelembung di peta**: ketuk untuk mengambil CIP (cara utama).
2. **Pencapaian negara**: negara baru yang terjangkau, ambang kefasihan tercapai, dan sebagainya.
3. **Memenangkan sidang** di Dewan Politik.
4. Pada level Santai, ada **hibah berkala**.

### Arti warna gelembung

| Gelembung | Artinya | Kalau diketuk |
|---|---|---|
| 🟡 **Kuning** (tren) | Kabar baik: jangkauan baru atau ambang tercapai | +CIP |
| 🔴 **Merah** (purisme) | Gerakan penolak bahasa muncul | +CIP dan purisme negara itu turun sedikit |
| 🟣 **Ungu** (dialek) | Dialek mulai bergeser | +CIP dan risiko pecah dialek turun |
| 🟠 **Oranye** (serangan lawan) | Blok bahasa lain menyerang | +CIP |

Gelembung **hilang sendiri** setelah beberapa detik, jadi ketuk cepat. Fitur **Kumpulkan misi kuning otomatis** di menu kampanye mengambil semua gelembung kuning otomatis, dengan hadiah sedikit lebih kecil. Gelembung merah, ungu, dan oranye dapat dikumpulkan di peta atau melalui **Agenda**.

---

## 6. Tujuh Indikator Bahasa

Periksa ketujuh indikator ini sebelum mengambil keputusan riset.

| Meter | Pengaruhnya | Baik bila |
|---|---|---|
| **Daya tarik** | Seberapa cepat bahasa menular ke negara baru dan orang baru | Tinggi |
| **Prestise** | Atap penyebaran, daya tarik, dan syarat membuka teknologi tinggi | Tinggi |
| **Niaga** | Kegunaan bahasa dalam perdagangan | Tinggi |
| **Pedagogi** | Kapasitas pengajaran | Tinggi |
| **Gesekan** | Ancaman yang dirasakan negara lain | Rendah |
| **Diplomasi** | Seberapa cepat penutur fasih menjadi penutur asli | Tinggi |
| **Dialek** | Peluang bahasa pecah menjadi dialek liar di negara tertentu | **Rendah** |

---

## 7. Pohon Teknologi

Ketuk **Riset** di bilah bawah atau tekan **T**. Pada layar kecil, cari saldo **CIP**. Setiap cabang memiliki delapan simpul.

1. **Linguistik**: aturan bahasa itu sendiri (ejaan, tata bahasa, kosakata).
2. **Jaringan & media** membentang dari jalur kereta hingga siaran global.
3. **Institusi** mencakup hukum maritim, bursa, pendidikan dan PBB.
4. **Diplomasi** menghubungkan budaya melalui sastra, kota kembar dan sekolah diaspora.

**Cara kerja:**

- Ketuk simpul untuk membaca rinciannya. Pada layar kecil, pilih teknologi dari daftar.
- Panah pada tujuh indikator menunjukkan efek pengesahan atau pencabutan. Hijau berarti menguntungkan.
- Periksa **prasyarat** setiap simpul. Beberapa kebijakan memerlukan tingkat prestise, niaga, pedagogi atau diplomasi tertentu.
- **Biaya naik** setelah setiap pengesahan. Riset yang mendahului era menambah biaya 40%. Doktrin yang sesuai memberi diskon 25%.
- Tombol **Cabut** mengembalikan **separuh biaya dasar** setelah pembulatan dan membatalkan efek kebijakan. Syaratnya tidak ada teknologi lanjutan yang bergantung padanya, dan simpul terakhir (Piagam PBB) tidak bisa dicabut.
- Gembok terbuka berarti syarat terpenuhi. Pilih nama prasyarat untuk meninjaunya.

### Teknologi kunci yang membuka akses

- **Komunitas daring** → membuka negara berfirewall (Tiongkok, Rusia, Iran, Kazakhstan).
- **Jurnal sains** dan **Regulasi AI** → membuka negara maju Tier-1 sekaligus memperlambat riset AI.
- **Bahasa ibu** → menurunkan boikot nasionalis.
- **Piagam PBB** → membuka atap adopsi 100% (kecuali negara sedang embargo).

**Strategi umum:** mulai dari teknologi murah di tiap tab, lalu fokus pada jalur yang menyelesaikan masalahmu saat itu.

---

## 8. Berbagai Cara Bahasa Menyebar

Bahasamu menular lewat tiga jalur:

| Jalur | Syarat |
|---|---|
| **Darat (kereta)** | Negara bertetangga |
| **Laut (kapal)** | Negara punya pelabuhan besar |
| **Udara (pesawat)** | Negara punya bandara besar, prestise ≥ 18 |

Penyebaran digambarkan sebagai panah dan kendaraan di peta. Negara yang **terisolasi** (tanpa tetangga, pelabuhan, atau bandara) paling sulit dijangkau.

### Hambatan penyebaran

- **Firewall digital**: Tiongkok, Rusia, Iran, Kazakhstan butuh teknologi Komunitas daring dulu.
- **Ekonomi Tier-1** (negara sangat kaya seperti AS, Jerman, Jepang): atap adopsinya sangat rendah sampai kamu punya teknologi akses Tier-1 atau doktrin Teknokrat.
- **Embargo**: bila perbatasan tertutup, penyebaran nyaris berhenti.
- **Atap adopsi**: tiap negara punya batas maksimal. Naikkan dengan **prestise tinggi**, **keterbukaan budaya**, dan **landmark**.

---

## 9. Reaksi Warga dan Krisis

Makin banyak warga memakai bahasamu, makin keras reaksi penolakannya:

| Tahap | Kapan (Normal) | Yang terjadi |
|---|---|---|
| **1. Debat Parlemen** | Adopsi sekitar 16% | Politisi mulai bersuara, purisme naik |
| **2. Proteksi & Kuota** | Adopsi sekitar 36% | Pemerintah memajaki media asing, sebagian pemula hilang, bisa muncul krisis |
| **3. Darurat Identitas** | Fasih sekitar 62% | Muncul **keputusan sulit** (lihat di bawah) |

### Jenis krisis

- **Boikot Nasionalis**: pertumbuhan anjlok dan penutur terus berkurang.
- **Sensor Algoritma**: platform digital memblokir bahasamu.
- **Mutasi Pijin Liar**: bahasa melenceng cepat menjadi dialek terpisah.
- **Intervensi Blok Asing**: blok lawan mensubsidi kursus tandingan.
- **Pemberontakan Sekolah Bawah Tanah**: ini akibat pemaksaan yang kelewatan.

Negara berkrisis ditandai **belah ketupat merah** di peta, dan muncul di **Agenda**. Ketuk nama wilayah untuk memeriksa pilihanmu. Krisis berlangsung beberapa pekan lalu mereda sendiri, atau bisa dipadamkan dengan **6 CIP** dari dasbor negara.

### Keputusan sulit

Kadang gim berhenti sendiri dan menampilkan **kartu keputusan** dengan beberapa pilihan (huruf A, B, dst). Baca efek dan biaya CIP-nya dengan teliti. Pilihan yang "gratis" biasanya punya harga tersembunyi, misalnya ancaman dunia naik atau boikot. Pilihan yang berlabel **+CIP** justru memberimu CIP, tetapi ada imbalannya (misalnya AI maju).

---

## 10. Dasbor Negara

Ketuk wilayah di peta, lalu ketuk lagi atau pilih **Wilayah** di bilah bawah untuk membuka laporannya.

**Tab data:**

- **Penutur**: diagram donat kelompok penutur.
- **Dinamika**: bilah paparan dan kefasihan (dengan penanda atap), tekanan pesaing, gejolak bawah tanah, purisme, dan divergensi kreol.
- **Struktur**: radar profil negara (digital, ekonomi, kohesi, keterbukaan, purisme, dominasi lawan).
- **Sejarah**: grafik perkembangan dunia. Sentuh grafik untuk melihat angka.
- **Lawan**: kartu Perebutan Bahasa, yaitu siapa yang unggul di negara itu.

**Tab Operasi** (menghabiskan CIP):

| Operasi | Biaya | Durasi | Fungsinya |
|---|---|---|---|
| **Ekspedisi Media** | 8 CIP | 25 hari | Mendorong penutur baru setiap hari secara damai |
| **Diplomasi Parlemen** | 10 CIP | 30 hari | Menurunkan purisme dan gejolak, membuka embargo |
| **Sertifikasi Baku** | 7 CIP | 25 hari | Mengubah pemula menjadi fasih, mencegah dialek liar |
| **Gugatan Korpus AI** | 15 CIP | 35 hari | Memundurkan riset AI global 7% |
| **Dekrit Asimilasi Paksa** | 9 CIP | tanpa batas | Penutur fasih melonjak menjadi penutur asli (lihat peringatan di bawah) |
| **Padamkan Krisis** | 6 CIP | seketika | Hanya muncul bila ada krisis |

Satu negara hanya bisa menjalankan **satu kampanye** pada satu waktu.

### Peringatan tentang Dekrit Paksa

Dekrit membuat penutur asli melonjak dan atap adopsi jebol, tetapi:

- **Gejolak bawah tanah** terus naik. Kalau mencapai 100%, meletuslah **pemberontakan** yang menghancurkan banyak penutur dan menutup perbatasan.
- **Ancaman dunia** naik, prestise turun.
- Setelah dicabut ada **jeda sekitar 25 hari** sebelum bisa dipasang lagi.

Pakai dekrit seperti obat keras: sebentar saja, lalu cabut sebelum gejolak penuh.

---

## 11. Bahasa Pesaing

Kamu tidak sendirian. Ada tujuh blok bahasa yang **hidup**: Inggris, Mandarin, Spanyol-Portugis, Prancis, Arab, Rusia, dan bahasa lokal. Mereka:

- **Berkembang sendiri** dan bisa sedang **viral**.
- **Menyebar** ke tetangga, pelabuhan, dan bandara.
- **Punya pusat dan sayap** sendiri (ikon bintang dan hub di peta).
- **Menekan penuturmu** setiap hari di negara tempat mereka kuat.
- **Menyerang balik** bila ancaman dunia sudah tinggi (setelah masa tenang awal), dengan panah berwarna ungu atau warna blok.

Kamu bisa melihat posisimu lewat **Peringkat bahasa** di menu kampanye. Ingat, peringkat hanya menghitung penutur **fasih dan asli**.

**Cara melawan:**

- Naikkan **kefasihan** di negara itu. Makin banyak warga fasih bahasamu, makin luruh bahasa lawan di sana.
- **Rebut pusat lawan**: bila kefasihan di negara pusat mereka mencapai ≥ 45%, pusat itu melemah.
- Jaga **ancaman dunia** tetap rendah. Itu pemicu serangan balik.

---

## 12. Pangkalan: Pusat dan Sayap

- **Pusat** adalah negara asalmu. Penyebaran dari sana lebih cepat dan tekanan lawan lebih kecil.
- **Sayap** adalah pangkalan tambahan, maksimal **3**, yang memperkuat penyebaran di kawasan jauh.

**Cara membangun sayap:** **tahan** tombol sayap (ikon jaringan, kiri atas), tunggu cincinnya terisi, lalu **seret** ke negara sasaran. Negara akan menyala **hijau** (layak) atau **merah** (belum layak) beserta alasannya. **Lepaskan** di atas negara hijau untuk membangunnya. Ketuk sekali saja untuk melihat info singkat.

**Syarat negara sasaran:**

- Adopsi ≥ 75%, kefasihan ≥ 35%.
- Prestise global ≥ 30.
- Berada di kawasan makro yang **berbeda** dari pusat dan sayap lainnya.
- Tidak sedang krisis atau embargo.
- CIP cukup (biaya naik tiap sayap: 30, 45, 65).

**Risiko:** warga setempat sedikit lebih nasionalis setelah sayap berdiri, ancaman dunia naik sedikit, dan ada biaya pemeliharaan berkala. Kalau adopsi di bawah 40%, sayap **runtuh** dan prestise turun 4.

---

## 13. Dewan Politik Bangsa-Bangsa

Buka **Dewan politik** di menu kampanye. Dewan terbuka pada 1945 atau lebih awal bila paparan dunia mencapai 12% atau kefasihan mencapai 25% di masing-masing dari tiga wilayah.

Di dalamnya ada empat tab:

1. **Sidang**: kursi parlemen dunia dan resolusi yang sedang dipungut suara.
   - **Hijau** = sekutu, **kuning** = goyah, **merah** = oposisi.
   - Saat hari pemungutan tiba, kamu **menang** bila jumlah sekutu cukup besar dibanding oposisi. Menang memberi **CIP dan prestise**, kalah berarti **sanksi** (penutur pemula di negara oposisi berkurang dan AI maju).
   - **Jamuan Diplomasi** (12 CIP) menarik hingga 3 negara ke kubu sekutu dan menurunkan ancaman.
2. **Kursi P5**: lima adidaya pemegang veto. Dikuasai kefasihan atau dilobi.
3. **Kaukus**: lobi negara satu per satu (**5 CIP**). Negara non-sekutu berubah jadi sekutu dan embargonya dibuka.
4. **Landmark**: delapan bangunan kawasan.

### Siapa yang menjadi sekutu?

Negara menjadi **sekutu** bila **kefasihannya ≥ 38%** atau sudah **dilobi**. Negara menjadi **oposisi** bila sedang krisis, embargo, atau sangat nasionalis di tengah ancaman tinggi.

### Landmark kawasan

Delapan kawasan punya satu landmark masing-masing, dengan efek besar, misalnya:

| Kawasan | Efek singkat |
|---|---|
| Asia Tenggara & Oseania | Atap adopsi +25%, penutur tidak mudah lupa |
| Asia Timur | Menembus firewall, riset AI mundur 8% |
| Timur Tengah & Afrika Utara | Purisme turun, boikot dicegah |
| Afrika Sub-Sahara | Pertumbuhan penutur berlipat, dialek liar diredam |
| Eropa Barat & Utara | Membuka atap negara maju Tier-1 |
| Benua Amerika | +10 prestise, penutur asli lebih cepat |

**Syarat membangun:** rata-rata kefasihan di kawasan itu minimal **20%** dan CIP cukup (15 sampai 20).

---

## 14. Lawan Terbesarmu: Riset AI

Mulai 1985, buka **Riset penerjemah AI** di menu kampanye untuk meninjau kemajuan riset. Riset makin cepat saat ancaman dunia tinggi.

**Cara memperlambat atau memundurkannya:**

- Teknologi institusi (Jurnal Sains, Korpus AI).
- **Gugatan Korpus AI** (15 CIP, mundur 7%).
- Menang sidang di dewan (mundur 6%).
- Landmark Asia Timur (mundur 8%).
- Menolak tawaran data AI di keputusan sulit.
- Doktrin Teknokrat (lebih lambat).

**Cara menjaga ancaman dunia tetap rendah:** jangan terlalu sering memakai dekrit paksa, jangan buru-buru membangun banyak sayap, dan manfaatkan Diplomasi Parlemen serta Jamuan.

---

## 15. Strategi untuk ambisi budaya

### Fase awal (bulan-bulan pertama)

1. Pilih negara asal yang baik (pelabuhan, bandara, tetangga).
2. **Ketuk gelembung** secepatnya. Tidak ada kegiatan lain yang lebih bernilai.
3. Buka **teknologi murah** di tiap tab (mulai dari Kamus besar dan Jalur kereta).
4. Gunakan **Ekspedisi Media** di negara tetangga yang terbuka.

### Fase tengah

1. Raih **Jaringan Fansub** untuk membuka Asia dan Rusia.
2. Buka jalur **Institusi** untuk akses negara maju dan memperlambat AI.
3. Bangun **sayap** pertama di kawasan lain.
4. Setelah dewan terbuka, **lobi** negara goyah dan siapkan suara untuk sidang.
5. Jaga prestise. Itu penentu atap dan teknologi tinggi.

### Fase akhir

1. Rebut adidaya satu per satu (target kefasihan ≥ 45%).
2. Bangun **landmark** di kawasan yang rata-rata kefasihannya sudah ≥ 20%.
3. Buka **Protokol Tunggal PBB** untuk menembus atap.
4. Pantau bar AI. Bila terlalu tinggi, prioritaskan sabotase dan kemenangan sidang.

---

## 16. Tips Cepat

- **Jeda tidak menghabiskan apa-apa.** Pakai sesering mungkin untuk berpikir.
- **Kefasihan lebih penting daripada paparan.** Pemula mudah lupa, jadi ubah mereka menjadi fasih lewat Sertifikasi Baku dan teknologi kefasihan.
- **Jangan menumpuk CIP.** CIP yang menganggur tidak menghasilkan apa-apa.
- **Lihat diagnosis di header dasbor negara.** Teks seperti "Mentok Atap Prestise" memberi tahu persis apa yang menahan negara itu.
- Buka **Kabar** untuk membaca berita terbaru beserta tanggalnya.
- **Satu masalah, satu solusi.** Boikot butuh Diplomasi Parlemen, dialek liar butuh Sertifikasi Baku, firewall butuh teknologi Komunitas daring.
- **Hati-hati dengan solusi "gratis".** Dekrit paksa dan pilihan keputusan tanpa CIP biasanya mahal dalam bentuk lain.

---

## 17. Menyimpan dan Melanjutkan

- Gim **menyimpan otomatis tiap 5 tick**.
- Tombol **Simpan dan kembali ke menu** di menu kampanye menjeda gim dan menyimpannya sebelum keluar.
- Dari menu, tombol **LANJUTKAN** akan memuat simpanan terakhir. Gim mulai dalam keadaan jeda, tekan Play untuk melanjutkan.
- Gim meminta konfirmasi untuk kampanye baru. Simpanan lama tertimpa saat markas baru diresmikan. Di web, simpanan berada di penyimpanan lokal browser untuk alamat situs tersebut. Simpanan lama tanpa data keluarga memperoleh riwayat keluarga bawaan.
- Simpanan tetap tersedia setelah pemilu, suksesi maupun pencapaian ambisi.

---

## 18. Istilah Singkat

| Istilah | Arti |
|---|---|
| **CIP** | Poin pengaruh budaya, kas organisasi |
| **L1 / L2** | Bahasa ibu / bahasa kedua |
| **Kreol** | Bahasa pecah menjadi dialek baru yang terpisah |
| **Purisme** | Keinginan warga mempertahankan bahasa lokal |
| **Embargo** | Perbatasan tertutup, penyebaran terhambat |
| **Atap adopsi** | Batas maksimal persentase penutur di suatu negara |
| **Tier-1** | Negara dengan ekonomi sangat besar |
| **P5** | Lima negara adidaya pemegang hak veto |
| **Hub / Pusat** | Pangkalan utama sebuah bahasa |

Selamat bermain, dan semoga bahasamu menjadi jembatan peradaban!
