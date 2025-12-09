import 'package:flutter/material.dart';
import 'add_note_page.dart';

class SelectReasonPage extends StatefulWidget {
  final String mainEmotion;
  final String subEmotion;

  const SelectReasonPage({
    super.key,
    required this.mainEmotion,
    required this.subEmotion,
  });

  @override
  State<SelectReasonPage> createState() => _SelectReasonPageState();
}

class _SelectReasonPageState extends State<SelectReasonPage> {
  List<String> _selectedReasons = []; // ✅ Ahora es una LISTA para múltiples

  final List<String> reasons = [
    "conmigo mismo",
    "con mi familia",
    "con amigos",
    "con mi pareja",
    "por la escuela",
    "por el trabajo",
    "por dinero",
    "por salud",
    "otro motivo",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("¿Por qué te sentiste así?"),
        actions: [
          if (_selectedReasons.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${_selectedReasons.length} seleccionados',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),

      body: Column(
        children: [
          // INSTRUCCIONES
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              "Puedes seleccionar varios motivos:",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
          ),

          // LISTA DE MOTIVOS (MULTISELECCIÓN)
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: reasons.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final reason = reasons[index];
                final isSelected = _selectedReasons.contains(reason);

                return Card(
                  elevation: isSelected ? 2 : 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isSelected ? Colors.blue : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: ListTile(
                    leading: Icon(
                      isSelected
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: isSelected ? Colors.blue : Colors.grey,
                    ),
                    title: Text(
                      reason,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        color: isSelected ? Colors.blue.shade800 : Colors.black87,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check, color: Colors.blue)
                        : null,
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedReasons.remove(reason);
                        } else {
                          _selectedReasons.add(reason);
                        }
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // BOTÓN CONTINUAR
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _selectedReasons.isEmpty
                    ? null
                    : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddNotePage(
                        mainEmotion: widget.mainEmotion,
                        subEmotion: widget.subEmotion,
                        reasons: _selectedReasons, // ✅ Ahora es List<String>
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("Continuar"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}