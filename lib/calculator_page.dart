// Elaborado por Victorino
import 'package:flutter/material.dart';
// Importa las herramientas visuales y widgets principales de Flutter

// Elaborado por Valentin
import 'package:firebase_auth/firebase_auth.dart';
// Permite obtener el usuario actualmente autenticado en Firebase

import 'package:cloud_firestore/cloud_firestore.dart';
// Permite hacer lecturas y consultas a la base de datos Firestore


// Elaborado por Victorino
class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
// Esta pantalla usa StatefulWidget porque el promedio se actualiza dinámicamente
}


// Elaborado por Valentin
class _CalculatorPageState extends State<CalculatorPage> {
  double average = 0;
  // Guarda el promedio calculado para mostrarlo en pantalla

  bool loading = true;
  // Indica si se están descargando datos de Firestore

  String periodText = '';
  // Mensaje que se mostrará arriba del promedio (“No hay datos”, “Promedio de 7 días”, etc.)

  @override
  void initState() {
    super.initState();
    _computeAverage();
    // Se llama una vez al abrir la pantalla para calcular el promedio automáticamente
  }


  // Elaborado por Victorino
  Future<void> _computeAverage() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    // Obtiene el ID del usuario logueado. Si no hay usuario, uid será null


    // SI NO HAY USUARIO LOGUEADO
    if (uid == null) {
      setState(() {
        loading = false;              // Quita la animación de carga
        average = 0;                  // No hay promedio posible
        periodText = 'No se encontró usuario.';
      });
      return;
      // Termina la función porque no se puede continuar sin usuario
    }


    // Elaborado por Valentin
    final now = DateTime.now();
    // Obtiene la fecha y hora actuales

    final sevenDaysAgo = now.subtract(const Duration(days: 7));
    // Calcula la fecha exacta de hace 7 días para filtrar datos por periodo


    // Consulta en Firestore todos los estados del usuario de los últimos 7 días
    final snapshot = await FirebaseFirestore.instance
        .collection('usuarios')           // Colección principal
        .doc(uid)                         // Documento con el ID del usuario
        .collection('estados')            // Subcolección de estados guardados
        .where(
      'timestamp',
      isGreaterThanOrEqualTo: Timestamp.fromDate(sevenDaysAgo),
    )                                 // Filtra solo los recientes
        .get();                           // Ejecuta la consulta y trae los datos

    final docs = snapshot.docs;
    // Guarda la lista de documentos encontrados


    // Elaborado por Victorino
    // SI NO EXISTE NI UN REGISTRO EN LOS ÚLTIMOS 7 DÍAS
    if (docs.isEmpty) {
      setState(() {
        average = 0;
        periodText = 'No hay datos en los últimos 7 días';
        loading = false;
      });
      return;
    }


    // Ahora filtramos solo valores válidos de "mood"
    final List<int> values = [];

    for (var doc in docs) {
      final data = doc.data();           // Obtiene todo el documento como mapa
      final moodValue = data['mood'];    // Extrae el campo "mood"

      // SI mood ES UN ENTERO Y MAYOR A 0, SE AGREGA A LA LISTA
      if (moodValue is int && moodValue > 0) {
        values.add(moodValue);
      }
    }


    // Elaborado por Valentin
    // SI TODOS LOS DOCUMENTOS TENÍAN mood INVÁLIDO
    if (values.isEmpty) {
      setState(() {
        average = 0;
        periodText = 'No hay datos válidos en los últimos 7 días';
        loading = false;
      });
      return;
    }

    // SUMA TODOS LOS VALORES
    final sum = values.reduce((a, b) => a + b);

    // PROMEDIO = SUMA / CANTIDAD DE REGISTROS
    final avg = sum / values.length;


    setState(() {
      average = avg;                         // Guarda el promedio real
      periodText = 'Promedio últimos 7 días';
      loading = false;                       // Termina la carga
    });
    // setState refresca la interfaz gráfica para que los datos aparezcan actualizados
  }


  // Elaborado por Victorino
  @override
  Widget build(BuildContext context) {
    // Si average = 0 mostramos "--". Si tiene valor, se formatea a 1 decimal.
    final displayAvg = average == 0 ? '--' : average.toStringAsFixed(1);

    // LinearProgressIndicator necesita un valor entre 0 y 1
    // Aquí normalizamos el promedio asumiendo que el máximo es 3
    final progress = (average / 3).clamp(0.0, 1.0);


    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora'),  // Título de la barra superior
      ),

      body: Padding(
        padding: const EdgeInsets.all(20), // Margen general

        child: loading
            ? const Center(
          child: CircularProgressIndicator(),
          // Animación mientras carga los datos
        )

            : Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Text(
              'Calculadora',
              style: Theme.of(context).textTheme.headlineSmall,
            ),

            const SizedBox(height: 8),

            Text(
              periodText, // Mensaje dinámico según el estado del cálculo
              style: const TextStyle(color: Colors.black54),
            ),

            const SizedBox(height: 20),


            // Elaborado por Valentin
            Text(
              displayAvg,
              // Muestra el promedio calculado o "--"
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),

            const SizedBox(height: 12),


            // Barra visual del progreso (0 → malo, 3 → excelente)
            LinearProgressIndicator(
              value: progress,  // Valor normalizado entre 0 y 1
              minHeight: 12,
            ),

            const SizedBox(height: 20),


            ElevatedButton(
              // onPressed: Se ejecuta al oprimir el botón
              onPressed: () => Navigator.pop(context),
              // Navigator.pop(context) regresa a la pantalla anterior
              // Esto funciona si home_page.dart llamó a CalculatorPage con:
              // Navigator.push(context, MaterialPageRoute(builder: (_) => CalculatorPage()));

              child: const Text('Regresar'),
            )
          ],
        ),
      ),
    );
  }
}