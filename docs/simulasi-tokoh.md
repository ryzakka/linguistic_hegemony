# Uji kampanye politik 1900–1920

Pertanyaan desainnya sederhana. Jika tokoh yang berbeda bersekongkol, apakah pemain perlu mengubah pendekatannya?

## Cara mengulang uji

Jalankan `dart run tool/political_sweep.dart` dari akar proyek setelah dependensi tersedia. Skrip memakai kode simulasi gim. Setiap strategi dicoba pada 160 keadaan awal yang sama, terdiri dari delapan profil pemerintahan, dua cara memasuki partai dan sepuluh susunan pengurus. Profil yang dipakai adalah Amerika Serikat, Britania Raya, Prancis, Rusia, Jerman, Hindia Belanda, Kanada dan Jepang.

Setiap tahun pemain mengutamakan penanganan intrik sesuai strategi, lalu mendaftar untuk mandat dan menggalang dukungan warga jika tersedia. Skrip menghitung status segera setelah respons, skandal baru saat Januari, biaya tindakan khusus untuk menanggapi intrik, serta jumlah kampanye yang pernah mencapai jabatan eksekutif. Pilihan yang berbeda mengubah jumlah intrik berikutnya. Sebagian skandal bisa dicegah secara tidak langsung oleh kegiatan rutin setelah pengukuran awal.

| Respons | Langsung terkendali | Skandal | Tindakan | Koin | Pernah memimpin |
|---|---:|---:|---:|---:|---:|
| Abaikan | 0/800 | 744 | 0 | 0 | 4/160 |
| Selalu bujuk orang dalam | 280/642 | 302 | 642 | 25.680 | 80/160 |
| Selalu temui pemimpin faksi | 20/800 | 718 | 800 | 28.000 | 4/160 |
| Penuhi tuntutan pribadi jika ada | 468/770 | 302 | 468 | 25.640 | 44/160 |
| Penuhi tuntutan, lalu gunakan faksi atau pers jika perlu | 768/768 | 0 | 996 | 38.460 | 80/160 |

Pada versi sebelum revisi, selalu membujuk orang dalam langsung mengatasi 673 dari 674 intrik. Setelah revisi, hasilnya menjadi sekitar 44%. Dalam pengujian ini, strategi gabungan berhasil mencegah seluruh skandal tetapi memakai 354 tindakan tambahan dibandingkan strategi membujuk orang dalam. Keduanya sama sering mencapai jabatan eksekutif. Pemain yang mengejar jabatan masih bisa menganggap skandal sebagai harga yang murah.

## Batas dan prioritas desain

Profil pemerintahan pada uji ini tetap. Perang dunia, dunia ekonomi yang berubah, dogma bahasa, pilihan pemain manusia, dan berbagai asal keluarga belum tercakup dalam perbandingan. Angka tersebut hanya menggambarkan aturan dalam skenario ini. Untuk menguji antarmuka, kesinambungan simpanan, hubungan keluarga, pergantian generasi dan otonomi, jalankan `flutter test`.

Tahap berikutnya perlu menilai beberapa keputusan dalam kampanye yang sama.

1. **Tokoh dan keluarga.** Ikuti satu pengurus yang kalah di kongres. Apakah ia mampu mendirikan organisasi tandingan atau mendukung pewaris keluarga pesaing? Saat ini tindakan mandiri berkisar pada pengurus, pasangan, pemimpin faksi dan jabatan yang sudah dimodelkan.
2. **Ekonomi dan patronase.** Bandingkan keluarga pemilik usaha dengan rumah tangga pekerja selama pemogokan. Aset saat ini masing-masing satu per jenis. Peralihan saham, utang bank dan pembagian warisan antaranggota keluarga masih merupakan sasaran pengembangan.
3. **Pemerintahan dan kolonialisme.** Uji pembatasan pers di monarki, pembubaran koalisi di parlemen, serta sekolah di koloni yang sedang berkonflik. Periksa apakah kewenangan tokoh, biaya publik dan dukungan warga cukup jelas untuk memilih tindakan.
4. **Hubungan internasional dan perubahan zaman.** Ukur dampak perubahan traktat, perang dan teknologi pada pendapatan penduduk lintas wilayah. Perluas model jika perubahan di negara tetangga belum menghasilkan pilihan diplomasi yang berarti.
5. **Uji bersama pemain.** Setelah lima tahun, tanyakan siapa lawan terkuatnya, apa tuntutannya dan siapa yang membayar harga keputusan terakhir. Ulangi setelah suksesi. Kejelasan sebab dan akibat lebih penting daripada menambah jumlah pemberitahuan.
