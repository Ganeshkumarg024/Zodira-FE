import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import '../models/prediction_models.dart';

/// Service class for payment-related operations
class PaymentService {
  final http.Client _client;

  PaymentService({http.Client? client}) : _client = client ?? http.Client();

  /// Get wallet balance for a user
  Future<double> getWalletBalance(String userId) async {
    final data = {'userId': userId};
    final response = await _apiCall('/wallet/balance', data);
    return response['balance'] ?? 0.0;
  }

  /// Add money to wallet
  Future<Map<String, dynamic>> addMoney(
    String userId,
    double amount,
    String paymentMethod,
  ) async {
    final data = {
      'userId': userId,
      'amount': amount,
      'paymentMethod': paymentMethod,
    };

    final response = await _apiCall('/wallet/add-money', data);
    return response;
  }

  /// Process payment for a service
  Future<Map<String, dynamic>> processPayment(
    String userId,
    String serviceId,
    double amount,
    String paymentMethod,
  ) async {
    final data = {
      'userId': userId,
      'serviceId': serviceId,
      'amount': amount,
      'paymentMethod': paymentMethod,
    };

    final response = await _apiCall('/payment/process', data);
    return response;
  }

  /// Get transaction history
  Future<List<Transaction>> getTransactionHistory(String userId) async {
    final data = {'userId': userId};
    final response = await _apiCall('/wallet/transactions', data);

    final transactions = response['transactions'] as List<dynamic>? ?? [];
    return transactions.map((e) => Transaction.fromJson(e)).toList();
  }

  /// Verify payment status
  Future<Map<String, dynamic>> verifyPayment(String transactionId) async {
    final data = {'transactionId': transactionId};
    final response = await _apiCall('/payment/verify', data);
    return response;
  }

  /// Get payment methods available
  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    final response = await _apiCall('/payment/methods', {});
    return List<Map<String, dynamic>>.from(response['methods'] ?? []);
  }

  /// Refund payment
  Future<Map<String, dynamic>> refundPayment(
      String transactionId, double amount) async {
    final data = {
      'transactionId': transactionId,
      'amount': amount,
    };

    final response = await _apiCall('/payment/refund', data);
    return response;
  }

  /// Get service pricing
  Future<Map<String, dynamic>> getServicePricing(String serviceId) async {
    final data = {'serviceId': serviceId};
    final response = await _apiCall('/services/pricing', data);
    return response;
  }

  /// Apply coupon code
  Future<Map<String, dynamic>> applyCoupon(
      String couponCode, double amount) async {
    final data = {
      'couponCode': couponCode,
      'amount': amount,
    };

    final response = await _apiCall('/payment/apply-coupon', data);
    return response;
  }

  /// Base API call method with error handling
  Future<Map<String, dynamic>> _apiCall(
      String endpoint, Map<String, dynamic> data) async {
    try {
      final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
      final response = await _client
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(data),
          )
          .timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
            'Payment API Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Payment Network Error: $e');
    }
  }

  /// Dispose of the HTTP client
  void dispose() {
    _client.close();
  }
}
