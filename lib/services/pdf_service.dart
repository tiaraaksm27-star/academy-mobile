import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/grade.dart';

class PdfService {
  static Future<void> generateRaporPDF({
    required String studentName,
    required String nis,
    required String kelas,
    required String jurusan,
    required List<Grade> nilaiList,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          _buildKopSekolah(),
          pw.SizedBox(height: 20),

          _buildJudulRapor(),
          pw.SizedBox(height: 20),

          _buildIdentitasSiswa(studentName, nis, kelas, jurusan),
          pw.SizedBox(height: 24),

          _buildJudulSection("A. Nilai Pengetahuan & Keterampilan"),
          pw.SizedBox(height: 10),

          _buildTableNilai(nilaiList),
          pw.SizedBox(height: 40),

          _buildTandaTangan(),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  // ============================================================
  // KOP SEKOLAH
  // ============================================================
  static pw.Widget _buildKopSekolah() {
    return pw.Column(
      children: [
        pw.Text(
          "PEMERINTAH KOTA MALANG",
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Text(
          "SMA NEGERI MALANG",
          style: pw.TextStyle(
            fontSize: 18,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          "Jl. Veteran No. 123, Malang | Telp: (021) 123456",
          style: const pw.TextStyle(fontSize: 11),
        ),
        pw.SizedBox(height: 12),
        pw.Container(height: 1.2, color: PdfColors.black),
      ],
    );
  }

  // ============================================================
  // JUDUL RAPOR
  // ============================================================
  static pw.Widget _buildJudulRapor() {
    return pw.Center(
      child: pw.Text(
        "LAPORAN HASIL BELAJAR (RAPOR)",
        style: pw.TextStyle(
          fontSize: 15,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  // ============================================================
  // IDENTITAS SISWA (TITIK DUA RATA)
  // ============================================================
  static pw.Widget _buildIdentitasSiswa(
      String name, String nis, String kelas, String jurusan) {
    return pw.Table(
      columnWidths: {
        0: const pw.FixedColumnWidth(90),
        1: const pw.FixedColumnWidth(10),
        2: const pw.FlexColumnWidth(),
      },
      children: [
        _rowIdentitas("Nama Siswa", name),
        _spaceRow(),
        _rowIdentitas("NIS", nis),
        _spaceRow(),
        _rowIdentitas("Kelas", kelas),
        _spaceRow(),
        _rowIdentitas("Jurusan", jurusan),
      ],
    );
  }

  static pw.TableRow _rowIdentitas(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 13)),
        pw.Text(":", style: const pw.TextStyle(fontSize: 13)),
        pw.Text(value, style: const pw.TextStyle(fontSize: 13)),
      ],
    );
  }

  static pw.TableRow _spaceRow() {
    return pw.TableRow(
      children: [
        pw.SizedBox(height: 6),
        pw.SizedBox(height: 6),
        pw.SizedBox(height: 6),
      ],
    );
  }

  // ============================================================
  // JUDUL SECTION
  // ============================================================
  static pw.Widget _buildJudulSection(String text) {
    return pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: 14,
        fontWeight: pw.FontWeight.bold,
      ),
    );
  }

  // ============================================================
  // TABEL NILAI
  // ============================================================
  static pw.Widget _buildTableNilai(List<Grade> list) {
    return pw.Table(
      border: pw.TableBorder.all(width: 1),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(1.2),
        2: const pw.FlexColumnWidth(1.2),
        3: const pw.FlexColumnWidth(1.2),
        4: const pw.FlexColumnWidth(1.4),
        5: const pw.FlexColumnWidth(1),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _cellHeader("Mata Pelajaran"),
            _cellHeader("Tugas"),
            _cellHeader("UTS"),
            _cellHeader("UAS"),
            _cellHeader("Nilai Akhir"),
            _cellHeader("Pred."),
          ],
        ),
        ...list.map((g) => pw.TableRow(children: [
              _cell(g.mapel),
              _cell(g.tugas.toString()),
              _cell(g.uts.toString()),
              _cell(g.uas.toString()),
              _cell(g.finalScore.toStringAsFixed(2)),
              _cell(g.predicate),
            ])),
      ],
    );
  }

  // ============================================================
  // TANDA TANGAN
  // ============================================================
  static pw.Widget _buildTandaTangan() {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        _ttd("Orang Tua / Wali"),
        _ttd("Wali Kelas"),
        _ttd("Kepala Sekolah"),
      ],
    );
  }

  static pw.Widget _ttd(String title) {
    return pw.Column(
      children: [
        pw.Text(title),
        pw.SizedBox(height: 60),
        pw.Text("( ______________________ )"),
      ],
    );
  }

  // ============================================================
  // CELL HELPERS
  // ============================================================
  static pw.Widget _cell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: const pw.TextStyle(fontSize: 12),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static pw.Widget _cellHeader(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 12,
          fontWeight: pw.FontWeight.bold,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }
}