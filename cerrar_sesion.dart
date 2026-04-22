import 'package:flutter/material.dart';
import 'login_screen.dart'; // Asegúrate de que la ruta sea correcta

class AuthService {
  // Esta función estática se puede llamar sin crear una instancia de la clase
  static void mostrarAlertaSalida(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // Obliga al usuario a elegir una opción
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.logout, color: Colors.redAccent),
              SizedBox(width: 10),
              Text("Cerrar Sesión"),
            ],
          ),
          content: const Text("¿Estás seguro de que quieres cerrar sesión en  U' KIINIL XOOK?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // Solo cierra el mensaje
              child: const Text("CANCELAR", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                // EL TRUCO MAESTRO: Borra el historial y va al Login
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
              child: const Text("SÍ, SALIR", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}