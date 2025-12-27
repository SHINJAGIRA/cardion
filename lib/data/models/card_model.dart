class CardModel {
  final String id;
  final String userId;
  final double balance;
  final String currency;
  final DateTime expiryDate;

  CardModel({
    required this.id,
    required this.userId,
    required this.balance,
    required this.currency,
    required this.expiryDate,
  });

  // TODO: Add fromJson and toJson methods for Firestore
}
