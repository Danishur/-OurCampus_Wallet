import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class OCRService {
  final TextRecognizer _textRecognizer = TextRecognizer();
  final ImagePicker _picker = ImagePicker();

  Future<Map<String, dynamic>> scanReceipt({bool useCamera = true}) async {
    try {
      // Ambil gambar
      final XFile? image = await _picker.pickImage(
        source: useCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) {
        return {
          'success': false,
          'message': 'Tidak ada gambar yang dipilih',
        };
      }

      // Proses OCR
      final inputImage = InputImage.fromFilePath(image.path);
      final RecognizedText recognizedText =
          await _textRecognizer.processImage(inputImage);

      // Extract data
      final extractedData = _extractReceiptData(recognizedText.text);

      return {
        'success': true,
        'data': extractedData,
        'imagePath': image.path,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  Map<String, dynamic> _extractReceiptData(String text) {
    double amount = 0.0;
    String category = 'lainnya';
    String title = 'Transaksi';

    // Pattern untuk mencari total
    final totalPatterns = [
      RegExp(r'total[:\s]*rp?\.?\s*(\d+[.,]?\d*)', caseSensitive: false),
      RegExp(r'(?:jumlah|bayar|grand\s*total)[:\s]*rp?\.?\s*(\d+[.,]?\d*)',
          caseSensitive: false),
      RegExp(r'rp\.?\s*(\d+[.,]\d{3}[.,]?\d*)', caseSensitive: false),
    ];

    for (var pattern in totalPatterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final amountStr =
            match.group(1)?.replaceAll('.', '').replaceAll(',', '') ?? '0';
        final parsedAmount = double.tryParse(amountStr);
        if (parsedAmount != null && parsedAmount > 0) {
          amount = parsedAmount;
          break;
        }
      }
    }

    // Kategorisasi otomatis berdasarkan kata kunci
    final lowerText = text.toLowerCase();
    
    final categoryKeywords = {
      'transport': ['gojek', 'grab', 'taxi', 'ojek', 'motor', 'angkot', 'bus'],
      'makanan': ['resto', 'cafe', 'warung', 'food', 'makan', 'minum', 'coffee', 'kopi', 'nasi', 'bakso', 'mie'],
      'hiburan': ['bioskop', 'cinema', 'tiket', 'film', 'game', 'streaming'],
      'belanja': ['indomaret', 'alfamart', 'supermarket', 'minimarket', 'toko', 'mart'],
      'kuliah': ['kampus', 'universitas', 'fotocopy', 'print', 'buku', 'alat tulis'],
      'kesehatan': ['apotek', 'obat', 'klinik', 'dokter', 'rumah sakit'],
    };

    for (var entry in categoryKeywords.entries) {
      for (var keyword in entry.value) {
        if (lowerText.contains(keyword)) {
          category = entry.key;
          title = keyword.capitalize();
          break;
        }
      }
      if (category != 'lainnya') break;
    }

    // Cari nama toko/tempat
    final lines = text.split('\n');
    if (lines.isNotEmpty && title == 'Transaksi') {
      // Ambil baris pertama yang tidak kosong sebagai nama toko
      for (var line in lines) {
        final trimmed = line.trim();
        if (trimmed.isNotEmpty && trimmed.length > 3) {
          title = trimmed.length > 30
              ? trimmed.substring(0, 30)
              : trimmed;
          break;
        }
      }
    }

    return {
      'amount': amount,
      'category': category,
      'title': title,
      'rawText': text,
    };
  }

  void dispose() {
    _textRecognizer.close();
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }
}