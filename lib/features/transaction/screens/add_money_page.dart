import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mobi_pay/features/transaction/repository/transaction_repository.dart';
import 'package:mobi_pay/local_storage/jwt_storage.dart';
import 'package:mobi_pay/shared/widgets/custom_text_form_field.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:app_links/app_links.dart';

class AddMoneyPage extends StatefulWidget {
  double availableBalance;
  AddMoneyPage({super.key, required this.availableBalance});

  @override
  State<AddMoneyPage> createState() => _AddMoneyPageState();
}

class _AddMoneyPageState extends State<AddMoneyPage> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TransactionRepository _repository = TransactionRepository(
    tokenStorage: JwtStorage(),
  );

  StreamSubscription? _linkSubscription;
  final AppLinks _appLinks = AppLinks();

  bool _isPaymentProcessing = false;

  double get enteredAmount =>
      double.tryParse(_amountController.text.replaceAll(r'$', '').trim()) ?? 0;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  /// Initialize app links listener
  void _initDeepLinks() async {
    try {
      // Handle initial app launch link
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink != null && _isPaymentProcessing) {
        _handleUri(initialLink.toString());
      }
    } catch (e) {
      debugPrint('Failed to get initial app link: $e');
    }

    // Listen to app link stream
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      if (uri != null) _handleUri(uri.toString());
    });
  }

  void _handleUri(String url) {
    //  Prevent old links from triggering UI
    if (!_isPaymentProcessing) return;

    if (url.contains('/payment/success/')) {
      final txnId = url.split('/').last;
      _handlePaymentSuccess(txnId);
    } else if (url.contains('/payment/failed')) {
      final txnId = url.split('/').last;
      _handlePaymentFailed(txnId);
    }

    _isPaymentProcessing = false;
  }

  Future<void> _handlePaymentSuccess(String transactionId) async {
    try {
      // 1️⃣ Call backend to confirm success
      await _repository.updateTransaction(transactionId, true);

      // 2️⃣ Update UI balance
      setState(() {
        widget.availableBalance += enteredAmount;
      });

      // 3️⃣ Show success bottom sheet
      _showPaymentSuccessSheet(enteredAmount);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to update payment: $e')));
    }
  }

  void _showPaymentSuccessSheet(double amountPaid) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 16),
              const Text(
                'Payment Successful',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your transaction was completed.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Text(
                '\$${amountPaid.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Done', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handlePaymentFailed(String transactionId) async {
    await _repository.updateTransaction(transactionId, false);
    showPaymentFailedBottomSheet(context);
  }

  void showPaymentFailedBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isDismissible: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Red Cross Icon
              Container(
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  shape: BoxShape.circle,
                ),
                padding: EdgeInsets.all(16),
                child: Icon(Icons.close, size: 48, color: Colors.red),
              ),
              SizedBox(height: 16),
              // Title
              Text(
                "Payment Failed",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              // Message
              Text(
                "Your transaction was not successful.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
              SizedBox(height: 24),
              // Retry Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Try Again",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _setQuickAmount(double amount) {
    _amountController.text = amount.toStringAsFixed(2);
    setState(() {});
  }

  /// Trigger backend payment creation & open Stripe checkout
  Future<void> _onConfirm() async {
    final amount = enteredAmount;
    final description = _descriptionController.text.trim();

    if (amount <= 0) return;

    setState(() {
      _isPaymentProcessing = true; // start tracking payment
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Processing payment...')));

    try {
      //  Call backend to create load-money transaction & get Stripe URL
      final paymentResponse = await _repository.loadMoney(amount, description);

      //  Open Stripe checkout externally
      if (await canLaunchUrlString(paymentResponse.paymentUrl)) {
        await launchUrlString(
          paymentResponse.paymentUrl,
          mode: LaunchMode.externalApplication,
        );
      } else {
        throw Exception("Could not open Stripe checkout");
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed: ${e.toString()}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Money',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              top: 16,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Available Balance
                    Container(
                      padding: const EdgeInsets.all(16),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'AVAILABLE BALANCE',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '\$${widget.availableBalance.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// Enter Amount
                    CustomTextFormField(
                      controller: _amountController,
                      labelText: 'Enter Amount',
                      hintText: '0.00',
                      prefixIcon: Icons.attach_money,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),

                    const SizedBox(height: 10),

                    /// Quick Amount Buttons
                    Wrap(
                      spacing: 8,
                      children: [20, 50, 100, 500].map((amount) {
                        return OutlinedButton(
                          onPressed: () => _setQuickAmount(amount.toDouble()),
                          child: Text('\$$amount'),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 30),

                    /// Description
                    CustomTextFormField(
                      controller: _descriptionController,
                      labelText: 'Enter description',
                      hintText: 'Optional',
                      keyboardType: TextInputType.text,
                      maxLine: 2,
                    ),

                    const SizedBox(height: 40),

                    /// Confirm Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: enteredAmount > 0 ? _onConfirm : null,
                        child: const Text(
                          'Confirm',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
