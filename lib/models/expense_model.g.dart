// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Expense _$ExpenseFromJson(Map<String, dynamic> json) => _Expense(
  id: json['id'] as String,
  tripId: json['tripId'] as String,
  title: json['title'] as String,
  paidById: json['paidById'] as String,
  amount: (json['amount'] as num).toDouble(),
  currency: json['currency'] as String,
  amountTwd: (json['amountTwd'] as num).toDouble(),
  exchangeRate: (json['exchangeRate'] as num).toDouble(),
  type: $enumDecode(_$ExpenseTypeEnumMap, json['type']),
  splitWithIds:
      (json['splitWithIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  category: json['category'] as String?,
  isSettled: json['isSettled'] as bool? ?? false,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$ExpenseToJson(_Expense instance) => <String, dynamic>{
  'id': instance.id,
  'tripId': instance.tripId,
  'title': instance.title,
  'paidById': instance.paidById,
  'amount': instance.amount,
  'currency': instance.currency,
  'amountTwd': instance.amountTwd,
  'exchangeRate': instance.exchangeRate,
  'type': _$ExpenseTypeEnumMap[instance.type]!,
  'splitWithIds': instance.splitWithIds,
  'category': instance.category,
  'isSettled': instance.isSettled,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$ExpenseTypeEnumMap = {
  ExpenseType.group: 'group',
  ExpenseType.personal: 'personal',
};
