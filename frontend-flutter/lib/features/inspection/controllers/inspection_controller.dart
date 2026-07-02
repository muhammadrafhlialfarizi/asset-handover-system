import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/api_service.dart';

class InspectionController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final Rx<Map<String, dynamic>?> currentInspection = Rx(null);
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxString overallResult = ''.obs;

  Future<void> createAndLoad({
    required String handoverForm,
    required String device,
  }) async {
    isLoading.value = true;
    currentInspection.value = null;
    try {
      final result = await _api.createInspection(
        handoverForm: handoverForm,
        device: device,
        inspectionDate: _today(),
        inspector: 'Administrator',
      );
      final detail =
          await _api.getInspectionDetail(result['inspection_name']);
      currentInspection.value = detail;
      overallResult.value = '';
    } catch (e) {
      Get.snackbar(
        'Gagal membuat formulir pengecekan',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> saveResults() async {
    final insp = currentInspection.value;
    if (insp == null) return false;

    // Validasi: semua poin harus diisi
    final rows = (insp['inspection_results'] as List?)
            ?.cast<Map<String, dynamic>>() ??
        [];

    final adaYangKosong = rows.any((r) =>
        r['result'] == null || (r['result'] as String).isEmpty);
    if (adaYangKosong) {
      Get.snackbar(
        'Perhatian',
        'Semua poin inspeksi harus diisi (OK atau Tidak OK).',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return false;
    }

    if (overallResult.value.isEmpty) {
      Get.snackbar('Perhatian', 'Pilih Hasil Keseluruhan terlebih dahulu.',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    isSaving.value = true;
    try {
      final results = rows
          .map((r) => {
                'point_name': r['point_name'],
                'result': r['result'] ?? '',
                'notes': r['notes'] ?? '',
              })
          .toList();

      await _api.saveInspectionResults(
        inspectionName: insp['name'],
        overallResult: overallResult.value,
        results: results,
      );

      Get.snackbar(
        'Berhasil',
        'Hasil pengecekan berhasil disimpan.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Gagal menyimpan',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  void setPointResult(int index, String result) {
    final insp = currentInspection.value;
    if (insp == null) return;
    final rows =
        List<Map<String, dynamic>>.from(insp['inspection_results'] ?? []);
    rows[index] = Map<String, dynamic>.from(rows[index])
      ..['result'] = result;
    currentInspection.value =
        Map<String, dynamic>.from(insp)..['inspection_results'] = rows;
  }

  String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }
}
