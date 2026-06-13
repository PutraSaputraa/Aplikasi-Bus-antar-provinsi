import 'package:flutter/material.dart';
import '../util/local_storage.dart';
import 'login.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _isObscure = true;
  bool _isError = false;

  void register() async {
    if (_username.text.isEmpty || _password.text.isEmpty) {
      setState(() => _isError = true);
      return;
    }

    // Simpan username & password di SharedPreferences
    await LocalStorage.saveUser(_username.text.trim(), _password.text);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Registrasi berhasil! Silakan login.")),
    );

    Navigator.pop(context); // Kembali ke login
  }

  Widget redEye() {
    return InkWell(
      onTap: () => setState(() => _isObscure = !_isObscure),
      child: Icon(
        _isObscure
            ? Icons.remove_red_eye_outlined
            : Icons.visibility_off_outlined,
        color: _isError ? Colors.red.shade800 : Colors.grey.shade600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                "Register",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text("Buat akun baru untuk melanjutkan."),
              const SizedBox(height: 16),
              TextField(
                controller: _username,
                decoration: InputDecoration(
                  labelText: "Username",
                  errorText: _isError && _username.text.isEmpty
                      ? "Username harus diisi"
                      : null,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _password,
                obscureText: _isObscure,
                decoration: InputDecoration(
                  labelText: "Password",
                  errorText: _isError && _password.text.isEmpty
                      ? "Password harus diisi"
                      : null,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: redEye(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: width,
                child: ElevatedButton(
                  onPressed: register,
                  child: const Text("Register"),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const Login()),
                  );
                },
                child: const Text("Belum punya akun? Daftar di sini"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
