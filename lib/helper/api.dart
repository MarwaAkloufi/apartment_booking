import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

class Api {
  Future<dynamic> get({required String url, @required String? token, required Map<String, String> queryParams}) async {
    Map<String, String> headers = {
      'Accept': 'application/json',
    };

    if (token != null) {
      headers.addAll({
        'Authorization': 'Bearer $token',
      });
    }
    Uri uri = Uri.parse(url);
    if (queryParams.isNotEmpty) {
      uri = uri.replace(queryParameters: queryParams);
    }

    try {
      print('🌐 GET Request to: ${uri.toString()}');
      print('📤 Headers: $headers');

      http.Response response = await http.get(uri, headers: headers);
      print('📥 Response status ${response.statusCode}');
      print('📏 Response body length: ${response.body.length}');

      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          print('⚠️ Response body is empty');
          return {'data': []};
        }

        try {
          String preview = response.body.length > 500
              ? response.body.substring(0, 500) + '...'
              : response.body;
          print('🔍 Response preview: $preview');

          var decoded = jsonDecode(response.body);

          return decoded;
        } catch (e) {
          print('❌ خطأ في الترميز: $e');
          print('📄 Response body: ${response.body}');
          return {'data': []};
        }
      } else {
        print('❌ خطأ HTTP: ${response.statusCode}');
        print('📄 Response: ${response.body}');
        throw Exception('هناك مشكلة مع الحالة ${response.statusCode}');
      }
    } catch (e) {
      print('❌ API Error: $e');
      rethrow;
    }
  }


  ////////////////////////////البحث

 static const String baseUrl = 'http://10.63.177.151:8000/api';

  // في Api.dart أضيفي هالدالة:
  Future<dynamic> searchApartments({required String city, String? token}) async {
    Map<String, String> headers = {
      'Accept': 'application/json',
    };

    if (token != null) {
      headers.addAll({'Authorization': 'Bearer $token'});
    }

    try {
      Uri uri = Uri.parse('$baseUrl/SearchByCity').replace(
          queryParameters: {'city': city}
      );

      print('🔍 Search Request to: ${uri.toString()}');

      http.Response response = await http.get(uri, headers: headers);
      print('📥 Response status ${response.statusCode}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Search failed with status: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Search API Error: $e');
      rethrow;
    }
  }














}



















