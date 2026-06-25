import 'package:equatable/equatable.dart';

class Device extends Equatable {
  const Device({required this.id, this.platform, this.appVersion});

  final String id;
  final String? platform;
  final String? appVersion;

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: (json['id'] as String?) ?? '',
      platform: json['platform'] as String?,
      appVersion: json['appVersion'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'platform': platform,
      'appVersion': appVersion,
    };
  }

  @override
  List<Object?> get props => <Object?>[id, platform, appVersion];
}