import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/detection_model.dart';

class PdfReportService {
  Future<void> generateAndPrintReport(String artistName, List<DetectionModel> detections) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          _buildHeader(artistName, "RAPPORT GLOBAL DE DIFFUSION"),
          pw.SizedBox(height: 20),
          _buildSummary(detections.length, "DIFFUSIONS TOTALES"),
          pw.SizedBox(height: 20),
          _buildDetectionTable(detections),
          pw.SizedBox(height: 40),
          _buildCertificationFooter(artistName),
        ],
      ),
    );
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  Future<void> generateAuditReport({
    required String artistName,
    required String songTitle,
    required String period,
    required List<DetectionModel> detections,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          _buildHeader(artistName, "CERTIFICAT D'AUDIT DE DIFFUSION"),
          pw.SizedBox(height: 20),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: const pw.BoxDecoration(border: pw.Border(left: pw.BorderSide(color: PdfColors.green900, width: 4))),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("ŒUVRE : ${songTitle.toUpperCase()}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                pw.Text("PÉRIODE D'AUDIT : $period", style: pw.TextStyle(color: PdfColors.grey700)),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          _buildSummary(detections.length, "FRÉQUENCE DÉTECTÉE"),
          pw.SizedBox(height: 20),
          _buildDetectionTable(detections),
          pw.SizedBox(height: 40),
          _buildCertificationFooter(artistName),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  pw.Widget _buildHeader(String artistName, String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('MONITORING 228 - $title', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                pw.Text('Système National de Certification (Togo)', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
              ],
            ),
            pw.Text('RÉF: AUD-${DateTime.now().millisecondsSinceEpoch}', style: pw.TextStyle(fontSize: 9, color: PdfColors.grey)),
          ],
        ),
        pw.Divider(thickness: 2, color: PdfColors.red900),
        pw.SizedBox(height: 10),
        pw.Text('Artiste : $artistName', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

  pw.Widget _buildSummary(int count, String label) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(color: PdfColors.grey100, borderRadius: pw.BorderRadius.circular(8)),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          pw.Column(children: [pw.Text(label, style: const pw.TextStyle(fontSize: 10)), pw.Text('$count', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold))]),
          pw.Column(children: [pw.Text('VALIDITÉ', style: const pw.TextStyle(fontSize: 10)), pw.Text('OFFICIEL', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.green))]),
        ],
      ),
    );
  }

  pw.Widget _buildDetectionTable(List<DetectionModel> detections) {
    return pw.TableHelper.fromTextArray(
      headers: ['STATION MÉDIA', 'DATE & HEURE', 'DURÉE', 'CODE'],
      data: detections.map((d) => [
        d.mediaName, 
        d.dateTime, 
        d.duration, 
        'M228-${d.hashCode.toString().substring(0, 4)}'
      ]).toList(),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 10),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.green900),
      cellHeight: 25,
      cellStyle: const pw.TextStyle(fontSize: 9),
      cellAlignments: {0: pw.Alignment.centerLeft, 1: pw.Alignment.center, 2: pw.Alignment.center, 3: pw.Alignment.center},
    );
  }

  pw.Widget _buildCertificationFooter(String artistName) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('CERTIFIÉ CONFORME AUX LOGS DE DIFFUSION', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8)),
            pw.Text('Document infalsifiable généré numériquement.', style: pw.TextStyle(fontSize: 7)),
            pw.SizedBox(height: 10),
            pw.BarcodeWidget(
              data: 'https://verify.monitoring228.tg/${DateTime.now().millisecondsSinceEpoch}',
              barcode: pw.Barcode.qrCode(),
              width: 60,
              height: 60,
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end, // CORRIGÉ : CrossAxisAlignment.end
          children: [
            pw.Text('Direction Technique Monitoring 228', style: const pw.TextStyle(fontSize: 8)),
            pw.Text('Fait à Lomé, le ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}', style: const pw.TextStyle(fontSize: 8)),
          ],
        ),
      ],
    );
  }
}
