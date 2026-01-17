import 'package:app_pinjam/screens/admin/dashboard_admin.dart';
import 'package:app_pinjam/screens/peminjam/dashboard_peminjam.dart';
import 'package:app_pinjam/screens/petugas/dashboard_petugas.dart';
import 'package:app_pinjam/utils/colors.dart';
import 'package:app_pinjam/utils/size.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_pinjam/controller/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController _authController = Get.put(AuthController());
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  String _errorMessage = '';
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _emailError;
  String? _passwordError;

  // Fungsi untuk menangani login
  void _login() async {
    // Reset error
    setState(() {
      _emailError = null;
      _passwordError = null;
      _errorMessage = '';
    });

    // Validasi input
    if (_emailController.text.isEmpty) {
      setState(() {
        _emailError = 'Email tidak boleh kosong';
      });
      return;
    }

    if (_passwordController.text.isEmpty) {
      setState(() {
        _passwordError = 'Password tidak boleh kosong';
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    try {
      final result = await _authController.login(email, password);

      setState(() {
        _isLoading = false;
      });

      if (result['success']) {
        // Jika login berhasil, lakukan navigasi berdasarkan role
        String role = result['role'];
        _navigateBasedOnRole(role);
      } else {
        // Jika login gagal, tampilkan pesan error
        String message = result['message'];
        if (message == 'email_salah') {
          setState(() {
            _emailError = 'Email tidak ditemukan';
          });
        } else if (message == 'password_salah') {
          setState(() {
            _passwordError = 'Password salah';
          });
        } else {
          setState(() {
            _errorMessage = message;
          });
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Terjadi kesalahan: $e';
      });
    }
  }

  // Fungsi untuk navigasi berdasarkan role
  void _navigateBasedOnRole(String? role) {
    if (role == null) {
      Get.snackbar("Error", "Role tidak ditemukan");
      return;
    }
    
    switch (role.toLowerCase()) {
      case 'admin':
        Get.offAll(() => const DashboardAdmin());
        break;
      case 'petugas':
        Get.offAll(() => const DashboardPetugas());
        break;
      case 'peminjam':
        Get.offAll(() => const DashboardPeminjam());
        break;
      default:
        Get.snackbar("Error", "Role tidak dikenal: $role");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: Sizes.xxl),
              Text(
                'CasHieR',
                style: TextStyle(
                  color: AppColors.Blue,
                  fontSize: Sizes.fontSizeB,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: Sizes.xxl),
              _buildTextField('Email', _emailController, false, _emailError),
              const SizedBox(height: Sizes.lg),
              _buildTextField('Password', _passwordController, true, _passwordError),
              
              // Tampilkan pesan error global
              if (_errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Text(
                    _errorMessage,
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              
              const SizedBox(height: Sizes.lg),
              SizedBox(
                width: 370,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.Blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)
                    ),
                  ),
                  child: _isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Masuk',
                        style: TextStyle(
                          color: AppColors.White,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label, 
    TextEditingController controller, 
    bool isPassword, 
    String? errorText
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword ? _obscurePassword : false,
        enabled: !_isLoading,
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Sizes.inputFieldRadius),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Sizes.inputFieldRadius),
            borderSide: BorderSide(
              color: errorText != null ? Colors.red : AppColors.Blue,
              width: 2,
            ),
          ),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility : Icons.visibility_off,
                    color: Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                )
              : null,
        ),
      ),
    );
  }
}