import 'dart:math';

class FrasesService {
  // Nuestra lista "secreta" de frases
  static final List<String> _frases = [
    "¡Vas por muy buen camino!",
    "Cada paso cuenta, sigue así.",
    "Hoy es un gran día para aprender algo nuevo.",
    "Tu esfuerzo de hoy es tu éxito de mañana.",
    "¡No te detengas, lo estás logrando!",
    "Organizar tu tiempo es organizar tu futuro.",
    "Haz que hoy valga la pena.",
    "¡Eres más capaz de lo que crees!",
    "La constancia es la clave del éxito.",
    "¡Dale con todo a tus estudios hoy!"
  ];

  // Esta función elige una al azar y la regresa
  static String obtenerFraseAleatoria() {
    final random = Random();
    return _frases[random.nextInt(_frases.length)];
  }
}