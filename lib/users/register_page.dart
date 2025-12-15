import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;

  static const Color _backgroundDarkBrown = Color(0xFF3E2723);
  static const Color _primaryBrown = Color(0xFF8D6E63);
  static const Color _cardLight = Color(0xFFFFFFFF);
  static const Color _errorColor = Color(0xFFEF5350);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // input
  InputDecoration _buildInputDecoration(String labelText, {String? hintText}) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      hintStyle: const TextStyle(color: Colors.grey),
      filled: true,
      fillColor: _cardLight,
      labelStyle: const TextStyle(color: Colors.black54),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: BorderSide(color: Colors.grey.shade400),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
        borderSide: const BorderSide(color: _primaryBrown, width: 2.0),
      ),
      contentPadding: const EdgeInsets.symmetric(
        vertical: 18.0,
        horizontal: 16.0,
      ),
    );
  }

  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _isLoading = true);
    final authProvider = context.read<AuthProvider>();
    try {
      final result = await authProvider.register(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        password: _passwordController.text,
        passwordConfirmation: _confirmPasswordController.text,
      );

      if (!mounted) {
        return;
      }

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration successful! Logging in...'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      } else {
        String message =
            result['message'] ??
            'Registration failed. Please check your inputs.';

        if (result.containsKey('errors')) {
          final errors = result['errors'] as Map<String, dynamic>;
          String errorDetails = errors.values
              .expand(
                (list) => (list as List<dynamic>).map((e) => e.toString()),
              )
              .join('\n- ');

          message = "$message\n- $errorDetails";
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: _errorColor,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Network Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final shadowColor = Colors.black.withAlpha(25);
    return Scaffold(
      backgroundColor: _backgroundDarkBrown,
      appBar: AppBar(
        title: const Text(
          'Customer Registration',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: _backgroundDarkBrown,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 1,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(32.0),
            decoration: BoxDecoration(
              color: _cardLight,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: _primaryBrown,
                    ),
                  ),
                  const SizedBox(height: 30),
                  //name
                  TextFormField(
                    controller: _nameController,
                    decoration: _buildInputDecoration(
                      'Full Name',
                      hintText: 'e.g. Juan C. Dela Cruz',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Name is required';
                      }
                      if (!RegExp(r'^[a-zA-Z\s\-]+$').hasMatch(value)) {
                        return 'Name must contain letters only';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  // Email
                  TextFormField(
                    controller: _emailController,
                    decoration: _buildInputDecoration(
                      'Email',
                      hintText: 'e.g. juan.delacruz@example.com',
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Email is required';
                      }
                      if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value)) {
                        return 'Enter a valid email address (e.g., user@domain.com)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  // phone num
                  TextFormField(
                    controller: _phoneController,
                    decoration: _buildInputDecoration(
                      'Phone Number (11 digits)',
                      hintText: 'e.g. 09171234567',
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Phone number is required';
                      }
                      if (!RegExp(r'^\d{11}$').hasMatch(value)) {
                        return 'Phone number must be exactly 11 digits';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  // address
                  TextFormField(
                    controller: _addressController,
                    decoration: _buildInputDecoration(
                      'Address',
                      hintText: 'e.g. purok, Brgy. San Jose, Isabela',
                    ),
                    maxLines: 2,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Address is required';
                      }
                      if (value.length < 10) {
                        return 'Please enter a complete address ';
                      }
                      final addressRegex = RegExp(
                        r'(\d+|\,).*[a-zA-Z]|[a-zA-Z].*(\d+|\,)',
                      );
                      if (!addressRegex.hasMatch(value)) {
                        return 'Please enter a valid format (e.g., Street/Purok, Town/City, Province)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  // password
                  TextFormField(
                    controller: _passwordController,
                    decoration: _buildInputDecoration(
                      'Password',
                      hintText: 'Must be at least 6 characters',
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  // confirm password
                  TextFormField(
                    controller: _confirmPasswordController,
                    decoration: _buildInputDecoration(
                      'Confirm Password',
                      hintText: 'Re-type password',
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value != _passwordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 30),
                  // register btn
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleRegister,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryBrown,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('REGISTER'),
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text(
                      "Already have an account? Login here",
                      style: TextStyle(color: _primaryBrown),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
