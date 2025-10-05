import 'package:flutter/material.dart';
import '../../services/database_helper.dart';
import '../../services/session_manager.dart';

class MoneyDonationScreen extends StatefulWidget {
  const MoneyDonationScreen({Key? key}) : super(key: key);

  @override
  State<MoneyDonationScreen> createState() => _MoneyDonationScreenState();
}

class _MoneyDonationScreenState extends State<MoneyDonationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _purposeController = TextEditingController();
  final _recipientController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitDonation() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final user = await SessionManager.getSession();

      final donation = {
        'userId': user?['id'],
        'amount': double.parse(_amountController.text),
        'donationDate': DateTime.now().toIso8601String(),
        'purpose': _purposeController.text.trim(),
        'recipientName': _recipientController.text.trim(),
      };

      await DatabaseHelper.instance.addMoneyDonation(donation);

      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thank you for your generous donation!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monetary Donation'),
        backgroundColor: const Color(0xFF9C27B0),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: const Color(0xFF9C27B0).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.volunteer_activism, size: 80, color: Color(0xFF9C27B0)),
              ),
              const SizedBox(height: 20),
              const Text(
                'Help Those in Need',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF9C27B0)),
              ),
              const SizedBox(height: 10),
              const Text(
                'Your donation can make a difference in someone\'s life',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 30),
              _buildTextField(
                controller: _amountController,
                label: 'Donation Amount (BDT)',
                icon: Icons.attach_money,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _recipientController,
                label: 'Recipient Name',
                icon: Icons.person,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _purposeController,
                label: 'Purpose of Donation',
                icon: Icons.description,
                maxLines: 3,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitDonation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9C27B0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    'Donate Now',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          if (label.contains('Amount') && double.tryParse(value) == null) {
            return 'Please enter valid amount';
          }
          return null;
        },
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _purposeController.dispose();
    _recipientController.dispose();
    super.dispose();
  }
}