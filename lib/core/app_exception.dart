class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
 
String firebaseMessage(String code) => switch (code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' =>
        'Утас эсвэл нууц үг буруу',
      'email-already-in-use' => 'Энэ утас бүртгэлтэй байна',
      'too-many-requests' => 'Олон удаа оролдлоо. Түр хүлээгээд дахин оролдоно уу',
      'network-request-failed' ||
      'unavailable' =>
        'Интернэт холболтоо шалгана уу',
      'permission-denied' => 'Танд энэ үйлдлийг хийх эрх алга',
      _ => 'Алдаа гарлаа ($code)',
    };
