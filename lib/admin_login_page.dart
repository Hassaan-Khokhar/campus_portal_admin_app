import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Required for Formatters
import 'package:provider/provider.dart';
import 'admin_dashboard.dart';
import 'providers/admin_provider.dart';

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _isObscured = true;
  final Color _themeColor = const Color(0xFF5E35B1); 

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<AdminProvider>(context, listen: false);
      
      try {
        await provider.loginWithAdminId(
          _idController.text.trim(), 
          _passwordController.text.trim()
        );

        if (mounted) {
          Navigator.pushReplacement(
            context, 
            MaterialPageRoute(builder: (context) => const AdminDashboard())
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Login Failed: $e"),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<AdminProvider>(context).isLoading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 1. Logo
                  Container(
                    height: 120, width: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _themeColor.withOpacity(0.1),
                    ),
                    child: ClipOval(
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Image.asset(
                          "assets/images/cp_admin.png",
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(Icons.school_rounded, size: 50, color: _themeColor);
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  
                  // 2. Header
                  Text("Admin Console", style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 8),
                  Text("System Management Access", style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey[600])),
                  const SizedBox(height: 40),

                  // 3. Form
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Admin ID Input (UPDATED)
                        TextFormField(
                          controller: _idController,
                          enabled: !isLoading,
                          // --- NEW: Input Formatter ---
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9-]')),
                            LengthLimitingTextInputFormatter(11), // Limit to length of CUI-ADM-000
                            AdminIdFormatter(), // Custom formatter defined below
                          ],
                          textCapitalization: TextCapitalization.characters, // Auto CAPS
                          decoration: InputDecoration(
                            labelText: 'Admin ID',
                            hintText: 'CUI-ADM-000', // Updated Hint
                            prefixIcon: Icon(Icons.badge_outlined, color: _themeColor),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Required';
                            if (value.length < 11) return 'Invalid Format (CUI-ADM-XXX)';
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // Password
                        TextFormField(
                          controller: _passwordController,
                          enabled: !isLoading,
                          obscureText: _isObscured,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock_outline, color: _themeColor),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            suffixIcon: IconButton(
                              icon: Icon(_isObscured ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                              onPressed: () => setState(() => _isObscured = !_isObscured),
                            ),
                          ),
                          validator: (value) => (value == null || value.isEmpty) ? 'Enter Password' : null,
                        ),
                        const SizedBox(height: 20),

                        // Login Button
                        SizedBox(
                          width: double.infinity, height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _themeColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: isLoading ? null : _handleLogin,
                            child: isLoading 
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text("ADMIN LOGIN", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  Text("© Campus Portal Admin v1.0", style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- CUSTOM FORMATTER FOR CUI-ADM-000 ---
class AdminIdFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String text = newValue.text.toUpperCase();
    
    // Remove existing hyphens to re-process
    text = text.replaceAll('-', '');
    
    // Safety check for length
    if (text.length > 9) text = text.substring(0, 9); // CUI(3) + ADM(3) + 000(3) = 9 chars without hyphens

    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      // Insert hyphen after 'CUI' (index 2) and 'ADM' (index 5)
      // Logic: if we are at index 2 (3rd char) or 5 (6th char), add hyphen
      if ((i == 2 || i == 5) && i != text.length - 1) {
        buffer.write('-');
      }
    }

    final newText = buffer.toString();
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}