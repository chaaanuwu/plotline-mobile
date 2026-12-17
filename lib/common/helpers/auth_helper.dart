import 'package:plotline_mobile/features/auth/data/sources/auth_local_data_source.dart';

class AuthHelper {
  static Future<String?> getUserId() async {
    final authLocalDataSource = AuthLocalDataSourceImpl();
    return await authLocalDataSource.getUserId();
  }
}
