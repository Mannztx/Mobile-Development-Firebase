import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

// Merubah fungsi main() menjadi asynchronous untuk memuat Firebase sebelum aplikasi berjalan.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi koneksi ke Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Live Notes',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState(); 
}

class _HomePageState extends State<HomePage> { 
  // Controller untuk formulir Create/Update
  final TextEditingController _titleController = TextEditingController(); 
  final TextEditingController _contentController = TextEditingController();

  // Referensi Koleksi Firestore
  final CollectionReference _notes = 
      FirebaseFirestore.instance.collection('notes');

  /// Method untuk menampilkan form Create (jika documentSnapshot==null) atau Update (jika documentSnapshot!=null)
  // Menambahkan parameter opsional [documentSnapshot] untuk menangani proses Update
  void _showForm(BuildContext context, [DocumentSnapshot? documentSnapshot]) {
    // 1. Jika ada data (documentSnapshot), isi controller dengan data lama (Update/Edit)
    if (documentSnapshot != null) {
      _titleController.text = documentSnapshot['title'];
      _contentController.text = documentSnapshot['content'];
    } else {
      // 2. Jika tidak ada data, bersihkan controller (Create/Tambah Baru)
      _titleController.clear();
      _contentController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          top: 20, 
          left: 20, 
          right: 20,
          // Menggeser form ke atas agar tidak tertutup keyboard
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Judul'),
            ),
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(labelText: 'Isi Catatan'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final String title = _titleController.text;
                final String content = _contentController.text;

                if (content.isNotEmpty) {
                  // Payload data yang akan disimpan/diupdate
                  final data = {
                    "title": title,
                    "content": content,
                    "timestamp": FieldValue.serverTimestamp(),
                  };

                  // LOGIC UPDATE (Challenge Praktikum) vs CREATE
                  if (documentSnapshot != null) {
                    // Update menggunakan .update(), menargetkan ID dokumen lama dan perbarui data
                    await _notes.doc(documentSnapshot.id).update(data); 
                  } else {
                    // Create/simpan menggunakan .add()
                    await _notes.add(data);
                  }

                  // Bersihkan Input & Tutup Modal
                  _titleController.clear();
                  _contentController.clear();
                  Navigator.of(context).pop();
                }
              },
              // Mengubah teks tombol berdasarkan mode (Create/Update)
              child: Text(documentSnapshot == null ? "Simpan Catatan" : "Update Catatan"),
            )
          ],
        ),
      ),
    );
  }

  // Membersihkan controller saat widget dihapus
  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  // Menampilkan Data (Read with StreamBuilder)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Live Notes Fire")),

      // StreamBuilder: Bagian terpenting untuk Real-time
      body: StreamBuilder(
        // Stream: Mendengarkan perubahan data di koleksi 'notes'
        stream: _notes.orderBy('timestamp', descending: true).snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          // Kondisi jika masih loading
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // Kondisi jika data kosong
          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Belum ada catatan."));
          }

          // Kondisi jika ada data akan menampilkan ListView
          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final DocumentSnapshot document = snapshot.data!.docs[index];
              
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  // Fitur edit/update
                  // Ketika ListTile ditekan (onTap), panggil _showForm dengan data dokumen yang ada
                  onTap: () => _showForm(context, document), 
                  
                  title: Text(
                    document['title'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(document['content']),
                  trailing: IconButton( //
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      // Fungsi Hapus (Delete)
                      _notes.doc(document.id).delete();
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      // Tombol untuk menambah data (Create)
      floatingActionButton: FloatingActionButton(
        // Panggil _showForm tanpa parameter (mode Create)
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}