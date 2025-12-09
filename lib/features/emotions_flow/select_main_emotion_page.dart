import 'package:flutter/material.dart';
import 'select_sub_emotion_page.dart';

class SelectMainEmotionPage extends StatefulWidget {
  final DateTime selectedDate;

  const SelectMainEmotionPage({
    super.key,
    required this.selectedDate,
  });

  @override
  State<SelectMainEmotionPage> createState() => _SelectMainEmotionPageState();
}

class _SelectMainEmotionPageState extends State<SelectMainEmotionPage> {
  String? _mainEmotion;

  final List<Map<String, dynamic>> emotions = [
    {'label': 'Feliz', 'icon': Icons.sentiment_satisfied_alt, 'color': Colors.green},
    {'label': 'Triste', 'icon': Icons.sentiment_dissatisfied, 'color': Colors.blue},
    {'label': 'Enojado', 'icon': Icons.sentiment_very_dissatisfied, 'color': Colors.red},
    {'label': 'Ansioso', 'icon': Icons.sentiment_neutral, 'color': Colors.orange},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("¿Cómo te sentiste?")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Selecciona la emoción principal que mejor representa tu día.",
              style: TextStyle(fontSize: 17),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            Expanded(
              child: GridView.builder(
                itemCount: emotions.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: .95,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                ),
                itemBuilder: (_, i) {
                  final emo = emotions[i];
                  final selected = _mainEmotion == emo['label'];

                  return GestureDetector(
                    onTap: () => setState(() => _mainEmotion = emo['label']),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: selected ? emo['color'].withOpacity(.15) : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: selected ? emo['color'] : Colors.grey.shade300,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(emo['icon'], size: 45, color: emo['color']),
                          const SizedBox(height: 10),
                          Text(
                            emo['label'],
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                              color: selected ? emo['color'] : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _mainEmotion == null
                    ? null
                    : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SelectSubEmotionPage(
                        mainEmotion: _mainEmotion!,  // <-- YA ES STRING
                      ),
                    ),
                  );
                },
                child: const Text("Siguiente"),
              ),
            )
          ],
        ),
      ),
    );
  }
}