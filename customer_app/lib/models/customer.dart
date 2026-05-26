class Customer {
  final String id;
  final String mobileNumber;
  final String? name;
  final String? email;
  final String? referralCode;
  final String? businessName;
  final String? shopImage; // Base64
  final String? addressLine1;
  final String? city;
  final String? state;
  final String? postalCode;
  final double? latitude;
  final double? longitude;
  final String? zoneId;
  final String? category;
  final bool isApproved;
  final double currentOutstandingBalance;

  Customer({
    required this.id,
    required this.mobileNumber,
    this.name,
    this.email,
    this.referralCode,
    this.businessName,
    this.shopImage,
    this.addressLine1,
    this.city,
    this.state,
    this.postalCode,
    this.latitude,
    this.longitude,
    this.zoneId,
    this.category,
    required this.isApproved,
    required this.currentOutstandingBalance,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'],
      mobileNumber: json['mobile_number'],
      name: json['name'],
      email: json['email'],
      referralCode: json['referral_code'],
      businessName: json['business_name'],
      shopImage: json['shop_image'],
      addressLine1: json['address_line1'],
      city: json['city'],
      state: json['state'],
      postalCode: json['postal_code'],
      latitude: json['latitude'] != null ? double.parse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.parse(json['longitude'].toString()) : null,
      zoneId: json['zone_id'],
      category: json['category'],
      isApproved: json['is_approved'] ?? false,
      currentOutstandingBalance: double.parse(json['current_outstanding_balance']  ?.toString() ?? '0.0'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mobile_number': mobileNumber,
      'name': name,
      'email': email,
      'referral_code': referralCode,
      'business_name': businessName,
      'shop_image': shopImage,
      'address_line1': addressLine1,
      'city': city,
      'state': state,
      'postal_code': postalCode,
      'latitude': latitude,
      'longitude': longitude,
      'zone_id': zoneId,
      'category': category,
      'is_approved': isApproved,
      'current_outstanding_balance': currentOutstandingBalance,
    };
  }

  Customer copyWith({
    String? id,
    String? mobileNumber,
    String? name,
    String? email,
    String? referralCode,
    String? businessName,
    String? shopImage,
    String? addressLine1,
    String? city,
    String? state,
    String? postalCode,
    double? latitude,
    double? longitude,
    String? zoneId,
    String? category,
    bool? isApproved,
    double? currentOutstandingBalance,
  }) {
    return Customer(
      id: id ?? this.id,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      name: name ?? this.name,
      email: email ?? this.email,
      referralCode: referralCode ?? this.referralCode,
      businessName: businessName ?? this.businessName,
      shopImage: shopImage ?? this.shopImage,
      addressLine1: addressLine1 ?? this.addressLine1,
      city: city ?? this.city,
      state: state ?? this.state,
      postalCode: postalCode ?? this.postalCode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      zoneId: zoneId ?? this.zoneId,
      category: category ?? this.category,
      isApproved: isApproved ?? this.isApproved,
      currentOutstandingBalance: currentOutstandingBalance ?? this.currentOutstandingBalance,
    );
  }
}
