import 'package:get/get.dart';
import '../../features/handover/controllers/handover_controller.dart';
import '../../features/device/controllers/device_management_controller.dart';

class HandoverBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<HandoverController>(HandoverController());
  }
}

class HandoverCreateBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<HandoverController>(HandoverController());
    Get.put<DeviceManagementController>(DeviceManagementController());
  }
}