class TransactionModel {
  final String id;
  final String userId;
  final String cardType;
  final double amount;
  final double rate;
  final double payoutAmount;
  final String imageUrl;
  final String status; // 'pending', 'completed', 'rejected'
  final DateTime timestamp;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.cardType,
    required this.amount,
    required this.rate,
    required this.payoutAmount,
    required this.imageUrl,
    required this.status,
    required this.timestamp,
  });
}
