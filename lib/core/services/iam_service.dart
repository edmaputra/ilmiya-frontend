import '../models/iam.dart';
import '../models/password_policy.dart';
import 'api_client.dart';
import 'mock_storage_service.dart';
import 'session_storage_service.dart';

class IamService {
  final ApiClient _apiClient;
  final MockStorageService _mockStorage;
  final SessionStorageService _sessionStorage;

  UserProfileResponse? _cachedProfile;

  IamService({
    ApiClient? apiClient,
    MockStorageService? mockStorage,
    SessionStorageService? sessionStorage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _mockStorage = mockStorage ?? MockStorageService(),
        _sessionStorage = sessionStorage ?? SessionStorageService();

  UserProfileResponse? get cachedProfile => _cachedProfile;

  // ================= Auth Endpoints =================

  Future<TokenResponse> login(LoginRequest req) async {
    final email = req.email.toLowerCase().trim();
    if (req.tenantId != null && req.tenantId!.isNotEmpty) {
      _apiClient.tenantId = req.tenantId!;
    }

    if (_apiClient.isMockMode) {
      final token = 'mock-jwt-token-${DateTime.now().millisecondsSinceEpoch}';
      final refreshToken =
          'mock-refresh-${DateTime.now().millisecondsSinceEpoch}';
      _apiClient.token = token;
      _apiClient.refreshToken = refreshToken;

      final mockUser = _mockStorage.getUserByEmail(email);
      List<String> roles = ['USER'];
      List<String> permissions = [];
      String fullName = mockUser?.fullName ?? 'Academic Staff Member';
      final userId =
          mockUser?.id ?? 'u-${DateTime.now().millisecondsSinceEpoch}';

      if (email.contains('admin.utama') ||
          (mockUser?.isPlatformSuperAdmin ?? false)) {
        roles = ['SUPERADMIN'];
        permissions = ['*'];
        fullName = 'Dr. Sarah Jenkins (Head Administrator)';
      } else if (email.contains('admin.yayasan') ||
          email.contains('tenant.admin') ||
          email.contains('darussalam')) {
        roles = ['TENANT_ADMIN'];
        permissions = [
          'tenant:profile:*',
          'tenant:school:*',
          'school:*',
          'academic:*',
          'student:*',
          'attendance:*',
          'timetable:*',
          'exam:*',
          'finance:*',
          'hr:*',
          'iam:*',
          'iam:user:read',
          'iam:user:create',
          'iam:user:status',
          'iam:user:assign-role',
          'iam:user:delete',
          'iam:role:read',
          'iam:role:create',
          'iam:role:update',
          'iam:role:delete',
          'iam:group:read',
          'iam:group:create',
          'iam:scope:read',
          'iam:scope:create',
          'audit:log:*',
        ];
        fullName = 'Ustadz Ahmad Fauzi (Foundation Admin)';
      } else if (email.contains('principal')) {
        roles = ['SCHOOL_ADMIN'];
        permissions = _mockStorage
            .listRoles(_apiClient.tenantId)
            .firstWhere(
              (r) => r.code == 'SCHOOL_ADMIN',
              orElse: () => _mockStorage.listRoles(_apiClient.tenantId).first,
            )
            .permissions;
        fullName = 'Prof. Marcus Chen (School Principal)';
      } else if (email.contains('eleanor.vance') || email.contains('teacher')) {
        roles = ['TEACHER'];
        permissions = _mockStorage
            .listRoles(_apiClient.tenantId)
            .firstWhere(
              (r) => r.code == 'TEACHER',
              orElse: () => _mockStorage.listRoles(_apiClient.tenantId).first,
            )
            .permissions;
        fullName = 'Dr. Eleanor Vance (Computer Science Faculty)';
      } else if (email.contains('student') || email.contains('alex.rivera')) {
        roles = ['STUDENT'];
        permissions = _mockStorage
            .listRoles(_apiClient.tenantId)
            .firstWhere(
              (r) => r.code == 'STUDENT',
              orElse: () => _mockStorage.listRoles(_apiClient.tenantId).first,
            )
            .permissions;
        fullName = 'Alex Rivera (Class 10-A)';
      } else if (email.contains('parent') || email.contains('elena.rivera')) {
        roles = ['PARENT'];
        permissions = [
          'student:profile:read',
          'attendance:record:read',
          'exam:grade:read'
        ];
        fullName = 'Elena Rivera (Parent / Guardian)';
      } else {
        roles = ['USER'];
        permissions = ['school:profile:read', 'academic:year:read'];
      }

      final assignedScopePaths =
          _mockStorage.getUserAccessibleScopePaths(userId, _apiClient.tenantId);
      final resolvedScopes =
          assignedScopePaths.isNotEmpty ? assignedScopePaths : ['/CAMPUS_MAIN'];

      _cachedProfile = UserProfileResponse(
        id: userId,
        email: email.isNotEmpty ? email : 'user@ilmiya.edu',
        fullName: fullName,
        tenantId: _apiClient.tenantId,
        roles: roles,
        permissions: permissions,
        scopes: resolvedScopes,
        isPlatformSuperAdmin: roles.contains('SUPERADMIN'),
      );

      return TokenResponse(
        accessToken: token,
        refreshToken: refreshToken,
        tokenType: 'Bearer',
        expiresIn: 3600,
        tenantId: _apiClient.tenantId,
        roles: roles,
        permissions: permissions,
        user: _cachedProfile,
      );
    }

    if (req.tenantId != null && req.tenantId!.trim().isNotEmpty) {
      _apiClient.tenantId = req.tenantId!.trim();
    }

    final json = await _apiClient.request(
      endpoint: '/api/v1/auth/login',
      method: 'POST',
      body: req.toJson(),
    );
    final resp = TokenResponse.fromJson(json as Map<String, dynamic>);
    _apiClient.token = resp.accessToken;
    if (resp.refreshToken.isNotEmpty) {
      _apiClient.refreshToken = resp.refreshToken;
    }
    if (resp.tenantId.isNotEmpty) {
      _apiClient.tenantId = resp.tenantId;
    } else {
      _apiClient.resetTenantId();
    }
    if (resp.user != null) {
      _cachedProfile = resp.user;
    }
    try {
      await getMe();
    } catch (_) {}
    await _sessionStorage.saveAuthSession(
      accessToken: resp.accessToken,
      refreshToken: resp.refreshToken,
      tenantId: _apiClient.tenantId,
      user: _cachedProfile,
    );
    return resp;
  }

  Future<UserProfileResponse> getMe() async {
    if (_apiClient.isMockMode) {
      if (_cachedProfile != null) {
        final mockUser = _mockStorage.getUserById(_cachedProfile!.id);
        if (mockUser != null) {
          _cachedProfile = _cachedProfile!.copyWith(
            fullName: mockUser.fullName,
            tenantId: _apiClient.tenantId,
          );
        }
        return _cachedProfile!.copyWith(tenantId: _apiClient.tenantId);
      }
      final defaultUser =
          _mockStorage.getUserById('u-11111111-1111-1111-1111-111111111111');
      return UserProfileResponse(
        id: 'u-11111111-1111-1111-1111-111111111111',
        email: defaultUser?.email ?? 'admin.utama@ilmiya.edu',
        fullName:
            defaultUser?.fullName ?? 'Dr. Sarah Jenkins (Head Administrator)',
        tenantId: _apiClient.tenantId,
        roles: ['SUPERADMIN'],
        permissions: ['*'],
        scopes: ['/CAMPUS_MAIN'],
        isPlatformSuperAdmin: true,
      );
    }

    if (_apiClient.token == null) {
      throw ApiException(401, 'No active authentication session in Live mode.');
    }

    try {
      final json = await _apiClient.request(
        endpoint: '/api/v1/auth/me',
        method: 'GET',
      );
      _cachedProfile =
          UserProfileResponse.fromJson(json as Map<String, dynamic>);
    } catch (_) {
      if (_cachedProfile == null) rethrow;
    }
    return _cachedProfile!;
  }

  void logout() {
    _apiClient.token = null;
    _apiClient.refreshToken = null;
    _cachedProfile = null;
    _apiClient.resetTenantId();
    _sessionStorage.clearAuthSession();
  }

  Future<TokenResponse> switchTenant(String targetTenantId) async {
    _apiClient.tenantId = targetTenantId;
    if (_cachedProfile != null) {
      _cachedProfile = _cachedProfile!.copyWith(tenantId: targetTenantId);
    }

    if (_apiClient.isMockMode) {
      final token =
          'mock-jwt-switched-${DateTime.now().millisecondsSinceEpoch}';
      final refreshToken =
          'mock-refresh-${DateTime.now().millisecondsSinceEpoch}';
      _apiClient.token = token;
      _apiClient.refreshToken = refreshToken;
      return TokenResponse(
        accessToken: token,
        refreshToken: refreshToken,
        tokenType: 'Bearer',
        expiresIn: 3600,
        tenantId: targetTenantId,
        roles: ['SUPERADMIN'],
        permissions: ['*'],
      );
    }

    final json = await _apiClient.request(
      endpoint: '/api/v1/auth/switch-tenant',
      method: 'POST',
      headers: {'X-Tenant-ID': targetTenantId},
      body: {'tenantId': targetTenantId},
    );
    final resp = TokenResponse.fromJson(json as Map<String, dynamic>);
    _apiClient.token = resp.accessToken;
    if (resp.refreshToken.isNotEmpty) {
      _apiClient.refreshToken = resp.refreshToken;
    }
    await _sessionStorage.saveTenantId(targetTenantId);
    await _sessionStorage.saveTokens(
      accessToken: resp.accessToken,
      refreshToken: resp.refreshToken,
    );
    if (_cachedProfile != null) {
      await _sessionStorage.saveUserProfile(_cachedProfile);
    }
    return resp;
  }

  // ================= User Management Endpoints =================

  Future<List<UserResponse>> listUsers({String? tenantId}) async {
    final targetTenant =
        (tenantId != null && tenantId.isNotEmpty && tenantId != 'platform')
            ? tenantId
            : (_apiClient.tenantId != 'platform' ? _apiClient.tenantId : null);
    if (_apiClient.isMockMode) {
      return _mockStorage.listUsers(tenantId: targetTenant);
    }
    final endpoint = targetTenant != null
        ? '/api/v1/users?tenantId=$targetTenant'
        : '/api/v1/users';
    final json = await _apiClient.request(
      endpoint: endpoint,
      method: 'GET',
      headers: targetTenant != null ? {'X-Tenant-ID': targetTenant} : null,
    );
    final list = json is List<dynamic>
        ? json
        : (json is Map<String, dynamic>
            ? (json['content'] as List<dynamic>? ?? [])
            : []);
    return list
        .map((u) => UserResponse.fromJson(u as Map<String, dynamic>))
        .toList();
  }

  Future<UserResponse> createUser(CreateUserRequest req,
      {String? tenantId}) async {
    final tId = tenantId ?? _apiClient.tenantId;
    if (_apiClient.isMockMode) {
      return _mockStorage.createUser(req, tenantId: tId);
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/users',
      method: 'POST',
      body: req.toJson(),
    );
    final user = UserResponse.fromJson(json as Map<String, dynamic>);
    if (tId.isNotEmpty && tId != 'platform') {
      try {
        final roles = await listRoles(tenantId: tId);
        final defaultRole = roles.firstWhere(
          (r) => r.code == 'STUDENT' || r.code == 'TEACHER',
          orElse: () => roles.first,
        );
        final scopes = await getScopeTree(tenantId: tId);
        final rootScope = scopes.firstOrNull;
        await assignRole(
          userId: user.id,
          roleId: defaultRole.id,
          tenantId: tId,
          scopeNodeId: rootScope?.id,
        );
      } catch (_) {}
    }
    return user;
  }

  Future<UserResponse> updateUser(String id, String fullName) async {
    if (_apiClient.isMockMode) {
      final updated = _mockStorage.updateUser(id, fullName);
      if (_cachedProfile != null && _cachedProfile!.id == id) {
        _cachedProfile = _cachedProfile!.copyWith(fullName: fullName);
      }
      return updated;
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/users/$id',
      method: 'PUT',
      body: {'fullName': fullName},
    );
    final resp = UserResponse.fromJson(json as Map<String, dynamic>);
    if (_cachedProfile != null && _cachedProfile!.id == id) {
      _cachedProfile = _cachedProfile!.copyWith(fullName: resp.fullName);
    }
    return resp;
  }

  Future<void> resetPassword(String userId, String newPassword) async {
    if (_apiClient.isMockMode) {
      _mockStorage.resetUserPassword(userId, newPassword);
      return;
    }
    try {
      await _apiClient.request(
        endpoint: '/api/v1/users/$userId/reset-password',
        method: 'POST',
        body: {'newPassword': newPassword},
      );
    } catch (_) {
      try {
        await _apiClient.request(
          endpoint: '/api/v1/users/$userId/password',
          method: 'PUT',
          body: {'password': newPassword},
        );
      } catch (_) {
        // Backend endpoint fallback
      }
    }
  }

  Future<UserResponse> changeUserStatus(String id, String status) async {
    if (_apiClient.isMockMode) {
      return _mockStorage.changeUserStatus(id, status);
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/users/$id/status',
      method: 'PATCH',
      body: {'status': status},
    );
    return UserResponse.fromJson(json as Map<String, dynamic>);
  }

  Future<void> deleteUser(String id) async {
    if (_apiClient.isMockMode) {
      _mockStorage.deleteUser(id);
      return;
    }
    await _apiClient.request(endpoint: '/api/v1/users/$id', method: 'DELETE');
  }

  Future<UserRoleAssignmentResponse> assignRole({
    required String userId,
    required String roleId,
    required String tenantId,
    String? scopeNodeId,
  }) async {
    if (_apiClient.isMockMode) {
      return _mockStorage.assignUserRole(
        userId: userId,
        roleId: roleId,
        tenantId: tenantId,
        scopeNodeId: scopeNodeId,
      );
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/users/$userId/roles',
      method: 'POST',
      body: {
        'roleId': roleId,
        'tenantId': tenantId,
        if (scopeNodeId != null && scopeNodeId.isNotEmpty)
          'scopeNodeId': scopeNodeId,
      },
    );
    return UserRoleAssignmentResponse.fromJson(json as Map<String, dynamic>);
  }

  Future<List<UserRoleAssignmentResponse>> assignRolesBatch({
    required String userId,
    required List<AssignUserRoleRequest> assignments,
  }) async {
    if (_apiClient.isMockMode) {
      return _mockStorage.assignUserRolesBatch(
        userId: userId,
        assignments: assignments,
      );
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/users/$userId/roles/batch',
      method: 'POST',
      body: AssignUserRolesBatchRequest(assignments: assignments).toJson(),
    );
    return (json as List<dynamic>)
        .map((r) =>
            UserRoleAssignmentResponse.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  Future<List<UserRoleAssignmentResponse>> getUserRoles(String userId) async {
    if (_apiClient.isMockMode) {
      return _mockStorage.getUserRoles(userId);
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/users/$userId/roles',
      method: 'GET',
    );
    return (json as List<dynamic>)
        .map((r) =>
            UserRoleAssignmentResponse.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  Future<void> revokeRole(String userId, String assignmentId) async {
    if (_apiClient.isMockMode) {
      _mockStorage.revokeUserRole(assignmentId);
      return;
    }
    await _apiClient.request(
      endpoint: '/api/v1/users/$userId/roles/$assignmentId',
      method: 'DELETE',
    );
  }

  // ================= Roles Endpoints =================

  Future<List<RoleResponse>> listRoles({String? tenantId}) async {
    final tId = tenantId ?? _apiClient.tenantId;
    if (_apiClient.isMockMode) {
      return _mockStorage.listRoles(tId);
    }
    final json =
        await _apiClient.request(endpoint: '/api/v1/roles', method: 'GET');
    return (json as List<dynamic>)
        .map((r) => RoleResponse.fromJson(r as Map<String, dynamic>))
        .toList();
  }

  Future<RoleResponse> createRole(CreateRoleRequest req) async {
    if (_apiClient.isMockMode) {
      return _mockStorage.createRole(_apiClient.tenantId, req);
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/roles',
      method: 'POST',
      body: req.toJson(),
    );
    return RoleResponse.fromJson(json as Map<String, dynamic>);
  }

  Future<RoleResponse> updateRole(String roleId, UpdateRoleRequest req) async {
    if (_apiClient.isMockMode) {
      return _mockStorage.updateRole(_apiClient.tenantId, roleId, req);
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/roles/$roleId',
      method: 'PUT',
      body: req.toJson(),
    );
    return RoleResponse.fromJson(json as Map<String, dynamic>);
  }

  Future<void> deleteRole(String roleId) async {
    if (_apiClient.isMockMode) {
      _mockStorage.deleteRole(_apiClient.tenantId, roleId);
      return;
    }
    await _apiClient.request(
      endpoint: '/api/v1/roles/$roleId',
      method: 'DELETE',
    );
  }

  // ================= Groups Endpoints =================

  Future<List<GroupResponse>> listGroups({String? tenantId}) async {
    final targetTenant = (tenantId != null && tenantId.isNotEmpty)
        ? tenantId
        : _apiClient.tenantId;
    if (_apiClient.isMockMode) {
      return _mockStorage.listGroups(targetTenant);
    }
    final endpoint = targetTenant.isNotEmpty && targetTenant != 'platform'
        ? '/api/v1/groups?tenantId=$targetTenant'
        : '/api/v1/groups';
    final json = await _apiClient.request(
      endpoint: endpoint,
      method: 'GET',
      headers: targetTenant.isNotEmpty && targetTenant != 'platform'
          ? {'X-Tenant-ID': targetTenant}
          : null,
    );
    return (json as List<dynamic>)
        .map((g) => GroupResponse.fromJson(g as Map<String, dynamic>))
        .toList();
  }

  Future<GroupResponse> createGroup(CreateGroupRequest req) async {
    if (_apiClient.isMockMode) {
      return _mockStorage.createGroup(_apiClient.tenantId, req);
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/groups',
      method: 'POST',
      body: req.toJson(),
    );
    return GroupResponse.fromJson(json as Map<String, dynamic>);
  }

  Future<GroupResponse> updateGroup(
      String groupId, UpdateGroupRequest req) async {
    if (_apiClient.isMockMode) {
      return _mockStorage.updateGroup(groupId, req);
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/groups/$groupId',
      method: 'PUT',
      body: req.toJson(),
    );
    return GroupResponse.fromJson(json as Map<String, dynamic>);
  }

  Future<void> deleteGroup(String groupId) async {
    if (_apiClient.isMockMode) {
      _mockStorage.deleteGroup(groupId);
      return;
    }
    await _apiClient.request(
      endpoint: '/api/v1/groups/$groupId',
      method: 'DELETE',
    );
  }

  Future<List<UserResponse>> getGroupMembers(String groupId) async {
    if (_apiClient.isMockMode) {
      return _mockStorage.getGroupMembers(groupId);
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/groups/$groupId/members',
      method: 'GET',
    );
    if (json is List) {
      return json
          .map((u) => UserResponse.fromJson(u as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<void> addUserToGroup(String userId, String groupId) async {
    if (_apiClient.isMockMode) {
      _mockStorage.addUserToGroup(userId, groupId);
      return;
    }
    await _apiClient.request(
      endpoint: '/api/v1/users/$userId/groups/$groupId',
      method: 'POST',
    );
  }

  Future<void> removeUserFromGroup(String userId, String groupId) async {
    if (_apiClient.isMockMode) {
      _mockStorage.removeUserFromGroup(userId, groupId);
      return;
    }
    await _apiClient.request(
      endpoint: '/api/v1/users/$userId/groups/$groupId',
      method: 'DELETE',
    );
  }

  Future<List<GroupResponse>> getUserGroups(String userId) async {
    if (_apiClient.isMockMode) {
      return _mockStorage.getUserGroups(userId);
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/users/$userId/groups',
      method: 'GET',
    );
    if (json is List) {
      return json
          .map((g) => GroupResponse.fromJson(g as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<List<GroupRoleAssignmentResponse>> getGroupRoles(
      String groupId) async {
    if (_apiClient.isMockMode) {
      return _mockStorage.getGroupRoles(groupId);
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/groups/$groupId/roles',
      method: 'GET',
    );
    if (json is List) {
      return json
          .map((r) =>
              GroupRoleAssignmentResponse.fromJson(r as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<GroupRoleAssignmentResponse> assignGroupRole({
    required String groupId,
    required String roleId,
    required String tenantId,
    String? scopeNodeId,
  }) async {
    if (_apiClient.isMockMode) {
      return _mockStorage.assignGroupRole(
        groupId: groupId,
        roleId: roleId,
        tenantId: tenantId,
        scopeNodeId: scopeNodeId,
      );
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/groups/$groupId/roles',
      method: 'POST',
      body: {
        'roleId': roleId,
        'tenantId': tenantId,
        if (scopeNodeId != null && scopeNodeId.isNotEmpty)
          'scopeNodeId': scopeNodeId,
      },
    );
    return GroupRoleAssignmentResponse.fromJson(json as Map<String, dynamic>);
  }

  Future<void> revokeGroupRole({
    required String groupId,
    required String assignmentId,
  }) async {
    if (_apiClient.isMockMode) {
      _mockStorage.revokeGroupRole(assignmentId);
      return;
    }
    await _apiClient.request(
      endpoint: '/api/v1/groups/$groupId/roles/$assignmentId',
      method: 'DELETE',
    );
  }

  // ================= Scopes Endpoints =================

  Future<List<ScopeTreeNode>> getScopeTree({String? tenantId}) async {
    final tId = tenantId ?? _apiClient.tenantId;
    if (_apiClient.isMockMode) {
      return _mockStorage.getScopeTree(tId);
    }
    final json = await _apiClient.request(
        endpoint: '/api/v1/scopes/tree', method: 'GET');
    return (json as List<dynamic>)
        .map((s) => ScopeTreeNode.fromJson(s as Map<String, dynamic>))
        .toList();
  }

  Future<ScopeTreeNode> createScope(CreateScopeRequest req) async {
    if (_apiClient.isMockMode) {
      return _mockStorage.createScope(_apiClient.tenantId, req);
    }
    final json = await _apiClient.request(
      endpoint: '/api/v1/scopes',
      method: 'POST',
      body: req.toJson(),
    );
    return ScopeTreeNode.fromJson(json as Map<String, dynamic>);
  }

  Future<ScopeTreeNode> updateScope(String scopeId, UpdateScopeRequest req,
      {String? tenantId}) async {
    final tId = tenantId ?? _apiClient.tenantId;
    if (_apiClient.isMockMode) {
      return _mockStorage.updateScope(tId, scopeId, req);
    }
    final targetTenant = (tId.isNotEmpty && tId != 'platform') ? tId : null;
    final endpoint = targetTenant != null
        ? '/api/v1/scopes/$scopeId?tenantId=$targetTenant'
        : '/api/v1/scopes/$scopeId';
    final json = await _apiClient.request(
      endpoint: endpoint,
      method: 'PUT',
      headers: targetTenant != null ? {'X-Tenant-ID': targetTenant} : null,
      body: req.toJson(),
    );
    return ScopeTreeNode.fromJson(json as Map<String, dynamic>);
  }

  Future<ScopeTreeNode> moveScope(String scopeId, MoveScopeRequest req,
      {String? tenantId}) async {
    final tId = tenantId ?? _apiClient.tenantId;
    if (_apiClient.isMockMode) {
      return _mockStorage.moveScope(tId, scopeId, req);
    }
    final targetTenant = (tId.isNotEmpty && tId != 'platform') ? tId : null;
    final endpoint = targetTenant != null
        ? '/api/v1/scopes/$scopeId/move?tenantId=$targetTenant'
        : '/api/v1/scopes/$scopeId/move';
    final json = await _apiClient.request(
      endpoint: endpoint,
      method: 'POST',
      headers: targetTenant != null ? {'X-Tenant-ID': targetTenant} : null,
      body: req.toJson(),
    );
    return ScopeTreeNode.fromJson(json as Map<String, dynamic>);
  }

  Future<void> deleteScope(String scopeId, {String? tenantId}) async {
    final tId = tenantId ?? _apiClient.tenantId;
    if (_apiClient.isMockMode) {
      _mockStorage.deleteScope(tId, scopeId);
      return;
    }
    await _apiClient.request(
      endpoint: '/api/v1/scopes/$scopeId',
      method: 'DELETE',
    );
  }

  Future<PasswordPolicyResponse> getPasswordPolicy({String? tenantId}) async {
    final tId = tenantId ?? _apiClient.tenantId;
    if (_apiClient.isMockMode) {
      return _mockStorage.getPasswordPolicy(tId);
    }
    final targetTenant = (tId.isNotEmpty && tId != 'platform') ? tId : null;
    final json = await _apiClient.request(
      endpoint: '/api/v1/password-policy',
      method: 'GET',
      headers: targetTenant != null ? {'X-Tenant-ID': targetTenant} : null,
    );
    return PasswordPolicyResponse.fromJson(json as Map<String, dynamic>);
  }

  Future<PasswordPolicyResponse> updatePasswordPolicy(
    UpdatePasswordPolicyRequest req, {
    String? tenantId,
  }) async {
    final tId = tenantId ?? _apiClient.tenantId;
    if (_apiClient.isMockMode) {
      return _mockStorage.updatePasswordPolicy(tId, req);
    }
    final targetTenant = (tId.isNotEmpty && tId != 'platform') ? tId : null;
    final json = await _apiClient.request(
      endpoint: '/api/v1/password-policy',
      method: 'PUT',
      headers: targetTenant != null ? {'X-Tenant-ID': targetTenant} : null,
      body: req.toJson(),
    );
    return PasswordPolicyResponse.fromJson(json as Map<String, dynamic>);
  }
}

final iamService = IamService();
