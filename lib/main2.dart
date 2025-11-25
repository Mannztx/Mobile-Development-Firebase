import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // [cite: 48]
import 'package:cloud_firestore/cloud_firestore.dart'; // [cite: 50]
import 'firebase_options.dart'; // File hasil generate dari flutterfire configure [cite: 51]

// Inisialisasi Firebase sebelum aplikasi berjalan [cite: 52]
void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // [cite: 53]

  // Inisialisasi koneksi ke Firebase [cite: 54]
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // [cite: 62]
  );
  
  runApp(const MyApp()); // [cite: 63]
}

class MyApp extends StatelessWidget { // [cite: 64]
  const MyApp({super.key}); // [cite: 70]

  @override // [cite: 65]
  Widget build(BuildContext context) { // [cite: 66]
    return MaterialApp( // [cite: 67]
      debugShowCheckedModeBanner: false, // [cite: 68]
      title: 'Live Notes', // [cite: 84]
      theme: ThemeData(primarySwatch: Colors.blue), // [cite: 85]
      home: const HomePage(), // [cite: 86]
    );
  }
}

class HomePage extends StatefulWidget { // [cite: 90]
  const HomePage({super.key}); // [cite: 92]

  @override // [cite: 93]
  State<HomePage> createState() => _HomePageState(); // Diubah menjadi _HomePageState (konvensi) [cite: 94]
}

class _HomePageState extends State<HomePage> { // [cite: 95]
  // Controller untuk formulir Create/Update [cite: 193, 196]
  final TextEditingController _titleController = TextEditingController(); 
  final TextEditingController _contentController = TextEditingController();

  // Referensi Koleksi Firestore [cite: 96]
  final CollectionReference _notes = 
      FirebaseFirestore.instance.collection('notes');

  /// Metode untuk menampilkan form Create (jika id==null) atau Update (jika id!=null)
  void _showForm(BuildContext context, [DocumentSnapshot? documentSnapshot]) {
    // 1. Jika ada data (documentSnapshot), isi controller dengan data lama (Update)
    if (documentSnapshot != null) {
      _titleController.text = documentSnapshot['title'];
      _contentController.text = documentSnapshot['content'];
    } else {
      // 2. Jika tidak ada data, bersihkan controller (Create)
      _titleController.clear();
      _contentController.clear();
    }

    showModalBottomSheet( // [cite: 220]
      context: context, // [cite: 221]
      isScrollControlled: true, // [cite: 222]
      builder: (_) => Padding( // [cite: 223]
        padding: EdgeInsets.only( // [cite: 224, 226]
          top: 20, 
          left: 20, 
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20, // [cite: 229]
        ),
        child: Column( // [cite: 230]
          mainAxisSize: MainAxisSize.min, // [cite: 231]
          children: [ // [cite: 232]
            TextField( // [cite: 233]
              controller: _titleController, // [cite: 235]
              decoration: const InputDecoration(labelText: 'Judul'), // [cite: 236]
            ),
            TextField( // [cite: 237]
              controller: _contentController, // [cite: 239]
              decoration: const InputDecoration(labelText: 'Isi Catatan'), // [cite: 240]
            ),
            const SizedBox(height: 20), // [cite: 241]
            ElevatedButton( // [cite: 242]
              onPressed: () async { // [cite: 243]
                final String title = _titleController.text; // [cite: 244]
                final String content = _contentController.text; // [cite: 245]

                if (content.isNotEmpty) { // [cite: 246]
                  // Payload data
                  final data = {
                    "title": title, // [cite: 258]
                    "content": content, // [cite: 259]
                    "timestamp": FieldValue.serverTimestamp(), // [cite: 260, 261]
                  };

                  // LOGIC UPDATE (Tantangan Praktikum) vs CREATE
                  if (documentSnapshot != null) {
                    // Perintah UPDATE menggunakan .update()
                    await _notes.doc(documentSnapshot.id).update(data); // 
                  } else {
                    // Perintah CREATE/SIMPAN menggunakan .add() [cite: 256]
                    await _notes.add(data);
                  }

                  // Bersihkan Input & Tutup Modal [cite: 262]
                  _titleController.clear(); // [cite: 263]
                  _contentController.clear(); // [cite: 264]
                  Navigator.of(context).pop(); // [cite: 265]
                }
              },
              child: Text(documentSnapshot == null ? "Simpan Catatan" : "Update Catatan"), // [cite: 266]
            )
          ],
        ),
      ),
    );
  }

  // Dipanggil saat widget di-dispose (dihapus)
  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override // [cite: 97]
  Widget build(BuildContext context) { // [cite: 98]
    return Scaffold( // [cite: 99]
      appBar: AppBar(title: const Text("Live Notes Fire")), // [cite: 100]

      // STREAMBUILDER: Bagian terpenting untuk Real-time [cite: 101]
      body: StreamBuilder(
        stream: _notes.orderBy('timestamp', descending: true).snapshots(), // [cite: 102]
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          // Kondisi 1: Masih Loading [cite: 103]
          if (!snapshot.hasData) { // [cite: 132]
            return const Center(child: CircularProgressIndicator()); // [cite: 133]
          }

          // Kondisi 2: Data Kosong [cite: 134]
          if (snapshot.data!.docs.isEmpty) { // [cite: 135]
            return const Center(child: Text("Belum ada catatan.")); // [cite: 137]
          }

          // Kondisi 3: Ada Data -> Tampilkan ListView [cite: 138]
          return ListView.builder(
            itemCount: snapshot.data!.docs.length, // [cite: 139]
            itemBuilder: (context, index) {
              final DocumentSnapshot document = snapshot.data!.docs[index]; // [cite: 140, 143]
              
              return Card( // [cite: 141]
                margin: const EdgeInsets.all(8), // [cite: 142]
                child: ListTile( // [cite: 148]
                  // **Fitur Update/Edit:** Panggil _showForm saat ListTile ditekan 
                  onTap: () => _showForm(context, document), 
                  title: Text(
                    document['title'], // [cite: 149]
                    style: const TextStyle(fontWeight: FontWeight.bold), // [cite: 150]
                  ),
                  subtitle: Text(document['content']), // [cite: 151]
                  trailing: IconButton( // [cite: 152]
                    icon: const Icon(Icons.delete, color: Colors.red), // [cite: 153]
                    onPressed: () {
                      // Fungsi Hapus (Delete) [cite: 154]
                      _notes.doc(document.id).delete(); // [cite: 159]
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton( // [cite: 176]
        onPressed: () => _showForm(context), // Panggil form untuk CREATE (tidak ada parameter) [cite: 177]
        child: const Icon(Icons.add), // [cite: 179]
      ),
    );
  }
}