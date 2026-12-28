/// The authenticated principal returned by the API — either a staff [User]
/// or a [Member]. Permissions come from the backend and drive navigation.
class SessionPrincipal {
  const SessionPrincipal({
    required this.type,
    this.user,
    this.member,
  });

  /// 'staff' or 'member'
  final String type;
  final StaffUser? user;
  final MemberProfile? member;

  bool get isStaff => type == 'staff';
  bool get isMember => type == 'member';

  factory SessionPrincipal.fromJson(Map<String, dynamic> json) {
    return SessionPrincipal(
      type: json['type'] as String? ?? 'member',
      user: json['user'] != null ? StaffUser.fromJson(json['user']) : null,
      member: json['member'] != null ? MemberProfile.fromJson(json['member']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'user': user?.toJson(),
        'member': member?.toJson(),
      };

  String get displayName =>
      isStaff ? (user?.name ?? '') : (member?.name ?? '');

  String get memberNo => member?.memberNo ?? '';

  bool hasPermission(String slug) {
    if (isStaff) {
      final perms = user?.permissions ?? const [];
      return perms.contains('*') || perms.contains(slug);
    }
    return false;
  }
}

class StaffUser {
  const StaffUser({
    required this.id,
    required this.name,
    this.username,
    this.email,
    this.phone,
    this.role,
    this.roleName,
    this.dashboard,
    this.branch,
    this.avatarUrl,
    this.permissions = const [],
  });

  final int id;
  final String name;
  final String? username;
  final String? email;
  final String? phone;
  final String? role;
  final String? roleName;
  final String? dashboard;
  final String? branch;
  final String? avatarUrl;
  final List<String> permissions;

  factory StaffUser.fromJson(Map<String, dynamic> json) => StaffUser(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        username: json['username'] as String?,
        email: json['email'] as String?,
        phone: json['phone'] as String?,
        role: json['role'] as String?,
        roleName: json['role_name'] as String?,
        dashboard: json['dashboard'] as String?,
        branch: json['branch'] as String?,
        avatarUrl: json['avatar_url'] as String?,
        permissions: (json['permissions'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'email': email,
        'phone': phone,
        'role': role,
        'role_name': roleName,
        'dashboard': dashboard,
        'branch': branch,
        'avatar_url': avatarUrl,
        'permissions': permissions,
      };
}

class MemberProfile {
  const MemberProfile({
    required this.id,
    required this.memberNo,
    required this.name,
    this.phone,
    this.email,
    this.status,
    this.memberCategory,
    this.joinedOn,
    this.branch,
    this.photoUrl,
  });

  final int id;
  final String memberNo;
  final String name;
  final String? phone;
  final String? email;
  final String? status;
  final String? memberCategory;
  final String? joinedOn;
  final String? branch;
  final String? photoUrl;

  factory MemberProfile.fromJson(Map<String, dynamic> json) => MemberProfile(
        id: json['id'] as int,
        memberNo: json['member_no'] as String? ?? '',
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String?,
        email: json['email'] as String?,
        status: json['status'] as String?,
        memberCategory: json['member_category'] as String?,
        joinedOn: json['joined_on'] as String?,
        branch: json['branch'] as String?,
        photoUrl: json['photo_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'member_no': memberNo,
        'name': name,
        'phone': phone,
        'email': email,
        'status': status,
        'member_category': memberCategory,
        'joined_on': joinedOn,
        'branch': branch,
        'photo_url': photoUrl,
      };
}
