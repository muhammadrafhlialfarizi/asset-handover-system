import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/employee_management_controller.dart';
import '../../../app/routes/app_routes.dart';

class EmployeeListView extends GetView<EmployeeManagementController> {
  const EmployeeListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Karyawan'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: controller.load),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.employeeCreate),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.employees.isEmpty) {
          return const Center(child: Text('Belum ada data karyawan.'));
        }
        return RefreshIndicator(
          onRefresh: controller.load,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: controller.employees.length,
            itemBuilder: (_, i) {
              final e = controller.employees[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF1A73E8).withOpacity(0.1),
                    child: Text(
                      (e['employee_name'] as String? ?? '?')[0].toUpperCase(),
                      style: const TextStyle(
                          color: Color(0xFF1A73E8), fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(e['employee_name'] ?? '-',
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: Text(
                      '${e['name']} · ${e['department'] ?? '-'} · ${e['position'] ?? '-'}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Status chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: e['status'] == 'Active'
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          e['status'] ?? '-',
                          style: TextStyle(
                              fontSize: 11,
                              color: e['status'] == 'Active'
                                  ? Colors.green
                                  : Colors.red),
                        ),
                      ),
                      const SizedBox(width: 4),
                      PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'edit') {
                            Get.toNamed(AppRoutes.employeeEdit, arguments: e);
                          } else if (v == 'delete') {
                            controller.confirmDelete(context, e);
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'edit', child: Text('Edit')),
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
