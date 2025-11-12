import 'package:flutter/material.dart';
import '../services/payment_service.dart';
import '../models/prediction_models.dart';

class WalletProvider with ChangeNotifier {
  final PaymentService _paymentService = PaymentService();

  double _balance = 0.0;
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  double get balance => _balance;
  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load wallet balance and transaction history
  Future<void> loadWalletData(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load balance and transactions in parallel
      final balanceFuture = _paymentService.getWalletBalance(userId);
      final transactionsFuture = _paymentService.getTransactionHistory(userId);

      final results = await Future.wait([balanceFuture, transactionsFuture]);

      _balance = results[0] as double;
      _transactions = results[1] as List<Transaction>;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add money to wallet
  Future<bool> addMoney(
      String userId, double amount, String paymentMethod) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result =
          await _paymentService.addMoney(userId, amount, paymentMethod);

      if (result['success'] == true) {
        // Reload wallet data after successful addition
        await loadWalletData(userId);
        return true;
      } else {
        _error = result['message'] ?? 'Failed to add money';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Process payment for a service
  Future<bool> processPayment(String userId, String serviceId, double amount,
      String paymentMethod) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _paymentService.processPayment(
          userId, serviceId, amount, paymentMethod);

      if (result['success'] == true) {
        // Reload wallet data after successful payment
        await loadWalletData(userId);
        return true;
      } else {
        _error = result['message'] ?? 'Payment failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Get available payment methods
  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    try {
      return await _paymentService.getPaymentMethods();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Apply coupon code
  Future<Map<String, dynamic>?> applyCoupon(
      String couponCode, double amount) async {
    try {
      return await _paymentService.applyCoupon(couponCode, amount);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Dispose of the payment service
  void dispose() {
    _paymentService.dispose();
    super.dispose();
  }
}
