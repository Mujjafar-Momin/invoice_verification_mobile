class ReqScannedResult {
  final String? batchNumber;
  final String? mrp;
  final String? expiryDate;
  final String? mfgDate;
  final String? imagePath;
  final String? packageType;
  final String? scanStatus;

  ReqScannedResult({
    this.batchNumber,
    this.packageType,
    this.mrp,
    this.expiryDate,
    this.mfgDate,
    this.imagePath,
    this.scanStatus,
  });

  /// Factory constructor to create from a Map
  factory ReqScannedResult.fromMap(Map<String, dynamic> map) {
    return ReqScannedResult(
      batchNumber: map['batch'] as String?,
      mrp: map['mrp'] as String?,
      expiryDate: map['expiry'] as String?,
      mfgDate: map['mfg'] as String?,
      imagePath: map['imagePath'] as String?,
      packageType: map['package_type'] as String?,
      scanStatus: map['scan_status'] as String?,
    );
  }

  /// Optional: convert back to Map if needed
  Map<String, dynamic> toMap() {
    return {
      'batch': batchNumber,
      'mrp': mrp,
      'expiry': expiryDate,
      'mfg': mfgDate,
      'imagePath': imagePath,
      'package_type': packageType,
      'scan_status': scanStatus,
    };
  }
}
