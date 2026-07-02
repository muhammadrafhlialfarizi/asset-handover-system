import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/api_service.dart';
import '../../../app/routes/app_routes.dart';

class DeviceTypeController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final RxList<Map<String, dynamic>> deviceTypes = <Map<String, dynamic>>[].obs;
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
      final result = await _api.getDeviceTypeList();
      deviceTypes.value = result.cast<Map<String, dynamic>>();
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> create({
    required String name,
    String? description,
    required List<Map<String, dynamic>> points,
  }) async {
    isSaving.value = true;
    try {
      await _api.createDeviceType(
        deviceTypeName: name,
        description: description,
        inspectionPoints: points,
      );
      await load();
      Get.snackbar('Berhasil', 'Jenis perangkat berhasil ditambahkan.',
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

  Future<bool> updateDeviceType(
    String name, {
    String? description,
    required List<Map<String, dynamic>> points,
  }) async {
    isSaving.value = true;
    try {
      await _api.updateDeviceType(
        name,
        description: description,
        inspectionPoints: points,
      );
      await load();
      Get.snackbar('Berhasil', 'Jenis perangkat berhasil diperbarui.',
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

  Future<Map<String, dynamic>?> getDetail(String name) async {
    try {
      return await _api.getDeviceTypeDetail(name);
    } catch (_) {
      return null;
    }
  }
}
