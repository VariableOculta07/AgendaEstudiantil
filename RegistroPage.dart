import 'package:flutter/material.dart';

// Este archivo contendrá el diseño turquesa para crear una nueva cuenta.
class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  // Controladores para capturar lo que el usuario escribe
  final _nombresController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  
  // Variable para ocultar/mostrar la contraseña
  bool _ocultarContrasena = true;

  @override
  void dispose() {
    // Limpiamos los controladores para ahorrar memoria al salir
    _nombresController.dispose();
    _apellidosController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  // --- LÓGICA DE REGISTRO SIMULADA ---
  void _realizarRegistro() {
    String nombres = _nombresController.text;
    String correo = _correoController.text;

    if (nombres.isNotEmpty && correo.isNotEmpty) {
      // Si los campos están llenos, simulamos éxito
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("¡Cuenta creada para $nombres!"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      // Regresamos a la pantalla de Login después de 2 segundos
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pop(context); 
      });
    } else {
      // Si falta algo, avisamos
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Por favor, llena los campos obligatorios."),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // --- BUILD DE LA INTERFAZ ---
  @override
  Widget build(BuildContext context) {
    // Definimos el color turquesa de tu diseño de referencia
    const colorTurquesaBase = Color(0xFF4DD0E1); 

    return Scaffold(
      backgroundColor: colorTurquesaBase, // Fondo turquesa completo
      body: SafeArea(
        child: SingleChildScrollView( // Permite hacer scroll si aparece el teclado
          child: Column(
            children: [
              // Botón para regresar al Login
              Padding(
                padding: const EdgeInsets.all(10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),

              // Título superior
              const Text(
                "REGISTRO DE USUARIO",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 30),

              // CONTENEDOR BLANCO PREMIUM (Similar al de tu diseño)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 25),
                padding: const EdgeInsets.fromLTRB(25, 30, 25, 40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(35), // Bordes redondeados
                  boxShadow: [
                    // Sombra suave estilo Premium
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icono de perfil gris central
                    const Center(
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: Color(0xFFF0F0F0),
                        child: Icon(Icons.person_rounded, size: 50, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // CAMPO: NOMBRES
                    _buildLabelFormulario("Nombres"),
                    _buildCampoTexto(_nombresController, Icons.person_outline_rounded, ""),
                    const SizedBox(height: 20),

                    // CAMPO: APELLIDOS
                    _buildLabelFormulario("Apellidos"),
                    _buildCampoTexto(_apellidosController, Icons.people_outline_rounded, " "),
                    const SizedBox(height: 20),

                    // CAMPO: CORREO
                    _buildLabelFormulario("Correo Electrónico"),
                    _buildCampoTexto(_correoController, Icons.email_outlined, "ejemplo@correo.com", tecladoEmail: true),
                    const SizedBox(height: 20),

                    // CAMPO: CONTRASEÑA
                    _buildLabelFormulario("Contraseña"),
                    _buildCampoContrasena(),
                    const SizedBox(height: 45),

                    // BOTÓN: REGISTRARSE (Inspirado en tu diseño de referencia)
                    Center(
                      child: SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          onPressed: _realizarRegistro,
                          icon: const Icon(Icons.app_registration_rounded, color: Colors.white),
                          label: const Text(
                            "CREAR CUENTA AHORA",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              letterSpacing: 1.0,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorTurquesaBase, // Color turquesa
                            elevation: 5,
                            shadowColor: colorTurquesaBase.withOpacity(0.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20), // Bordes del botón
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGETS AUXILIARES PARA EL FORMULARIO ---

  // Etiqueta negra arriba del campo
  Widget _buildLabelFormulario(String texto) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, bottom: 8),
      child: Text(
        texto,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Colors.black87),
      ),
    );
  }

  // Campo de texto estándar
  Widget _buildCampoTexto(TextEditingController controller, IconData icono, String hint, {bool tecladoEmail = false}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: TextField(
        controller: controller,
        keyboardType: tecladoEmail ? TextInputType.emailAddress : TextInputType.text,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
          prefixIcon: Icon(icono, color: Colors.grey, size: 20),
          border: InputBorder.none, // Quitamos el borde por defecto
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }

  // Campo de texto especial para contraseña (con el ojito)
  Widget _buildCampoContrasena() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: TextField(
        controller: _contrasenaController,
        obscureText: _ocultarContrasena, // Oculta el texto
        decoration: InputDecoration(
          hintText: "contraseña",
          hintStyle: const TextStyle(color: Colors.grey),
          prefixIcon: const Icon(Icons.lock_outline_rounded, color: Colors.grey, size: 20),
          // Icono del ojito para mostrar/ocultar
          suffixIcon: IconButton(
            icon: Icon(
              _ocultarContrasena ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              color: Colors.grey,
              size: 20,
            ),
            onPressed: () {
              setState(() {
                _ocultarContrasena = !_ocultarContrasena;
              });
            },
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }
}