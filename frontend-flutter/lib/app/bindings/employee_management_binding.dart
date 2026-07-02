import 'package:get/get.dart';
import '../../features/employee/controllers/employee_management_controller.dart';

class EmployeeManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<EmployeeManagementController>(EmployeeManagementController());
  }
}
