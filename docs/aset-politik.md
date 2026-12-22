# Galeri politik 1900

Keempat puluh delapan ilustrasi ini dibuat khusus untuk *The Age of Ambition* dengan bantuan generasi gambar. Potret dan lencana menggambarkan tokoh dan lembaga rekaan. Pakaian serta interior mengambil inspirasi dari pergantian abad ke-20. Nama partai, jabatan, angka dan keputusan ditulis oleh gim agar tetap terbaca saat layar berubah ukuran.

## Tujuh lembar gambar

Gim memuat berkas WebP lokal dalam `assets/atlas/`. Lembar persegi berukuran 900 × 900 piksel, dengan sembilan sel 300 × 300 piksel. Baca setiap baris dari kiri ke kanan, mulai dari atas.

| Posisi | Faksi dan dua set potret | Lambang faksi | Tindakan dan sumber kekuasaan |
| --- | --- | --- | --- |
| 1 | Pembaruan | Pena dan buku | Koin untuk ekonomi |
| 2 | Ketertiban | Gedung berkolom | Kotak suara untuk politik |
| 3 | Rakyat | Matahari dan gandum | Perisai untuk militer |
| 4 | Bangsawan | Benteng | Koran untuk pers |
| 5 | Industrialis | Pabrik dan roda gigi | Buku dan toga untuk pendidikan |
| 6 | Serikat buruh | Dua palu | Bola dunia untuk bahasa dan budaya |
| 7 | Korps perwira | Dua pedang | Obor untuk agama dan ideologi |
| 8 | Pemuka agama | Pelita | Jabat tangan untuk relasi |
| 9 | Elite kerajaan | Mahkota | Pena dan tinta untuk keputusan umum |

- `factions.webp` mengikuti urutan `Bloc`. Lambang yang sama muncul di daftar faksi, profil, perundingan dan rincian negara.
- `leaders.webp` dan `leaders_east.webp` mengikuti urutan yang sama. Negara seperti Hindia Belanda dan Aceh memulai kampanye dengan set kedua. Setiap pergantian pemimpin menukar set. Setelah dua masa jabatan, wajah bisa muncul kembali. Satu potret dapat mewakili tokoh berbeda di negara lain.
- `powers.webp` mengikuti urutan `Power`, dengan pena dan tinta pada sel terakhir. Kartu Relasi membuka tab Koalisi untuk memilih pengurus.
- `politics.webp` berukuran 1440 × 810 piksel. Empat adegan berukuran 720 × 405 piksel memperlihatkan pidato di dewan, perundingan (Koalisi), rapat kabinet (Negara), serta pewarisan keluarga (Dinasti).

- `chambers.webp` berukuran 1536 × 1024 piksel. Empat lukisan berukuran 768 × 512 piksel menggambarkan parlemen, ruang kabinet, istana dan ruang diplomasi. Kantor pribadi memakai kembali `study.webp`. Lukisan ini mewakili jenis institusi secara umum. Potret menteri dan utusan diambil dari pemimpin faksi fiktif.

- `intrigue.webp` berukuran 1536 × 1024 piksel. Empat sel mengikuti urutan Laporan, Partai, Pers dan Mosi. Potret di bawah lukisan mewakili pengurus dan pemimpin faksi yang terlibat saat itu.

## Memperbarui ilustrasi

Pertahankan proporsi dan urutan saat mengganti lembar. Pusatkan wajah dan lambang agar masuk ke bingkai lingkaran. Letakkan tokoh utama adegan di sisi kanan untuk menyisakan ruang bagi judul. Komponen di `political_art.dart` memotong lembar saat ditampilkan dan menyembunyikan gambar dekoratif dari pembaca layar. Pemilihan potret mengikuti masa jabatan yang sudah dihitung oleh gim sehingga berkas simpanan lama tetap dapat digunakan.
