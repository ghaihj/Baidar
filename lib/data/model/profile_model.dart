class ProfileModel {
  final int id;
  final String name;
  final String email;
  final String location;
  final bool filterByLocation;
  final String? image;

  const ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.location,
    required this.filterByLocation,
    this.image,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      filterByLocation: json['filter_by_location'] ?? false,
      image: json['image']?.toString(),
    );
  }

  // Map<String, dynamic> toJson() {
  //   return {
  //     'name': name,
  //     'email': email,
  //     'location': location,
  //   };
  // }
  ProfileModel copyWith({
    int? id,
    String? name,
    String? email,
    String? location,
    bool? filterByLocation,
    String? image,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      location: location ?? this.location,
      filterByLocation: filterByLocation ?? this.filterByLocation,
      image: image ?? this.image,
    );
  }

}