import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'inventory_item_model.g.dart';

@JsonSerializable()
class InventoryItemModel extends Equatable {
  final int id;
  final String name;
  final String? description;
  final String? category;
  final String? type;
  @JsonKey(name: 'serial_number')
  final String? serialNumber;
  final String status;
  @JsonKey(name: 'quantity_on_hand')
  final int quantityOnHand;
  @JsonKey(name: 'reorder_level')
  final int reorderLevel;
  @JsonKey(name: 'is_low_stock')
  final bool isLowStock;
  @JsonKey(name: 'purchase_date')
  final String? purchaseDate;
  @JsonKey(name: 'warranty_expiry')
  final String? warrantyExpiry;
  @JsonKey(name: 'assigned_to_type')
  final String? assignedToType;
  @JsonKey(name: 'assigned_to_id')
  final int? assignedToId;
  @JsonKey(name: 'last_maintenance_date')
  final String? lastMaintenanceDate;
  @JsonKey(name: 'next_maintenance_due')
  final String? nextMaintenanceDue;
  @JsonKey(name: 'maintenance_schedule')
  final String? maintenanceSchedule;
  final String? notes;
  @JsonKey(name: 'supplier_id')
  final int? supplierId;
  final InventorySupplierModel? supplier;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  const InventoryItemModel({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.type,
    this.serialNumber,
    required this.status,
    required this.quantityOnHand,
    required this.reorderLevel,
    required this.isLowStock,
    this.purchaseDate,
    this.warrantyExpiry,
    this.assignedToType,
    this.assignedToId,
    this.lastMaintenanceDate,
    this.nextMaintenanceDue,
    this.maintenanceSchedule,
    this.notes,
    this.supplierId,
    this.supplier,
    this.createdAt,
    this.updatedAt,
  });

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) =>
      _$InventoryItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$InventoryItemModelToJson(this);

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        category,
        type,
        serialNumber,
        status,
        quantityOnHand,
        reorderLevel,
        isLowStock,
        purchaseDate,
        warrantyExpiry,
        assignedToType,
        assignedToId,
        lastMaintenanceDate,
        nextMaintenanceDue,
        maintenanceSchedule,
        notes,
        supplierId,
        supplier,
        createdAt,
        updatedAt,
      ];
}

@JsonSerializable()
class InventorySupplierModel extends Equatable {
  final int id;
  final String name;
  @JsonKey(name: 'contact_person')
  final String? contactPerson;
  final String? phone;
  final String? email;

  const InventorySupplierModel({
    required this.id,
    required this.name,
    this.contactPerson,
    this.phone,
    this.email,
  });

  factory InventorySupplierModel.fromJson(Map<String, dynamic> json) =>
      _$InventorySupplierModelFromJson(json);

  Map<String, dynamic> toJson() => _$InventorySupplierModelToJson(this);

  @override
  List<Object?> get props => [id, name, contactPerson, phone, email];
}
