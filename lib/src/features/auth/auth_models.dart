import '../../core/api/json.dart';

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.timeZone,
  });

  final String name;
  final String email;
  final String timeZone;

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: asString(json['name']),
    email: asString(json['email']),
    timeZone: asString(json['time_zone'], 'Asia/Jakarta'),
  );
}
