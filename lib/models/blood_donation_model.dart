class BloodDonationModel {
  final int? id;
  final int userId;
  final String donationDate;
  final String location;
  final String hospitalName;

  BloodDonationModel({
    this.id,
    required this.userId,
    required this.donationDate,
    required this.location,
    required this.hospitalName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'donationDate': donationDate,
      'location': location,
      'hospitalName': hospitalName,
    };
  }

  factory BloodDonationModel.fromMap(Map<String, dynamic> map) {
    return BloodDonationModel(
      id: map['id'],
      userId: map['userId'],
      donationDate: map['donationDate'],
      location: map['location'],
      hospitalName: map['hospitalName'],
    );
  }
}
