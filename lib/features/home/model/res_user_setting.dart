class ResUserSettingMaster {
  String status;
  String message;
  ResUserSetting data;

  ResUserSettingMaster({required this.status, required this.message, required this.data});

  factory ResUserSettingMaster.fromJson(Map<String, dynamic> json) => ResUserSettingMaster(
    status: json["status"] ?? '',
    message: json["message"] ?? '',
    data: ResUserSetting.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {"status": status, "message": message, "data": data.toJson()};
}

class ResUserSetting {
  String id;
  bool updateQuantityEnabled;
  bool pickerEnabled;
  bool checkerEnabled;
  bool packedEnabled;
  bool rackEnabled;
  bool showProductQty;
  String updatedAt;

  ResUserSetting({
    required this.id,
    required this.updateQuantityEnabled,
    required this.pickerEnabled,
    required this.checkerEnabled,
    required this.packedEnabled,
    required this.rackEnabled,
    required this.updatedAt,
    required this.showProductQty,
  });

  factory ResUserSetting.fromJson(Map<String, dynamic> json) => ResUserSetting(
    id: json["id"] ?? '',
    updatedAt: json["updated_at"] ?? '',
    updateQuantityEnabled: json["update_quantity_enabled"] ?? false,
    pickerEnabled: json["picker_enabled"] ?? false,
    checkerEnabled: json["checker_enabled"] ?? false,
    packedEnabled: json["packed_enabled"] ?? false,
    rackEnabled: json["rack_enabled"] ?? false,
    showProductQty: json["show_actual_qty"] ?? false,
  );

  factory ResUserSetting.empty() => ResUserSetting(
    id: '',
    updateQuantityEnabled: false,
    pickerEnabled: false,
    checkerEnabled: false,
    packedEnabled: false,
    rackEnabled: false,
    showProductQty: false,
    updatedAt: '',
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "update_quantity_enabled": updateQuantityEnabled,
    "picker_enabled": pickerEnabled,
    "checker_enabled": checkerEnabled,
    "packed_enabled": packedEnabled,
    "rack_enabled": rackEnabled,
    "updated_at": updatedAt,
    "show_actual_qty": showProductQty,
  };
}
