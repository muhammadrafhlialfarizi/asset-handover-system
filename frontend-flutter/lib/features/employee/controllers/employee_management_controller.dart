import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/api_service.dart';

class EmployeeManagementController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final RxList<Map<String, dynamic>> employees = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      final result = await _api.getEmployeeList();
      employees.value = result.cast<Map<String, dynamic>>();
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> create({
    required String name,
    required String id,
    String? dept,
    String? position,
    String? email,
    String? phone,
  }) async {
    isSaving.value = true;
    try {
      await _api.createEmployee(
        employeeName: name,
        employeeId: id,
        department: dept,
        position: position,
        email: email,
        phone: phone,
      );
      await load();
      Get.snackbar('Berhasil', 'Karyawan berhasil ditambahkan.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
      return true;
    } catch (_) {
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updateEmployee(
    String employeeName, {
    String? dept,
    String? position,
    String? email,
    String? phone,
    String? status,
  }) async {
    isSaving.value = true;
    try {
      await _api.updateEmployee(
        employeeName,
        department: dept,
        position: position,
        email: email,
        phone: phone,
        status: status,
      );
      await load();
      Get.snackbar('Berhasil', 'Data karyawan berhasil diperbarui.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
      return true;
    } catch (_) {
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> delete(String employeeName) async {
    try {
      await _api.deleteEmployee(employeeName);
      await load();
      Get.snackbar('Berhasil', 'Karyawan berhasil dihapus.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    } catch (_) {}
  }

  void confirmDelete(BuildContext context, Map<String, dynamic> employee) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Karyawan'),
        content: Text(
            'Hapus "${employee['employee_name']}"? Karyawan yang masih memegang perangkat tidak bisa dihapus.'),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              delete(employee['name']);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
