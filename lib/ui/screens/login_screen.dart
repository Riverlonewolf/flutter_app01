import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/portfolio_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  
  bool _obscureText = true;
  bool _isLoading = false;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    // 1. Client-Side Validation
    if (!_formKey.currentState!.validate()) return;
    
    // 2. Start Loading State
    setState(() => _isLoading = true);
    
    // 3. Process Authentication
    final provider = Provider.of<PortfolioProvider>(context, listen: false);
    bool success = await provider.loginAdmin(_emailCtrl.text.trim(), _passCtrl.text.trim());
    
    if (mounted) {
      setState(() => _isLoading = false); // Stop Loading State
      if (success) {
        // สำเร็จ: ย้อนกลับไปหน้าจอ Home Screen ทันที
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🔓 เข้าสู่ระบบแล้ว! โหมดแก้ไขถูกปลดล็อก'), backgroundColor: Colors.green),
        );
      } else {
        // ล้มเหลว: กฎความปลอดภัย ห้ามบอกว่าบัญชีหรือรหัสผ่านตัวไหนผิด ให้แจ้งเตือนแบบคลุมเครือ
        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('❌ อีเมลหรือรหัสผ่านไม่ถูกต้อง'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Access'), 
        elevation: 0,
        backgroundColor: Colors.transparent, // โปร่งแสง
        foregroundColor: Colors.black, // ไอคอนกลับสีดำ
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            // AutofillGroup ดึงการจำรหัสผ่านจาก OS (iOS Keychain, Android AutoFill)
            child: AutofillGroup( 
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.admin_panel_settings, size: 80, color: Colors.blueAccent),
                    const SizedBox(height: 16),
                    const Text('CMS Portal', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('เข้าสู่ระบบเพื่อแก้ไขเนื้อหา Portfolio', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 16)),
                    const SizedBox(height: 40),
                    
                    // ช่องอีเมล (Email / Username Field)
                    TextFormField(
                       controller: _emailCtrl,
                       autofillHints: const [AutofillHints.email, AutofillHints.username],
                       keyboardType: TextInputType.emailAddress,
                       decoration: InputDecoration(
                         labelText: 'Email or Username',
                         hintText: 'admin@example.com',
                         prefixIcon: const Icon(Icons.email_outlined),
                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                         filled: true,
                         fillColor: Colors.grey[50], // สีเทาอ่อนๆ บนกล่องเวลาพิมพ์
                       ),
                       validator: (value) {
                         if (value == null || value.trim().isEmpty) return 'กรุณากรอก Email หรือ Username';
                         // ตรวจรูปแบบอีเมลพื้นฐานแบบง่ายๆ
                         if (value.contains('@') && !value.contains('.')) return 'รูปแบบอีเมลไม่ถูกต้อง';
                         return null;
                       },
                    ),
                    const SizedBox(height: 20),
                    
                    // ช่องรหัสผ่าน (Password Field)
                    TextFormField(
                       controller: _passCtrl,
                       autofillHints: const [AutofillHints.password],
                       obscureText: _obscureText,
                       decoration: InputDecoration(
                         labelText: 'Password',
                         prefixIcon: const Icon(Icons.lock_outline),
                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                         filled: true,
                         fillColor: Colors.grey[50],
                         // ดวงตาสลับการมองเห็น (Show/Hide)
                         suffixIcon: IconButton(
                           icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                           onPressed: () => setState(() => _obscureText = !_obscureText),
                         ),
                       ),
                       validator: (value) {
                         if (value == null || value.isEmpty) return 'กรุณากรอกรหัสผ่าน';
                         if (value.length < 5) return 'รหัสผ่านต้องมีความยาวอย่างน้อย 5 ตัวอักษร';
                         return null;
                       },
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // แถบ Remember Me
                    Row(
                      children: [
                        Checkbox(
                          value: _rememberMe, 
                          activeColor: Colors.blueAccent,
                          onChanged: (val) => setState(() => _rememberMe = val ?? false)
                        ),
                        const Text('Remember me', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // ปุ่มล็อกอินยักษ์ (Big Login Button)
                    SizedBox(
                      height: 56, // ปุ่มขนาดใหญ่ชินนิ้ว
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                           backgroundColor: Colors.blueAccent,
                           elevation: 2,
                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        // ยกเลิกปุ่มถ้ากำลังโหลด เพื่อกันกดซ้ำ
                        onPressed: _isLoading ? null : _submit,
                        child: _isLoading 
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                                SizedBox(width: 12),
                                Text('กำลังตรวจสอบ...', style: TextStyle(color: Colors.white, fontSize: 16))
                              ],
                            )
                          : const Text('Sign In', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                      ),
                    ),
                    

                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
