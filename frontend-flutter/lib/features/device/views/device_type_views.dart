import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/device_type_controller.dart';
import '../../../app/routes/app_routes.dart';

// ─────────────────────────────────────────────
// LIST
// ─────────────────────────────────────────────

class DeviceTypeListView extends GetView<DeviceTypeController> {
  const DeviceTypeListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jenis Perangkat'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: controller.load),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.deviceTypeCreate),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.deviceTypes.isEmpty) {
          return const Center(child: Text('Belum ada jenis perangkat.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
          itemCount: controller.deviceTypes.length,
          itemBuilder: (_, i) {
            final dt = controller.deviceTypes[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.category,
                    color: Color(0xFF1A73E8)),
                title: Text(dt['device_type_name'] ?? dt['name'],
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                subtitle: Text(dt['description'] ?? '-',
                    style: const TextStyle(fontSize: 12)),
                trailing: IconButton(
                  icon: const Icon(Icons.edit_outlined,
                      color: Color(0xFF1A73E8)),
                  onPressed: () =>
                      Get.toNamed(AppRoutes.deviceTypeEdit, arguments: dt),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────
// CREATE / EDIT FORM
// ─────────────────────────────────────────────

class DeviceTypeFormView extends GetView<DeviceTypeController> {
  const DeviceTypeFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final existing = Get.arguments as Map<String, dynamic>?;
    final isEdit = existing != null;

    final nameCtrl =
        TextEditingController(text: existing?['device_type_name'] ?? '');
    final descCtrl =
        TextEditingController(text: existing?['description'] ?? '');

    // Poin inspeksi — dikelola sebagai RxList agar reaktif
    final RxList<Map<String, dynamic>> points = <Map<String, dynamic>>[].obs;

    // Kalau edit, load detail dulu untuk dapat inspection_points
    if (isEdit) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final detail = await controller.getDetail(existing!['name']);
        if (detail != null) {
          final raw =
              (detail['inspection_points'] as List?)
                  ?.cast<Map<String, dynamic>>() ??
              [];
          points.value = raw
              .map((p) => {
                    'point_name': p['point_name'] ?? '',
                    'is_mandatory': p['is_mandatory'] == 1 || p['is_mandatory'] == true,
                  })
              .toList();
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Jenis Perangkat' : 'Tambah Jenis Perangkat'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Nama Jenis Perangkat *',
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
            const SizedBox(height: 5),
            TextField(
              controller: nameCtrl,
              enabled: !isEdit,
              decoration: _dec(hint: isEdit ? 'Tidak bisa diubah' : null),
            ),
            const SizedBox(height: 14),

            const Text('Deskripsi',
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
            const SizedBox(height: 5),
            TextField(controller: descCtrl, decoration: _dec()),
            const SizedBox(height: 20),

            // Poin Inspeksi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Poin Inspeksi',
                    style: TextStyle(
                        fontWeight: FontWeight.w500, fontSize: 13)),
                TextButton.icon(
                  onPressed: () => points.add(
                      {'point_name': '', 'is_mandatory': false}),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Tambah Poin'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Obx(() => points.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text('Belum ada poin inspeksi.',
                          style: TextStyle(color: Colors.grey)),
                    ),
                  )
                : Column(
                    children: points.asMap().entries.map((entry) {
                      final i = entry.key;
                      final p = entry.value;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          child: Row(
                            children: [
                              // Nama poin
                              Expanded(
                                child: TextFormField(
                                  initialValue: p['point_name'],
                                  decoration: const InputDecoration(
                                    hintText: 'Nama poin inspeksi',
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                  onChanged: (v) {
                                    points[i] = {...p, 'point_name': v};
                                  },
                                ),
                              ),
                              // Wajib toggle
                              Row(
                                children: [
                                  const Text('Wajib',
                                      style: TextStyle(fontSize: 12)),
                                  Obx(() => Switch(
                                        value: points[i]['is_mandatory']
                                            as bool,
                                        onChanged: (v) {
                                          points[i] = {
                                            ...points[i],
                                            'is_mandatory': v
                                          };
                                        },
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      )),
                                ],
                              ),
                              // Hapus baris
                              IconButton(
                                icon: const Icon(Icons.remove_circle,
                                    color: Colors.red, size: 18),
                                onPressed: () => points.removeAt(i),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  )),

            const SizedBox(height: 32),
            Obx(() => ElevatedButton(
                  onPressed: controller.isSaving.value
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty) {
                            Get.snackbar('Perhatian',
                                'Nama jenis perangkat wajib diisi.',
                                snackPosition: SnackPosition.BOTTOM);
                            return;
                          }

                          // Validasi semua nama poin terisi
                          final hasEmpty = points
                              .any((p) => (p['point_name'] as String).isEmpty);
                          if (hasEmpty) {
                            Get.snackbar('Perhatian',
                                'Semua nama poin inspeksi harus diisi.',
                                snackPosition: SnackPosition.BOTTOM);
                            return;
                          }

                          final pointsPayload = points
                              .map((p) => {
                                    'point_name': p['point_name'],
                                    'is_mandatory':
                                        p['is_mandatory'] == true ? 1 : 0,
                                  })
                              .toList();

                          bool ok;
                          if (isEdit) {
                            ok = await controller.updateDeviceType(
                              existing!['name'],
                              description: descCtrl.text.trim().isEmpty
                                  ? null
                                  : descCtrl.text.trim(),
                              points: pointsPayload,
                            );
                          } else {
                            ok = await controller.create(
                              name: nameCtrl.text.trim(),
                              description: descCtrl.text.trim().isEmpty
                                  ? null
                                  : descCtrl.text.trim(),
                              points: pointsPayload,
                            );
                          }
                          if (ok) Get.back();
                        },
                  child: controller.isSaving.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Text(isEdit
                          ? 'Simpan Perubahan'
                          : 'Tambah Jenis Perangkat'),
                )),
          ],
        ),
      ),
    );
  }
}

InputDecoration _dec({String? hint}) => InputDecoration(
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
