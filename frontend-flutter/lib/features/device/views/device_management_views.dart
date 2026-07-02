import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/device_management_controller.dart';
import '../../../app/routes/app_routes.dart';

// ─────────────────────────────────────────────
// LIST VIEW
// ─────────────────────────────────────────────

class DeviceManagementListView extends GetView<DeviceManagementController> {
  const DeviceManagementListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Perangkat'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: controller.load),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.deviceCreate),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.devices.isEmpty) {
          return const Center(child: Text('Belum ada data perangkat.'));
        }
        return RefreshIndicator(
          onRefresh: controller.load,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: controller.devices.length,
            itemBuilder: (_, i) {
              final d = controller.devices[i];
              final color = controller.statusColor(d['status']);
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    d['category'] == 'Satuan'
                        ? Icons.devices
                        : Icons.inventory_2,
                    color: const Color(0xFF1A73E8),
                  ),
                  title: Text(d['device_name'] ?? d['name'],
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: Text(
                      '${d['category']} · ${d['inventory_no'] ?? '-'}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(d['status'] ?? '-',
                            style: TextStyle(
                                fontSize: 11,
                                color: color,
                                fontWeight: FontWeight.w500)),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'edit') {
                            Get.toNamed(AppRoutes.deviceEdit, arguments: d);
                          } else if (v == 'delete') {
                            controller.delete(context, d);
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                              value: 'edit', child: Text('Edit')),
                          const PopupMenuItem(
                              value: 'delete',
                              child: Text('Hapus',
                                  style: TextStyle(color: Colors.red))),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────
// CREATE / EDIT VIEW
// ─────────────────────────────────────────────

class DeviceFormView extends GetView<DeviceManagementController> {
  const DeviceFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final existing = Get.arguments as Map<String, dynamic>?;
    final isEdit = existing != null;

    final nameCtrl =
        TextEditingController(text: existing?['device_name'] ?? '');
    final invCtrl =
        TextEditingController(text: existing?['inventory_no'] ?? '');
    final qtyCtrl = TextEditingController(
        text: existing?['quantity']?.toString() ?? '');

    final category = RxString((existing?['category'] ?? 'Satuan').toString());
    final condition = RxString((existing?['condition'] ?? 'Baik').toString());
    final status = RxString((existing?['status'] ?? 'Tersedia').toString());
    final deviceType = RxString((existing?['device_type'] ?? '').toString());

    return Scaffold(
      appBar: AppBar(
          title: Text(isEdit ? 'Edit Perangkat' : 'Tambah Perangkat')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Nama Perangkat *'),
            TextField(controller: nameCtrl, decoration: _dec()),
            const SizedBox(height: 14),

            _label('Kategori *'),
            Obx(() => DropdownButtonFormField<String>(
                  value: category.value,
                  decoration: _dec(),
                  items: ['Satuan', 'Gabungan']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: isEdit ? null : (v) => category.value = v!,
                )),
            const SizedBox(height: 14),

            // Jenis Perangkat
            _label('Jenis Perangkat'),
            Obx(() {
              final types = controller.deviceTypes;
              if (types.isEmpty) {
                return TextField(
                  decoration: _dec(hint: 'Jenis perangkat (opsional)'),
                  onChanged: (v) => deviceType.value = v,
                );
              }
              return DropdownButtonFormField<String>(
                value: deviceType.value.isEmpty ? null : deviceType.value,
                decoration: _dec(hint: 'Pilih jenis perangkat'),
                items: types
                    .map((t) => DropdownMenuItem(
                        value: t['name'] as String,
                        child: Text(t['device_type_name'] ?? t['name'])))
                    .toList(),
                onChanged: (v) => deviceType.value = v ?? '',
              );
            }),
            const SizedBox(height: 14),

            // Nomor inventaris (hanya untuk Satuan)
            Obx(() => category.value == 'Satuan'
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Nomor Inventaris *'),
                      TextField(
                          controller: invCtrl,
                          enabled: !isEdit,
                          decoration: _dec(
                              hint: isEdit ? 'Tidak bisa diubah' : null)),
                      const SizedBox(height: 14),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Jumlah Stok *'),
                      TextField(
                          controller: qtyCtrl,
                          keyboardType: TextInputType.number,
                          decoration: _dec()),
                      const SizedBox(height: 14),
                    ],
                  )),

            _label('Kondisi'),
            Obx(() => DropdownButtonFormField<String>(
                  value: condition.value,
                  decoration: _dec(),
                  items: ['Baik', 'Rusak Ringan', 'Rusak Berat']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => condition.value = v!,
                )),

            if (isEdit) ...[
              const SizedBox(height: 14),
              _label('Status'),
              Obx(() => DropdownButtonFormField<String>(
                    value: status.value,
                    decoration: _dec(),
                    items: [
                      'Tersedia',
                      'Dipegang Karyawan',
                      'Dalam Perbaikan',
                      'Nonaktif'
                    ]
                        .map((s) =>
                            DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => status.value = v!,
                  )),
            ],

            const SizedBox(height: 32),
            Obx(() => ElevatedButton(
                  onPressed: controller.isSaving.value
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty) {
                            Get.snackbar('Perhatian',
                                'Nama perangkat wajib diisi.',
                                snackPosition: SnackPosition.BOTTOM);
                            return;
                          }
                          if (category.value == 'Satuan' &&
                              !isEdit &&
                              invCtrl.text.trim().isEmpty) {
                            Get.snackbar('Perhatian',
                                'Nomor Inventaris wajib diisi untuk Perangkat Satuan.',
                                snackPosition: SnackPosition.BOTTOM);
                            return;
                          }

                          bool ok;
                          if (isEdit) {
                            ok = await controller.updateDevice(
                              existing!['name'],
                              condition: condition.value,
                              status: status.value,
                              deviceType: deviceType.value.isEmpty
                                  ? null
                                  : deviceType.value,
                              quantity: category.value == 'Gabungan' &&
                                      qtyCtrl.text.isNotEmpty
                                  ? int.tryParse(qtyCtrl.text)
                                  : null,
                            );
                          } else {
                            ok = await controller.create(
                              deviceName: nameCtrl.text.trim(),
                              category: category.value,
                              deviceType: deviceType.value.isEmpty
                                  ? null
                                  : deviceType.value,
                              inventoryNo: category.value == 'Satuan'
                                  ? invCtrl.text.trim()
                                  : null,
                              quantity: category.value == 'Gabungan'
                                  ? int.tryParse(qtyCtrl.text)
                                  : null,
                              condition: condition.value,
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
                          : 'Tambah Perangkat'),
                )),
          ],
        ),
      ),
    );
  }
}

Widget _label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child:
          Text(text, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
    );

InputDecoration _dec({String? hint}) => InputDecoration(
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
