import 'dart:convert';
import 'package:dio/dio.dart';
import '../network/api_client.dart';

class ApiService {
  final Dio _dio = ApiClient.instance;

  // ─── AUTH ───────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await _dio.post(
      '/api/method/login',
      data: 'usr=$username&pwd=$password',
      options: Options(contentType: 'application/x-www-form-urlencoded'),
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<String> getLoggedUser() async {
    final response =
        await _dio.get('/api/method/frappe.auth.get_logged_user');
    return response.data['message'] as String;
  }

  Future<void> logout() async {
    await _dio.get('/api/method/logout');
  }

  // ─── DEVICE ─────────────────────────────────────────────────────────────────

  Future<List<dynamic>> getDeviceList() async {
    final response = await _dio.get(
      '/api/method/asset_handover.api.device.get_device_list',
    );
    return response.data['message'] as List;
  }

  Future<Map<String, dynamic>> getDeviceDetail(String deviceName) async {
    final response = await _dio.get(
      '/api/method/asset_handover.api.device.get_device_detail',
      queryParameters: {'device_name': deviceName},
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  // ─── HANDOVER ────────────────────────────────────────────────────────────────

  Future<List<dynamic>> getHandoverList() async {
    final response = await _dio.get(
      '/api/method/asset_handover.api.handover.get_handover_list',
    );
    return response.data['message'] as List;
  }

  Future<Map<String, dynamic>> getHandoverDetail(String handoverName) async {
    final response = await _dio.get(
      '/api/method/asset_handover.api.handover.get_handover_detail',
      queryParameters: {'handover_name': handoverName},
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  Future<Map<String, dynamic>> createHandover({
    required String transactionType,
    required String employee,
    required String transactionDate,
    required List<Map<String, dynamic>> devices,
  }) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.handover.create_handover',
      data: {
        'transaction_type': transactionType,
        'employee': employee,
        'transaction_date': transactionDate,
        'devices': devices,
      },
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  Future<Map<String, dynamic>> submitHandover(String handoverName) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.handover.submit_handover',
      data: {'handover_name': handoverName},
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  // ─── INSPECTION ──────────────────────────────────────────────────────────────

  Future<List<dynamic>> getInspectionList({String? handoverName}) async {
    final response = await _dio.get(
      '/api/method/asset_handover.api.inspection.get_inspection_list',
      queryParameters:
          handoverName != null ? {'handover_name': handoverName} : null,
    );
    return response.data['message'] as List;
  }

  Future<Map<String, dynamic>> getInspectionDetail(
      String inspectionName) async {
    final response = await _dio.get(
      '/api/method/asset_handover.api.inspection.get_inspection_detail',
      queryParameters: {'inspection_name': inspectionName},
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  Future<Map<String, dynamic>> createInspection({
    required String handoverForm,
    required String device,
    required String inspectionDate,
    required String inspector,
  }) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.inspection.create_inspection',
      data: {
        'handover_form': handoverForm,
        'device': device,
        'inspection_date': inspectionDate,
        'inspector': inspector,
      },
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  Future<Map<String, dynamic>> saveInspectionResults({
    required String inspectionName,
    required String overallResult,
    required List<Map<String, dynamic>> results,
  }) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.inspection.save_inspection_results',
      data: {
        'inspection_name': inspectionName,
        'overall_result': overallResult,
        'results': jsonEncode(results),
      },
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  // ─── TOKEN (KARYAWAN) ────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> generateToken(String handoverName,
      {int expiresDays = 7}) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.token.generate_token',
      data: {'handover_name': handoverName, 'expires_days': expiresDays},
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  Future<Map<String, dynamic>> validateToken(String token) async {
    final response = await _dio.get(
      '/api/method/asset_handover.api.token.validate_token',
      queryParameters: {'token': token},
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  Future<Map<String, dynamic>> submitEmployeeForm({
    required String token,
    required String signatureImage,
  }) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.token.submit_employee_form',
      data: {'token': token, 'signature_image': signatureImage},
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  // ─── EMPLOYEE (LIST) ─────────────────────────────────────────────────────────

  Future<List<dynamic>> getEmployeeList() async {
    final response = await _dio.get(
      '/api/method/asset_handover.api.management.get_employee_list',
    );
    return response.data['message'] as List;
  }

  Future<Map<String, dynamic>> getEmployeeDetail(String employeeName) async {
    final response = await _dio.get(
      '/api/method/asset_handover.api.management.get_employee_detail',
      queryParameters: {'employee_name': employeeName},
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  // ─── DEVICE MANAGEMENT ───────────────────────────────────────────────────────

  Future<Map<String, dynamic>> createDevice({
    required String deviceName,
    required String category,
    String? deviceType,
    String? inventoryNo,
    int? quantity,
    String condition = 'Baik',
    String? purchaseDate,
  }) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.management.create_device',
      data: {
        'device_name': deviceName,
        'category': category,
        if (deviceType != null) 'device_type': deviceType,
        if (inventoryNo != null) 'inventory_no': inventoryNo,
        if (quantity != null) 'quantity': quantity,
        'condition': condition,
        if (purchaseDate != null) 'purchase_date': purchaseDate,
      },
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  Future<Map<String, dynamic>> updateDevice(
    String deviceName, {
    String? condition,
    String? status,
    String? deviceType,
    int? quantity,
  }) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.management.update_device',
      data: {
        'device_name': deviceName,
        if (condition != null) 'condition': condition,
        if (status != null) 'status': status,
        if (deviceType != null) 'device_type': deviceType,
        if (quantity != null) 'quantity': quantity,
      },
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  Future<Map<String, dynamic>> deleteDevice(String deviceName) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.management.delete_device',
      data: {'device_name': deviceName},
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  // ─── EMPLOYEE MANAGEMENT ─────────────────────────────────────────────────────

  Future<Map<String, dynamic>> createEmployee({
    required String employeeName,
    required String employeeId,
    String? department,
    String? position,
    String? email,
    String? phone,
    String status = 'Active',
  }) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.management.create_employee',
      data: {
        'employee_name': employeeName,
        'employee_id': employeeId,
        if (department != null) 'department': department,
        if (position != null) 'position': position,
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        'status': status,
      },
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  Future<Map<String, dynamic>> updateEmployee(
    String employeeName, {
    String? department,
    String? position,
    String? email,
    String? phone,
    String? status,
  }) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.management.update_employee',
      data: {
        'employee_name': employeeName,
        if (department != null) 'department': department,
        if (position != null) 'position': position,
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        if (status != null) 'status': status,
      },
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  Future<Map<String, dynamic>> deleteEmployee(String employeeName) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.management.delete_employee',
      data: {'employee_name': employeeName},
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  // ─── DEVICE TYPE MANAGEMENT ──────────────────────────────────────────────────

  Future<List<dynamic>> getDeviceTypeList() async {
    final response = await _dio.get(
      '/api/method/asset_handover.api.management.get_device_type_list',
    );
    return response.data['message'] as List;
  }

  Future<Map<String, dynamic>> getDeviceTypeDetail(String name) async {
    final response = await _dio.get(
      '/api/method/asset_handover.api.management.get_device_type_detail',
      queryParameters: {'device_type_name': name},
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  Future<Map<String, dynamic>> createDeviceType({
    required String deviceTypeName,
    String? description,
    List<Map<String, dynamic>>? inspectionPoints,
  }) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.management.create_device_type',
      data: {
        'device_type_name': deviceTypeName,
        if (description != null) 'description': description,
        if (inspectionPoints != null)
          'inspection_points': jsonEncode(inspectionPoints),
      },
    );
    return Map<String, dynamic>.from(response.data['message']);
  }

  Future<Map<String, dynamic>> updateDeviceType(
    String deviceTypeName, {
    String? description,
    List<Map<String, dynamic>>? inspectionPoints,
  }) async {
    final response = await _dio.post(
      '/api/method/asset_handover.api.management.update_device_type',
      data: {
        'device_type_name': deviceTypeName,
        if (description != null) 'description': description,
        if (inspectionPoints != null)
          'inspection_points': jsonEncode(inspectionPoints),
      },
    );
    return Map<String, dynamic>.from(response.data['message']);
  }
}
