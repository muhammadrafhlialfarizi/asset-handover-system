import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/handover_controller.dart';
import '../../device/controllers/device_management_controller.dart';

class HandoverCreateView extends GetView<HandoverController> {
  const HandoverCreateView({super.key});

  @override
  Widget build(BuildContext context) {
    final deviceCtrl = Get.find<DeviceManagementController>();
    // State lokal untuk device yang ditambahkan ke form ini
    final RxList<Map<String, dynamic>> formDevices =
        <Map<String, dynamic>>[].obs;

    return Scaffold(
      appBar: AppBar(title: const Text('Buat Formulir Penyerahan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Jenis Transaksi
            const Text('Jenis Transaksi',
                style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Obx(() => DropdownButtonFormField<String>(
                  value: controller.selectedTransactionType.value,
                  decoration: _inputDecoration(),
                  items: ['Penyerahan', 'Pengembalian']
                      .map((e) =>
                          DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) =>
                      controller.selectedTransactionType.value = v!,
                )),
            const SizedBox(height: 16),

            // Karyawan
            const Text('Karyawan',
                style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Obx(() {
              if (controller.employees.isEmpty) {
                return const TextField(
                  decoration: InputDecoration(
                    hintText: 'Ketik employee ID (data belum termuat)',
                  ),
                );
              }
              return DropdownButtonFormField<String>(
                decoration: _inputDecoration(hint: 'Pilih karyawan'),
                items: controller.employees.map((e) {
                  final label =
                      '${e['employee_name'] ?? ''} (${e['name'] ?? ''})';
                  return DropdownMenuItem(
                      value: e['name'] as String, child: Text(label));
                }).toList(),
                onChanged: (v) => controller.selectedEmployee.value = v ?? '',
              );
            }),
            const SizedBox(height: 20),

            // Daftar Perangkat
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Perangkat',
                    style: TextStyle(fontWeight: FontWeight.w500)),
                TextButton.icon(
                  onPressed: () =>
                      _showDevicePicker(context, deviceCtrl, formDevices),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah'),
                ),
              ],
            ),
            Obx(() {
              if (formDevices.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text('Belum ada perangkat dipilih',
                        style: TextStyle(color: Colors.grey)),
                  ),
                );
              }
              return Column(
                children: formDevices.map((d) {
                  return Card(
                    child: ListTile(
                      dense: true,
                      title: Text(d['device_name'] ?? d['device'],
                          style: const TextStyle(fontSize: 13)),
                      subtitle: DropdownButton<String>(
                        value: d['condition_before'] ?? 'Baik',
                        underline: const SizedBox(),
                        isDense: true,
                        items: ['Baik', 'Rusak Ringan', 'Rusak Berat']
                            .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) {
                          final idx = formDevices.indexOf(d);
                          formDevices[idx] = {...d, 'condition_before': v};
                        },
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.remove_circle,
                            color: Colors.red, size: 20),
                        onPressed: () => formDevices.remove(d),
                      ),
                    ),
                  );
                }).toList(),
              );
            }),

            const SizedBox(height: 32),
            Obx(() => ElevatedButton(
                  onPressed: controller.isSubmitting.value
                      ? null
                      : () {
                          if (controller.selectedEmployee.value.isEmpty) {
                            Get.snackbar(
                                'Perhatian', 'Pilih karyawan terlebih dahulu.',
                                snackPosition: SnackPosition.BOTTOM);
                            return;
                          }
                          if (formDevices.isEmpty) {
                            Get.snackbar(
                                'Perhatian', 'Tambahkan minimal satu perangkat.',
                                snackPosition: SnackPosition.BOTTOM);
                            return;
                          }
                          controller.createHandover(
                            formDevices
                                .map((d) => {
                                      'device': d['device'],
                                      'condition_before':
                                          d['condition_before'] ?? 'Baik',
                                      'notes': '',
                                    })
                                .toList(),
                          );
                        },
                  child: controller.isSubmitting.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text('Simpan Formulir'),
                )),
          ],
        ),
      ),
    );
  }

  void _showDevicePicker(BuildContext context, DeviceManagementController deviceCtrl,
      RxList<Map<String, dynamic>> formDevices) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Pilih Perangkat'),
        content: SizedBox(
          width: 400,
          height: 400,
          child: Obx(() => ListView.builder(
                itemCount: deviceCtrl.devices.length,
                itemBuilder: (_, i) {
                  final d = deviceCtrl.devices[i];
                  final alreadyAdded =
                      formDevices.any((x) => x['device'] == d['name']);
                  return ListTile(
                    title: Text(d['device_name'] ?? d['name']),
                    subtitle:
                        Text('${d['category']} · ${d['status'] ?? ''}'),
                    trailing: alreadyAdded
                        ? const Icon(Icons.check, color: Colors.green)
                        : null,
                    onTap: alreadyAdded
                        ? null
                        : () {
                            formDevices.add({
                              'device': d['name'],
                              'device_name': d['device_name'],
                              'condition_before': 'Baik',
                            });
                            Get.back();
                          },
                  );
                },
              )),
        ),
        actions: [
          TextButton(
              onPressed: () => Get.back(), child: const Text('Tutup')),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({String? hint}) => InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      );
}
