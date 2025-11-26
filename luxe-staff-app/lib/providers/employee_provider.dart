// ============================================
// LUXE STAFF APP - Employee Providers
// ============================================
// Riverpod providers for employee management

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/employee.dart';
import '../models/role.dart';
import '../services/employee_service.dart';

/// Provider for all employees list
final employeesProvider = FutureProvider.autoDispose<List<Employee>>((
  ref,
) async {
  return await EmployeeService.getAllEmployees();
});

/// Provider for all roles
final rolesProvider = FutureProvider.autoDispose<List<Role>>((ref) async {
  return await EmployeeService.getAllRoles();
});

/// Provider for single employee by ID
final employeeByIdProvider = FutureProvider.autoDispose.family<Employee, int>((
  ref,
  id,
) async {
  return await EmployeeService.getEmployeeById(id);
});
