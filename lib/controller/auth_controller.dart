import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;
  var isLoggedIn = false.obs;
  var role = ''.obs;

  // Fungsi login untuk email dan password
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      // 🔹 Cek apakah email ada di tabel users
      final emailCheck = await _supabase
          .from('users')
          .select('id, role')
          .eq('email', email)
          .maybeSingle();

      if (emailCheck == null) {
        // Email tidak terdaftar
        print("Email tidak terdaftar: $email");  // Tambahkan log
        return {'success': false, 'message': 'email_salah'};
      }

      // 🔹 Email ada, coba login
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null || response.session == null) {
        print("Password salah atau tidak ada sesi"); // Tambahkan log
        return {'success': false, 'message': 'password_salah'};
      }

      final userRole = emailCheck['role'] ?? 'petugas'; // Menentukan role

      // 🔹 Simpan session & role
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('authToken', response.session!.accessToken);
      await prefs.setString('role', userRole);

      // Update status login dan role di controller
      isLoggedIn.value = true;
      role.value = userRole;

      print("Login berhasil, role: $userRole");  // Tambahkan log

      return {
        'success': true,
        'message': 'Login berhasil',
        'user': response.user,
        'role': userRole,
      };
    } on AuthException catch (e) {
      print("AuthException: ${e.message}");  // Log jika ada AuthException
      if (e.message.contains('Invalid login credentials')) {
        return {'success': false, 'message': 'password_salah'};
      } else if (e.message.contains('User not found')) {
        return {'success': false, 'message': 'email_salah'};
      } else {
        return {'success': false, 'message': e.message};
      }
    } catch (e) {
      print("Error umum: $e");  // Log untuk error lain
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Fungsi untuk logout
  Future<void> logout() async {
    await _supabase.auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    isLoggedIn.value = false;
    role.value = '';
  }

  // ================= ROLE =================
  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role');
  }

  // ================= AUTH =================
  User? getCurrentUser() => _supabase.auth.currentUser;
  Session? getCurrentSession() => _supabase.auth.currentSession;

  Future<bool> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('authToken');
  }
}
