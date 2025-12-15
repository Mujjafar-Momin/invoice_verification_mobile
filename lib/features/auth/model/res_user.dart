import 'package:invoice_verification_mobile/core/core.dart';

class ResBaseModel {
  String? status;
  ResUser? resUser;
  JsonPayLoad? data;
  JsonPayLoad? product;
  String? message;

  ResBaseModel({this.status, this.resUser, this.message, this.data, this.product});

  factory ResBaseModel.fromJson(Map<String, dynamic> json) => ResBaseModel(
    status: json["status"],
    resUser: json["data"] == null ? null : ResUser.fromJson(json["data"]),
    data: json["data"] == null ? null : json["data"],
    product: json["product"] == null ? null : json["product"],
    message: json["message"],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": resUser != null ? resUser?.toJson() : data,
    "message": message,
    'product': product,
  };
}

class ResUser {
  String? token;
  ResProvider? provider;
  int? scanCount;
  String? expiryDate;
  String? accessToken;
  String? refreshToken;
  int? userId;
  String? email;

  ResUser({
    this.token,
    this.provider,
    this.scanCount,
    this.expiryDate,
    this.accessToken,
    this.refreshToken,
    this.userId,
    this.email,
  });

  factory ResUser.fromJson(Map<String, dynamic> json) => ResUser(
    token: json["token"],
    provider: json["provider"] == null ? null : ResProvider.fromJson(json["provider"]),
    scanCount: json["scanCount"],
    expiryDate: json["expiryDate"],
    accessToken: json["access_token"],
    refreshToken: json["refresh_token"],
    userId: json["user_id"],
    email: json["email"],
  );

  Map<String, dynamic> toJson() => {
    "token": token,
    "provider": provider?.toJson(),
    "scanCount": scanCount,
    "expiryDate": expiryDate,
    "access_token": accessToken,
    "refresh_token": refreshToken,
    "user_id": userId,
    "email": email,
  };
}

class ResProvider {
  String? userName;
  String? name;
  String? address;
  String? phone1;
  String? phone2;
  String? email1;
  String? email2;
  String? gst;
  String? pan;
  String? dl1;
  String? dl2;
  String? dl3;
  String? dl4;
  String? erpCode;
  String? uiVersion;
  String? exeVersion;
  String? latestExeVersion;
  String? exeUrl;
  String? clientId;
  String? installationId;
  String? type;
  String? password;
  String? activeSessionToken;
  String? city;
  String? state;
  String? pinCode;
  String? paymentStatus;
  int? licenseCount;
  bool? isActive;
  bool? deleted;
  DateTime? createdOn;
  DateTime? registeredOn;
  String? id;
  int? v;

  ResProvider({
    this.userName,
    this.name,
    this.address,
    this.phone1,
    this.phone2,
    this.email1,
    this.email2,
    this.gst,
    this.pan,
    this.dl1,
    this.dl2,
    this.dl3,
    this.dl4,
    this.erpCode,
    this.uiVersion,
    this.exeVersion,
    this.latestExeVersion,
    this.exeUrl,
    this.clientId,
    this.installationId,
    this.type,
    this.password,
    this.activeSessionToken,
    this.city,
    this.state,
    this.pinCode,
    this.paymentStatus,
    this.licenseCount,
    this.isActive,
    this.deleted,
    this.createdOn,
    this.registeredOn,
    this.id,
    this.v,
  });

  factory ResProvider.fromJson(Map<String, dynamic> json) => ResProvider(
    userName: json["userName"],
    name: json["name"],
    address: json["address"],
    phone1: json["phone1"],
    phone2: json["phone2"],
    email1: json["email1"],
    email2: json["email2"],
    gst: json["gst"],
    pan: json["pan"],
    dl1: json["dl1"],
    dl2: json["dl2"],
    dl3: json["dl3"],
    dl4: json["dl4"],
    erpCode: json["erpCode"],
    uiVersion: json["ui_version"],
    exeVersion: json["exe_version"],
    latestExeVersion: json["latest_exe_version"],
    exeUrl: json["exe_url"],
    clientId: json["clientId"],
    installationId: json["installationId"],
    type: json["type"],
    password: json["password"],
    activeSessionToken: json["activeSessionToken"],
    city: json["city"],
    state: json["state"],
    pinCode: json["pinCode"],
    paymentStatus: json["paymentStatus"],
    licenseCount: json["licenseCount"],
    isActive: json["isActive"],
    deleted: json["deleted"],
    createdOn: json["createdOn"] == null ? null : DateTime.parse(json["createdOn"]),
    registeredOn: json["registeredOn"] == null ? null : DateTime.parse(json["registeredOn"]),
    id: json["_id"],
    v: json["__v"],
  );

  Map<String, dynamic> toJson() => {
    "userName": userName,
    "name": name,
    "address": address,
    "phone1": phone1,
    "phone2": phone2,
    "email1": email1,
    "email2": email2,
    "gst": gst,
    "pan": pan,
    "dl1": dl1,
    "dl2": dl2,
    "dl3": dl3,
    "dl4": dl4,
    "erpCode": erpCode,
    "ui_version": uiVersion,
    "exe_version": exeVersion,
    "latest_exe_version": latestExeVersion,
    "exe_url": exeUrl,
    "clientId": clientId,
    "installationId": installationId,
    "type": type,
    "password": password,
    "activeSessionToken": activeSessionToken,
    "city": city,
    "state": state,
    "pinCode": pinCode,
    "paymentStatus": paymentStatus,
    "licenseCount": licenseCount,
    "isActive": isActive,
    "deleted": deleted,
    "createdOn": createdOn?.toIso8601String(),
    "registeredOn": registeredOn?.toIso8601String(),
    "_id": id,
    "__v": v,
  };
}
