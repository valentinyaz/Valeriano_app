import 'package:flutter/material.dart';
import 'package:valeriano_app/home_page.dart'; // Tu página principal

class EmotionSavedPage extends StatelessWidget {
  final String mainEmotion;
  final String subEmotion;
  final String reason;
  final String? note;

  const EmotionSavedPage({
    super.key,
    required this.mainEmotion,
    required this.subEmotion,
    required this.reason,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Registro guardado"),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icono de éxito
            const Center(
              child: Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 70,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "¡Tu registro emocional ha sido guardado!",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            _infoBox("Emoción principal", mainEmotion),
            const SizedBox(height: 14),

            _infoBox("Sub-emoción", subEmotion),
            const SizedBox(height: 14),

            _infoBox("Motivo", reason),
            const SizedBox(height: 14),

            if (note != null && note!.trim().isNotEmpty)
              _infoBox("Nota adicional", note!),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // Esto SÍ lleva al inicio
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HomePage(),
                    ),
                        (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Volver al inicio",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _infoBox(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: const TextStyle(fontSize: 16),
          )
        ],
      ),
    );
  }
}