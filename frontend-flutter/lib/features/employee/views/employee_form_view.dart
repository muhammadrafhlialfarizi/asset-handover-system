import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:signature/signature.dart';
import '../controllers/employee_controller.dart';

class EmployeeFormView extends GetView<EmployeeController> {
  const EmployeeFormView({super.key});

  @override
  Widget build(BuildContext context) {
    // Baca token dari GetX route parameters
    // Ini bekerja untuk URL: asset.localhost:5000/#/employee?token=xxx
    final token = Get.parameters['token'] ?? '';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (token.isNotEmpty) {
        controller.loadFromToken(token);
      } else {
        controller.errorMessage.value =
            'Token tidak ditemukan di URL. Pastikan link yang kamu buka sudah benar.';
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Formulir Serah Terima Perangkat')),
      body: Obx(() {
        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(controller.errorMessage.value,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15)),
                ],
              ),
            ),
          );
        }

        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.isSubmitted.value) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, size: 80, color: Colors.green),
                  SizedBox(height: 16),
                  Text('Formulir berhasil ditandatangani!',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text(
                      'Terima kasih. Link ini sudah tidak berlaku lagi.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          );
        }

        final data = controller.handoverData.value;
        if (data == null) return const SizedBox.shrink();

        return _FormContent(data: data, controller: controller);
      }),
    );
  }
}

class _FormContent extends StatelessWidget {
  final Map<String, dynamic> data;
  final EmployeeController controller;

  const _FormContent({required this.data, required this.controller});

  @override
  Widget build(BuildContext context) {
    final signatureCtrl = SignatureController(
      penStrokeWidth: 2,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );

    final devices =
        (data['devices'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info karyawan
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Row('Nama', data['employee_name']),
                  _Row('ID Karyawan', data['employee_id']),
                  _Row('Jenis Transaksi', data['transaction_type']),
                  _Row('Tanggal', data['transaction_date']?.toString()),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          const Text('Daftar Perangkat',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 8),
          ...devices.map((d) => Card(
                margin: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.devices,
                      size: 20, color: Color(0xFF1A73E8)),
                  title: Text(d['device_name'] ?? d['device'],
                      style: const TextStyle(fontSize: 13)),
                  subtitle: Text(
                      'No. Inventaris: ${d['inventory_no'] ?? '-'}\nKondisi: ${d['condition_before'] ?? '-'}',
                      style: const TextStyle(fontSize: 12)),
                  isThreeLine: true,
                ),
              )),

          const SizedBox(height: 24),
          const Text('Tanda Tangan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 4),
          const Text(
              'Tanda tangani di dalam kotak di bawah untuk menyetujui formulir ini.',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Signature(
                controller: signatureCtrl,
                height: 180,
                backgroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: signatureCtrl.clear,
            icon: const Icon(Icons.clear, size: 16),
            label: const Text('Hapus Tanda Tangan'),
          ),
          const SizedBox(height: 24),

          Obx(() => ElevatedButton.icon(
                onPressed: controller.isSubmitting.value
                    ? null
                    : () => _submit(context, signatureCtrl),
                icon: const Icon(Icons.send),
                label: controller.isSubmitting.value
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Kirim & Tandatangani Formulir'),
              )),
        ],
      ),
    );
  }

  Future<void> _submit(
      BuildContext context, SignatureController signatureCtrl) async {
    if (signatureCtrl.isEmpty) {
      Get.snackbar('Perhatian', 'Tanda tangan tidak boleh kosong.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final image = await signatureCtrl.toImage();
    if (image == null) return;
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) return;
    final base64Str =
        'data:image/png;base64,${base64Encode(bytes.buffer.asUint8List())}';

    await controller.submitSignature(base64Str);
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String? value;
  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
              width: 130,
              child: Text(label,
                  style: const TextStyle(color: Colors.grey, fontSize: 13))),
          Expanded(
              child: Text(value ?? '-',
                  style: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 13))),
        ],
      ),
    );
  }
}
