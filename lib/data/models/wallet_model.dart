import 'package:equatable/equatable.dart';

class WalletModel extends Equatable {
  final int? id;
  final String name;
  final double balance;
  final String type;

  const WalletModel({
    this.id,
    required this.name,
    required this.balance,
    required this.type,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id'],
      name: json['name'],
      balance: json['balance'],
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'balance': balance,
      'type': type,
    };
  }

  WalletModel copyWith({
    int? id,
    String? name,
    double? balance,
    String? type,
  }) {
    return WalletModel(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      type: type ?? this.type,
    );
  }

  @override
  List<Object?> get props => [id, name, balance, type];
}
