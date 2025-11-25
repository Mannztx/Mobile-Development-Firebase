# PRAKTIKUM INTEGRASI FLUTTER & FIREBASE (PROJECT BASED)

### Disusun Oleh:
- Nama: Firman Ardiansyah
- NIM: 362458302101
- Prodi: TRPL
- Kelas: 2D

## TUGAS PRAKTIKUM
1. Update Feature: Menambahkan fitur edit. Ketika ListTile ditekan (onTap), akan memunculkan formulir yang sudah terisi data lama, dan update data tersebut di Firebase menggunakan perintah .update().
2. Testing: Menjalankan aplikasi di 2 device berbeda (Emulator HP Fisik atau 2 Emulator). Buktikan bahwa data tersinkronisasi secara otomatis.

### Tahapan/Langkah-langkah Praktikum
- Menambahkan parameter opsional "DocumentSnapshot? documentSnapshot" (pada baris signature lib/main.dart), yang mana parameter ini berfungsi sebagai penanda apakah form sedang digunakan untuk create atau update.
- Menambahkan logika if (documentSnapsjot != null) untuk mengisi _titleController dan _contentController dengan data yang ada, jadi saat form dibuka untuk mengedit input sudah terisi dengan data lama agar pengguna bisa memodifikasinya. Juga menambahkan blok else untuk membersihkan controller jika documentSnapshot null, jadi blok ini memastikan saat form dibuka untuk create, inputnya kosong/bersih (lib/main.dart).
- Memperbarui teks tombol submit "Update Catatan" (pada baris tombol submit lib/main.dart).
- Menambahkan logika pengkondisian untuk membedakan antara Update dan Create (memilih perintah firestore yang tepat antara update() atau add()) pada baris onPressed lib/main.dart.
- Menambahkan callback onTap "onTap: () => _showForm(context, document)" yang mana ketika ListTile ditekan, form edit akan muncul dengan data catatan tersebut sebagai parameter.
- Menjalankan aplikasi (flutter run), menguji fitur update dan menjalankan aplikasi di 2 devices untuk membuktikan bahwa data tersinkronisasi secara otomatis.

Jadi, setelah data berhasil diubah di Firestore, firestore secara otomatis mengirimkan pembaruan data (Snapshot) kembali ke aplikasi, StreamBuilder mendengarkan/membaca perubahan ini dan membangun ulang ListView.builder secara otomatis, sehingga data tersinkronisasi secara otomatis/real-time tanpa perlu memanggil setState() atau merefresh secara manual.