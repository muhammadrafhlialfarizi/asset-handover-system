import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/api_service.dart';

class DeviceManagementController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final RxList<Map<String, dynamic>> devices = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> deviceTypes = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
    loadDeviceTypes();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      final result = await _api.getDeviceList();
      devices.value = result.cast<Map<String, dynamic>>();
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadDeviceTypes() async {
    try {
      final result = await _api.getDeviceTypeList();
      deviceTypes.value = result.cast<Map<String, dynamic>>();
    } catch (_) {}
  }

  Future<bool> create({
    required String deviceName,
    required String category,
    String? deviceType,
    String? inventoryNo,
    int? quantity,
    String condition = 'Baik',
  }) async {
    isSaving.value = true;
    try {
      await _api.createDevice(
        deviceName: deviceName,
        category: category,
        deviceType: deviceType,
        inventoryNo: inventoryNo,
        quantity: quantity,
        condition: condition,
      );
      await load();
      Get.snackbar('Berhasil', 'Perangkat berhasil ditambahkan.',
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

  Future<bool> updateDevice(
    String deviceName, {
    String? condition,
    String? status,
    String? deviceType,
    int? quantity,
  }) async {
    isSaving.value = true;
    try {
      await _api.updateDevice(
        deviceName,
        condition: condition,
        status: status,
        deviceType: deviceType,
        quantity: quantity,
      );
      await load();
      Get.snackbar('Berhasil', 'Perangkat berhasil diperbarui.',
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

  Future<void> delete(BuildContext context, Map<String, dynamic> device) async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Perangkat'),
        content: Text(
            'Hapus "${device['device_name']}"? Perangkat yang sedang digunakan tidak bisa dihapus.'),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              try {
                await _api.deleteDevice(device['name']);
                await load();
                Get.snackbar('Berhasil', 'Perangkat berhasil dihapus.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.green,
                    colorText: Colors.white);
              } catch (_) {}
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Color statusColor(String? status) {
    switch (status) {
      case 'Tersedia':        return Colors.green;
      case 'Dipegang Karyawan': return Colors.blue;
      case 'Dalam Perbaikan': return Colors.orange;
      case 'Nonaktif':        return Colors.red;
      default:                return Colors.grey;
    }
  }
}
