// transaction_model.dart

class TransactionModel {
  final double amount;
  final String time;
  final String type;
  final String status;

  TransactionModel({
    required this.amount,
    required this.time,
    required this.type,
    required this.status,
  });
}

final List<TransactionModel> transactions = [
  TransactionModel(
    amount: 120.50,
    time: "yesterday",
    type: "Deposited",
    status: "completed",
  ),
  TransactionModel(
    amount: 75.00,
    time: "Aug 5",
    type: "Withdrawn",
    status: "pending",
  ),
  TransactionModel(
    amount: 75.00,
    time: "Aug 5",
    type: "Withdrawn",
    status: "Completed",
  ),
  TransactionModel(
    amount: 75.00,
    time: "Aug 5",
    type: "Withdrawn",
    status: "pending",
  ),
  TransactionModel(
    amount: 110.00,
    time: "Aug 20",
    type: "Withdrawn",
    status: "Completed",
  ),
  TransactionModel(
    amount: 300.00,
    time: 'Aug 3',
    type: "Deposited",
    status: "completed",
  ),
  TransactionModel(
    amount: 99.00,
    time: "Aug 5",
    type: "Withdrawn",
    status: "Completed",
  ),
];
