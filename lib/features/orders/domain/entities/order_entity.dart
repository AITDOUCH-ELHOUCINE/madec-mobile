class OrderLineEntity {
  const OrderLineEntity({
    this.id = 0,
    required this.productCode,
    required this.productName,
    this.unitPrice = 0,
    this.quantity = 0,
    this.lineAmount = 0,
    this.discount = 0,
    this.blQuantity,
    this.imagePath,
  });

  final int id;
  final String productCode;
  final String productName;
  final double unitPrice;
  final double quantity;
  final double lineAmount;
  final double discount;
  final double? blQuantity;
  final String? imagePath;
}

class OrderStatusHistoryEntity {
  const OrderStatusHistoryEntity({
    required this.id,
    required this.status,
    required this.createdAt,
    this.notes,
  });

  final int id;
  final String status;
  final DateTime createdAt;
  final String? notes;
}

class OrderEntity {
  const OrderEntity({
    required this.id,
    required this.sorderCode,
    required this.status,
    required this.amount,
    this.dueamount,
    this.blAmount,
    this.fixedtax = 0,
    this.paymentMode = 'especes',
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.lines = const [],
    this.lineCount,
    this.statusHistory = const [],
  });

  final int id;
  final String sorderCode;
  final String status;
  final double amount;
  final double? dueamount;
  /// Montant BL (articles validés Assabil/ETL) — prioritaire pour le total affiché.
  final double? blAmount;
  final double fixedtax;
  final String paymentMode;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<OrderLineEntity> lines;
  final int? lineCount;
  final List<OrderStatusHistoryEntity> statusHistory;

  // UI compatibility
  String get orderNumber => sorderCode;
  double get total => blAmount ?? dueamount ?? amount;

  bool get isActive =>
      status == 'pending' ||
      status == 'validated' ||
      status == 'processing' ||
      status == 'ready' ||
      status == 'shipped';
}
