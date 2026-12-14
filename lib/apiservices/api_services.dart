// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:jwt_decoder/jwt_decoder.dart';

// Project imports:
import 'package:konstruct/apiservices/core_http.dart';
import 'package:konstruct/constant/application_url.dart';
import 'package:konstruct/src/login/model/token_model.dart';
import '../sessions/local_preference.dart';

class ApiServices {
  static Future<String> accessToken() async {
    final accessToken = await LocalPreference.getAccessToken();
    bool hasExpired = JwtDecoder.isExpired(accessToken);
    if (hasExpired) {
      return await accessTokenRefreshApi();
    } else {
      return accessToken;
    }
  }

  static Future<String> accessTokenRefreshApi() async {
    final refreshToken = await LocalPreference.getRefreshToken();
    try {
      String body = jsonEncode({"refresh": refreshToken});
      String url = ApplicationUrl.tokenRefresh;
      final response = await postHttp(url, body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final parsed = jsonDecode(response.body);
        RefreshModel refreshModel = RefreshModel.fromJson(parsed);
        return refreshModel.access ?? "";
      } else {
        return "";
      }
    } catch (e) {
      return "";
    }
  }
}
