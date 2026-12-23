import 'dart:io';
import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:qrpay/base/utils/utils.dart';
import 'package:share_plus/share_plus.dart';

/// Builds a branded PDF receipt for a transaction and exposes share /
/// download actions. Share opens the system sheet (WhatsApp, Gmail, etc.).
class TransactionDetailsController extends GetxController {
  final RxBool isSharing = false.obs;
  final RxBool isDownloading = false.obs;

  // Wise-style brand colors for the receipt.
  static const _forest = PdfColor.fromInt(0xFF1D3FC7);
  static const _neon = PdfColor.fromInt(0xFF7B2FF7);
  static const _grey = PdfColor.fromInt(0xFF6B7085);
  static const _line = PdfColor.fromInt(0xFFDCE0EE);

  Future<Uint8List> _buildReceiptPdf({
    required String title,
    required List<MapEntry<String, String>> rows,
  }) async {
    final doc = pw.Document();

    pw.Widget row(String label, String value) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 7),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 4,
                child: pw.Text(label,
                    style: const pw.TextStyle(fontSize: 11, color: _grey)),
              ),
              pw.Expanded(
                flex: 6,
                child: pw.Text(
                  value,
                  textAlign: pw.TextAlign.right,
                  style: pw.TextStyle(
                    fontSize: 11,
                    color: _forest,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Container(
          padding: const pw.EdgeInsets.all(32),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    Strings.appName.isEmpty ? 'BANKGATE GLOBAL BILL PAY' : Strings.appName,
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: _forest,
                    ),
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: pw.BoxDecoration(
                      color: _neon,
                      borderRadius: pw.BorderRadius.circular(20),
                    ),
                    child: pw.Text(
                      'Transaction Receipt',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: _forest,
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 8),
              pw.Text(title,
                  style: const pw.TextStyle(fontSize: 12, color: _grey)),
              pw.SizedBox(height: 20),
              pw.Divider(color: _line, thickness: 1),
              pw.SizedBox(height: 8),
              ...rows.map((e) => row(e.key, e.value)),
              pw.SizedBox(height: 8),
              pw.Divider(color: _line, thickness: 1),
              pw.Spacer(),
              pw.Text(
                'Generated on ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}',
                style: const pw.TextStyle(fontSize: 9, color: _grey),
              ),
            ],
          ),
        ),
      ),
    );
    return doc.save();
  }

  Future<void> shareReceipt({
    required String trx,
    required String title,
    required List<MapEntry<String, String>> rows,
  }) async {
    if (isSharing.value) return;
    isSharing.value = true;
    try {
      final bytes = await _buildReceiptPdf(title: title, rows: rows);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/receipt_$trx.pdf');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/pdf')],
        text: '$title — $trx',
      );
    } catch (e) {
      CustomSnackBar.error(Strings.somethingWentWrong.translation);
    } finally {
      isSharing.value = false;
    }
  }

  Future<void> downloadReceipt({
    required String trx,
    required String title,
    required List<MapEntry<String, String>> rows,
  }) async {
    if (isDownloading.value) return;
    isDownloading.value = true;
    try {
      final bytes = await _buildReceiptPdf(title: title, rows: rows);
      // saveAs opens the system "Save as" dialog (SAF on Android, document
      // picker on iOS) so the file lands somewhere the user can actually see
      // (e.g. Downloads). saveFile writes to the app-private dir, which looks
      // like the download silently did nothing.
      final String? savedPath = await FileSaver.instance.saveAs(
        name: 'receipt_$trx',
        bytes: bytes,
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
      );
      // Null/empty means the user dismissed the picker — not an error.
      if (savedPath != null && savedPath.isNotEmpty) {
        CustomSnackBar.success(Strings.receiptSaved.translation);
      }
    } catch (e) {
      CustomSnackBar.error(Strings.somethingWentWrong.translation);
    } finally {
      isDownloading.value = false;
    }
  }
}
