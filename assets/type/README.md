# Font lokal

Gim memakai Cinzel untuk judul dan Source Sans 3 untuk teks. Flutter Web memerlukan keluarga bernama persis `Roboto` di manifes agar CanvasKit memakai salinan lokal saat mulai. `Roboto-Regular.ttf` berasal dari `bin/cache/artifacts/material_fonts` di SDK Flutter.

Dua berkas kecil menyediakan karakter tambahan untuk lencana, aksara, contoh bahasa dan label peta.

* `AtlasSymbols.ttf` memuat glif dari [DejaVu Sans](https://dejavu-fonts.github.io/). Subset dibuat dengan FontTools dari DejaVuSans.ttf dengan teks `☸∿≋★♪˥˧✓→≥−`.
* `AtlasHan.ttf` memuat glif dari [Noto Sans JP](https://github.com/google/fonts/tree/main/ofl/notosansjp). Subset dibuat dengan FontTools dari NotoSansJP[wght].ttf dengan teks `【語・界】字文書言話道心学国`, lalu ditetapkan ke bobot 400.

Lisensi setiap sumber disertakan dalam direktori ini dan dalam aset build. Jika menambah teks pada peta, tetapkan keluarga font pada `TextPainter` karena pelukis tidak mewarisi tema. Untuk memeriksa build web, kosongkan cache browser dan periksa permintaan jaringan sampai peta, wilayah, politik dan pohon teknologi terbuka. Semua font bawaan harus berasal dari aset lokal.
