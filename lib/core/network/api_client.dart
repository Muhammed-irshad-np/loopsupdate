import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'dart:convert';
import 'dart:async';
import 'package:f2cflutter/core/constants/app_constants.dart';

class ApiService {
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  //API GET METHOD
  Future<dynamic> get(String url, {Map<String, String>? headers}) async {
    final String token = await storage.read(key: "token") ?? "";
    debugPrint('Hitting GET API ${Uri.parse(baseFullUrl + apiUrl + url)}');
    dynamic responseJson;

    try {
      final response = await http.get(
        Uri.parse(baseFullUrl + apiUrl + url),
        headers: headers ??
            {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': token,
            },
      ).timeout(const Duration(seconds: 30));
      responseJson = _response(response);
    } on SocketException catch (e) {
      log('SocketException in GET: $e');
      final Map<String, dynamic> check = {
        "error": 'No internet connection. Please check your network.',
      };
      return Response(jsonEncode(check), 503);
    } on TimeoutException catch (e) {
      log('TimeoutException in GET: $e');
      final Map<String, dynamic> check = {
        "error": 'Request timed out. Please try again.',
      };
      return Response(jsonEncode(check), 408);
    } on HttpException catch (e) {
      log('HttpException in GET: $e');
      final Map<String, dynamic> check = {
        "error": 'HTTP error: ${e.message}',
      };
      return Response(jsonEncode(check), 500);
    } on FormatException catch (e) {
      log('FormatException in GET: $e');
      final Map<String, dynamic> check = {
        "error": 'Invalid response format',
      };
      return Response(jsonEncode(check), 400);
    } catch (e) {
      log('Unexpected error in GET: $e');
      final Map<String, dynamic> check = {
        "error": 'Something went wrong. Please try again later.',
      };
      return Response(jsonEncode(check), 500);
    }
    return responseJson;
  }

  //API POST METHOD
  Future<dynamic> post(
    String url,
    Object? body, {
    Map<String, String>? headers,
  }) async {
    final String? token = await storage.read(key: "token");
    debugPrint('Hitting POST API ${Uri.parse(baseFullUrl + apiUrl + url)}');
    debugPrint('HEADERS $headers');
    debugPrint('BODY $body');
    dynamic responseJson;

    try {
      final response = await http.post(
        Uri.parse(baseFullUrl + apiUrl + url),
        headers: headers ??
            {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': token != null ? 'Bearer $token' : '',
            },
        body: body,
      ).timeout(const Duration(seconds: 30));
      responseJson = _response(response);
    } on SocketException catch (e) {
      log('SocketException in POST: $e');
      final Map<String, dynamic> check = {
        "error": 'No internet connection. Please check your network.',
      };
      return Response(jsonEncode(check), 503);
    } on TimeoutException catch (e) {
      log('TimeoutException in POST: $e');
      final Map<String, dynamic> check = {
        "error": 'Request timed out. Please try again.',
      };
      return Response(jsonEncode(check), 408);
    } on HttpException catch (e) {
      log('HttpException in POST: $e');
      final Map<String, dynamic> check = {
        "error": 'HTTP error: ${e.message}',
      };
      return Response(jsonEncode(check), 500);
    } on FormatException catch (e) {
      log('FormatException in POST: $e');
      final Map<String, dynamic> check = {
        "error": 'Invalid response format',
      };
      return Response(jsonEncode(check), 400);
    } catch (e) {
      log('Unexpected error in POST: $e');
      final Map<String, dynamic> check = {
        "error": 'Something went wrong. Please try again later.',
      };
      return Response(jsonEncode(check), 500);
    }
    return responseJson;
  }

  //API PUT METHOD
  Future<dynamic> put(String url, Object? body) async {
    final String? token = await storage.read(key: "token");
    debugPrint('Hitting PUT API ${Uri.parse(baseFullUrl + apiUrl + url)}');
    dynamic responseJson;
    try {
      final response = await http.put(
        Uri.parse(baseFullUrl + apiUrl + url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': token != null ? 'Bearer $token' : '',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 30));
      responseJson = _response(response);
    } on SocketException catch (e) {
      log('SocketException in PUT: $e');
      final Map<String, dynamic> check = {
        "error": 'No internet connection. Please check your network.',
      };
      return Response(jsonEncode(check), 503);
    } on TimeoutException catch (e) {
      log('TimeoutException in PUT: $e');
      final Map<String, dynamic> check = {
        "error": 'Request timed out. Please try again.',
      };
      return Response(jsonEncode(check), 408);
    } on HttpException catch (e) {
      log('HttpException in PUT: $e');
      final Map<String, dynamic> check = {
        "error": 'HTTP error: ${e.message}',
      };
      return Response(jsonEncode(check), 500);
    } on FormatException catch (e) {
      log('FormatException in PUT: $e');
      final Map<String, dynamic> check = {
        "error": 'Invalid response format',
      };
      return Response(jsonEncode(check), 400);
    } catch (e) {
      log('Unexpected error in PUT: $e');
      final Map<String, dynamic> check = {
        "error": 'Something went wrong. Please try again later.',
      };
      return Response(jsonEncode(check), 500);
    }
    return responseJson;
  }

  //API DELETE METHOD
  Future<dynamic> delete(String url, {Object? body}) async {
    final String? token = await storage.read(key: "token");
    debugPrint('Hitting DELETE API ${Uri.parse(baseFullUrl + apiUrl + url)}');
    dynamic responseJson;
    try {
      final response = await http.delete(
        Uri.parse(baseFullUrl + apiUrl + url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': token != null ? 'Bearer $token' : '',
        },
        body: body != null ? jsonEncode(body) : null,
      ).timeout(const Duration(seconds: 30));
      responseJson = _response(response);
    } on SocketException catch (e) {
      log('SocketException in DELETE: $e');
      final Map<String, dynamic> check = {
        "error": 'No internet connection. Please check your network.',
      };
      return Response(jsonEncode(check), 503);
    } on TimeoutException catch (e) {
      log('TimeoutException in DELETE: $e');
      final Map<String, dynamic> check = {
        "error": 'Request timed out. Please try again.',
      };
      return Response(jsonEncode(check), 408);
    } on HttpException catch (e) {
      log('HttpException in DELETE: $e');
      final Map<String, dynamic> check = {
        "error": 'HTTP error: ${e.message}',
      };
      return Response(jsonEncode(check), 500);
    } on FormatException catch (e) {
      log('FormatException in DELETE: $e');
      final Map<String, dynamic> check = {
        "error": 'Invalid response format',
      };
      return Response(jsonEncode(check), 400);
    } catch (e) {
      log('Unexpected error in DELETE: $e');
      final Map<String, dynamic> check = {
        "error": 'Something went wrong. Please try again later.',
      };
      return Response(jsonEncode(check), 500);
    }
    return responseJson;
  }

  dynamic _response(http.Response response) {
    switch (response.statusCode) {
      case 200:
        return response;
      case 201:
        return response;
      case 400:
        return response;
      case 401:
        return response;
      case 403:
        return response;
      case 404:
        return response;
      case 409:
        return response;
      case 500:
        return response;
      case 503:
        return response;
      default:
        return response;
    }
  }
}
