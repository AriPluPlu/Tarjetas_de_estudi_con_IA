import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/modeloTar.dart'; // Importamos tu modelo
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:math';

Future<List<ModeloTarjeta>> generarTarjetasIA(String materia) async {
  final apiKey = dotenv.env['API_KEY'] ?? '';

  // Usaremos el modelo flash que es rapidísimo
  final model = GenerativeModel(
    model: 'gemini-3-flash-preview',
    apiKey: apiKey,
  );
  final prompt =
      '''
  Hola geminis, puedes generarme 20 preguntas con sus respectivas respuestas para estudiar sobre la materia "$materia".
  Es vital que respondas ESTRICTAMENTE con un arreglo en formato JSON con la siguiente estructura, sin texto adicional ni saludos:
  [
    {"pregunta": "Aquí va la pregunta 1", "respuesta": "Aquí va la respuesta 1"},
    {"pregunta": "Aquí va la pregunta 2", "respuesta": "Aquí va la respuesta 2"}
  ]
  ''';

  final content = [Content.text(prompt)];
  final response = await model.generateContent(content);

  final String textoRespuesta = response.text ?? '[]';
  final String jsonLimpio = textoRespuesta
      .replaceAll('```json', '')
      .replaceAll('```', '')
      .trim();

  // Convertimos el texto JSON a una lista de Dart
  List<dynamic> datosMapeados = jsonDecode(jsonLimpio);
  final random = Random();
  final misImagenes = [
    'assets/images/abeja.jpeg',
    'assets/images/platano.jpeg',
  ];

  // Convertimos esa lista en una lista de tu "ModeloTarjeta"
  List<ModeloTarjeta> tarjetasFinales = datosMapeados.map((item) {
    String imagenElegida = misImagenes[random.nextInt(misImagenes.length)];
    return ModeloTarjeta(
      preguntaTexto: item['pregunta'],
      respuestaTexto: item['respuesta'],
      imagenRuta: imagenElegida, // Aquí asignamos la imagen aleatoria
    );
  }).toList();

  return tarjetasFinales;
}
