import 'package:flutter/material.dart';
import '../models/modeloTar.dart'; // Importamos tu modelo

class TarjetaEstudio extends StatefulWidget {
  final ModeloTarjeta tarjeta;

  const TarjetaEstudio({super.key, required this.tarjeta});

  @override
  State<TarjetaEstudio> createState() => _TarjetaEstudioState();
}

class _TarjetaEstudioState extends State<TarjetaEstudio> {
  // Esta variable controla si vemos la pregunta (false) o la respuesta (true)
  bool mostrarRespuesta = false;

  // Función para voltear la tarjeta al tocarla
  void _voltearTarjeta() {
    setState(() {
      mostrarRespuesta = !mostrarRespuesta;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return OrientationBuilder(
      builder: (context, orientation) {
        // Checamos si la orientación es horizontal
        final esHorizontal = orientation == Orientation.landscape;

        return GestureDetector(
          onTap: _voltearTarjeta,
          child: Container(
            // Ajustamos las proporciones:
            // Si está horizontal, ocupa la mitad del ancho. Si está vertical, el 85%.
            width: esHorizontal ? size.width * 0.5 : size.width * 0.85,
            height: esHorizontal ? size.height * 0.7 : size.height * 0.65,
            decoration: BoxDecoration(
              color: const Color(0xFFe3dce4),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFFa377f8),
                  offset: Offset(8, 8),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              // Le pasamos la variable 'esHorizontal' a la pregunta para acomodar la imagen
              child: mostrarRespuesta
                  ? _construirRespuesta()
                  : _construirPregunta(esHorizontal),
            ),
          ),
        );
      },
    );
  }

  Widget _construirPregunta(bool esHorizontal) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // La imagen (si existe)
        if (widget.tarjeta.imagenRuta != null) ...[
          Expanded(
            flex: esHorizontal ? 3 : 2,
            child: Image.asset(widget.tarjeta.imagenRuta!, fit: BoxFit.contain),
          ),
          const SizedBox(height: 20), // Espacio entre imagen y texto
        ],

        // EL COMBO MÁGICO PARA EL TEXTO: Flexible + Scroll
        Flexible(
          flex: 4, // Le damos prioridad de espacio al texto
          child: SingleChildScrollView(
            physics:
                const BouncingScrollPhysics(), // Hace que el scroll se vea suave al rebotar
            child: Text(
              widget.tarjeta.preguntaTexto,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20, // Ajusté a 20 para que quepa mejor
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- Cara de la RESPUESTA ---
  Widget _construirRespuesta() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // EL COMBO MÁGICO APLICADO A LA RESPUESTA
        Flexible(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(
                8.0,
              ), // Un margencito extra de seguridad
              child: Text(
                widget.tarjeta.respuestaTexto,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
