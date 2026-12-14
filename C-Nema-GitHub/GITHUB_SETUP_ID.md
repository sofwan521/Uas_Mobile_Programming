# Menyiapkan C-Nema untuk GitHub

ZIP ini berisi source code aplikasi, termasuk fitur Favorit dan rekomendasi/notifikasi. File rahasia `config/supabase.json` dan `config/tmdb.json` sengaja tidak disertakan.

## Sebelum build

1. Salin `config/supabase.example.json` menjadi `config/supabase.json`.
2. Salin `config/tmdb.example.json` menjadi `config/tmdb.json`.
3. Isi file baru tersebut dengan konfigurasi Supabase dan TMDB milikmu. File lokal ini sudah dikecualikan oleh `.gitignore`, jadi jangan memaksa menambahkannya ke GitHub.
4. Jalankan `flutter pub get`.
5. Di Windows, jalankan `tools/build_release.cmd`. APK hasil build disimpan di folder `dist`.

Favorit disimpan di perangkat, dipisahkan menurut akun. Rekomendasi mengambil genre dari review rating 4–5. Notifikasi lokal dapat ditampilkan maksimal sekali sehari saat halaman For You dibuka dan izin Android diberikan.
