class TrayInvoiceUpdate {
  String? status;
  String? message;
  String? trayNo;
  String? invoiceId;

  TrayInvoiceUpdate({this.status, this.message, this.trayNo, this.invoiceId});

  factory TrayInvoiceUpdate.fromJson(Map<String, dynamic> json) => TrayInvoiceUpdate(
    status: json["status"],
    message: json["message"],
    trayNo: json["tray_no"],
    invoiceId: json["invoice_id"],
  );

  Map<String, dynamic> toJson() => {"message": message, "status": status, "tray_no": trayNo, "invoice_id": invoiceId};
}
