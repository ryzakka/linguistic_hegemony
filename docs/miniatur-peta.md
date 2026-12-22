# Miniatur atlas 1900

Pada peta **Negara**, tekan tombol bergambar miniatur di antara legenda dan tombol perbesar. Pilih satu dari tiga tampilan.

- **Kota dan konflik** menampilkan pusat perkotaan, pelabuhan, bangunan, serta pedang bersilang di wilayah perang. Sorotan emas pada pasukan menandakan mobilisasi.
- **Kekuatan militer** memperlihatkan jenis angkatan dan angka kesiapan pemerintah. Kapal menandai doktrin armada, benteng menandai garnisun yang siaga, dan serdadu mewakili kekuatan darat. Lapisan ini menyembunyikan penanda markas bahasa. Lokasi unit bersifat simbolis.
- **Tanpa miniatur** mempertahankan warna politik, batas, arsiran dan penanda kegiatan organisasi.

Perbesar untuk membaca nama kota atau angka kesiapan. Ketuk miniatur di tampilan regional untuk memilih wilayah. Pada skala dunia, pilihan di daratan mengikuti batas negara agar wilayah kecil tetap bisa dipilih. Legenda politik memuat pintasan ke seluruh wilayah yang sedang berkonflik, termasuk wilayah yang terlalu berdekatan untuk ditandai sekaligus.

Pencarian mengenali nama kota. Misalnya, cari **Batavia**, **Kutaraja** atau **Sankt-Peterburg**. Pemilihan hasil kota memusatkan peta pada lokasinya dan mengaktifkan detail kota. Nama historis dipertahankan sepanjang kampanye.

## Cakupan dan interpretasi

Daftar 86 kota mewakili sebagian pusat politik, perdagangan dan industri sekitar tahun 1900. Koordinatnya adalah perkiraan titik pusat kota. Fungsi kota beragam, misalnya Jaipur mewakili kota kerajaan di India dan Łódź mewakili industri tekstil. Gambar bangunan dan seragam adalah ilustrasi bergaya atlas yang dipakai bersama oleh beberapa wilayah. Bentuk bangunan tidak selalu persis seperti pada tahun 1900.

Perang mengikuti tahun kampanye, sementara mobilisasi dan kesiapan mengikuti keputusan pemerintah. Tidak ada pertempuran baru yang ditentukan oleh posisi gambar. Pergantian tampilan bersifat lokal dan tidak mengubah simpanan.

## Berkas

Dua lembar WebP transparan berukuran 720 × 720 piksel dimuat dari aset lokal. Urutan sel dibaca dari kiri ke kanan, mulai dari baris atas. Lembar kedua memiliki sedikit perbedaan tinggi baris, yang sudah diakomodasi dalam komponen MapPiece.

| Baris | miniatures.webp | landmarks.webp |
| --- | --- | --- |
| 1 | Kota, istana, paviliun | Kubah, istana India, kompleks Siam |
| 2 | Permukiman, benteng, pabrik | Katedral, bangunan Sahel, istana dataran tinggi |
| 3 | Pasukan, armada, konflik | Kastel Jepang, kubah Rusia, pelabuhan |

Ilustrasi dibuat khusus untuk gim dengan bantuan generasi gambar. Daftar koordinat dan pasangan gambar ada di `lib/features/map/domain/landmarks.dart`. Pengaturan jarak, ukuran, prioritas dan tampilan ada di `lib/features/map/presentation/map_miniatures.dart`.
