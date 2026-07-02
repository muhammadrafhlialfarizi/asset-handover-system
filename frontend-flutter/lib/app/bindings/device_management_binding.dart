import 'package:get/get.dart';
import '../../features/device/controllers/device_management_controller.dart';
import '../../features/device/controllers/device_type_controller.dart';

class DeviceManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<DeviceManagementController>(DeviceManagementController());
  }
}

class DeviceTypeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<DeviceTypeController>(DeviceTypeController());
  }
}
