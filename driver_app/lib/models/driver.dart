class Driver {
  final String id;
  final String mobileNumber;
  final String? name;
  final String? licensePhoto; // Base64
  final String? vehicleRc; // Base64
  final String? primaryZoneId;
  final bool isActive;

  Driver({
    required this.id,
    required this.mobileNumber,
    this.name,
    this.licensePhoto,
    this.vehicleRc,
    this.primaryZoneId,
    required this.isActive,
  });

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: json['id'],
      mobileNumber: json['mobile_number'],
      name: json['name'],
      licensePhoto: json['license_photo'],
      vehicleRc: json['vehicle_rc'],
      primaryZoneId: json['primary_zone_id'],
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mobile_number': mobileNumber,
      'name': name,
      'license_photo': licensePhoto,
      'vehicle_rc': vehicleRc,
      'primary_zone_id': primaryZoneId,
      'is_active': isActive,
    };
  }
}
