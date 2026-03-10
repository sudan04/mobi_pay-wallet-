import 'package:flutter/material.dart';
import 'package:mobi_pay/dto/change_password_request.dart';
import 'package:mobi_pay/features/profile/repository/user_details_repository.dart';
import 'package:mobi_pay/local_storage/jwt_storage.dart';

class ChangePasswordDialog extends StatefulWidget {
  final UserDetailsRepository repository;

  const ChangePasswordDialog({super.key, required this.repository});

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  final _oldController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool loading = false;
  bool showPassword = false;

  Future<void> _submit() async {
    if (_newController.text != _confirmController.text) {
      _showError("Passwords do not match");
      return;
    }

    setState(() => loading = true);

    try {
      final token = await JwtStorage().getToken();
      if (token == null) throw Exception("Not authenticated");

      await widget.repository.changePassword(
        token,
        ChangePasswordRequest(
          oldPassword: _oldController.text,
          newPassword: _newController.text,
        ),
      );

      if (!mounted) return;

      Navigator.pop(context);
      _showSuccess();
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _showSuccess() {
    showDialog(
      context: context,
      useRootNavigator: true,
      builder: (context) => AlertDialog(
        title: const Text("Success"),
        content: const Text("Password changed successfully"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showError(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Failed"),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Change Password"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _oldController,
            obscureText: !showPassword,
            decoration: const InputDecoration(labelText: "Old Password"),
          ),
          TextField(
            controller: _newController,
            obscureText: !showPassword,
            decoration: const InputDecoration(labelText: "New Password"),
          ),
          TextField(
            controller: _confirmController,
            obscureText: !showPassword,
            decoration: const InputDecoration(
              labelText: "Confirm New Password",
            ),
          ),

          const SizedBox(height: 8),

          ///  Show password checkbox
          Row(
            children: [
              Checkbox(
                value: showPassword,
                onChanged: (value) {
                  setState(() {
                    showPassword = value ?? false;
                  });
                },
              ),
              const Text("Show password"),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: loading ? null : () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: loading ? null : _submit,
          child: loading
              ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text("Change"),
        ),
      ],
    );
  }
}
