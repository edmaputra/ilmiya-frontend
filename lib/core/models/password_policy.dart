import 'package:flutter/foundation.dart';

@immutable
class PasswordPolicyResponse {
  final String tenantId;
  final int minLength;
  final bool requireUppercase;
  final bool requireLowercase;
  final bool requireNumbers;
  final bool requireSpecialCharacters;
  final int expiryDays;
  final int maxFailedAttempts;
  final int lockoutDurationMinutes;
  final int preventReuse;
  final String updatedAt;

  const PasswordPolicyResponse({
    required this.tenantId,
    required this.minLength,
    required this.requireUppercase,
    required this.requireLowercase,
    required this.requireNumbers,
    required this.requireSpecialCharacters,
    required this.expiryDays,
    required this.maxFailedAttempts,
    required this.lockoutDurationMinutes,
    required this.preventReuse,
    required this.updatedAt,
  });

  factory PasswordPolicyResponse.defaultPolicy({String tenantId = 'default'}) {
    return PasswordPolicyResponse(
      tenantId: tenantId,
      minLength: 8,
      requireUppercase: true,
      requireLowercase: true,
      requireNumbers: true,
      requireSpecialCharacters: true,
      expiryDays: 90,
      maxFailedAttempts: 5,
      lockoutDurationMinutes: 15,
      preventReuse: 3,
      updatedAt: DateTime.now().toIso8601String(),
    );
  }

  factory PasswordPolicyResponse.fromJson(Map<String, dynamic> json) {
    return PasswordPolicyResponse(
      tenantId: json['tenantId'] as String? ?? 'default',
      minLength: (json['minLength'] as num?)?.toInt() ?? 8,
      requireUppercase: json['requireUppercase'] as bool? ?? true,
      requireLowercase: json['requireLowercase'] as bool? ?? true,
      requireNumbers: json['requireNumbers'] as bool? ?? true,
      requireSpecialCharacters:
          json['requireSpecialCharacters'] as bool? ?? true,
      expiryDays: (json['expiryDays'] as num?)?.toInt() ?? 90,
      maxFailedAttempts: (json['maxFailedAttempts'] as num?)?.toInt() ?? 5,
      lockoutDurationMinutes:
          (json['lockoutDurationMinutes'] as num?)?.toInt() ?? 15,
      preventReuse: (json['preventReuse'] as num?)?.toInt() ?? 3,
      updatedAt:
          json['updatedAt'] as String? ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tenantId': tenantId,
      'minLength': minLength,
      'requireUppercase': requireUppercase,
      'requireLowercase': requireLowercase,
      'requireNumbers': requireNumbers,
      'requireSpecialCharacters': requireSpecialCharacters,
      'expiryDays': expiryDays,
      'maxFailedAttempts': maxFailedAttempts,
      'lockoutDurationMinutes': lockoutDurationMinutes,
      'preventReuse': preventReuse,
      'updatedAt': updatedAt,
    };
  }

  PasswordPolicyResponse copyWith({
    String? tenantId,
    int? minLength,
    bool? requireUppercase,
    bool? requireLowercase,
    bool? requireNumbers,
    bool? requireSpecialCharacters,
    int? expiryDays,
    int? maxFailedAttempts,
    int? lockoutDurationMinutes,
    int? preventReuse,
    String? updatedAt,
  }) {
    return PasswordPolicyResponse(
      tenantId: tenantId ?? this.tenantId,
      minLength: minLength ?? this.minLength,
      requireUppercase: requireUppercase ?? this.requireUppercase,
      requireLowercase: requireLowercase ?? this.requireLowercase,
      requireNumbers: requireNumbers ?? this.requireNumbers,
      requireSpecialCharacters:
          requireSpecialCharacters ?? this.requireSpecialCharacters,
      expiryDays: expiryDays ?? this.expiryDays,
      maxFailedAttempts: maxFailedAttempts ?? this.maxFailedAttempts,
      lockoutDurationMinutes:
          lockoutDurationMinutes ?? this.lockoutDurationMinutes,
      preventReuse: preventReuse ?? this.preventReuse,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  UpdatePasswordPolicyRequest toUpdateRequest() {
    return UpdatePasswordPolicyRequest(
      minLength: minLength,
      requireUppercase: requireUppercase,
      requireLowercase: requireLowercase,
      requireNumbers: requireNumbers,
      requireSpecialCharacters: requireSpecialCharacters,
      expiryDays: expiryDays,
      maxFailedAttempts: maxFailedAttempts,
      lockoutDurationMinutes: lockoutDurationMinutes,
      preventReuse: preventReuse,
    );
  }
}

@immutable
class UpdatePasswordPolicyRequest {
  final int minLength;
  final bool requireUppercase;
  final bool requireLowercase;
  final bool requireNumbers;
  final bool requireSpecialCharacters;
  final int expiryDays;
  final int maxFailedAttempts;
  final int lockoutDurationMinutes;
  final int preventReuse;

  const UpdatePasswordPolicyRequest({
    required this.minLength,
    required this.requireUppercase,
    required this.requireLowercase,
    required this.requireNumbers,
    required this.requireSpecialCharacters,
    required this.expiryDays,
    required this.maxFailedAttempts,
    required this.lockoutDurationMinutes,
    required this.preventReuse,
  });

  factory UpdatePasswordPolicyRequest.fromJson(Map<String, dynamic> json) {
    return UpdatePasswordPolicyRequest(
      minLength: (json['minLength'] as num?)?.toInt() ?? 8,
      requireUppercase: json['requireUppercase'] as bool? ?? true,
      requireLowercase: json['requireLowercase'] as bool? ?? true,
      requireNumbers: json['requireNumbers'] as bool? ?? true,
      requireSpecialCharacters:
          json['requireSpecialCharacters'] as bool? ?? true,
      expiryDays: (json['expiryDays'] as num?)?.toInt() ?? 90,
      maxFailedAttempts: (json['maxFailedAttempts'] as num?)?.toInt() ?? 5,
      lockoutDurationMinutes:
          (json['lockoutDurationMinutes'] as num?)?.toInt() ?? 15,
      preventReuse: (json['preventReuse'] as num?)?.toInt() ?? 3,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'minLength': minLength,
      'requireUppercase': requireUppercase,
      'requireLowercase': requireLowercase,
      'requireNumbers': requireNumbers,
      'requireSpecialCharacters': requireSpecialCharacters,
      'expiryDays': expiryDays,
      'maxFailedAttempts': maxFailedAttempts,
      'lockoutDurationMinutes': lockoutDurationMinutes,
      'preventReuse': preventReuse,
    };
  }
}
