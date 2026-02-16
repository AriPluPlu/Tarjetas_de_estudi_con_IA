//Aqui solo debe ir la estructura de los datos que debe llevar la atejeta
class ModeloTarjeta {
  final String preguntaTexto;
  final String respuestaTexto;
  final String? imagenRuta;

  ModeloTarjeta({
    required this.preguntaTexto,
    required this.respuestaTexto,
    this.imagenRuta,
  });
}
