import 'package:get/get.dart';
import '../../features/employee/controllers/employee_controller.dart';

class EmployeeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<EmployeeController>(EmployeeController());
  }
}
