enum TeamMemberStatus { active, blocked }

class TeamPermission {
  const TeamPermission({required this.id, required this.label});

  final String id;
  final String label;
}

class TeamRole {
  const TeamRole({required this.id, required this.label, required this.permissions});

  final String id;
  final String label;
  final List<TeamPermission> permissions;

  bool can(String permissionId) => permissions.any((permission) => permission.id == permissionId);
}

class TeamMember {
  const TeamMember({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneDialCode,
    required this.phone,
    required this.genderId,
    required this.roleId,
    required this.status,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneDialCode;
  final String phone;
  final String genderId;
  final String roleId;
  final TeamMemberStatus status;

  String get fullName => '$firstName $lastName'.trim();

  bool get isBlocked => status == TeamMemberStatus.blocked;

  TeamMember copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneDialCode,
    String? phone,
    String? genderId,
    String? roleId,
    TeamMemberStatus? status,
  }) {
    return TeamMember(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneDialCode: phoneDialCode ?? this.phoneDialCode,
      phone: phone ?? this.phone,
      genderId: genderId ?? this.genderId,
      roleId: roleId ?? this.roleId,
      status: status ?? this.status,
    );
  }
}
