import 'dart:convert';

import 'package:invoice_verification_mobile/core/constants/endpoint_constants.dart';

ResQrData resQrDataFromJson(String str) => ResQrData.fromJson(json.decode(str));

String resQrDataToJson(ResQrData data) => json.encode(data.toJson());

class ResQrData {
  String? port;
  String? ipAddress;

  ResQrData({this.port, this.ipAddress});

  factory ResQrData.fromJson(Map<String, dynamic> json) => ResQrData(port: json["port"], ipAddress: json["ip_address"]);

  Map<String, dynamic> toJson() => {"port": port, "ip_address": ipAddress};

  String get baseUrl {
    if ((port ?? '').isNotEmpty) {
      return 'http://$ipAddress:$port' + EndpointConstants.api;
    }
    return 'https://$ipAddress' + EndpointConstants.api;
  }
}
