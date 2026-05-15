import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../constants/app_constants.dart';

/// Typed exceptions for precise error handling in the UI layer.
class NetworkException implements Exception {
  final String message;
  final int? statusCode;
  const NetworkException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ProductService {
  ProductService._internal();
  static final ProductService _instance = ProductService._internal();
  factory ProductService() => _instance;

  final _client = http.Client();

  /// Fetches all products with auto-retry (up to [AppConstants.maxRetries] times).
  Future<List<Product>> fetchProducts() async {
    NetworkException? lastError;

    for (int attempt = 1; attempt <= AppConstants.maxRetries; attempt++) {
      try {
        final uri = Uri.parse(
          '${AppConstants.baseUrl}${AppConstants.productsEndpoint}',
        );
        final response = await _client.get(uri).timeout(
          const Duration(seconds: AppConstants.requestTimeoutSeconds),
        );

        if (response.statusCode == 200) {
          final List<dynamic> data = json.decode(response.body);
          return data
              .map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList();
        }

        if (response.statusCode >= 500) {
          lastError = NetworkException(
            'Server is unavailable (${response.statusCode}). Retrying…',
            statusCode: response.statusCode,
          );
          // Retry on 5xx
        } else {
          throw NetworkException(
            'Request failed with status ${response.statusCode}.',
            statusCode: response.statusCode,
          );
        }
      } on SocketException {
        lastError = const NetworkException(
          'No internet connection.\nPlease check your network and try again.',
        );
      } on HttpException {
        lastError = const NetworkException(
          'Could not reach the server.\nPlease try again later.',
        );
      } on FormatException {
        throw const NetworkException(
          'Received invalid data from server.',
        );
      } on NetworkException {
        rethrow;
      } catch (e) {
        lastError = NetworkException('Unexpected error: ${e.toString()}');
      }

      if (attempt < AppConstants.maxRetries) {
        await Future.delayed(Duration(seconds: attempt));
      }
    }

    throw lastError ??
        const NetworkException(
          'Failed after ${AppConstants.maxRetries} attempts.\nPlease try again.',
        );
  }

  void dispose() => _client.close();
}
