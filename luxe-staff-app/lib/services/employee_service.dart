// ============================================
// LUXE STAFF APP - Employee Service
// ============================================
// Service for managing employee operations

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/employee.dart';
import '../models/role.dart';
import '../utils/app_constants.dart';

class EmployeeService {
  static const String _baseUrl = AppConstants.apiBaseUrl;

  /// Get all employees (filter out customers)
  static Future<List<Employee>> getAllEmployees() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/users'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final List<dynamic> result = data['result'] as List<dynamic>;

        // Filter out customers (role-customer)
        final employees = result
            .map((json) => Employee.fromJson(json as Map<String, dynamic>))
            .where((emp) => emp.roleCode != 'role-customer')
            .toList();

        return employees;
      } else {
        throw Exception('Failed to load employees: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching employees: $e');
    }
  }

  /// Get employee by ID
  static Future<Employee> getEmployeeById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/users/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return Employee.fromJson(data['result'] as Map<String, dynamic>);
      } else if (response.statusCode == 404) {
        throw Exception('Employee not found');
      } else {
        throw Exception('Failed to load employee: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching employee: $e');
    }
  }

  /// Create new employee
  static Future<Employee> createEmployee(CreateEmployeeDto dto) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/users'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return Employee.fromJson(data['result'] as Map<String, dynamic>);
      } else if (response.statusCode == 400) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        throw Exception(data['message'] ?? 'Validation failed');
      } else if (response.statusCode == 404) {
        throw Exception('Hotel or Role not found');
      } else {
        throw Exception('Failed to create employee: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating employee: $e');
    }
  }

  /// Update employee
  static Future<Employee> updateEmployee(int id, UpdateEmployeeDto dto) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/users/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(dto.toJson()),
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        return Employee.fromJson(data['result'] as Map<String, dynamic>);
      } else if (response.statusCode == 400) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        throw Exception(data['message'] ?? 'Validation failed');
      } else if (response.statusCode == 404) {
        throw Exception('Employee, Hotel or Role not found');
      } else {
        throw Exception('Failed to update employee: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating employee: $e');
    }
  }

  /// Delete employee (soft delete - set isActive = false)
  static Future<void> deleteEmployee(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/users/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return;
      } else if (response.statusCode == 404) {
        throw Exception('Employee not found');
      } else {
        throw Exception('Failed to delete employee: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting employee: $e');
    }
  }

  /// Get all roles
  static Future<List<Role>> getAllRoles() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/roles'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        final List<dynamic> result = data['result'] as List<dynamic>;

        // Filter out customer role
        final roles = result
            .map((json) => Role.fromJson(json as Map<String, dynamic>))
            .where((role) => role.isStaffRole)
            .toList();

        return roles;
      } else {
        throw Exception('Failed to load roles: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching roles: $e');
    }
  }

  /// Reset employee password (admin only)
  static Future<void> resetPassword(int employeeId, String newPassword) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/users/$employeeId/password/reset'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'newPassword': newPassword}),
      );

      if (response.statusCode == 200) {
        return;
      } else if (response.statusCode == 404) {
        throw Exception('Employee not found');
      } else {
        final data = json.decode(utf8.decode(response.bodyBytes));
        throw Exception(data['message'] ?? 'Failed to reset password');
      }
    } catch (e) {
      throw Exception('Error resetting password: $e');
    }
  }
}
