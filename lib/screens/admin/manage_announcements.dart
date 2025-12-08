import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/announcement.dart';
import '../../providers/announcement_provider.dart';

class ManageAnnouncementsScreen extends StatelessWidget {
  ManageAnnouncementsScreen({super.key});

  // ===========================
  // CONTROLLERS & VARIABLES
  // ===========================
  // Menggunakan pattern yang sama dengan manage_teacher
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _tentangController = TextEditingController();
  
  // Warna disamakan dengan manage_teacher
  final Color primaryColor = Colors.blue.shade700;
  final Color accentColor = Colors.lightBlueAccent;

  // ===========================
  // INPUT FIELD HELPER
  // ===========================
  Widget _buildField(TextEditingController c, String label, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: primaryColor, width: 2),
          ),
        ),
      ),
    );
  }

  // ===========================
  // FORM ADD / EDIT (DIALOG)
  // ===========================
  void _showForm(BuildContext ctx, {Announcement? edit}) {
    // Reset atau Isi Data
    String currentRole = "all"; // Default role

    if (edit != null) {
      _namaController.text = edit.nama;
      _tentangController.text = edit.tentang;
      currentRole = edit.targetRole;
    } else {
      _namaController.clear();
      _tentangController.clear();
      currentRole = "all";
    }

    final provider = Provider.of<AnnouncementProvider>(ctx, listen: false);

    showDialog(
      context: ctx,
      barrierDismissible: false,
      builder: (dialogContext) {
        // Menggunakan StatefulBuilder agar Dropdown bisa berubah state-nya di dalam Dialog
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                edit == null ? "Tambah Pengumuman" : "Edit Pengumuman",
                style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildField(_namaController, "Judul Pengumuman"),
                    _buildField(_tentangController, "Isi Pengumuman", maxLines: 3),
                    
                    // Dropdown Custom Style
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: currentRole,
                          isExpanded: true,
                          icon: Icon(Icons.arrow_drop_down, color: primaryColor),
                          items: const [
                            DropdownMenuItem(value: "all", child: Text("Semua")),
                            DropdownMenuItem(value: "guru", child: Text("Guru")),
                            DropdownMenuItem(value: "siswa", child: Text("Siswa")),
                          ],
                          onChanged: (value) {
                            setState(() {
                              currentRole = value.toString();
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Batal"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    // Validasi Sederhana
                    if (_namaController.text.isEmpty || _tentangController.text.isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(content: Text("Judul dan Isi wajib diisi!")),
                      );
                      return;
                    }

                    final newData = Announcement(
                      id: edit?.id ?? '', // ID kosong jika baru, nanti dihandle provider/backend
                      nama: _namaController.text,
                      tentang: _tentangController.text,
                      dibuat: edit?.dibuat ?? DateTime.now(),
                      targetRole: currentRole,
                    );

                    // Logic Provider (Tetap sama seperti aslinya)
                    if (edit == null) {
                      await provider.add(newData);
                    } else {
                      await provider.update(newData);
                    }

                    if (context.mounted) Navigator.pop(context);
                    
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(
                        content: Text(edit == null ? "Pengumuman berhasil ditambah!" : "Pengumuman diperbarui!"),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: Text(edit == null ? "Simpan" : "Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ===========================
  // KONFIRMASI HAPUS
  // ===========================
  void _confirmDelete(BuildContext context, Announcement data) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Hapus Pengumuman"),
        content: Text("Yakin ingin menghapus \"${data.nama}\"?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              // Panggil Provider Delete
              Provider.of<AnnouncementProvider>(context, listen: false).delete(data.id);
              
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Pengumuman berhasil dihapus!"), backgroundColor: Colors.red),
              );
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kelola Pengumuman"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      // Floating Action Button Design Style
      floatingActionButton: FloatingActionButton(
        backgroundColor: accentColor,
        onPressed: () => _showForm(context),
        child: const Icon(Icons.campaign, size: 28), // Ikon pengumuman
      ),
      body: Consumer<AnnouncementProvider>(
        builder: (context, provider, child) {
          if (provider.announcements.isEmpty) {
            return const Center(
              child: Text("Belum ada pengumuman", style: TextStyle(fontSize: 16)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.announcements.length,
            itemBuilder: (context, index) {
              final data = provider.announcements[index];
              
              // Helper text untuk target
              String targetText = data.targetRole == 'all' ? 'Semua' 
                  : data.targetRole == 'guru' ? 'Guru' : 'Siswa';

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: primaryColor.withOpacity(0.15),
                    child: Icon(Icons.notifications_active, color: primaryColor),
                  ),
                  title: Text(data.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        data.tentang,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8)
                        ),
                        child: Text(
                          "Untuk: $targetText",
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
                        ),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.orange.shade700),
                        onPressed: () => _showForm(context, edit: data),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_forever, color: Colors.red),
                        onPressed: () => _confirmDelete(context, data),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}