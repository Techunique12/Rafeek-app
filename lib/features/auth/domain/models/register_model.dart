class RegisterModel {
  final String name;
  final String email;
  final String password;
  final String passwordConfirmation;
  final String phoneNumber;
  final String country;
  final bool terms;
  final String? deviceName;

  RegisterModel({
    required this.name,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
    required this.phoneNumber,
    required this.country,
    required this.terms,
    this.deviceName,
  });

  RegisterModel copyWith({
    String? name,
    String? email,
    String? password,
    String? passwordConfirmation,
    String? phoneNumber,
    String? country,
    bool? terms,
    String? deviceName,
  }) {
    return RegisterModel(
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      passwordConfirmation: passwordConfirmation ?? this.passwordConfirmation,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      country: country ?? this.country,
      terms: terms ?? this.terms,
      deviceName: deviceName ?? this.deviceName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'phone_number': phoneNumber,
      'country': country,
      'terms': terms,
      'device_name': deviceName,
    };
  }
}
