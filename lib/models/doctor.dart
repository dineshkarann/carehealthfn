class Doctor {
  final String id;
  final String name;
  final String specialization;
  final String hospital;
  final int experienceYears;
  final double rating;
  final double consultationFee;
  final String about;
  final bool isAvailableOnline;
  final String imageUrl;
  final List<String> availableSlots;

  const Doctor({
    required this.id,
    required this.name,
    required this.specialization,
    required this.hospital,
    required this.experienceYears,
    required this.rating,
    required this.consultationFee,
    required this.about,
    required this.isAvailableOnline,
    required this.imageUrl,
    required this.availableSlots,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'] as String,
      name: json['name'] as String,
      specialization: json['specialization'] as String,
      hospital: json['hospital'] as String,
      experienceYears: json['experienceYears'] as int,
      rating: (json['rating'] as num).toDouble(),
      consultationFee: (json['consultationFee'] as num).toDouble(),
      about: json['about'] as String,
      isAvailableOnline: json['isAvailableOnline'] as bool,
      imageUrl: json['imageUrl'] as String,
      availableSlots: List<String>.from(json['availableSlots'] as List),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialization': specialization,
      'hospital': hospital,
      'experienceYears': experienceYears,
      'rating': rating,
      'consultationFee': consultationFee,
      'about': about,
      'isAvailableOnline': isAvailableOnline,
      'imageUrl': imageUrl,
      'availableSlots': availableSlots,
    };
  }
}
