import 'dart:io';
import 'package:flutter/foundation.dart';
import '../storage/secure_storage_service.dart';

class ApiConstants {
  static const String defaultBaseUrl = 'https://zogo-realtor.onrender.com';

  static const List<String> candidateBaseUrls = [
    defaultBaseUrl,
    'http://172.20.10.5:5000',
    'http://127.0.0.1:5000',
    'http://10.88.120.76:5000',
    'http://10.0.2.2:5000',
    'http://192.168.0.200:5000',
  ];

  static const List<String> _legacyLocalUrls = [
    'http://172.20.10.5:5000',
    'http://127.0.0.1:5000',
    'http://10.88.120.76:5000',
    'http://10.0.2.2:5000',
    'http://192.168.0.200:5000',
    'http://localhost:5000',
  ];

  static String _currentBaseUrl = defaultBaseUrl;

  static String get baseUrl => _currentBaseUrl;

  static String _normalizeUrl(String url) =>
      url.trim().replaceFirst(RegExp(r'/+$'), '');

  static Future<void> init() async {
    try {
      final saved = await SecureStorageService().getServerUrl();
      final normalized = saved == null ? '' : _normalizeUrl(saved);
      if (normalized.isNotEmpty && !_legacyLocalUrls.contains(normalized)) {
        _currentBaseUrl = normalized;
        debugPrint('ApiConstants: Active server URL -> $_currentBaseUrl');
      } else {
        _currentBaseUrl = defaultBaseUrl;
        if (_legacyLocalUrls.contains(normalized)) {
          await SecureStorageService().setServerUrl(defaultBaseUrl);
        }
      }
    } catch (e) {
      debugPrint('ApiConstants: Error loading server URL: $e');
      _currentBaseUrl = defaultBaseUrl;
    }

    // Wait briefly for auto-probe so the first API call uses a working endpoint
    await probeAndAutoSwitch();
  }

  /// Probes candidate URLs in parallel and switches to the first responding endpoint
  static Future<String?> probeAndAutoSwitch() async {
    if (await pingUrl(_currentBaseUrl)) {
      return _currentBaseUrl;
    }

    final candidates = candidateBaseUrls.where((c) => c != _currentBaseUrl).toList();
    if (candidates.isEmpty) return null;

    final results = await Future.wait(
      candidates.map((candidate) async {
        final ok = await pingUrl(candidate);
        return ok ? candidate : null;
      }),
    );

    final working = results.whereType<String>().firstOrNull;
    if (working != null) {
      debugPrint('ApiConstants: Auto-switched server URL from $_currentBaseUrl to $working');
      await setBaseUrl(working);
      return working;
    }

    return null;
  }

  /// Pings a server URL to test responsiveness
  static Future<bool> pingUrl(String url) async {
    final normalized = _normalizeUrl(url);
    final isHttps = normalized.startsWith('https://');
    final client = HttpClient()
      ..connectionTimeout = Duration(milliseconds: isHttps ? 6000 : 1200);
    try {
      final uri = Uri.parse('$normalized/api/v1/health');
      final req = await client.getUrl(uri);
      final resp = await req.close().timeout(
            Duration(milliseconds: isHttps ? 8000 : 1500),
          );
      return resp.statusCode >= 200 && resp.statusCode < 500;
    } catch (_) {
      return false;
    } finally {
      client.close(force: true);
    }
  }

  static Future<void> setBaseUrl(String url) async {
    _currentBaseUrl = _normalizeUrl(url);
    try {
      await SecureStorageService().setServerUrl(_currentBaseUrl);
      debugPrint('ApiConstants: Updated server URL -> $_currentBaseUrl');
    } catch (e) {
      debugPrint('ApiConstants: Error saving server URL: $e');
    }
  }

  static const String login = '/api/Auth/login';
  static const String register = '/api/Auth/register';
  static const String googleLogin = '/api/Auth/google';
  static const String agreements = '/api/v1/agreements';
  static String agreementByType(String type) => '/api/v1/agreements/$type';

  // Buyer endpoints
  static const String buyerProperties = '/api/v1/buyer/properties';
  static const String buyerFavorites = '/api/v1/buyer/favorites';
  static const String buyerInterests = '/api/v1/buyer/property-interests';
  static const String buyerInteractions = '/api/v1/buyer/property-interactions';
  static const String visits = '/api/v1/visits';
  static const String myVisits = '/api/v1/visits/my';
  static const String offers = '/api/v1/offers';
  static const String myOffers = '/api/v1/offers/my';
  static const String sellerOffers = '/api/v1/offers/seller/my';
  static const String transactions = '/api/v1/transactions';
  static const String notifications = '/api/v1/notifications';
  static const String notificationsUnreadCount = '/api/v1/notifications/unread-count';
  static const String notificationsReadAll = '/api/v1/notifications/read-all';

  // Agent endpoints
  static const String agentDashboard = '/api/v1/agent/dashboard';
  static const String agentInterestedProperties = '/api/v1/agent/properties/interested';
  static const String agentPendingVisits = '/api/v1/agent/visits/pending';
  static const String agentPendingDocuments = '/api/v1/agent/documents/pending';
  static const String agentTerritoryProperties = '/api/v1/agent/territory/properties';
  static const String agentVisits = '/api/v1/visits/agent';
  static String agentMarkVisited(String propertyId) => '/api/v1/agent/properties/$propertyId/visit';
  static String agentMarkVisitRequested(String propertyId) => '/api/v1/agent/properties/$propertyId/visit-request';
  static String agentMarkDocumentsRequested(String propertyId) => '/api/v1/agent/properties/$propertyId/documents-request';
  static String agentMarkFinalOffer(String propertyId) => '/api/v1/agent/properties/$propertyId/final-offer';

  // Admin & Review endpoints
  static const String adminProperties = '/api/v1/admin/properties';
  static String adminPropertyReview(String id) => '/api/v1/admin/properties/$id';
  static String adminPropertyStartReview(String id) => '/api/v1/admin/properties/$id/start-review';
  static String adminPropertyApprove(String id) => '/api/v1/admin/properties/$id/approve';
  static String adminPropertyRequestChanges(String id) => '/api/v1/admin/properties/$id/request-changes';
  static String adminPropertyReject(String id) => '/api/v1/admin/properties/$id/reject';
  static const String adminTransactions = '/api/v1/admin/transactions';
  static const String adminCommissions = '/api/v1/admin/transactions/commissions';
}