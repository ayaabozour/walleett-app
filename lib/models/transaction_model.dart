import 'package:walleett_app/models/user_model.dart';

class TransactionModel {
  int id;
  UserModel user;
  String type;
  String amount;
  String balanceBefore;
  String balanceAfter;
  String reference;
  String? description;

  TransactionModel({
    required this.id,
    required this.user,
    required this.type,
    required this.amount,
    required this.balanceBefore,
    required this.balanceAfter,
    required this.reference,
    this.description,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      user: UserModel.fromJson(json['user']),
      type: json['type'],
      amount: json['amount'],
      balanceBefore: json['balance_before'],
      balanceAfter: json['balance_after'],
      reference: json['reference'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user': user.toJson(),
    'type': type,
    'amount': amount,
    'balance_before': balanceBefore,
    'balance_after': balanceAfter,
    'reference': reference,
    'description': description,
  };
}
