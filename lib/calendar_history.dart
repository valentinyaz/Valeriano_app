import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class CalendarHistoryPage extends StatefulWidget {
  const CalendarHistoryPage({super.key});

  @override
  State<CalendarHistoryPage> createState() => _CalendarHistoryPageState();
}

class _CalendarHistoryPageState extends State<CalendarHistoryPage> {
  DateTime _selectedDate = DateTime.now();
  final Map<DateTime, List<Map<String, dynamic>>> _registrosPorDia = {};

  @override
  void initState() {
    super.initState();
    _cargarRegistros();
  }

  Future<void> _cargarRegistros() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(user.uid)
        .collection('estados')
        .orderBy('timestamp', descending: true)
        .get();

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final timestamp = data['timestamp'] as Timestamp?;
      if (timestamp != null) {
        final fecha = timestamp.toDate();
        final fechaSinHora = DateTime(fecha.year, fecha.month, fecha.day);

        if (!_registrosPorDia.containsKey(fechaSinHora)) {
          _registrosPorDia[fechaSinHora] = [];
        }

        _registrosPorDia[fechaSinHora]!.add({
          'id': doc.id,
          ...data,
        });
      }
    }

    setState(() {});
  }

  // Obtener emoción principal del día (para mostrar en calendario)
  String? _getEmocionDelDia(DateTime fecha) {
    final registros = _registrosPorDia[fecha];
    if (registros == null || registros.isEmpty) return null;

    // Toma la primera emoción del día
    final registro = registros.first;
    return registro['mainEmotion'] ??
        _getEmocionVieja(registro['mood']);
  }

  String? _getEmocionVieja(int? mood) {
    switch (mood) {
      case 1: return 'Feliz';
      case 2: return 'Neutral';
      case 3: return 'Triste';
      case 4: return 'Enojado';
      default: return null;
    }
  }

  Color _getColorEmocion(String? emocion) {
    switch (emocion?.toLowerCase()) {
      case 'feliz': return Colors.green;
      case 'triste': return Colors.blue;
      case 'enojado': return Colors.red;
      case 'ansioso': return Colors.orange;
      case 'neutral': return Colors.grey;
      default: return Colors.grey.shade300;
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final diasEnMes = DateUtils.getDaysInMonth(now.year, now.month);
    final primerDia = DateTime(now.year, now.month, 1);
    final diaInicio = primerDia.subtract(Duration(days: primerDia.weekday - 1));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bitácora'),
        actions: [
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () => setState(() => _selectedDate = DateTime.now()),
          ),
        ],
      ),
      body: Column(
        children: [
          // ENCABEZADO CON MES Y AÑO
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.grey.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMMM yyyy', 'es').format(now),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Racha actual',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const Text(
                      '1 día',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Mejor racha',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const Text(
                      '7 días',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // DÍAS DE LA SEMANA
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: ['L', 'M', 'M', 'J', 'V', 'S', 'D']
                  .map((dia) => Expanded(
                child: Center(
                  child: Text(
                    dia,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ))
                  .toList(),
            ),
          ),

          // CALENDARIO
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1,
              ),
              itemCount: 42, // 6 semanas
              itemBuilder: (context, index) {
                final fecha = diaInicio.add(Duration(days: index));
                final esMesActual = fecha.month == now.month;
                final esHoy = _isSameDay(fecha, DateTime.now());
                final emocion = _getEmocionDelDia(fecha);

                return GestureDetector(
                  onTap: () {
                    if (esMesActual && _registrosPorDia.containsKey(fecha)) {
                      _mostrarRegistrosDia(context, fecha);
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: esHoy
                          ? Colors.blue.shade50
                          : Colors.transparent,
                      border: esHoy
                          ? Border.all(color: Colors.blue, width: 2)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          fecha.day.toString(),
                          style: TextStyle(
                            color: esMesActual ? Colors.black : Colors.grey.shade400,
                            fontWeight: esHoy ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        if (emocion != null) ...[
                          const SizedBox(height: 4),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _getColorEmocion(emocion),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // REGISTROS DEL DÍA SELECCIONADO
          if (_registrosPorDia.containsKey(_selectedDate))
            _buildRegistrosDia(_selectedDate),
        ],
      ),
    );
  }

  void _mostrarRegistrosDia(BuildContext context, DateTime fecha) {
    showModalBottomSheet(
      context: context,
      builder: (context) => _buildRegistrosDiaModal(fecha),
    );
  }

  Widget _buildRegistrosDiaModal(DateTime fecha) {
    final registros = _registrosPorDia[fecha] ?? [];

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat('EEEE d MMMM', 'es').format(fecha),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...registros.map((registro) => _buildTarjetaRegistro(registro)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegistrosDia(DateTime fecha) {
    final registros = _registrosPorDia[fecha] ?? [];

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Registros del ${DateFormat('d MMMM', 'es').format(fecha)}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...registros.map((registro) => _buildTarjetaRegistro(registro)),
        ],
      ),
    );
  }

  Widget _buildTarjetaRegistro(Map<String, dynamic> registro) {
    final esNuevo = registro['flowType'] == 'complete';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('hh:mm a').format(
                    (registro['timestamp'] as Timestamp).toDate(),
                  ),
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'eliminar',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Eliminar'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'descargar',
                      child: Row(
                        children: [
                          Icon(Icons.download),
                          SizedBox(width: 8),
                          Text('Descargar'),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'eliminar') {
                      _eliminarRegistro(registro['id']);
                    }
                  },
                ),
              ],
            ),

            if (esNuevo) ...[
              Text(
                registro['mainEmotion'] ?? '',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (registro['subEmotion'] != null)
                Chip(
                  label: Text(registro['subEmotion']),
                  backgroundColor: Colors.blue.shade50,
                ),
              if (registro['reason'] != null)
                Text('Motivo: ${registro['reason']}'),
            ] else ...[
              Row(
                children: [
                  _getIconoEmocionVieja(registro['mood']),
                  const SizedBox(width: 8),
                  Text(_getEmocionVieja(registro['mood']) ?? ''),
                ],
              ),
            ],

            if (registro['note'] != null && registro['note'].isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  registro['note'],
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _getIconoEmocionVieja(int? mood) {
    switch (mood) {
      case 1: return const Icon(Icons.sentiment_satisfied, color: Colors.green);
      case 2: return const Icon(Icons.sentiment_neutral, color: Colors.orange);
      case 3: return const Icon(Icons.sentiment_dissatisfied, color: Colors.blue);
      case 4: return const Icon(Icons.sentiment_very_dissatisfied, color: Colors.red);
      default: return const Icon(Icons.help_outline, color: Colors.grey);
    }
  }

  Future<void> _eliminarRegistro(String id) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(user.uid)
        .collection('estados')
        .doc(id)
        .delete();

    await _cargarRegistros();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}