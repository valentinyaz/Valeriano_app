import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'emotion_saved_page.dart';

class AddNotePage extends StatefulWidget {
  final String mainEmotion;
  final String subEmotion;
  final List<String> reasons;

  const AddNotePage({
    super.key,
    required this.mainEmotion,
    required this.subEmotion,
    required this.reasons,
  });

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final TextEditingController _noteController = TextEditingController();
  bool _isSaving = false;
  bool _hasSaved = false;
  final GlobalKey _buttonKey = GlobalKey();

  Future<void> _saveToFirestore() async {
    if (_isSaving || _hasSaved) {
      print('⚠️ Ya se está guardando o ya se guardó, ignorando');
      return;
    }

    setState(() {
      _isSaving = true;
      _hasSaved = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No hay usuario logueado')),
        );
        _resetSavingState();
        return;
      }

      final uid = user.uid;
      final uniqueId = '${DateTime.now().millisecondsSinceEpoch}_${uid}';

      // VERIFICACIÓN EXTRA: Revisar si YA existe
      final docRef = FirebaseFirestore.instance
          .collection('usuarios')
          .doc(uid)
          .collection('estados')
          .doc(uniqueId);

      final exists = await docRef.get();

      if (exists.exists) {
        print('⚠️ El documento $uniqueId YA EXISTE, navegando sin guardar');
      } else {
        // SOLO GUARDAR SI NO EXISTE
        await docRef.set({
          'flowType': 'complete',
          'mainEmotion': widget.mainEmotion,
          'subEmotion': widget.subEmotion,
          'motives': widget.reasons,
          'reason': widget.reasons.join(', '),
          'note': _noteController.text.trim(),
          'timestamp': Timestamp.now(),
          'createdAt': FieldValue.serverTimestamp(),
          'uniqueDocId': uniqueId,
        });

        print('✅ Emoción guardada ÚNICA: $uniqueId');
      }

      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => EmotionSavedPage(
            mainEmotion: widget.mainEmotion,
            subEmotion: widget.subEmotion,
            reason: widget.reasons.join(', '),
            note: _noteController.text.trim(),
          ),
        ),
            (route) => false,
      );

    } catch (e) {
      print('❌ Error: $e');
      _resetSavingState();
    }
  }

  void _resetSavingState() {
    if (mounted) {
      setState(() {
        _isSaving = false;
        _hasSaved = false;
      });
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("¿Quieres agregar algo más?"),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Resumen:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSummaryRow('Emoción principal:', widget.mainEmotion),
                    _buildSummaryRow('Sub-emoción:', widget.subEmotion),
                    _buildSummaryRow(
                      'Motivos:',
                      widget.reasons.join('\n• '),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            const Text(
              "Puedes agregar detalles sobre cómo te sentiste o qué pasó:",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _noteController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Escribe aquí (opcional)...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const Spacer(),

            SizedBox(
              key: _buttonKey,
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveToFirestore,
                child: _isSaving
                    ? const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(width: 10),
                    Text('Guardando...'),
                  ],
                )
                    : const Text("Guardar y Finalizar"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}