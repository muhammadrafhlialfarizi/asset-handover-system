import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/api_service.dart';

class EmployeeController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isSubmitted = false.obs;
  final RxString errorMessage = ''.obs;

  final Rxn<Map<String, dynamic>> handoverData = Rxn<Map<String, dynamic>>();

  // Disimpan supaya bisa dipakai lagi saat submit
  String _token = '';

  Future<void> loadFromToken(String token) async {
    _token = token;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _api.validateToken(token);

      // Jika backend menandai token tidak valid/sudah dipakai/kadaluarsa
      if (result['valid'] == false) {
        errorMessage.value = result['message'] ??
            'Link ini sudah tidak berlaku atau sudah pernah digunakan.';
        return;
      }

      handoverData.value = result;
    } catch (e) {
      errorMessage.value =
          'Gagal memuat data formulir. Pastikan koneksi internet stabil dan link masih berlaku.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> submitSignature(String signatureImageBase64) async {
    if (_token.isEmpty) {
      Get.snackbar('Perhatian', 'Token tidak ditemukan.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isSubmitting.value = true;
    try {
      await _api.submitEmployeeForm(
        token: _token,
        signatureImage: signatureImageBase64,
      );
      isSubmitted.value = true;
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Formulir gagal dikirim. Silakan coba lagi.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }
}
