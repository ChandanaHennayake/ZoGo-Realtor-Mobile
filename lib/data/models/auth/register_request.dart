class RegisterRequest {
  final String firstName;
  final String lastName;
  final String email;
  final String? phoneNumber;
  final String password;
  final bool acceptBuyerAgreement;
  final String? agreementId;

  const RegisterRequest({
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumber,
    required this.password,
    required this.acceptBuyerAgreement,
    this.agreementId,
  });

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'password': password,
      'acceptBuyerAgreement': acceptBuyerAgreement,
      if (agreementId != null && agreementId!.isNotEmpty) 'agreementId': agreementId,
    };
  }
}