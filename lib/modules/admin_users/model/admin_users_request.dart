class AdminUsersRequest {
  final String? username;
  final String? email;
  final String? password;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? role;
  final String? profileImage;
  final int? isVerified;
  final String? lastLogin;
  final String? status;
  final String? passwordResetToken;
  final String? passwordResetExpires;

  AdminUsersRequest({
    this.username,
    this.email,
    this.password,
    this.firstName,
    this.lastName,
    this.phone,
    this.role,
    this.profileImage,
    this.isVerified,
    this.lastLogin,
    this.status,
    this.passwordResetToken,
    this.passwordResetExpires,
  });

  factory AdminUsersRequest.fromJson(Map<String, dynamic> json) => AdminUsersRequest(
    username: json['username'] as String?,
    email: json['email'] as String?,
    password: json['password'] as String?,
    firstName: json['first_name'] as String?,
    lastName: json['last_name'] as String?,
    phone: json['phone'] as String?,
    role: json['role'] as String?,
    profileImage: json['profile_image'] as String?,
    isVerified: json['is_verified'] as int?,
    lastLogin: json['last_login'] as String?,
    status: json['status'] as String?,
    passwordResetToken: json['password_reset_token'] as String?,
    passwordResetExpires: json['password_reset_expires'] as String?,
  );

  Map<String, dynamic> toJson() => {
        if (username != null) 'username': username,
        if (email != null) 'email': email,
        if (password != null) 'password': password,
        if (firstName != null) 'first_name': firstName,
        if (lastName != null) 'last_name': lastName,
        if (phone != null) 'phone': phone,
        if (role != null) 'role': role,
        if (profileImage != null) 'profile_image': profileImage,
        if (isVerified != null) 'is_verified': isVerified,
        if (lastLogin != null) 'last_login': lastLogin,
        if (status != null) 'status': status,
        if (passwordResetToken != null) 'password_reset_token': passwordResetToken,
        if (passwordResetExpires != null) 'password_reset_expires': passwordResetExpires,
  };
}
