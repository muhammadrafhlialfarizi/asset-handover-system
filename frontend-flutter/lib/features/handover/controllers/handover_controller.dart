import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/api_service.dart';

class HandoverController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final RxList<Map<String, dynamic>> handovers = <Map<String, dynamic>>[].obs;
  final Rx<Map<String, dynamic>?> selectedHandover = Rx(null);
  final RxList<Map<String, dynamic>> employees = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;

  // State untuk form create
  final RxString selectedTransactionType = 'Penyerahan'.obs;
  final RxString selectedEmployee = ''.obs;
  final RxList<Map<String, dynamic>> selectedDevices =
      <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadHandovers();
    loadEmployees();
  }

  Future<void> loadHandovers() async {
    isLoading.value = true;
    try {
      final result = await _api.getHandoverList();
      handovers.value = result.cast<Map<String, dynamic>>();
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadHandoverDetail(String name) async {
    selectedHandover.value = null;
    try {
      selectedHandover.value = await _api.getHandoverDetail(name);
    } catch (_) {}
  }

  Future<void> loadEmployees() async {
    try {
      final result = await _api.getEmployeeList();
      employees.value = result.cast<Map<String, dynamic>>();
    } catch (_) {}
  }

  Future<bool> createHandover(List<Map<String, dynamic>> devices) async {
    isSubmitting.value = true;
    try {
      final now = DateTime.now();
      final dateStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      await _api.createHandover(
        transactionType: selectedTransactionType.value,
        employee: selectedEmployee.value,
        transactionDate: dateStr,
        devices: devices,
      );

      await loadHandovers();
      Get.back();
      Get.snackbar('Berhasil', 'Formulir penyerahan berhasil dibuat.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
      return true;
    } catch (_) {
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> submitHandover(String name) async {
    isSubmitting.value = true;
    try {
      await _api.submitHandover(name);
      await loadHandoverDetail(name);
      Get.snackbar('Berhasil', 'Formulir berhasil di-submit.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    } catch (_) {
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<String?> generateToken(String handoverName) async {
    try {
      final result = await _api.generateToken(handoverName);
      return result['token'] as String?;
    } catch (_) {
      return null;
    }
  }

  Color statusColor(String? status, {int? docstatus}) {
    if (docstatus == 1) return Colors.green;
    if (docstatus == 2) return Colors.red;
    switch (status) {
      case 'Selesai':
        return Colors.green;
      case 'Menunggu Tanda Tangan':
        return Colors.orange;
      case 'Kedaluwarsa':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String statusLabel(Map<String, dynamic> h) {
    if (h['docstatus'] == 1) return 'Submitted';
    if (h['docstatus'] == 2) return 'Cancelled';
    return h['status'] ?? 'Draft';
  }

  void resetForm() {
    selectedTransactionType.value = 'Penyerahan';
    selectedEmployee.value = '';
    selectedDevices.clear();
  }
}
