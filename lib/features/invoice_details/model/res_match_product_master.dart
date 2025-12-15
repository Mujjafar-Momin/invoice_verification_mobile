import 'package:invoice_verification_mobile/features/features.dart';

class ResMatchProductMaster {
  String status;
  String message;
  int page;
  int pageSize;
  int total;
  List<ResInvoiceProduct> data;

  ResMatchProductMaster({
    required this.status,
    required this.message,
    required this.page,
    required this.pageSize,
    required this.total,
    required this.data,
  });

  factory ResMatchProductMaster.fromJson(Map<String, dynamic> json) => ResMatchProductMaster(
    status: json["status"],
    message: json["message"],
    page: json["page"],
    pageSize: json["page_size"],
    total: json["total"],
    data: List<ResInvoiceProduct>.from(json["data"].map((x) => ResInvoiceProduct.fromJson(x))),
  );

  factory ResMatchProductMaster.empty() =>
      ResMatchProductMaster(status: '', message: '', page: 0, pageSize: 0, total: 0, data: []);

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "page": page,
    "page_size": pageSize,
    "total": total,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}
