import 'package:get/get.dart';
import '../../features/device/controllers/device_management_controller.dart';

class DeviceBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<DeviceManagementController>(DeviceManagementController());
  }
}