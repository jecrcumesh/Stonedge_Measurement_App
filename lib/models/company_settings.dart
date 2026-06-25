class CompanySettings {
  final int? id;
  final String companyName;
  final String address;
  final String phone;
  final String email;
  final String website;
  final String gstin;
  final String logoPath;

  CompanySettings({
    this.id,
    required this.companyName,
    required this.address,
    required this.phone,
    required this.email,
    required this.website,
    required this.gstin,
    required this.logoPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id ?? 1,
      'company_name': companyName,
      'address': address,
      'phone': phone,
      'email': email,
      'website': website,
      'gstin': gstin,
      'logo_path': logoPath,
    };
  }

  factory CompanySettings.fromMap(
    Map<String, dynamic> map,
  ) {
    return CompanySettings(
      id: map['id'],
      companyName:
          map['company_name'] ?? '',
      address:
          map['address'] ?? '',
      phone:
          map['phone'] ?? '',
      email:
          map['email'] ?? '',
      website:
          map['website'] ?? '',
      gstin:
    map['gstin'] ?? '',
      logoPath:
          map['logo_path'] ?? '',
    );
  }
}