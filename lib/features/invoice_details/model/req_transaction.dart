import 'package:invoice_verification_mobile/core/core.dart';
import 'package:invoice_verification_mobile/features/features.dart';

class ReqTransaction {
  final int? id;
  final String invoiceId;
  final String invoiceProductId;
  final String operationType;
  final String operationStatus;
  final ScanStatus scanStatus;
  final int timestamp;
  final int isSynced;

  ReqTransaction({
    this.id,
    required this.invoiceId,
    required this.invoiceProductId,
    required this.operationType,
    required this.operationStatus,
    required this.scanStatus,
    required this.timestamp,
    this.isSynced = 0,
  });

  factory ReqTransaction.fromJson(Map<String, dynamic> json) {
    return ReqTransaction(
      id: json['id'],
      invoiceId: json['invoice_id'] ?? "",
      invoiceProductId: json['invoice_product_id'] ?? "",
      operationStatus: json['operation_status'] ?? "",
      operationType: json['operation_type'] ?? "",
      scanStatus: (json['scan_status'] ?? "").toString().toScanStatus(),
      timestamp: json['timestamp'] ?? DateTime.now().microsecondsSinceEpoch,
      isSynced: json['is_synced'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'invoice_product_id': invoiceProductId,
      'operation_type': operationType,
      'scan_status': scanStatus.value,
      'timestamp': timestamp,
      'is_synced': isSynced,
    };
  }

  Map<String, dynamic> toStoreJson() {
    return {
      'invoice_product_id': invoiceProductId,
      'operation_type': operationType,
      'scan_status': scanStatus.value,
      'timestamp': timestamp,
      'operation_status': operationStatus,
    };
  }

  factory ReqTransaction.fromProduct(ResInvoiceProduct p, String invoiceId, String operationStatus) {
    return ReqTransaction(
      invoiceId: invoiceId,
      invoiceProductId: p.productId,
      operationType: 'scan',
      scanStatus: p.scanStatus,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      operationStatus: operationStatus,
    );
  }
}
