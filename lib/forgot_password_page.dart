import 'package:flutter/material.dart';

class AdminForgotPasswordPage extends StatefulWidget {
  const AdminForgotPasswordPage({super.key});

  @override
  State<AdminForgotPasswordPage> createState() => _AdminForgotPasswordPageState();
}

class _AdminForgotPasswordPageState extends State<AdminForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();

  // Admin Theme: Deep Purple
  final Color _adminColor = const Color(0xFF5E35B1);

  // State to track the current step
  // 0: Enter Email
  // 1: Enter OTP
  // 2: Reset Password
  int _currentStep = 0;

  // Controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  // Password Visibility
  bool _isObscured = true;
  bool _isConfirmObscured = true;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _passController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        children: [ Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 1. Icon Header
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _adminColor.withOpacity(0.1),
                      ),
                      child: Icon(
                        _getIconForStep(),
                        size: 50,
                        color: _adminColor,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // 2. Title & Subtitle
                    Text(
                      _getTitleForStep(),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _getSubtitleForStep(),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 40),

                    // 3. Dynamic Form Fields (Animated Transition)
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      child: _buildCurrentStepInput(),
                    ),

                    const SizedBox(height: 30),

                    // 4. Action Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _adminColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _handleButtonPress,
                        child: Text(
                          _getButtonText(),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  // --- UI Logic ---

  Widget _buildCurrentStepInput() {
    switch (_currentStep) {
      case 0:
        return TextFormField(
          key: const ValueKey('email_field'),
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: 'Admin Email Address',
            hintText: 'admin@campus.edu',
            prefixIcon: Icon(Icons.email_outlined, color: _adminColor),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: _adminColor, width: 2),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          validator: (value) {
            if (value == null || value.isEmpty || !value.contains('@')) {
              return 'Please enter a valid email';
            }
            return null;
          },
        );
      case 1:
        return TextFormField(
          key: const ValueKey('otp_field'),
          controller: _otpController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            labelText: 'Enter OTP',
            hintText: 'XXXX',
            prefixIcon: Icon(Icons.lock_clock_outlined, color: _adminColor),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: _adminColor, width: 2),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          validator: (value) {
            if (value == null || value.length < 4) {
              return 'Please enter valid OTP';
            }
            return null;
          },
        );
      case 2:
        return Column(
          key: const ValueKey('reset_fields'),
          children: [
            TextFormField(
              controller: _passController,
              obscureText: _isObscured,
              decoration: InputDecoration(
                labelText: 'New Password',
                prefixIcon: Icon(Icons.lock_outline, color: _adminColor),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: _adminColor, width: 2),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isObscured ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _isObscured = !_isObscured;
                    });
                  },
                ),
              ),
              validator: (value) => (value?.isEmpty ?? true) ? "Enter password" : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _confirmPassController,
              obscureText: _isConfirmObscured,
              decoration: InputDecoration(
                labelText: 'Confirm Password',
                prefixIcon: Icon(Icons.lock_outline, color: _adminColor),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: _adminColor, width: 2),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isConfirmObscured ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _isConfirmObscured = !_isConfirmObscured;
                    });
                  },
                ),
              ),
              validator: (value) {
                if (value != _passController.text) return "Passwords do not match";
                return null;
              },
            ),
          ],
        );
      default:
        return Container();
    }
  }

  // --- Helper Texts & Icons ---

  IconData _getIconForStep() {
    if (_currentStep == 0) return Icons.mark_email_read_outlined;
    if (_currentStep == 1) return Icons.sms_outlined;
    return Icons.lock_reset_outlined;
  }

  String _getTitleForStep() {
    if (_currentStep == 0) return "Forgot Password";
    if (_currentStep == 1) return "Verify OTP";
    return "Reset Password";
  }

  String _getSubtitleForStep() {
    if (_currentStep == 0) return "Enter your registered admin email to receive an OTP.";
    if (_currentStep == 1) return "Enter the 4-digit code sent to ${_emailController.text}";
    return "Create a strong new password for your account.";
  }

  String _getButtonText() {
    if (_currentStep == 0) return "SEND OTP";
    if (_currentStep == 1) return "VERIFY";
    return "UPDATE PASSWORD";
  }

  // --- Logic Handlers ---

  void _handleButtonPress() {
    if (_formKey.currentState!.validate()) {
      if (_currentStep == 0) {
        // Logic: Send OTP API Call here
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: const Text("OTP sent successfully!"), backgroundColor: _adminColor)
        );
        setState(() => _currentStep = 1);
      } else if (_currentStep == 1) {
        // Logic: Verify OTP API Call here
        if (_otpController.text == "1234") { // Mock verification
          ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: const Text("OTP Verified!"), backgroundColor: _adminColor)
          );
          setState(() => _currentStep = 2);
        } else {
           // For demo purposes, allow proceeding even if OTP doesn't match strict logic (simulating success)
           // In real app handle error
           setState(() => _currentStep = 2); 
        }
      } else if (_currentStep == 2) {
        // Logic: Update Password API Call here
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: const Text("Password updated successfully!"), backgroundColor: _adminColor)
        );
        Navigator.pop(context); // Go back to Login
      }
    }
  }
}