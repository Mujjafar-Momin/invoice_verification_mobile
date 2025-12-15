class TrayInvoiceMaster {
  String status;
  String message;
  TrayInvoiceData data;

  TrayInvoiceMaster({required this.status, required this.message, required this.data});

  factory TrayInvoiceMaster.fromJson(Map<String, dynamic> json) => TrayInvoiceMaster(
    status: json["status"],
    message: json["message"],
    data: json.containsKey('data') && json['data'] != null
        ? TrayInvoiceData.fromJson(json["data"])
        : TrayInvoiceData.empty(),
  );

  factory TrayInvoiceMaster.empty() => TrayInvoiceMaster(status: '', message: '', data: TrayInvoiceData.empty());

  Map<String, dynamic> toJson() => {"status": status, "message": message, "data": data.toJson()};
}

class TrayInvoiceData {
  int id;
  String trayNo;
  String trayQrValue;
  String invoiceId;

  TrayInvoiceData({required this.id, required this.trayNo, required this.trayQrValue, required this.invoiceId});

  factory TrayInvoiceData.fromJson(Map<String, dynamic> json) => TrayInvoiceData(
    id: json["id"] ?? -1,
    trayNo: json["tray_no"] ?? '',
    trayQrValue: json["tray_qr_value"] ?? '',
    invoiceId: json["invoice_id"] ?? '',
  );

  factory TrayInvoiceData.empty() => TrayInvoiceData(id: -1, trayNo: '', trayQrValue: '', invoiceId: '');

  Map<String, dynamic> toJson() => {"id": id, "tray_no": trayNo, "tray_qr_value": trayQrValue, "invoice_id": invoiceId};
}
