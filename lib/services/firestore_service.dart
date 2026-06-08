import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student.dart';
import '../models/teacher.dart';
import '../models/schedule.dart';
import '../models/announcement.dart';
import '../models/nilai.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ============================================================
  // 👥 USERS (SISWA & GURU)
  // ============================================================

  Stream<List<Student>> getStudentsStream() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'siswa')
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Student.fromMap(d.id, d.data())).toList());
  }

  Stream<List<Teacher>> getTeachersStream() {
    return _db
        .collection('users')
        .where('role', isEqualTo: 'guru')
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Teacher.fromMap(d.id, d.data())).toList());
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final q = await _db
        .collection("users")
        .where("email", isEqualTo: email)
        .limit(1)
        .get();
    if (q.docs.isEmpty) return null;
    return q.docs.first.data();
  }

  Future<String?> getUserRole(String uid) async {
    final doc = await _db.collection("users").doc(uid).get();
    if (!doc.exists) return null;
    return doc.get("role");
  }

  // ============================================================
  // 📢 PENGUMUMAN
  // ============================================================

  Stream<List<Announcement>> getAnnouncements() {
    return _db
        .collection('pengumuman')
        .orderBy("dibuat", descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Announcement.fromMap(d.id, d.data())).toList());
  }

  Future<void> addAnnouncement(Announcement a) async {
    await _db.collection('pengumuman').add(a.toMap());
  }

  Future<void> updateAnnouncement(Announcement a) async {
    await _db.collection('pengumuman').doc(a.id).update(a.toMap());
  }

  Future<void> deleteAnnouncement(String id) async {
    await _db.collection('pengumuman').doc(id).delete();
  }

  // ============================================================
  // 📅 JADWAL (SOLUSI FINAL: NO SORTING IN QUERY)
  // ============================================================
  
  Stream<List<Schedule>> getScheduleByRole({
    required String role,
    String? idGuru,
    String? idKelas,
  }) {
    // 1. Query POLOS - Tanpa 'where' dan TANPA 'orderBy' di Firestore.
    // Ini adalah cara paling aman agar data PASTI terdownload.
    // Sorting kita lakukan manual di memory (List) nanti.
    Query<Map<String, dynamic>> query = _db.collection('jadwal');

    // SAYA HAPUS orderBy('createdAt') KARENA INI SERING BIKIN DATA HILANG
    // JIKA FIELDNYA TIDAK ADA DI DATA LAMA.

    return query.snapshots().map((snap) {
      // 2. Lakukan FILTER DI DALAM APLIKASI (Client-Side)
      
      var filteredDocs = snap.docs.where((doc) {
        final data = doc.data();

        if (role == 'guru' && idGuru != null) {
          // Cek berbagai variasi penulisan ID Guru
          final val1 = data['guruId'];
          final val2 = data['idguru'];
          final val3 = data['id_guru']; // Jaga-jaga variasi lain
          
          return val1.toString() == idGuru || 
                 val2.toString() == idGuru ||
                 val3.toString() == idGuru;
        } 
        
        else if (role == 'siswa' && idKelas != null) {
          // Cek berbagai variasi penulisan Kelas
          final val1 = data['kelasId'];
          final val2 = data['idkelas'];
          final val3 = data['kelas'];
          final val4 = data['id_kelas'];
          
          return val1.toString() == idKelas || 
                 val2.toString() == idKelas || 
                 val3.toString() == idKelas ||
                 val4.toString() == idKelas;
        }
        
        // Admin atau All: Ambil semua
        return true;
      });

      // 3. Mapping ke Model
      List<Schedule> results = filteredDocs
          .map((d) => Schedule.fromMap(d.id, d.data()))
          .toList();

      // (Opsional) Jika mau sorting, lakukan disini secara manual (Dart Sort)
      // results.sort((a, b) => ...); 

      return results;
    });
  }

  Future<void> addJadwal(Schedule s) async {
    final docRef = _db.collection('jadwal').doc(); 
    // Saat save, pastikan key mapnya konsisten.
    await docRef.set(s.toMap());
  }

  Future<void> updateJadwal(Schedule s) async {
    if (s.id.isEmpty) return;
    await _db.collection('jadwal').doc(s.id).update(s.toMap());
  }

  Future<void> deleteJadwal(String id) async {
    await _db.collection('jadwal').doc(id).delete();
  }

  // ============================================================
  // 📝 NILAI SISWA
  // ============================================================

  Stream<List<Nilai>> streamNilaiByStudent(String studentId) {
    return _db
        .collection("nilai")
        .where("siswaId", isEqualTo: studentId)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Nilai.fromMap(d.id, d.data())).toList());
  }

  Stream<List<Nilai>> streamSemuaNilai() {
    return _db.collection("nilai").snapshots().map((snap) =>
        snap.docs.map((d) => Nilai.fromMap(d.id, d.data())).toList());
  }

  Future<void> saveNilai(Nilai nilai) async {
    await _db.collection("nilai").add(nilai.toMap());
  }
}