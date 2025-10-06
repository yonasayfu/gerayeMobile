import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import 'inventory_item_model.dart';

part 'inventory_request_model.g.dart';

@JsonSerializable()
class InventoryRequestModel extends Equatable {
  final int id;
  @JsonKey(name: 'item_id')
  final int itemId;
  @JsonKey(name: 'requester_id')
  final int? requesterId;
  @JsonKey(name: 'approver_id')
  final int? approverId;
  @JsonKey(name: 'quantity_requested')
  final int quantityRequested;
  @JsonKey(name: 'quantity_approved')
  final int? quantityApproved;
  final String? reason;
  final String status;
  final String priority;
  @JsonKey(name: 'needed_by_date')
  final String? neededByDate;
  @JsonKey(name: 'approved_at')
  final String? approvedAt;
  @JsonKey(name: 'fulfilled_at')
  final String? fulfilledAt;
  final InventoryItemModel? item;
  final InventoryStaffSummary? requester;
  final InventoryStaffSummary? approver;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  const InventoryRequestModel({
    required this.id,
    required this.itemId,
    this.requesterId,
    this.approverId,
    required this.quantityRequested,
    this.quantityApproved,
    this.reason,
    required this.status,
    required this.priority,
    this.neededByDate,
    this.approvedAt,
    this.fulfilledAt,
    this.item,
    this.requester,
    this.approver,
    this.createdAt,
    this.updatedAt,
  });

  factory InventoryRequestModel.fromJson(Map<String, dynamic> json) =>
      _$InventoryRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$InventoryRequestModelToJson(this);

  bool get isApproved => status.toLowerCase() == 'approved';
  bool get isPending => status.toLowerCase() == 'pending';
  bool get isFulfilled => status.toLowerCase() == 'fulfilled' || status.toLowerCase() == 'completed';

  @override
  List<Object?> get props => [
        id,
        itemId,
        requesterId,
        approverId,
        quantityRequested,
        quantityApproved,
        reason,
        status,
        priority,
        neededByDate,
        approvedAt,
        fulfilledAt,
        item,
        requester,
        approver,
        createdAt,
        updatedAt,
      ];
}

@JsonSerializable()
class InventoryStaffSummary extends Equatable {
  final int id;
  @JsonKey(name: 'first_name')
  final String? firstName;
  @JsonKey(name: 'last_name')
  final String? lastName;
  final String? email;

  const InventoryStaffSummary({
    required this.id,
    this.firstName,
    this.lastName,
    this.email,
  });

  String get fullName {
    final parts = [firstName, lastName].where((value) => value != null && value.isNotEmpty).cast<String>().toList();
    if (parts.isEmpty) return 'Unknown';
    return parts.join(' ');
  }

  factory InventoryStaffSummary.fromJson(Map<String, dynamic> json) =>
      _$InventoryStaffSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$InventoryStaffSummaryToJson(this);

  @override
  List<Object?> get props => [id, firstName, lastName, email];
}
