class MoneyDonationModel {
  final int? id;
  final int userId;
  final double amount;
  final String donationDate;
  final String purpose;
  final String recipientName;

  MoneyDonationModel({
    this.id,
    required this.userId,
    required this.amount,
    required this.donationDate,
    required this.purpose,
    required this.recipientName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'amount': amount,
      'donationDate': donationDate,
      'purpose': purpose,
      'recipientName': recipientName,
    };
  }

  factory MoneyDonationModel.fromMap(Map<String, dynamic> map) {
    return MoneyDonationModel(
      id: map['id'],
      userId: map['userId'],
      amount: map['amount'],
      donationDate: map['donationDate'],
      purpose: map['purpose'],
      recipientName: map['recipientName'],
    );
  }
}