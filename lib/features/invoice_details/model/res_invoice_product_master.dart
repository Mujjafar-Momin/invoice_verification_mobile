import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';
import 'package:invoice_verification_mobile/packages.dart';

class ResInvoiceProductMaster {
  String status;
  String message;
  ResInvoiceProductData data;

  ResInvoiceProductMaster({required this.status, required this.message, required this.data});

  factory ResInvoiceProductMaster.fromJson(Map<String, dynamic> json) => ResInvoiceProductMaster(
    status: json["status"] ?? '',
    message: json["message"] ?? '',
    data: json["data"] != null ? ResInvoiceProductData.fromJson(json["data"]) : ResInvoiceProductData.empty(),
  );

  factory ResInvoiceProductMaster.empty() =>
      ResInvoiceProductMaster(status: '', message: '', data: ResInvoiceProductData.empty());

  Map<String, dynamic> toJson() => {"status": status, "message": message, "data": data.toJson()};
}

class ResInvoiceProductData {
  int total;
  int page;
  int pageSize;
  ResInvoice invoice;
  List<ResInvoiceProduct> productList;
  List<ResInvoiceProduct> dataList;

  ResInvoiceProductData({
    required this.total,
    required this.page,
    required this.pageSize,
    required this.invoice,
    required this.productList,
    required this.dataList,
  });

  factory ResInvoiceProductData.fromJson(Map<String, dynamic> json) => ResInvoiceProductData(
    total: json["total"] ?? 0,
    page: json["page"] ?? 0,
    pageSize: json["page_size"] ?? 0,
    invoice: json["invoice"] != null ? ResInvoice.fromJson(json["invoice"]) : ResInvoice.empty(),
    productList: json["lines"] == null || !json.containsKey('lines')
        ? []
        : List<ResInvoiceProduct>.from(json["lines"].map((x) => ResInvoiceProduct.fromJson(x))),
    dataList: json["data"] == null || !json.containsKey('data')
        ? []
        : List<ResInvoiceProduct>.from(json["data"].map((x) => ResInvoiceProduct.fromJson(x))),
  );

  factory ResInvoiceProductData.empty() =>
      ResInvoiceProductData(total: 0, page: 0, pageSize: 0, invoice: ResInvoice.empty(), productList: [], dataList: []);

  Map<String, dynamic> toJson() => {
    "total": total,
    "page": page,
    "page_size": pageSize,
    "invoice": invoice.toJson(),
    "lines": List<dynamic>.from(productList.map((x) => x.toJson())),
    "data": List<dynamic>.from(dataList.map((x) => x.toJson())),
  };
}

class ResInvoiceProduct {
  String productId;
  String productName;
  String batchNumber;
  String expiryDate;
  String invoiceId;
  num mrp;
  num actualQty;
  num scannedQty;
  num shipperUom;
  num boxUom;
  num stripUom;
  String division;
  String barcode1;
  String barcode2;
  String optional1;
  String optional2;
  String mfgDate;
  String packageType;
  ScanStatus scanStatus;
  int fuzzyAdded;
  int isUpdated;

  ResInvoiceProduct({
    required this.productId,
    required this.productName,
    required this.batchNumber,
    required this.expiryDate,
    required this.mrp,
    required this.actualQty,
    required this.scannedQty,
    required this.invoiceId,
    required this.shipperUom,
    required this.boxUom,
    required this.stripUom,
    required this.division,
    required this.barcode1,
    required this.barcode2,
    required this.optional1,
    required this.optional2,
    required this.mfgDate,
    required this.scanStatus,
    this.packageType = "Strip",
    this.fuzzyAdded = 0,
    this.isUpdated = 0,
  });

  factory ResInvoiceProduct.fromJson(Map<String, dynamic> json) => ResInvoiceProduct(
    productId: json["product_id"] ?? '',
    invoiceId: json["invoice_id"] ?? "",
    productName: json["product_name"] ?? '',
    batchNumber: json["batch_number"] ?? '',
    expiryDate: json["expiry_date"] ?? '',
    actualQty: json["actual_qty"] ?? 0,
    mrp: (json["mrp"] ?? 0).toDouble(),
    scannedQty: json["scanned_qty"] ?? 0,
    boxUom: json["box_uom"] ?? 0,
    shipperUom: json["shipper_uom"] ?? 0,
    stripUom: json["strip_uom"] ?? 0,
    division: json["division"] ?? '',
    barcode1: json["barcode1"] ?? '',
    barcode2: json["barcode2"] ?? '',
    optional1: json["optional1"] ?? '',
    optional2: json["optional2"] ?? '',
    mfgDate: json["mfg_date"] ?? '',
    scanStatus: (json["scan_status"] ?? '').toString().toScanStatus(),
    isUpdated: json["is_updated"] ?? 0,
    fuzzyAdded: json["fuzzy_added"] ?? 0,
    packageType: json["package_type"] ?? "Strip",
  );

  factory ResInvoiceProduct.empty() => ResInvoiceProduct(
    productId: '',
    productName: '',
    batchNumber: '',
    expiryDate: '',
    mrp: 0,
    actualQty: 0,
    scannedQty: 0,
    invoiceId: '',
    barcode1: '',
    shipperUom: 0,
    boxUom: 0,
    stripUom: 0,
    division: '',
    barcode2: '',
    optional1: '',
    optional2: '',
    mfgDate: '',
    isUpdated: 0,
    scanStatus: ScanStatus.defaultStatus,
    packageType: "Strip",
    fuzzyAdded: 0,
  );

  factory ResInvoiceProduct.batchNumber(String b) => ResInvoiceProduct(
    productId: '',
    productName: '',
    batchNumber: b,
    expiryDate: '',
    mrp: 0,
    actualQty: 0,
    scannedQty: 0,
    invoiceId: '',
    barcode1: '',
    shipperUom: 0,
    boxUom: 0,
    stripUom: 0,
    division: '',
    barcode2: '',
    optional1: '',
    optional2: '',
    mfgDate: '',
    isUpdated: 0,
    scanStatus: ScanStatus.defaultStatus,
    packageType: "Strip",
    fuzzyAdded: 0,
  );

  Map<String, dynamic> toJson() => {
    "product_id": productId,
    "product_name": productName,
    "batch_number": batchNumber,
    "expiry_date": expiryDate,
    "mrp": mrp,
    "actual_qty": actualQty,
    "scanned_qty": scannedQty,
    "invoice_id": invoiceId,
    "shipper_uom": shipperUom,
    "box_uom": boxUom,
    "strip_uom": stripUom,
    "division": division,
    "barcode1": barcode1,
    "barcode2": barcode2,
    "optional1": optional1,
    "optional2": optional2,
    "mfg_date": mfgDate,
    "is_updated": isUpdated,
    "package_type": packageType,
    "fuzzy_added": fuzzyAdded,
    "scan_status": scanStatus.value,
  };

  /// productColor : returns color based on scannedQty and actualQty
  /// - If scannedQty == 0 : Light Surface Color
  /// - If scannedQty > actualQty : Orange Color
  /// - If scannedQty <= actualQty : Green Color
  /// Returns: Color(Background Color), Color(Border Color)
  (Color, Color) get productColor {
    if (manuallyAdded) {
      return (AppState.appColor.errorBase.withValues(alpha: .1), AppState.appColor.errorBase);
    } else if (scannedQty == 0) {
      return (AppState.appColor.surfaceLight, AppState.appColor.transparent);
    } else if (scannedQty < actualQty) {
      return (AppState.appColor.warningAlternate, AppState.appColor.warningBase);
    } else if (scannedQty == actualQty) {
      return (AppState.appColor.successBase.withValues(alpha: .3), AppState.appColor.successBase);
    } else if (scannedQty > actualQty) {
      return (AppState.appColor.grey400.withValues(alpha: .3), AppState.appColor.grey400);
    } else {
      return (AppState.appColor.surfaceLight, AppState.appColor.transparent);
    }
  }

  bool get manuallyAdded => scanStatus == ScanStatus.manual;
}
