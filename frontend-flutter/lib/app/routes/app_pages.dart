import 'package:get/get.dart';

// Views
import '../../features/auth/views/login_view.dart';
import '../../features/dashboard/views/dashboard_view.dart';
import '../../features/device/views/device_management_views.dart';
import '../../features/device/views/device_type_views.dart';
import '../../features/handover/views/handover_list_view.dart';
import '../../features/handover/views/handover_create_view.dart';
import '../../features/handover/views/handover_detail_view.dart';
import '../../features/inspection/views/inspection_form_view.dart';
import '../../features/employee/views/employee_form_view.dart';
import '../../features/employee/views/employee_list_management_view.dart';
import '../../features/employee/views/employee_form_management_view.dart';

// Bindings
import '../bindings/auth_binding.dart';
import '../bindings/device_binding.dart';
import '../bindings/device_management_binding.dart';
import '../bindings/handover_binding.dart';
import '../bindings/inspection_binding.dart';
import '../bindings/employee_binding.dart';
import '../bindings/employee_management_binding.dart';

import 'app_routes.dart';

class AppPages {
  static const initial = AppRoutes.login;

  static final routes = [
    // Auth
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardView(),
    ),

    // Device — IT Staff (read only) pakai DeviceListView biasa
    GetPage(
      name: AppRoutes.deviceList,
      page: () => const DeviceManagementListView(),
      binding: DeviceManagementBinding(),
    ),
    GetPage(
      name: AppRoutes.deviceCreate,
      page: () => const DeviceFormView(),
      binding: DeviceManagementBinding(),
    ),
    GetPage(
      name: AppRoutes.deviceEdit,
      page: () => const DeviceFormView(),
      binding: DeviceManagementBinding(),
    ),

    // Handover
    GetPage(
      name: AppRoutes.handoverList,
      page: () => const HandoverListView(),
      binding: HandoverBinding(),
    ),
    GetPage(
      name: AppRoutes.handoverCreate,
      page: () => const HandoverCreateView(),
      binding: HandoverCreateBinding(),
    ),
    GetPage(
      name: AppRoutes.handoverDetail,
      page: () => const HandoverDetailView(),
      binding: HandoverBinding(),
    ),

    // Inspection
    GetPage(
      name: AppRoutes.inspectionForm,
      page: () => const InspectionFormView(),
      binding: InspectionBinding(),
    ),

    // Employee Management
    GetPage(
      name: AppRoutes.employeeList,
      page: () => const EmployeeListView(),
      binding: EmployeeManagementBinding(),
    ),
    GetPage(
      name: AppRoutes.employeeCreate,
      page: () => const EmployeeFormManagementView(),
      binding: EmployeeManagementBinding(),
    ),
    GetPage(
      name: AppRoutes.employeeEdit,
      page: () => const EmployeeFormManagementView(),
      binding: EmployeeManagementBinding(),
    ),

    // Device Type Management
    GetPage(
      name: AppRoutes.deviceTypeList,
      page: () => const DeviceTypeListView(),
      binding: DeviceTypeBinding(),
    ),
    GetPage(
      name: AppRoutes.deviceTypeCreate,
      page: () => const DeviceTypeFormView(),
      binding: DeviceTypeBinding(),
    ),
    GetPage(
      name: AppRoutes.deviceTypeEdit,
      page: () => const DeviceTypeFormView(),
      binding: DeviceTypeBinding(),
    ),

    // Karyawan one-time link
    GetPage(
      name: AppRoutes.employeeForm,
      page: () => const EmployeeFormView(),
      binding: EmployeeBinding(),
    ),
  ];
}
