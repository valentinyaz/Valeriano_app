import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  DateTime? selectedDate;
  bool filterWeek = false;
  bool filterMonth = false;
  bool _showCalendar = false;

  Stream<QuerySnapshot<Map<String, dynamic>>> _baseQuery() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return FirebaseFirestore.instance
        .collection('usuarios')
        .doc(uid)
        .collection('estados')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  String _getEmotionText(Map<String, dynamic> data) {
    if (data['flowType'] == 'complete') {
      final main = data['mainEmotion'] ?? '';
      final sub = data['subEmotion'] != null && data['subEmotion'].isNotEmpty
          ? ' (${data['subEmotion']})'
          : '';
      return '$main$sub';
    }
    return moodLabel(data['mood'] ?? 0);
  }

  Color _getEmotionColor(Map<String, dynamic> data) {
    if (data['flowType'] == 'complete') {
      final emotion = (data['mainEmotion'] ?? '').toLowerCase();
      switch (emotion) {
        case 'feliz': return Colors.green;
        case 'triste': return Colors.blue;
        case 'enojado': return Colors.red;
        case 'ansioso': return Colors.orange;
        default: return Colors.blueAccent;
      }
    }

    switch (data['mood']) {
      case 1: return Colors.green;
      case 2: return Colors.orange;
      case 3: return Colors.blue;
      case 4: return Colors.red;
      default: return Colors.grey;
    }
  }

  IconData _getEmotionIcon(Map<String, dynamic> data) {
    if (data['flowType'] == 'complete') {
      final emotion = (data['mainEmotion'] ?? '').toLowerCase();
      switch (emotion) {
        case 'feliz': return Icons.sentiment_satisfied_alt;
        case 'triste': return Icons.sentiment_dissatisfied;
        case 'enojado': return Icons.sentiment_very_dissatisfied;
        case 'ansioso': return Icons.sentiment_neutral;
        default: return Icons.emoji_emotions;
      }
    }

    switch (data['mood']) {
      case 1: return Icons.sentiment_satisfied_alt;
      case 2: return Icons.sentiment_neutral;
      case 3: return Icons.sentiment_dissatisfied;
      case 4: return Icons.sentiment_very_dissatisfied;
      default: return Icons.help_outline;
    }
  }

  Future<void> _showOptions(BuildContext context, String docId) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            onTap: () => Navigator.pop(context, 'eliminar'),
          ),
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Descargar como PDF'),
            onTap: () => Navigator.pop(context, 'descargar'),
          ),
          ListTile(
            leading: const Icon(Icons.close),
            title: const Text('Cancelar'),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );

    if (result == 'eliminar') {
      await _deleteRecord(docId, context);
    } else if (result == 'descargar') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Descargando...')),
      );
    }
  }

  Future<void> _deleteRecord(String docId, BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar registro'),
        content: const Text('¿Estás seguro de eliminar este registro?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(uid)
          .collection('estados')
          .doc(docId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registro eliminado')),
      );
    }
  }

  Widget _buildCalendarView() {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);

    return StatefulBuilder(
      builder: (context, setState) {
        var displayMonth = currentMonth;

        const monthNames = [
          'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
          'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
        ];

        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        displayMonth = DateTime(displayMonth.year, displayMonth.month - 1);
                      });
                    },
                    icon: const Icon(Icons.arrow_back_ios, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.grey.shade100,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  Text(
                    '${monthNames[displayMonth.month - 1]} ${displayMonth.year}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      setState(() {
                        displayMonth = DateTime(displayMonth.year, displayMonth.month + 1);
                      });
                    },
                    icon: const Icon(Icons.arrow_forward_ios, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.grey.shade100,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatCard('Racha actual', '1 día'),
                  _buildStatCard('Mejor racha', '7 días'),
                  _buildStatCard('Registros', '12'),
                ],
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: const [
                    Expanded(child: Center(child: Text('L', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)))),
                    Expanded(child: Center(child: Text('M', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)))),
                    Expanded(child: Center(child: Text('M', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)))),
                    Expanded(child: Center(child: Text('J', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)))),
                    Expanded(child: Center(child: Text('V', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)))),
                    Expanded(child: Center(child: Text('S', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)))),
                    Expanded(child: Center(child: Text('D', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)))),
                  ],
                ),
              ),

              Expanded(
                child: _buildMonthCalendar(displayMonth, context, setState),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMonthCalendar(DateTime month, BuildContext context, StateSetter setState) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final startOffset = firstDay.weekday - 1;
    final totalDays = lastDay.day;

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.2,
      ),
      itemCount: 42,
      itemBuilder: (context, index) {
        final dayIndex = index - startOffset + 1;
        final isCurrentMonth = dayIndex > 0 && dayIndex <= totalDays;

        if (!isCurrentMonth) {
          return Container();
        }

        final day = DateTime(month.year, month.month, dayIndex);
        final isToday = _isSameDay(day, DateTime.now());

        return GestureDetector(
          onTap: () {
            setState(() {
              _showCalendar = false;
              selectedDate = day;
              filterWeek = false;
              filterMonth = false;
            });
          },
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isToday
                  ? Colors.blue.shade50
                  : Colors.transparent,
              border: Border.all(
                color: isToday
                    ? Colors.blue
                    : Colors.grey.shade200,
                width: isToday ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  dayIndex.toString(),
                  style: TextStyle(
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    color: isToday ? Colors.blue : Colors.black,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blueAccent,
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String moodLabel(int mood) {
    switch (mood) {
      case 1: return 'Feliz';
      case 2: return 'Neutral';
      case 3: return 'Triste';
      case 4: return 'Enojado';
      default: return '—';
    }
  }

  bool filterDocument(Timestamp ts) {
    final date = ts.toDate();

    if (selectedDate != null) {
      return date.year == selectedDate!.year &&
          date.month == selectedDate!.month &&
          date.day == selectedDate!.day;
    }

    if (filterWeek) {
      DateTime now = DateTime.now();
      DateTime weekStart = now.subtract(Duration(days: now.weekday - 1));
      DateTime weekEnd = weekStart.add(const Duration(days: 6));
      return date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
          date.isBefore(weekEnd.add(const Duration(days: 1)));
    }

    if (filterMonth) {
      DateTime now = DateTime.now();
      return date.year == now.year && date.month == now.month;
    }

    return true;
  }

  Future<void> pickDate() async {
    final DateTime? newDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
    );

    if (newDate != null) {
      setState(() {
        selectedDate = newDate;
        filterWeek = false;
        filterMonth = false;
        _showCalendar = false;
      });
    }
  }

  void clearFilters() {
    setState(() {
      selectedDate = null;
      filterWeek = false;
      filterMonth = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Bitácora",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _showCalendar = !_showCalendar;
              });
            },
            icon: Icon(
              _showCalendar ? Icons.list : Icons.calendar_today,
              color: Colors.blueAccent,
            ),
          ),
        ],
      ),

      backgroundColor: const Color(0xFFF5F7FA),

      body: Column(
        children: [
          if (!_showCalendar) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    blurRadius: 6,
                    color: Colors.black12,
                    offset: Offset(0, 2),
                  )
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton(
                    onPressed: pickDate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.blueAccent,
                      side: const BorderSide(color: Colors.blueAccent),
                    ),
                    child: const Text("Elegir día"),
                  ),

                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        filterWeek = true;
                        selectedDate = null;
                        filterMonth = false;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      filterWeek ? Colors.blueAccent : Colors.white,
                      foregroundColor:
                      filterWeek ? Colors.white : Colors.blueAccent,
                      side: const BorderSide(color: Colors.blueAccent),
                    ),
                    child: const Text("Semana"),
                  ),

                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        filterMonth = true;
                        selectedDate = null;
                        filterWeek = false;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      filterMonth ? Colors.blueAccent : Colors.white,
                      foregroundColor:
                      filterMonth ? Colors.white : Colors.blueAccent,
                      side: const BorderSide(color: Colors.blueAccent),
                    ),
                    child: const Text("Mes"),
                  ),

                  IconButton(
                    onPressed: clearFilters,
                    icon: const Icon(Icons.close, color: Colors.redAccent),
                  ),
                ],
              ),
            ),
          ],

          Expanded(
            child: _showCalendar
                ? _buildCalendarView()
                : _buildListView(),
          ),
        ],
      ),
    );
  }

  Widget _buildListView() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _baseQuery(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.blueAccent),
          );
        }

        if (!snap.hasData || snap.data!.docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.emoji_emotions_outlined,
                    size: 60, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  "No hay registros aún",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        final filtered = snap.data!.docs.where((doc) {
          final ts = doc.data()['timestamp'] as Timestamp?;
          if (ts == null) return false;
          return filterDocument(ts);
        }).toList();

        if (filtered.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.filter_alt_off, size: 60, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  "No hay registros con ese filtro",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                SizedBox(height: 8),
                Text(
                  "Intenta con otro filtro o quita los filtros",
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: filtered.length,
          itemBuilder: (context, i) {
            final doc = filtered[i];
            final data = doc.data();
            final note = (data['note'] as String?) ?? '';
            final ts = data['timestamp'] as Timestamp?;
            final date = ts != null
                ? DateFormat('dd/MM/yyyy HH:mm').format(ts.toDate())
                : "Sin fecha";
            final reason = data['reason'] as String?;

            return Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getEmotionColor(data),
                  child: Icon(
                    _getEmotionIcon(data),
                    color: Colors.white,
                  ),
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getEmotionText(data),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 17,
                      ),
                    ),
                    if (reason != null && reason.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Chip(
                        label: Text(
                          reason,
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: Colors.blue.shade50,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(date, style: TextStyle(color: Colors.grey.shade600)),
                    if (note.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          note,
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () => _showOptions(context, doc.id),
                ),
                isThreeLine: note.isNotEmpty || (reason != null && reason.isNotEmpty),
              ),
            );
          },
        );
      },
    );
  }
}