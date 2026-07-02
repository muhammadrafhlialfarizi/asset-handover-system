import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/handover_controller.dart';
import '../../../app/routes/app_routes.dart';

class HandoverListView extends GetView<HandoverController> {
  const HandoverListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Formulir Penyerahan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.loadHandovers,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          controller.resetForm();
          Get.toNamed(AppRoutes.handoverCreate);
        },
        icon: const Icon(Icons.add),
        label: const Text('Buat Baru'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.handovers.isEmpty) {
          return const Center(child: Text('Belum ada formulir penyerahan.'));
        }
        return RefreshIndicator(
          onRefresh: controller.loadHandovers,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: controller.handovers.length,
            itemBuilder: (_, i) {
              final h = controller.handovers[i];
              return _HandoverCard(
                handover: h,
                statusLabel: controller.statusLabel(h),
                statusColor: controller.statusColor(h['status'],
                    docstatus: h['docstatus']),
                onTap: () => Get.toNamed(AppRoutes.handoverDetail,
                    arguments: h['name']),
              );
            },
          ),
        );
      }),
    );
  }
}

class _HandoverCard extends StatelessWidget {
  final Map<String, dynamic> handover;
  final String statusLabel;
  final Color statusColor;
  final VoidCallback onTap;

  const _HandoverCard({
    required this.handover,
    required this.statusLabel,
    required this.statusColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          handover['transaction_type'] == 'Penyerahan'
              ? Icons.arrow_forward_ios
              : Icons.arrow_back_ios,
          color: const Color(0xFF1A73E8),
        ),
        title: Text(handover['name'] ?? '-',
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
        subtitle: Text(
            '${handover['transaction_type'] ?? ''} · ${handover['employee'] ?? ''}\n${handover['transaction_date'] ?? ''}'),
        isThreeLine: true,
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(statusLabel,
              style: TextStyle(
                  fontSize: 11,
                  color: statusColor,
                  fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }
}
