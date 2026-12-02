class RegistrationProfile {
  const RegistrationProfile({
    required this.fullName,
    required this.role,
    this.shopName,
    this.phoneNumber,
    this.bio,
  });

  final String fullName;

  /// Stable storage values: `buyer` and `artist_seller`.
  final String role;
  final String? shopName;
  final String? phoneNumber;
  final String? bio;

  bool get isArtistSeller => role == 'artist_seller';
}
