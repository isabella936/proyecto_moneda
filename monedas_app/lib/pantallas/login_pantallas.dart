import 'package:flutter/material.dart';
import '../servicios/api_servicios.dart';
import 'home_pantallas.dart';

class LoginPantallas extends StatefulWidget {
  const LoginPantallas({super.key});

  @override
  State<LoginPantallas> createState() => _LoginPantallasState();
}

class _LoginPantallasState extends State<LoginPantallas> {
  final TextEditingController userCtrl = TextEditingController(text: 'admin');
  final TextEditingController passCtrl = TextEditingController(text: '123');


  bool loading = false;
  final ApiServicios api = ApiServicios();

  void doLogin() async {
    setState(() => loading = true);

    final token = await api.login(userCtrl.text.trim(), passCtrl.text.trim());

    setState(() => loading = false);

    if (token != null) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomePantallas(
            token: token,
            api: ApiServicios(),
          ),
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Login fallido")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login - Monedas")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: userCtrl, decoration: const InputDecoration(labelText: "Usuario")),
            const SizedBox(height: 12),
            TextField(controller: passCtrl, decoration: const InputDecoration(labelText: "Contraseña"), obscureText: true),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : doLogin,
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Iniciar sesión"),
            ),
          ],
        ),
      ),
    );
  }
}
