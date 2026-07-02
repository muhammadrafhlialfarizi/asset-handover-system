import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../core/services/api_service.dart';
import '../../../app/routes/app_routes.dart';

class AuthController extends GetxController {
  final ApiService _api = Get.find<ApiService>();
  final GetStorage _storage = GetStorage();

  final RxBool isLoading = false.obs;
  final RxString loggedUser = ''.obs;

  /// true jika user adalah Administrator atau IT Manager
  /// IT Staff tidak punya akses ke fitur management
  final RxBool isManager = false.obs;

  @override
  void onInit() {
    super.onInit();
    _checkExistingSession();
  }

  Future<void> _checkExistingSession() async {
    final savedUser = _storage.read<String>('logged_user');
    if (savedUser != null && savedUser.isNotEmpty) {
      try {
        final user = await _api.getLoggedUser();
        if (user != 'Guest' && user.isNotEmpty) {
          loggedUser.value = user;
          isManager.value = _storage.read<bool>('is_manager') ?? false;
          Get.offAllNamed(AppRoutes.dashboard);
          return;
        }
      } catch (_) {
        _storage.remove('logged_user');
        _storage.remove('is_manager');
      }
    }
  }

  Future<void> login(String username, String password) async {
    isLoading.value = true;
    try {
      final result = await _api.login(username, password);
      if (result['message'] == 'Logged In') {
        // Tentukan role berdasarkan username
        // Administrator dan akun dengan 'manager' di namanya → isManager = true
        final lowerUser = username.toLowerCase();
        final managerAccess = lowerUser == 'administrator' ||
            lowerUser.contains('manager') ||
            lowerUser.contains('admin');

        _storage.write('logged_user', username);
        _storage.write('is_manager', managerAccess);
        loggedUser.value = username;
        isManager.value = managerAccess;

        Get.offAllNamed(AppRoutes.dashboard);
      } else {
        Get.snackbar('Login Gagal', 'Username atau password salah.',
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (_) {}
    _storage.remove('logged_user');
    _storage.remove('is_manager');
    loggedUser.value = '';
    isManager.value = false;
    Get.offAllNamed(AppRoutes.login);
  }
}
