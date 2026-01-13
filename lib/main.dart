import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DashboardNagari(),
  ));
}

class DashboardNagari extends StatefulWidget {
  const DashboardNagari({super.key});

  @override
  State<DashboardNagari> createState() => _DashboardNagariState();
}

class _DashboardNagariState extends State<DashboardNagari> {
  // 1. VARIABLE NAVIGASI UTAMA
  int _selectedIndex = 1; // Default langsung ke menu Persuratan

  // 2. VARIABLE PENAMPUNG SURAT YANG SEDANG DIBUKA
  // Jika null = Tampilkan daftar surat utama
  // Jika terisi = Tampilkan tabel pemohon dari surat tersebut
  Map<String, dynamic>? _suratTerpilih; 

  // 3. DATA LENGKAP (Surat + Daftar Pemohon di dalamnya)
  List<Map<String, dynamic>> daftarSurat = [
    {
      "judul": "Surat Keterangan Tidak Mampu (SKTM)",
      "info": "3 Pemohon Baru",
      "pemohon": [
        {"no": "1", "nama": "Budi Santoso", "nik": "1371010001", "tgl": "10 Jan 2026", "status": "Menunggu"},
        {"no": "2", "nama": "Siti Aminah", "nik": "1371010002", "tgl": "09 Jan 2026", "status": "Menunggu"},
        {"no": "3", "nama": "Udin Sedunia", "nik": "1371010003", "tgl": "08 Jan 2026", "status": "Menunggu"},
      ]
    },
    {
      "judul": "Surat Keterangan Usaha (SKU)",
      "info": "1 Pemohon Baru",
      "pemohon": [
        {"no": "1", "nama": "Rina Mariani", "nik": "1371020055", "tgl": "10 Jan 2026", "status": "Menunggu"},
      ]
    },
    {
      "judul": "Surat Pengantar Nikah (NA)",
      "info": "5 Pemohon Baru",
      "pemohon": [
        {"no": "1", "nama": "Andi Saputra", "nik": "1375550001", "tgl": "11 Jan 2026", "status": "Verifikasi"},
        {"no": "2", "nama": "Dewi Sartika", "nik": "1375550002", "tgl": "11 Jan 2026", "status": "Verifikasi"},
        {"no": "3", "nama": "Joko Anwar", "nik": "1375550003", "tgl": "10 Jan 2026", "status": "Menunggu"},
        {"no": "4", "nama": "Sarah Sechan", "nik": "1375550004", "tgl": "09 Jan 2026", "status": "Menunggu"},
        {"no": "5", "nama": "Tukul Arwana", "nik": "1375550005", "tgl": "08 Jan 2026", "status": "Menunggu"},
      ]
    },
    {
      "judul": "Surat Domisili",
      "info": "0 Pemohon Baru",
      "pemohon": [] // Data kosong
    },
  ];

  // Controller Input Form
  final TextEditingController _judulController = TextEditingController();

  // --- LOGIKA PROGRAM ---

  void _onMenuTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _suratTerpilih = null; // Reset tampilan detail saat ganti menu sidebar
    });
  }

  // Fungsi Tambah Surat Baru (Master Data)
  void _simpanSuratBaru() {
    if (_judulController.text.isNotEmpty) {
      setState(() {
        daftarSurat.insert(0, {
          "judul": _judulController.text,
          "info": "0 Pemohon Baru",
          "pemohon": [] 
        });
      });
      _judulController.clear();
      Navigator.of(context).pop();
    }
  }

  // Popup Form
  void _tampilkanPopupForm() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Tambah Jenis Surat"),
          content: TextField(controller: _judulController, decoration: const InputDecoration(labelText: "Nama Surat")),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
            ElevatedButton(onPressed: _simpanSuratBaru, child: const Text("Simpan")),
          ],
        );
      },
    );
  }

  // --- TAMPILAN PERSURATAN (LOGIKA UTAMA) ---
  Widget _viewPersuratan() {
    // KONDISI 1: Jika sedang membuka detail surat (Melihat Pemohon)
    if (_suratTerpilih != null) {
      List<dynamic> listPemohon = _suratTerpilih!['pemohon'];

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Detail: Tombol Kembali + Judul
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () {
                  setState(() {
                    _suratTerpilih = null; // KEMBALI KE MENU UTAMA
                  });
                },
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_suratTerpilih!['judul'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text("Data per ${DateTime.now().toString().split(' ')[0]}", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const Divider(thickness: 1, height: 30),
          
          // Tabel Data Pemohon
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade200)),
              child: listPemohon.isEmpty 
              ? Center( // Tampilan jika data kosong (Surat Domisili)
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.folder_off, size: 60, color: Colors.grey[300]),
                      const SizedBox(height: 10),
                      const Text("Belum ada permohonan baru", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : SingleChildScrollView( // Tampilan jika ada data
                  scrollDirection: Axis.vertical,
                  child: DataTable(
                    headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
                    columns: const [
                      DataColumn(label: Text("No")),
                      DataColumn(label: Text("Nama Pemohon")),
                      DataColumn(label: Text("NIK")),
                      DataColumn(label: Text("Tanggal Masuk")),
                      DataColumn(label: Text("Status")),
                      DataColumn(label: Text("Aksi")),
                    ],
                    rows: listPemohon.map((pemohon) {
                      return DataRow(cells: [
                        DataCell(Text(pemohon['no'])),
                        DataCell(Text(pemohon['nama'], style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(Text(pemohon['nik'])),
                        DataCell(Text(pemohon['tgl'])),
                        DataCell(Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange[100], 
                            borderRadius: BorderRadius.circular(10)
                          ),
                          child: Text(pemohon['status'], style: TextStyle(color: Colors.orange[900], fontSize: 12)),
                        )),
                        DataCell(Row(
                          children: [
                            IconButton(icon: const Icon(Icons.check_circle, color: Colors.green), onPressed: (){}),
                            IconButton(icon: const Icon(Icons.cancel, color: Colors.red), onPressed: (){}),
                          ],
                        )),
                      ]);
                    }).toList(),
                  ),
                ),
            ),
          ),
        ],
      );
    }

    // KONDISI 2: Tampilan Awal (Daftar Jenis Surat)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Manajemen Surat", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        
        Expanded(
          child: ListView.separated(
            itemCount: daftarSurat.length,
            separatorBuilder: (c, i) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final surat = daftarSurat[index];
              return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(side: BorderSide(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                child: ListTile(
                  // LOGIKA KLIK DISINI
                  onTap: () {
                    setState(() {
                      _suratTerpilih = surat; // BUKA DETAIL SURAT INI
                    });
                  },
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(5)),
                    child: const Icon(Icons.description, color: Colors.blue),
                  ),
                  title: Text(surat['judul'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(surat['info'], style: TextStyle(color: Colors.grey.shade600)),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: 200, height: 50,
          child: ElevatedButton.icon(
            onPressed: _tampilkanPopupForm,
            icon: const Icon(Icons.add),
            label: const Text("Buat Surat Baru"),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4CAF50)),
          ),
        ),
      ],
    );
  }

  // --- BUILD UTAMA ---
  @override
  Widget build(BuildContext context) {
    // Halaman Dummy Lainnya
    final List<Widget> pages = [
      const Center(child: Text("Halaman Dashboard")),
      _viewPersuratan(), // Menu Persuratan (Index 1)
      const Center(child: Text("Halaman Data Warga")),
      const Center(child: Text("Halaman Bantuan Sos")),
    ];

    return Scaffold(
      body: Row(
        children: [
          // SIDEBAR
          Container(
            width: 250,
            color: const Color(0xFF2C3E50),
            child: Column(
              children: [
                const SizedBox(height: 30),
                const Icon(Icons.account_balance, size: 50, color: Colors.white),
                const SizedBox(height: 10),
                const Text("KANTOR WALI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                const Divider(color: Colors.white54),
                _menuItem(0, Icons.dashboard, "Dashboard"),
                _menuItem(1, Icons.mail, "Persuratan"), // Aktif
                _menuItem(2, Icons.people, "Data Warga"),
                _menuItem(3, Icons.card_giftcard, "Bantuan Sos"),
              ],
            ),
          ),
          // KONTEN
          Expanded(
            child: Container(
              color: Colors.grey[50],
              padding: const EdgeInsets.all(30),
              child: pages[_selectedIndex],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuItem(int index, IconData icon, String title) {
    bool isActive = _selectedIndex == index;
    return ListTile(
      onTap: () => _onMenuTapped(index),
      leading: Icon(icon, color: isActive ? Colors.blue : Colors.white70),
      title: Text(title, style: TextStyle(color: isActive ? Colors.blue : Colors.white70)),
      selected: isActive,
      tileColor: isActive ? Colors.white10 : null,
    );
  }
}