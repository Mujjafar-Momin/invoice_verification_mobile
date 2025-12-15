class ResHealth {
  String? status;
  String? version;
  DateTime? time;
  String? service;
  String? message;

  ResHealth({this.status, this.version, this.time, this.service, this.message});

  factory ResHealth.fromJson(Map<String, dynamic> json) => ResHealth(
    status: json["status"],
    version: json["version"],
    time: json["time"] == null ? null : DateTime.parse(json["time"]),
    service: json["service"],
    message: json["message"],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "version": version,
    "time": time?.toIso8601String(),
    "service": service,
    "message": message,
  };
}
