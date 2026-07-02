import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/employee_management_controller.dart';

/// Dipakai untuk Create (arguments == null) maupun Edit (arguments == Map)
class EmployeeFormManagementView
    extends GetView<EmployeeManagementController> {
  const EmployeeFormManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    final existing = Get.arguments as Map<String, dynamic>?;
    final isEdit = existing != null;

    final nameCtrl =
        TextEditingController(text: existing?['employee_name'] ?? '');
    final idCtrl =
        TextEditingController(text: existing?['name'] ?? '');
    final deptCtrl =
        TextEditingController(text: existing?['department'] ?? '');
    final posCtrl =
        TextEditingController(text: existing?['position'] ?? '');
    final emailCtrl =
        TextEditingController(text: existing?['email'] ?? '');
    final phoneCtrl =
        TextEditingController(text: existing?['phone'] ?? '');
    final statusObs = RxString((existing?['status'] ?? 'Active').toString());
    

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Karyawan' : 'Tambah Karyawan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Field('Nama Karyawan *', nameCtrl, enabled: true),
            _Field('ID Karyawan *', idCtrl, enabled: !isEdit,
                hint: isEdit ? 'Tidak bisa diubah' : 'Contoh: EMP-003'),
            _Field('Departemen', deptCtrl),
            _Field('Jabatan', posCtrl),
            _Field('Email', emailCtrl, keyboard: TextInputType.emailAddress),
            _Field('Nomor HP', phoneCtrl, keyboard: TextInputType.phone),

            if (isEdit) ...[
              const SizedBox(height: 8),
              const Text('Status',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),
              Obx(() => DropdownButtonFormField<String>(
                    value: statusObs.value,
                    decoration: _dec(),
                    items: ['Active', 'Mutasi', 'Resign']
                        .map((s) =>
                            DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => statusObs.value = v ?? 'Active',
                  )),
            ],

            const SizedBox(height: 32),
            Obx(() => ElevatedButton(
                  onPressed: controller.isSaving.value
                      ? null
                      : () async {
                          if (nameCtrl.text.trim().isEmpty ||
                              idCtrl.text.trim().isEmpty) {
                            Get.snackbar('Perhatian',
                                'Nama dan ID Karyawan wajib diisi.',
                                snackPosition: SnackPosition.BOTTOM);
                            return;
                          }
                          bool ok;
                          if (isEdit) {
                            ok = await controller.updateEmployee(
                              existing!['name'],
                              dept: deptCtrl.text.trim().isEmpty
                                  ? null
                                  : deptCtrl.text.trim(),
                              position: posCtrl.text.trim().isEmpty
                                  ? null
                                  : posCtrl.text.trim(),
                              email: emailCtrl.text.trim().isEmpty
                                  ? null
                                  : emailCtrl.text.trim(),
                              phone: phoneCtrl.text.trim().isEmpty
                                  ? null
                                  : phoneCtrl.text.trim(),
                              status: statusObs.value,
                            );
                          } else {
                            ok = await controller.create(
                              name: nameCtrl.text.trim(),
                              id: idCtrl.text.trim(),
                              dept: deptCtrl.text.trim().isEmpty
                                  ? null
                                  : deptCtrl.text.trim(),
                              position: posCtrl.text.trim().isEmpty
                                  ? null
                                  : posCtrl.text.trim(),
                              email: emailCtrl.text.trim().isEmpty
                                  ? null
                                  : emailCtrl.text.trim(),
                              phone: phoneCtrl.text.trim().isEmpty
                                  ? null
                                  : phoneCtrl.text.trim(),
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
                      : Text(isEdit ? 'Simpan Perubahan' : 'Tambah Karyawan'),
                )),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final bool enabled;
  final String? hint;
  final TextInputType keyboard;

  const _Field(this.label, this.ctrl,
      {this.enabled = true,
      this.hint,
      this.keyboard = TextInputType.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w500, fontSize: 13)),
          const SizedBox(height: 5),
          TextField(
            controller: ctrl,
            enabled: enabled,
            keyboardType: keyboard,
            decoration: _dec(hint: hint),
          ),
        ],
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
