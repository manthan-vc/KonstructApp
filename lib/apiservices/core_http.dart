// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:http/http.dart' as http;

// Project imports:
import 'package:konstruct/apiservices/api_services.dart';

Future<http.Response> getHttp(String url) async {
  final token = await ApiServices.accessToken();
  final response = await http.get(Uri.parse(url), headers: <String, String>{
    "Content-Type": "application/json",
    "Accept": "application/json",
    "Authorization": "Bearer $token",
  });
  if (response.statusCode == 200) {
    return response;
  } else {
    return response;
  }
}

Future<http.Response> postHttp(String url, String body) async {
  final response = await http.post(headers: <String, String>{
    "Content-Type": "application/json",
    "Accept": "application/json",
  }, Uri.parse(url), body: body);
  if (response.statusCode == 200 || response.statusCode == 201) {
    return response;
  } else {
    return response;
  }
}

Future<http.Response> postHttpToken(String url, String body) async {
  final token = await ApiServices.accessToken();
  final response = await http.post(headers: <String, String>{
    "Content-Type": "application/json",
    "Accept": "application/json",
    "Authorization": "Bearer $token",
  }, Uri.parse(url), body: body);
  if (response.statusCode == 200 || response.statusCode == 201) {
    return response;
  } else {
    return response;
  }
}

Future<http.Response> postHttpTokenAttchement(
  String url,
  Map<String, dynamic> fields,
  List<File> files,
  List<String> fileFieldNames,
) async {
  try {
    final token = await ApiServices.accessToken();

    var request = http.MultipartRequest('POST', Uri.parse(url));

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    fields.forEach((key, value) {
      if (value is List) {
        for (int i = 0; i < value.length; i++) {
          request.fields['$key[$i]'] = value[i].toString();
        }
      } else {
        request.fields[key] = value.toString();
      }
    });

    for (int i = 0; i < files.length; i++) {
      String fieldName =
          i < fileFieldNames.length ? fileFieldNames[i] : 'file$i';

      var multipartFile = await http.MultipartFile.fromPath(
        fieldName,
        files[i].path,
      );
      request.files.add(multipartFile);
    }

    final streamedResponse = await request.send();
    return await http.Response.fromStream(streamedResponse);
  } catch (e) {
    rethrow;
  }
}

Future<http.Response> patchHttp(String url, String body) async {
  final token = await ApiServices.accessToken();
  final response = await http.patch(headers: <String, String>{
    "Content-Type": "application/json",
    "Accept": "application/json",
    "Authorization": "Bearer $token",
  }, Uri.parse(url), body: body);
  if (response.statusCode == 200 || response.statusCode == 201) {
    return response;
  } else {
    return response;
  }
}

Future patchHttpTokenAttachments(
  String url,
  Map<String, String> fields,
  List<File> files,
  List<String> fileFieldNames,
) async {
  try {
    final token = await ApiServices.accessToken();

    // Create multipart request with PATCH method
    var request = http.MultipartRequest('PATCH', Uri.parse(url));

    // Add authorization header
    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    // Add text fields
    request.fields.addAll(fields);

    // Add files
    for (int i = 0; i < files.length; i++) {
      String fieldName =
          i < fileFieldNames.length ? fileFieldNames[i] : 'file$i';

      var multipartFile = await http.MultipartFile.fromPath(
        fieldName,
        files[i].path,
      );

      request.files.add(multipartFile);
    }

    // Send request and get streamed response
    var streamedResponse = await request.send();

    // Convert streamed response to regular response
    var response = await http.Response.fromStream(streamedResponse);

    return response;
  } catch (e) {
    debugPrint('Error in patchHttpTokenAttachments: $e');
    rethrow;
  }
}

Future<http.Response> getHttpBytes(String url) async {
  final token = await ApiServices.accessToken();
  final response = await http.get(
    Uri.parse(url),
    headers: <String, String>{
      "Authorization": "Bearer $token",
    },
  );
  return response;
}
