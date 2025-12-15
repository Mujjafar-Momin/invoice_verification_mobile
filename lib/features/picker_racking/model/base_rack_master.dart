import 'dart:convert';

ResBaseRackMaster baseRackMasterFromJson(String str) => ResBaseRackMaster.fromJson(json.decode(str));

String baseRackMasterToJson(ResBaseRackMaster data) => json.encode(data.toJson());

class ResBaseRackMaster {
  String status;
  String message;
  int page;
  int pageSize;
  int total;
  List<ResRackMaster> racks;

  ResBaseRackMaster({
    required this.status,
    required this.message,
    required this.page,
    required this.pageSize,
    required this.total,
    required this.racks,
  });

  factory ResBaseRackMaster.fromJson(Map<String, dynamic> json) => ResBaseRackMaster(
    status: json["status"] ?? "",
    message: json["message"] ?? "",
    page: json["page"] ?? 0,
    pageSize: json["page_size"] ?? 0,
    total: json["total"] ?? 0,
    racks: json["data"] != null ? List<ResRackMaster>.from(json["data"].map((x) => ResRackMaster.fromJson(x))) : [],
  );

  factory ResBaseRackMaster.empty() =>
      ResBaseRackMaster(status: '', message: '', page: 0, pageSize: 0, total: 0, racks: []);

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "page": page,
    "page_size": pageSize,
    "total": total,
    "data": List<dynamic>.from(racks.map((x) => x.toJson())),
  };
}

class ResRackMaster {
  int id;
  String rackNo;
  String rackName;
  String userAssigned;
  String updatedAt;

  ResRackMaster({
    required this.id,
    required this.rackNo,
    required this.rackName,
    required this.userAssigned,
    required this.updatedAt,
  });

  factory ResRackMaster.fromJson(Map<String, dynamic> json) => ResRackMaster(
    id: json["id"] ?? '',
    rackNo: json["rack_no"] ?? '',
    rackName: json["rack_name"] ?? '',
    userAssigned: json["user_assigned"] != null ? json["user_assigned"].toString() : "",
    updatedAt: json["updated_at"] ?? "",
  );

  factory ResRackMaster.empty() => ResRackMaster(id: 0, rackNo: '', rackName: '', userAssigned: '', updatedAt: '');

  Map<String, dynamic> toJson() => {
    "id": id,
    "rack_no": rackNo,
    "rack_name": rackName,
    "user_assigned": userAssigned,
    "updated_at": updatedAt,
  };
}
