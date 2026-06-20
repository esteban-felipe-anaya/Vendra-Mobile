import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/env.dart';

/// Typed-ish Dio client for the Vendra Spring Boot API. Attaches the Supabase JWT
/// on every request so the backend verifies + authorizes by role. No mock data.
///
/// (Models are hand-written in lib/data/models; for a fully generated client run
/// `dart run build_runner` with retrofit — wired in a later pass. The endpoints
/// here mirror docs/openapi.json exactly.)
class ApiClient {
  ApiClient() : _dio = Dio(BaseOptions(baseUrl: Env.apiBaseUrl)) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = Supabase.instance.client.auth.currentSession?.accessToken;
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;

  // ---- public catalog ----
  Future<List<dynamic>> categories() async =>
      (await _dio.get('/api/v1/categories')).data as List<dynamic>;

  Future<List<dynamic>> shops() async =>
      (await _dio.get('/api/v1/shops')).data as List<dynamic>;

  Future<List<dynamic>> products({String? category, String? shop, String? q}) async =>
      (await _dio.get('/api/v1/products', queryParameters: {
        if (category != null) 'category': category,
        if (shop != null) 'shop': shop,
        if (q != null) 'q': q,
      }))
          .data as List<dynamic>;

  Future<Map<String, dynamic>> product(String id) async =>
      (await _dio.get('/api/v1/products/$id')).data as Map<String, dynamic>;

  // ---- cart + checkout (customer) ----
  Future<Map<String, dynamic>> cart() async =>
      (await _dio.get('/api/v1/cart')).data as Map<String, dynamic>;

  Future<Map<String, dynamic>> addToCart(String productId, {String? variantId, int quantity = 1}) async =>
      (await _dio.post('/api/v1/cart/items', data: {
        'productId': productId,
        'variantId': variantId,
        'quantity': quantity,
      }))
          .data as Map<String, dynamic>;

  Future<Map<String, dynamic>> checkout(String addressId, {String? promoCode}) async =>
      (await _dio.post('/api/v1/checkout', data: {
        'addressId': addressId,
        'promoCode': promoCode,
      }))
          .data as Map<String, dynamic>;

  // ---- orders (customer) ----
  Future<List<dynamic>> myOrders() async =>
      (await _dio.get('/api/v1/orders')).data as List<dynamic>;

  Future<Map<String, dynamic>> order(String id) async =>
      (await _dio.get('/api/v1/orders/$id')).data as Map<String, dynamic>;

  // ---- courier ----
  Future<void> setAvailability(String availability) async =>
      _dio.put('/api/v1/courier/availability', data: {'availability': availability});

  Future<List<dynamic>> offers() async =>
      (await _dio.get('/api/v1/courier/offers')).data as List<dynamic>;

  Future<List<dynamic>> courierDeliveries() async =>
      (await _dio.get('/api/v1/courier/deliveries')).data as List<dynamic>;

  Future<Map<String, dynamic>> acceptOffer(String deliveryId) async =>
      (await _dio.post('/api/v1/courier/offers/$deliveryId/accept')).data as Map<String, dynamic>;

  Future<Map<String, dynamic>> advanceDelivery(String deliveryId, String to) async =>
      (await _dio.post('/api/v1/courier/deliveries/$deliveryId/transition', data: {'to': to}))
          .data as Map<String, dynamic>;

  Future<void> postLocation(String deliveryId, double lat, double lng, {double? heading}) async =>
      _dio.post('/api/v1/courier/deliveries/$deliveryId/location',
          data: {'lat': lat, 'lng': lng, 'heading': heading});

  // ---- me ----
  Future<Map<String, dynamic>> me() async =>
      (await _dio.get('/api/v1/me')).data as Map<String, dynamic>;
}
