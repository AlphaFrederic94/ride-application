import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../utils/constants.dart';
import '../dashboard/dashboard_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await _authService.signUp(
        email: _emailController.text,
        password: _passwordController.text,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        phoneNumber: _phoneController.text.isNotEmpty 
            ? _phoneController.text 
            : null,
      );

      if (success) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const DashboardScreen(),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(AppStrings.userAlreadyExists),
              backgroundColor: AppConstants.errorColor,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.errorOccurred),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppConstants.onBackgroundColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.mediumSpacing),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                const Text(
                  'Create Account',
                  style: AppConstants.headingStyle,
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: AppConstants.smallSpacing),
                
                const Text(
                  'Join us and start your journey',
                  style: AppConstants.captionStyle,
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: AppConstants.largeSpacing),
                
                // First Name
                CustomTextField(
                  label: AppStrings.firstName,
                  controller: _firstNameController,
                  textCapitalization: TextCapitalization.words,
                  prefixIcon: Icons.person_outline,
                  validator: _authService.validateName,
                ),
                
                const SizedBox(height: AppConstants.mediumSpacing),
                
                // Last Name
                CustomTextField(
                  label: AppStrings.lastName,
                  controller: _lastNameController,
                  textCapitalization: TextCapitalization.words,
                  prefixIcon: Icons.person_outline,
                  validator: _authService.validateName,
                ),
                
                const SizedBox(height: AppConstants.mediumSpacing),
                
                // Email
                CustomTextField(
                  label: AppStrings.email,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: _authService.validateEmail,
                ),
                
                const SizedBox(height: AppConstants.mediumSpacing),
                
                // Phone Number (Optional)
                CustomTextField(
                  label: '${AppStrings.phoneNumber} (Optional)',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone_outlined,
                ),
                
                const SizedBox(height: AppConstants.mediumSpacing),
                
                // Password
                CustomTextField(
                  label: AppStrings.password,
                  controller: _passwordController,
                  obscureText: true,
                  prefixIcon: Icons.lock_outline,
                  validator: _authService.validatePassword,
                ),
                
                const SizedBox(height: AppConstants.mediumSpacing),
                
                // Confirm Password
                CustomTextField(
                  label: AppStrings.confirmPassword,
                  controller: _confirmPasswordController,
                  obscureText: true,
                  prefixIcon: Icons.lock_outline,
                  validator: _validateConfirmPassword,
                ),
                
                const SizedBox(height: AppConstants.largeSpacing),
                
                // Sign Up Button
                CustomButton(
                  text: AppStrings.signUp,
                  onPressed: _signUp,
                  isLoading: _isLoading,
                ),
                
                const SizedBox(height: AppConstants.mediumSpacing),
                
                // Sign In Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      AppStrings.alreadyHaveAccount,
                      style: AppConstants.bodyStyle,
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        AppStrings.signIn,
                        style: TextStyle(
                          color: AppConstants.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
