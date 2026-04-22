import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/agenda_screen.dart'; 
// IMPORTANTE: Asegúrate de que esta ruta coincida con el nombre de tu archivo de registro
import 'package:flutter_application_1/screens/RegistroPage.dart'; 

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controladores para leer el texto de los inputs
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _intentarLogin() {
    String user = _userController.text;
    String pass = _passwordController.text;

    // Validación solicitada
    if ((user == "joel" && pass == "joelito123") || 
        (user == "adrian" && pass == "adrian1")) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          // --- AQUÍ SE AGREGÓ EL PARÁMETRO PARA EL NOMBRE ---
          builder: (context) => AgendaPage(nombreUsuario: user),
        ),
      );
    } else {
      // Mensaje en caso de error
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Usuario o contraseña incorrectos"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const celestialBlue = Color(0xFF26C6DA);

    return Scaffold(
      backgroundColor: celestialBlue,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
          child: Column(
            children: [
              const SizedBox(height: 60),
              const Text(
                "Inicio de sesión",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 30),
              Card(
                elevation: 10,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(40.0),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 40.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.account_circle,
                        size: 110,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 30),
                      
                      // Input Usuario
                      _buildTextField(
                        controller: _userController,
                        hintText: "Username",
                      ),
                      const SizedBox(height: 15),
                      
                      // Input Contraseña
                      _buildTextField(
                        controller: _passwordController,
                        hintText: "Password",
                        isPassword: true,
                      ),

                      Align(
                        alignment: Alignment.center,
                        child: TextButton(
                          onPressed: () {},
                          child: const Text(
                            "Forgot Password?",
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      
                      // Botón Login con validación
                      ElevatedButton(
                        onPressed: _intentarLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30.0),
                          ),
                        ),
                        child: const Text(
                          "Login",
                          style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("No tengo cuenta.", style: TextStyle(color: Colors.black54)),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const RegistroPage()),
                              );
                            },
                            child: const Text(
                              "Crear cuenta",
                              style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              const Align(alignment: Alignment.center, child: Icon(Icons.keyboard_arrow_up, color: Colors.white, size: 30)),
              const Text("Swipe up", style: TextStyle(color: Colors.white, fontSize: 13)),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.black),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.black45),
        contentPadding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: const BorderSide(color: Colors.black12, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: const BorderSide(color: Colors.grey, width: 2),
        ),
      ),
    );
  }
}