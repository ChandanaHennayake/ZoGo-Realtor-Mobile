import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';

class AgreementModel {
  final String id;
  final String type;
  final String title;
  final String version;
  final String content;

  const AgreementModel({
    required this.id,
    required this.type,
    required this.title,
    required this.version,
    required this.content,
  });

  factory AgreementModel.fromJson(Map<String, dynamic> json) {
    return AgreementModel(
      id: (json['id'] ?? json['Id'] ?? '').toString(),
      type: (json['type'] ?? json['Type'] ?? '').toString(),
      title: (json['title'] ?? json['Title'] ?? 'Agreement').toString(),
      version: (json['version'] ?? json['Version'] ?? '1.0').toString(),
      content: (json['content'] ?? json['Content'] ?? '').toString(),
    );
  }
}

class AgreementService {
  final Dio _dio;

  AgreementService([Dio? dio])
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                validateStatus: (status) => status != null && status < 500,
              ),
            );

  Future<AgreementModel> getAgreementByType(String type) async {
    try {
      final response = await _dio.get(ApiConstants.agreementByType(type));
      if (response.statusCode == 200) {
        final resData = response.data;
        final data = resData is Map && resData.containsKey('data') && resData['data'] != null
            ? resData['data']
            : resData;
        return AgreementModel.fromJson(Map<String, dynamic>.from(data as Map));
      }
      throw Exception('Failed to load $type agreement (HTTP ${response.statusCode})');
    } on DioException catch (e) {
      debugPrint('DioException fetching $type agreement: $e');
      throw Exception('Could not load $type agreement. Check server connection.');
    }
  }
}

