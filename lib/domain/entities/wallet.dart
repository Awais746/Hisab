import 'package:equatable/equatable.dart';

class WalletEntity extends Equatable {
  final int? id;
  final String name;
  final double balance;
  final String type;

  const WalletEntity({
    this.id,
    required this.name,
    required this.balance,
    required this.type,
  });

  WalletEntity copyWith({
    int? id,
    String? name,
    double? balance,
    String? type,
  }) {
    return WalletEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      type: type ?? this.type,
    );
  }

  @override
  List<Object?> get props => [id, name, balance, type];
}
