import 'package:invoice_verification_mobile/core/core.dart';

class ResInvoiceBaseMaster {
  String status;
  String message;
  ResInvoiceMaster? data;

  ResInvoiceBaseMaster({required this.status, required this.message, required this.data});

  factory ResInvoiceBaseMaster.fromJson(Map<String, dynamic> json) => ResInvoiceBaseMaster(
    status: json["status"] ?? '',
    message: json["message"] ?? '',
    data: ResInvoiceMaster.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {"status": status, "message": message, "data": data?.toJson()};
}

class ResInvoiceMaster {
  int page;
  int pageSize;
  int total;
  List<ResInvoice> invoices;

  ResInvoiceMaster({required this.page, required this.pageSize, required this.total, required this.invoices});

  factory ResInvoiceMaster.fromJson(Map<String, dynamic> json) => ResInvoiceMaster(
    page: json["page"] ?? 0,
    pageSize: json["page_size"] ?? 0,
    total: json["total"] ?? 0,
    invoices: json["invoices"] == null || !json.containsKey('invoices')
        ? []
        : List<ResInvoice>.from(json["invoices"].map((x) => ResInvoice.fromJson(x))),
  );

  factory ResInvoiceMaster.empty() => ResInvoiceMaster(page: 0, pageSize: 0, total: 0, invoices: []);

  Map<String, dynamic> toJson() => {
    "page": page,
    "page_size": pageSize,
    "total": total,
    "invoices": List<dynamic>.from(invoices.map((x) => x.toJson())),
  };
}

class ResInvoice {
  String id;
  String invoiceNo;
  String invoiceDate;
  String priority;
  String status;
  Party party;
  bool isCompleted;
  int timeStamp;

  ResInvoice({
    required this.id,
    required this.invoiceNo,
    required this.invoiceDate,
    required this.priority,
    required this.status,
    required this.party,
    required this.isCompleted,
    required this.timeStamp,
  });

  factory ResInvoice.fromJson(Map<String, dynamic> json) => ResInvoice(
    id: json["id"] ?? json["invoice_id"] ?? '',
    invoiceNo: json["invoice_no"] ?? '',
    invoiceDate: json["invoice_date"] ?? '',
    priority: json["priority"] ?? '',
    status: json["status"] ?? '',
    isCompleted: json["is_completed"] ?? false,
    timeStamp: json["timestamp"] ?? DateTime.now().millisecondsSinceEpoch,
    party: json['party'] != null ? Party.fromJson(json["party"]) : Party.empty(),
  );

  factory ResInvoice.empty() => ResInvoice(
    id: '',
    invoiceNo: '',
    invoiceDate: '',
    priority: '',
    status: '',
    party: Party.empty(),
    isCompleted: false,
    timeStamp: DateTime.now().millisecondsSinceEpoch,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "invoice_no": invoiceNo,
    "invoice_date": invoiceDate,
    "priority": priority,
    "status": status,
    "party": party.toJson(),
    "is_completed": isCompleted,
    "timestamp": timeStamp,
  };

  Map<String, dynamic> toJsonForDb() => {
    "invoice_id": id,
    "invoice_no": invoiceNo,
    "invoice_date": invoiceDate,
    "priority": priority,
    "status": status,
    "timestamp": DateTime.now().millisecondsSinceEpoch,
  };

  InvoicePriority get invoicePriority {
    switch (priority.toLowerCase()) {
      case 'low':
        return InvoicePriority.low;
      case 'medium':
        return InvoicePriority.medium;
      case 'high':
        return InvoicePriority.high;
      default:
        return InvoicePriority.low;
    }
  }

  String get formattedInvoiceDate {
    return DateUtils.dateFormatDdMmYyDash(invoiceDate);
  }

  bool get isVerified {
    return (AppState.flowType == FlowType.checker && status.toLowerCase() == 'checking_end') ||
        (AppState.flowType == FlowType.picker && status.toLowerCase() == "picking_end") ||
        isCompleted;
  }
}

class Party {
  String partyCode;
  String partyName;
  int active;

  Party({required this.partyCode, required this.partyName, required this.active});

  factory Party.fromJson(Map<String, dynamic> json) =>
      Party(partyCode: json["party_code"] ?? '', partyName: json["party_name"] ?? '', active: json["active"] ?? 0);

  factory Party.empty() => Party(partyCode: '', partyName: '', active: 0);

  Map<String, dynamic> toJson() => {"party_code": partyCode, "party_name": partyName, "active": active};
}
