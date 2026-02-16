import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'APISS/gemini.dart';
import 'models/modeloTar.dart';
import 'diseños/tarDiseño.dart';

// Cambiamos void main() a Future<void> main() async
Future<void> main() async {
  // Le decimos a Flutter que espere a cargar todo antes de iniciar
  WidgetsFlutterBinding.ensureInitialized();

  // Cargamos nuestro archivo secreto
  await dotenv.load(fileName: ".env");

  runApp(const MiAppEstudio());
}

class MiAppEstudio extends StatelessWidget {
  const MiAppEstudio({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Estudiando',
      home: PantallaInicio(),
    );
  }
}

// --- PANTALLA 1: INICIO ---
class PantallaInicio extends StatefulWidget {
  const PantallaInicio({super.key});

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  final TextEditingController _controladorMateria = TextEditingController();
  bool _cargando = false; // Para mostrar un circulito mientras Gemini piensa

  void _buscarMateria() async {
    if (_controladorMateria.text.isEmpty) return; // No hacer nada si está vacío

    setState(() {
      _cargando = true;
    });

    try {
      // Llamamos a la IA
      List<ModeloTarjeta> tarjetasGeneradas = await generarTarjetasIA(
        _controladorMateria.text,
      );

      // Si todo sale bien, navegamos a la pantalla de las tarjetas
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PantallaTarjetas(tarjetas: tarjetasGeneradas),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Uy, hubo un error: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 217, 245, 250),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Ingresa el tema o materia ",
              style: TextStyle(
                color: Colors.black,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controladorMateria,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                hintText: "Ej. Biología",
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.black54),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.black, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 40),
            _cargando
                ? const CircularProgressIndicator(color: Color(0xFFa377f8))
                : ElevatedButton(
                    onPressed: _buscarMateria,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(
                        0xFFa377f8,
                      ), // Color morado de tu tarjeta
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Generar Tarjetas"),
                  ),
          ],
        ),
      ),
    );
  }
}

// --- PANTALLA 2: LAS TARJETAS (PAGEVIEW VERTICAL) ---
class PantallaTarjetas extends StatelessWidget {
  final List<ModeloTarjeta> tarjetas;

  const PantallaTarjetas({super.key, required this.tarjetas});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFfad9d9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0, // Sin sombra
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      // PageView.builder nos permite hacer el "swipe"
      body: PageView.builder(
        scrollDirection:
            Axis.vertical, // ¡Esto hace que se deslice hacia arriba!
        itemCount: tarjetas.length + 1, // +1 para agregar la pantalla final
        itemBuilder: (context, index) {
          // Si llegamos al final de las tarjetas...
          if (index == tarjetas.length) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "¡FELICIDADES TERMINASTE!",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // Regresa a la pantalla de inicio
                  },
                  child: const Text("Volver al inicio"),
                ),
              ],
            );
          }

          // Si no es el final, mostramos la tarjeta correspondiente centrada
          return Center(child: TarjetaEstudio(tarjeta: tarjetas[index]));
        },
      ),
    );
  }
}
