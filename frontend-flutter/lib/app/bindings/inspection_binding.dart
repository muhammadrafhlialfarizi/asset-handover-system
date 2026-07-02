import 'package:get/get.dart';
import '../../features/inspection/controllers/inspection_controller.dart';

class InspectionBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<InspectionController>(InspectionController());
  }
}
