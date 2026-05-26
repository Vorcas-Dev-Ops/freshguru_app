class Customer {
  final String id;
  final String mobileNumber;
  final String? businessName;
  final String? shopImage; // Base64
  final double? latitude;
  final double? longitude;
  final String? zoneId;
  final bool isApproved;
  final double currentOutstandingBalance;

  Customer({
    required this.id,
    required this.mobileNumber,
    this.businessName,
    this.shopImage,
    this.latitude,
    this.longitude,
    this.zoneId,
    required this.isApproved,
    required this.currentOutstandingBalance,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'],
      mobileNumber: json['mobile_number'],
      businessName: json['business_name'],
      shopImage: json['shop_image'],
      latitude: json['latitude'] != null ? double.parse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.parse(json['longitude'].toString()) : null,
      zoneId: json['zone_id'],
      isApproved: json['is_approved'] ?? false,
      currentOutstandingBalance: double.parse(json['current_outstanding_balance']?.toString() ?? '0.0'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mobile_number': mobileNumber,
      'business_name': businessName,
      'shop_image': shopImage,
      'latitude': latitude,
      'longitude': longitude,
      'zone_id': zoneId,
      'is_approved': isApproved,
      'current_outstanding_balance': currentOutstandingBalance,
    };
  }
}
