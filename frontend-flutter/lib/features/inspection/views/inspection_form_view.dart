import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/inspection_controller.dart';

class InspectionFormView extends GetView<InspectionController> {
  const InspectionFormView({super.key});

  @override
  Widget build(BuildContext context) {
    // arguments: {'handover': handoverDoc}
    final args = Get.arguments as Map<String, dynamic>?;
    final handover = args?['handover'] as Map<String, dynamic>?;
    final devices = (handover?['devices'] as List?)
            ?.cast<Map<String, dynamic>>() ??
        [];

    // State lokal untuk device yang dipilih di halaman ini
    final RxString selectedDevice = ''.obs;
    final RxBool formCreated = false.obs;

    return Scaffold(
      appBar: AppBar(title: const Text('Formulir Pengecekan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Obx(() {
          // Step 1: Pilih device dan buat inspection
          if (!formCreated.value) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (handover != null) ...[
                  Text('Formulir Penyerahan: ${handover['name']}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w500, fontSize: 13)),
                  const SizedBox(height: 16),
                ],
                const Text('Pilih Perangkat yang Diperiksa',
                    style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                ...devices.map((d) => RadioListTile<String>(
                      title: Text(d['device'] ?? '-'),
                      subtitle: Text('Kondisi: ${d['condition_before'] ?? '-'}'),
                      value: d['device'] as String,
                      groupValue: selectedDevice.value,
                      onChanged: (v) => selectedDevice.value = v ?? '',
                    )),
                if (devices.isEmpty)
                  const Text(
                      'Tidak ada perangkat dalam formulir ini.',
                      style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: selectedDevice.value.isEmpty
                      ? null
                      : () async {
                          await controller.createAndLoad(
                            handoverForm: handover?['name'] ?? '',
                            device: selectedDevice.value,
                          );
                          formCreated.value = true;
                        },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Mulai Pengecekan'),
                ),
              ],
            );
          }

          // Step 2: Isi hasil pengecekan
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          final insp = controller.currentInspection.value;
          if (insp == null) {
            return const Text('Gagal membuat formulir pengecekan.');
          }

          final points = (insp['inspection_results'] as List?)
                  ?.cast<Map<String, dynamic>>() ??
              [];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Perangkat: ${insp['device'] ?? '-'}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 4),
              Text('Form: ${insp['name']}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const Divider(height: 24),

              if (points.isEmpty)
                const Text(
                    'Tidak ada poin inspeksi. Periksa konfigurasi Device Type.',
                    style: TextStyle(color: Colors.orange)),

              ...points.asMap().entries.map((entry) {
                final i = entry.key;
                final p = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p['point_name'] ?? '-',
                            style: const TextStyle(
                                fontWeight: FontWeight.w500, fontSize: 13)),
                        Row(
                          children: ['OK', 'Tidak OK'].map((opt) {
                            final selected = p['result'] == opt;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8, top: 4),
                              child: ChoiceChip(
                                label: Text(opt),
                                selected: selected,
                                selectedColor: opt == 'OK'
                                    ? Colors.green.shade100
                                    : Colors.red.shade100,
                                onSelected: (_) =>
                                    controller.setPointResult(i, opt),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                );
              }),

              const SizedBox(height: 16),
              const Text('Hasil Keseluruhan',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Row(
                children: ['Lolos', 'Tidak Lolos'].map((opt) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Obx(() => ChoiceChip(
                          label: Text(opt),
                          selected: controller.overallResult.value == opt,
                          selectedColor: opt == 'Lolos'
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          onSelected: (_) =>
                              controller.overallResult.value = opt,
                        )),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),
              Obx(() => ElevatedButton.icon(
                    onPressed: controller.isSaving.value
                        ? null
                        : () async {
                            if (controller.overallResult.value.isEmpty) {
                              Get.snackbar('Perhatian',
                                  'Pilih hasil keseluruhan terlebih dahulu.',
                                  snackPosition: SnackPosition.BOTTOM);
                              return;
                            }
                            final ok = await controller.saveResults();
                            if (ok) Get.back();
                          },
                    icon: const Icon(Icons.save),
                    label: controller.isSaving.value
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text('Simpan Hasil'),
                  )),
            ],
          );
        }),
      ),
    );
  }
}
