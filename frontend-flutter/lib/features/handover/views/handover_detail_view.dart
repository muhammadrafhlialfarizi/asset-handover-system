import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/handover_controller.dart';
import '../../../app/routes/app_routes.dart';

class HandoverDetailView extends GetView<HandoverController> {
  const HandoverDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final String handoverName = Get.arguments as String;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadHandoverDetail(handoverName);
    });

    return Scaffold(
      appBar: AppBar(title: Text(handoverName)),
      body: Obx(() {
        final h = controller.selectedHandover.value;
        if (h == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final isSubmitted = h['docstatus'] == 1;
        final isDraft = h['docstatus'] == 0;
        final devices =
            (h['devices'] as List?)?.cast<Map<String, dynamic>>() ?? [];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info utama
              _InfoCard(handover: h),
              const SizedBox(height: 16),

              // Daftar perangkat
              const Text('Daftar Perangkat',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 8),
              ...devices.map((d) => _DeviceRow(device: d)),
              const SizedBox(height: 20),

              // Tombol aksi
              if (isDraft) ...[
                // Buat Pengecekan — untuk setiap Satuan device
                OutlinedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.inspectionForm,
                      arguments: {'handover': h}),
                  icon: const Icon(Icons.checklist),
                  label: const Text('Buat Formulir Pengecekan'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                  ),
                ),
                const SizedBox(height: 10),

                // Generate token
                OutlinedButton.icon(
                  onPressed: () => _generateAndShowToken(context, handoverName),
                  icon: const Icon(Icons.link),
                  label: const Text('Generate Link Karyawan'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                  ),
                ),
                const SizedBox(height: 10),

                // Submit
                Obx(() => ElevatedButton.icon(
                      onPressed: controller.isSubmitting.value
                          ? null
                          : () => _confirmSubmit(context, handoverName),
                      icon: const Icon(Icons.check_circle),
                      label: controller.isSubmitting.value
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Text('Submit Formulir'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 44),
                      ),
                    )),
              ],

              if (isSubmitted)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 8),
                      Text('Formulir sudah di-submit',
                          style: TextStyle(color: Colors.green)),
                    ],
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _generateAndShowToken(
      BuildContext context, String handoverName) async {
    final token = await controller.generateToken(handoverName);
    if (!context.mounted) return;
    if (token == null) return;

    // Bangun token lengkap untuk karyawan
    final fullUrl = 'http://asset.localhost:5000/#/employee?token=$token';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Link untuk Karyawan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kirim link ini ke karyawan:', style: TextStyle(fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(fullUrl, style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: fullUrl));
              Get.back();
              Get.snackbar('Disalin', 'Link sudah disalin ke clipboard.',
                  snackPosition: SnackPosition.BOTTOM);
            },
            child: const Text('Salin Link'),
          ),
          TextButton(onPressed: Get.back, child: const Text('Tutup')),
        ],
      ),
    );
  }

  void _confirmSubmit(BuildContext context, String handoverName) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi Submit'),
        content: const Text(
            'Setelah di-submit, formulir tidak bisa diubah. Lanjutkan?'),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.submitHandover(handoverName);
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Map<String, dynamic> handover;
  const _InfoCard({required this.handover});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _Row('Jenis Transaksi', handover['transaction_type']),
            _Row('Karyawan', '${handover['employee_name'] ?? ''} (${handover['employee'] ?? ''})'),
            _Row('Tanggal', handover['transaction_date']?.toString()),
            _Row('Status', handover['status']),
            if (handover['signed_on'] != null)
              _Row('Ditandatangani', handover['signed_on'].toString()),
          ],
        ),
      ),
    );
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

class _DeviceRow extends StatelessWidget {
  final Map<String, dynamic> device;
  const _DeviceRow({required this.device});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.devices, size: 20, color: Color(0xFF1A73E8)),
        title: Text(device['device'] ?? '-',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        subtitle: Text('Kondisi: ${device['condition_before'] ?? '-'}',
            style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}
