abstract class AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  AuthLoginRequested({required this.email, required this.password});
}

class AuthRegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String fullName;
  AuthRegisterRequested({
    required this.email,
    required this.password,
    required this.fullName,
  });
}

class AuthLogoutRequested extends AuthEvent {}

class AuthCheckRequested extends AuthEvent {}

class AuthProfileUpdateRequested extends AuthEvent {
  final String fullName;
  AuthProfileUpdateRequested({required this.fullName});
}
