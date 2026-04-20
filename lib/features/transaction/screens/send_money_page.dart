import 'package:flutter/material.dart';
import 'package:mobi_pay/features/auth/validators/signup_validators.dart';
import 'package:mobi_pay/features/transaction/repository/transaction_repository.dart';
import 'package:mobi_pay/local_storage/jwt_storage.dart';
import 'package:mobi_pay/shared/widgets/custom_text_form_field.dart';
import 'package:mobi_pay/dto/transaction_request_dto.dart';

class SendMoneyPage extends StatefulWidget {
  final double availableBalance;

  const SendMoneyPage({super.key, required this.availableBalance});

  @override
  State<SendMoneyPage> createState() => _SendMoneyPageState();
}

class _SendMoneyPageState extends State<SendMoneyPage> {
  final _phoneController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _repository = TransactionRepository(tokenStorage: JwtStorage());

  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();

  double get enteredAmount =>
      double.tryParse(_amountController.text.trim()) ?? 0;

  void _setQuickAmount(double amount) {
    _amountController.text = amount.toStringAsFixed(2);
    setState(() {});
  }

  Future<void> _showPinDialog() async {
    final pinController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          title: const Text("Enter PIN"),
          content: TextField(
            controller: pinController,
            obscureText: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: "****"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _transfer(pinController.text);
              },
              child: const Text("Confirm"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _transfer(String pin) async {
    setState(() => _isLoading = true);

    try {
      final request = TransactionRequestDto(
        amount: enteredAmount,
        description: _descriptionController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        pin: pin,
      );

      await _repository.transferMoney(request);

      _showSuccessSheet();
    } catch (e) {
      _showFailureSheet(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccessSheet() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 64),
              const SizedBox(height: 16),
              const Text(
                "Transfer Successful",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "\$${enteredAmount.toStringAsFixed(2)} sent successfully",
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: const Text("Done"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFailureSheet(String message) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error, color: Colors.red, size: 64),
              const SizedBox(height: 16),
              const Text(
                "Transfer Failed",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Try Again"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Send Money",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Balance Card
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

              CustomTextFormField(
                hintText: "9800000000",
                controller: _phoneController,
                labelText: "Recipient Phone Number",
                keyboardType: TextInputType.phone,
                validator: SignupValidators.phone,
              ),

              const SizedBox(height: 20),

              CustomTextFormField(
                hintText: "0.00",
                controller: _amountController,
                labelText: "Enter Amount",
                prefixIcon: Icons.attach_money,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
              ),

              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                children: [20, 50, 100, 500].map((e) {
                  return OutlinedButton(
                    onPressed: () => _setQuickAmount(e.toDouble()),
                    child: Text("\$$e"),
                  );
                }).toList(),
              ),

              const SizedBox(height: 30),

              CustomTextFormField(
                keyboardType: TextInputType.text,
                hintText: "Description about transfer",
                controller: _descriptionController,
                labelText: "Enter description",
                maxLine: 2,
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: enteredAmount > 0 && !_isLoading
                      ? () {
                          if (_formKey.currentState!.validate()) {
                            _showPinDialog();
                          }
                        }
                      : null,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Proceed"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
