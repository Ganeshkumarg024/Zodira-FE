import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class WalletView extends StatefulWidget {
  final dynamic profile;
  const WalletView({super.key, this.profile});

  @override
  State<WalletView> createState() => _WalletViewState();
}

class _WalletViewState extends State<WalletView> with TickerProviderStateMixin {
  late AnimationController _balanceAnimationController;
  late AnimationController _cardAnimationController;
  late Animation<double> _balanceAnimation;
  late Animation<double> _cardAnimation;

  // Firebase instances
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Wallet data
  double _currentBalance = 0.0;
  String _walletId = '';
  List<Transaction> _transactions = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _fetchWalletData();
  }

  void _initializeAnimations() {
    _balanceAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _cardAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _balanceAnimation = CurvedAnimation(
      parent: _balanceAnimationController,
      curve: Curves.easeOutBack,
    );

    _cardAnimation = CurvedAnimation(
      parent: _cardAnimationController,
      curve: Curves.easeInOut,
    );

    // Start animations
    Future.delayed(const Duration(milliseconds: 200), () {
      _balanceAnimationController.forward();
    });

    Future.delayed(const Duration(milliseconds: 400), () {
      _cardAnimationController.forward();
    });
  }

  Future<void> _fetchWalletData() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      final doc = await _firestore
          .collection('wallet')
          .doc("${widget.profile}")
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _currentBalance = (data['currentBalance'] ?? 0).toDouble();
          _walletId = data['walletId'] ?? 'ZW-000000';

          // Parse transactions
          final transactionsData = data['transactions'] as List<dynamic>? ?? [];
          _transactions = transactionsData.map((transactionData) {
            return Transaction.fromMap(Map<String, dynamic>.from(transactionData));
          }).toList();

          // Sort transactions by date (newest first)
          _transactions.sort((a, b) => b.date.compareTo(a.date));
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Wallet data not found';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to fetch wallet data: $e';
      });
    }
  }

  // Function to upload initial data (call this once)
  Future<void> addSampleWalletData() async {
    try {
      final defaultTransactions = _getDefaultTransactions();

      final data = {
        'currentBalance': 2580.0,
        'walletId': 'ZW-847291',
        'transactions': defaultTransactions.map((transaction) => transaction.toMap()).toList(),
        'lastUpdated': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('wallet')
          .doc("04f93182-636c-4d33-b9fb-c13e07e3b62f")
          .set(data);

      print('Initial wallet data uploaded successfully!');
      _fetchWalletData(); // Refresh data after upload
    } catch (e) {
      print('Error uploading initial data: $e');
    }
  }

  List<Transaction> _getDefaultTransactions() {
    return [
      Transaction(
        id: '1',
        title: 'Wallet Top-up',
        subtitle: 'Jan 15, 2024 • 2:30 PM',
        amount: 1000,
        type: 'credit',
        status: 'Success',
        date: DateTime(2024, 1, 15, 14, 30),
        icon: 'Icons.add_circle',
      ),
      Transaction(
        id: '2',
        title: 'Deep Horoscope Analysis',
        subtitle: 'Jan 14, 2024 • 11:45 AM',
        amount: 299,
        type: 'debit',
        status: 'Success',
        date: DateTime(2024, 1, 14, 11, 45),
        icon: 'Icons.star',
      ),
    ];
  }

  @override
  void dispose() {
    _balanceAnimationController.dispose();
    _cardAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 600;
    final isVerySmallScreen = screenWidth < 360;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context, isVerySmallScreen),
            const SizedBox(height: 20),
            if (_isLoading) _buildLoadingState(context)
            // else if (_errorMessage.isNotEmpty) _buildErrorState(context, _errorMessage)
            else _buildContent(context, isVerySmallScreen, screenHeight),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, bool isVerySmallScreen, double screenHeight) {
    return Column(
      children: [
        _buildBalanceCard(isVerySmallScreen),
        const SizedBox(height: 24),
        _buildQuickActions(),
        const SizedBox(height: 24),
        _buildTransactionHistory(isVerySmallScreen),
      ],
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

/*
  Widget _buildErrorState(BuildContext context, String error) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade300, size: 48),
          const SizedBox(height: 16),
          Text(
            'Unable to load wallet data',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: addSampleWalletData,
            child: const Text('Upload Sample Data'),
          ),
        ],
      ),
    );
  }
*/

  Widget _buildHeader(BuildContext context, bool isVerySmallScreen) {
    final iconSize = isVerySmallScreen ? 20.0 : 24.0;
    final containerSize = isVerySmallScreen ? 40.0 : 48.0;
    final titleSize = isVerySmallScreen ? 20.0 : 24.0;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFFF8E1),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: containerSize,
                height: containerSize,
                decoration: BoxDecoration(
                  color: const Color(0xFFFCD34D).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.arrow_back,
                  color: const Color(0xFF2D3748),
                  size: iconSize,
                ),
              ),
            ),
            Text(
              'My Wallet',
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3748),
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(bool isVerySmallScreen) {
    return AnimatedBuilder(
      animation: _balanceAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _balanceAnimation.value,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFCD34D),
                  Color(0xFFF59E0B),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFCD34D).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Current Balance',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isVerySmallScreen ? 14 : 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.refresh,
                        color: Colors.white,
                        size: isVerySmallScreen ? 18 : 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '₹${_currentBalance.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isVerySmallScreen ? 28 : 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Wallet ID',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isVerySmallScreen ? 12 : 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _walletId,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isVerySmallScreen ? 14 : 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.account_balance_wallet,
                        color: Colors.white,
                        size: isVerySmallScreen ? 20 : 24,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickActions() {
    return AnimatedBuilder(
      animation: _cardAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - _cardAnimation.value)),
          child: Opacity(
            opacity: _cardAnimation.value,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.add,
                      title: 'Add Money',
                      onTap: () {
                        _showAddMoneyBottomSheet();
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.send,
                      title: 'Send Money',
                      onTap: () {
                        _showSendMoneyBottomSheet();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final iconSize = isVerySmallScreen ? 24.0 : 28.0;
    final containerSize = isVerySmallScreen ? 48.0 : 56.0;
    final titleSize = isVerySmallScreen ? 12.0 : 16.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: containerSize,
              height: containerSize,
              decoration: BoxDecoration(
                color: const Color(0xFFFCD34D),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: iconSize,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: titleSize,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3748),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionHistory(bool isVerySmallScreen) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Transactions',
                style: TextStyle(
                  fontSize: isVerySmallScreen ? 18 : 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D3748),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: const Color(0xFFFCD34D),
                    fontWeight: FontWeight.w600,
                    fontSize: isVerySmallScreen ? 12 : null,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._transactions.map((transaction) => Column(
            children: [
              _buildTransactionItem(
                transaction: transaction,
                isVerySmallScreen: isVerySmallScreen,
              ),
              const SizedBox(height: 16),
            ],
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildTransactionItem({
    required Transaction transaction,
    required bool isVerySmallScreen,
  }) {
    final iconSize = isVerySmallScreen ? 20.0 : 24.0;
    final containerSize = isVerySmallScreen ? 40.0 : 48.0;
    final titleSize = isVerySmallScreen ? 14.0 : 16.0;
    final subtitleSize = isVerySmallScreen ? 12.0 : 14.0;
    final amountSize = isVerySmallScreen ? 14.0 : 18.0;
    final statusSize = isVerySmallScreen ? 10.0 : 12.0;

    // Determine icon and colors based on transaction type
    IconData icon;
    Color iconColor;
    Color amountColor;
    String amountPrefix;

    if (transaction.type == 'credit') {
      icon = Icons.add_circle;
      iconColor = const Color(0xFF10B981);
      amountColor = const Color(0xFF10B981);
      amountPrefix = '+';
    } else {
      icon = Icons.star;
      iconColor = const Color(0xFFFCD34D);
      amountColor = const Color(0xFFEF4444);
      amountPrefix = '-';
    }

    final statusColor = transaction.status == 'Success'
        ? const Color(0xFF10B981)
        : const Color(0xFFEF4444);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: containerSize,
            height: containerSize,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: iconSize,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  transaction.subtitle,
                  style: TextStyle(
                    fontSize: subtitleSize,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$amountPrefix₹${transaction.amount.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: amountSize,
                  fontWeight: FontWeight.bold,
                  color: amountColor,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  transaction.status,
                  style: TextStyle(
                    fontSize: statusSize,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ... Keep all your existing bottom sheet methods unchanged
  void _showAddMoneyBottomSheet() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Add Money',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 20 : 24,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    _buildAmountSelector(isVerySmallScreen),
                    const SizedBox(height: 24),
                    _buildPaymentMethods(isVerySmallScreen),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _showSuccessMessage('Money added successfully!');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFCD34D),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Add Money',
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 14 : 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountSelector(bool isVerySmallScreen) {
    final amounts = ['₹100', '₹500', '₹1000', '₹2000', '₹5000', 'Other'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Amount',
          style: TextStyle(
            fontSize: isVerySmallScreen ? 16 : 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.5,
          ),
          itemCount: amounts.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {},
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFCD34D).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFFCD34D).withOpacity(0.3),
                  ),
                ),
                child: Center(
                  child: Text(
                    amounts[index],
                    style: TextStyle(
                      fontSize: isVerySmallScreen ? 14 : 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFF59E0B),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPaymentMethods(bool isVerySmallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Method',
          style: TextStyle(
            fontSize: isVerySmallScreen ? 16 : 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3748),
          ),
        ),
        const SizedBox(height: 16),
        _buildPaymentMethodItem(
          icon: Icons.account_balance,
          title: 'UPI Payment',
          subtitle: 'Pay using UPI apps',
          isSelected: true,
          isVerySmallScreen: isVerySmallScreen,
        ),
        const SizedBox(height: 12),
        _buildPaymentMethodItem(
          icon: Icons.credit_card,
          title: 'Credit/Debit Card',
          subtitle: 'Visa, Mastercard, Rupay',
          isSelected: false,
          isVerySmallScreen: isVerySmallScreen,
        ),
      ],
    );
  }

  Widget _buildPaymentMethodItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required bool isVerySmallScreen,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFFFCD34D).withOpacity(0.1)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? const Color(0xFFFCD34D) : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color:
              isSelected ? const Color(0xFFFCD34D) : Colors.grey.shade400,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: isVerySmallScreen ? 18 : 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 14 : 16,
                    fontWeight: FontWeight.bold,
                    color: isSelected
                        ? const Color(0xFF2D3748)
                        : Colors.grey.shade700,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: isVerySmallScreen ? 12 : 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          if (isSelected)
            const Icon(
              Icons.check_circle,
              color: Color(0xFFFCD34D),
              size: 24,
            ),
        ],
      ),
    );
  }

  void _showSendMoneyBottomSheet() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Send Money',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 20 : 24,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Enter phone number or UPI ID',
                        prefixIcon: const Icon(Icons.person),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Enter amount',
                        prefixIcon: const Icon(Icons.currency_rupee),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _showSuccessMessage('Money sent successfully!');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFCD34D),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Send Money',
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 14 : 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class Transaction {
  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final String type;
  final String status;
  final DateTime date;
  final String icon;

  Transaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.type,
    required this.status,
    required this.date,
    required this.icon,
  });

  factory Transaction.fromMap(Map<String, dynamic> data) {
    return Transaction(
      id: data['id'] ?? '',
      title: data['title'] ?? '',
      subtitle: data['subtitle'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      type: data['type'] ?? 'debit',
      status: data['status'] ?? 'Success',
      date: (data['date'] as Timestamp).toDate(),
      icon: data['icon'] ?? 'Icons.star',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'amount': amount,
      'type': type,
      'status': status,
      'date': Timestamp.fromDate(date),
      'icon': icon,
    };
  }
}