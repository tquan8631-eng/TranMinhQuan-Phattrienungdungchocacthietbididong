import 'package:dio/dio.dart';
import '../models/auth_user.dart';
import '../utils/constants.dart';

class AuthApiService {
  late final Dio _dio;

  AuthApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.timeout,
        receiveTimeout: AppConstants.timeout,
        sendTimeout: AppConstants.timeout,
        headers: {'Content-Type': 'application/json'},
        validateStatus: (status) => status != null && status < 500,
      ),
    );
  }

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await _dio.post('/register', data: {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
    });

    return _parseAuthResponse(
      res,
      requireToken: false,
    );
  }

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post('/login', data: {
      'email': email.trim(),
      'password': password,
    });

    return _parseAuthResponse(
      res,
      requireToken: true,
    );
  }

  // GOOGLE LOGIN:
  // Chỉ dùng ở trang Login.
  // Nếu tài khoản Google chưa có trong database thì backend phải báo lỗi.
  Future<AuthUser> loginGoogle(String idToken) async {
    final res = await _dio.post('/google-login', data: {
      'idToken': idToken,
    });

    return _parseAuthResponse(
      res,
      requireToken: true,
    );
  }

  // GOOGLE REGISTER:
  // Chỉ dùng ở trang Sign up.
  // Nếu đăng ký thành công thì không bắt buộc backend trả token.
  Future<AuthUser> registerGoogle(String idToken) async {
    final res = await _dio.post('/google-register', data: {
      'idToken': idToken,
    });

    return _parseAuthResponse(
      res,
      requireToken: false,
    );
  }

  // FACEBOOK LOGIN:
  // Chỉ dùng ở trang Login.
  Future<AuthUser> loginFacebook(String idToken) async {
    final res = await _dio.post('/facebook-login', data: {
      'idToken': idToken,
    });

    return _parseAuthResponse(
      res,
      requireToken: true,
    );
  }

  // FACEBOOK REGISTER:
  // Chỉ dùng ở trang Sign up.
  Future<AuthUser> registerFacebook(String idToken) async {
    final res = await _dio.post('/facebook-register', data: {
      'idToken': idToken,
    });

    return _parseAuthResponse(
      res,
      requireToken: false,
    );
  }

  AuthUser _parseAuthResponse(
    Response<dynamic> res, {
    required bool requireToken,
  }) {
    if (res.statusCode == null ||
        res.statusCode! < 200 ||
        res.statusCode! >= 300) {
      throw Exception(
        _extractError(
          res.data,
          fallback: 'Lỗi server: ${res.statusCode}',
        ),
      );
    }

    if (res.data is Map<String, dynamic>) {
      final user = AuthUser.fromJson(res.data as Map<String, dynamic>);

      if (requireToken && user.token.isEmpty) {
        throw Exception('Backend không trả về token. Kiểm tra API response.');
      }

      return user;
    }

    throw Exception(
      _extractError(
        res.data,
        fallback: 'Dữ liệu backend không hợp lệ',
      ),
    );
  }

  String _extractError(dynamic data, {required String fallback}) {
    if (data == null) return fallback;

    if (data is String && data.trim().isNotEmpty) {
      return data;
    }

    if (data is Map) {
      for (final key in ['message', 'error', 'detail']) {
        final value = data[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString();
        }
      }
    }
  
    return fallback;
  }
}