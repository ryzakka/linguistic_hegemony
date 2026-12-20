# Atlas kampanye 1 Januari 1900

Peta ini merupakan rekonstruksi untuk permainan. Setiap entri dalam `territories.psv` mempunyai identitas, bentuk, tetangga darat dan titik interaksi. Warna menunjukkan penguasa atau administrator utama yang dipilih untuk simulasi. Keterangan wilayah menjelaskan perbedaan antara kedaulatan nominal dan administrasi, misalnya di Mesir dan Bosnia. Tanda `-` berarti pemerintahan sendiri dalam simulasi, kode biasa menunjukkan penguasa lain, dan awalan `=` menunjukkan bagian yang mengikuti induknya saat berganti pemerintahan.

## Cakupan

- Garis pantai dan danau berasal dari [Natural Earth 1:50m](https://www.naturalearthdata.com/about/terms-of-use/), domain publik. Skrip menggabungkan dan memotong poligon menggunakan koordinat perkiraan yang dibuat untuk kampanye, termasuk pembagian Polandia, Alsace-Lorraine, Galicia, wilayah Utsmani di Balkan, Acre, negara Boer, Borneo, Nugini dan enam koloni Australia.
- Garis 1900 belum diverifikasi terhadap atlas sejarah menyeluruh. Batas modern masih menjadi pendekatan untuk sejumlah bagian. Peta menyederhanakan negara kepangeranan, wilayah adat, konsesi, klaim kolonial dan daerah peralihan seperti pedalaman Afrika, Arabia, Tibet dan Nusantara. Beberapa pulau kecil, enklave dan negara mikro digabung atau dihilangkan pada skala ini. Antarktika berada di luar simulasi.
- Tekstur medan bersumber dari NOAA National Geophysical Data Center, Amante dan Eakins (2009), [ETOPO1 Global Relief Model](https://doi.org/10.7289/V5C8276M), melalui berkas `etopo1.jpg` dalam basemap-data 2.0.0. Gambar diubah ke skala abu-abu untuk menonjolkan relief. Bentuk permukaan air mengikuti data geografis modern.
- Simulasi mempertahankan jumlah populasi total dari 62 profil lama. Bobot wilayah adalah parameter permainan. Tiap wilayah dapat menjadi markas dan tetap memiliki suara dalam dewan bahasa gim. Status koloni memengaruhi kemerdekaan dan peta. Konflik pembuka yang dipilih berpengaruh terhadap pengajaran. Tanggal berakhirnya diatur sebagai parameter skenario. Tidak ada jadwal otomatis yang memaksakan perubahan batas setelah 1900.

## Pembuatan ulang

Proyek menyertakan geometri siap pakai di `lib/features/map/domain/atlas_data.g.dart`. Gim tidak memerlukan koneksi ke penyedia peta. Untuk memodifikasi batas, gunakan Python 3.12 dan Shapely 2.2.0 dari direktori proyek. Skrip memeriksa SHA-256 untuk memastikan versi kedua masukan sesuai.

```sh
python3 -m pip install shapely==2.2.0
curl -fLO https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_50m_admin_0_countries.geojson
curl -fLO https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_50m_lakes.geojson
python3 tool/atlas.py ne_50m_admin_0_countries.geojson ne_50m_lakes.geojson
flutter test test/world_map_test.dart
```

Koordinat sumber berbentuk bujur dan lintang. Geometri yang dihasilkan menyimpan pasangan lintang dan bujur dalam satuan 0,0001 derajat. Ganti versi migrasi simpanan jika mengubah pembagian populasi atau kode wilayah.
