# Versi online — belum diaktifkan

Halaman lama tetap berfungsi dengan pengiriman manual. Versi online memerlukan database privat Supabase, dua akun yang diundang dan persetujuan pengiriman satu kali ke penerima yang ditampilkan. Tidak ada pencatatan klik atau IP mentah.

1. Buat proyek Supabase privat. Jalankan `online-schema.sql` sekali melalui SQL Editor. Jangan menonaktifkan RLS.
2. Authentication: undang pengirim dan penerima (dengan persetujuan mereka), nonaktifkan pendaftaran publik jika sesuai. Tambahkan URL redirect yang tepat: https://leonashr.github.io/my-html/instagram/online.html dan https://leonashr.github.io/my-html/instagram/online-dashboard.html. Gunakan template magic link bawaan.
3. Di SQL Editor, tambahkan pairing menggunakan dua UUID akun sesuai contoh pada SQL. Label harus mengidentifikasi penerima yang sebenarnya. Jangan simpan UUID pribadi di GitHub.
4. Isi `online-config.js` dengan URL proyek dan publishable key saja. Jangan gunakan secret/service_role key.
5. Uji dengan dua akun yang setuju: sebelum centang dan tekan tombol tidak ada data; setelah tindakan eksplisit, penerima dapat memuat ulang riwayat. Uji bahwa akun tidak terkait tidak dapat membaca atau menulis data. Uji penghapusan.
6. Pengguna dapat mencabut persetujuan untuk pengiriman berikutnya, dan menghapus riwayat yang telah dibagikan. Hapus pairing melalui SQL editor jika akses perlu dihentikan.

Lokasi hanya estimasi IP yang dibulatkan. Tidak ada pengambilan GPS atau pemeriksaan otomatis. Penyimpanan cloud berlaku hanya setelah backend dikonfigurasi. Data di dashboard tidak terpublikasi ke GitHub.
