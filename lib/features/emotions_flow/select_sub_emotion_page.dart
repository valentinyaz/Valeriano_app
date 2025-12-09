import 'package:flutter/material.dart';
import 'select_reason_page.dart';

class SelectSubEmotionPage extends StatefulWidget {
  final String mainEmotion;

  const SelectSubEmotionPage({
    super.key,
    required this.mainEmotion,
  });

  @override
  State<SelectSubEmotionPage> createState() => _SelectSubEmotionPageState();
}

class _SelectSubEmotionPageState extends State<SelectSubEmotionPage> {
  String? _selectedSubEmotion;

  // Sub-emociones según la emoción principal (como en tu imagen)
  List<String> _getSubEmotions() {
    switch (widget.mainEmotion.toLowerCase()) {
      case 'feliz':
        return ['Agradecido', 'Emocionado', 'Orgulloso', 'Tranquilo', 'Contento', 'Optimista'];
      case 'triste':
        return ['Desanimado', 'Melancólico', 'Desesperanzado', 'Solo', 'Vulnerable', 'Afectado'];
      case 'enojado':
        return ['Frustrado', 'Irritado', 'Molesto', 'Indignado', 'Impaciente', 'Resentido'];
      case 'ansioso':
        return ['Nervioso', 'Preocupado', 'Asustado', 'Inseguro', 'Agobiado', 'Intranquilo'];
      default:
        return ['Confundido', 'Neutral', 'Cansado', 'Indiferente', 'Expectante'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final subEmotions = _getSubEmotions();

    return Scaffold(
      appBar: AppBar(
        title: Text("Selecciona una sub-emoción"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Selecciona la emoción específica que mejor describe cómo te sientes:",
              style: TextStyle(fontSize: 17, color: Colors.grey.shade700),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.separated(
                itemCount: subEmotions.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final subEmotion = subEmotions[index];
                  final selected = _selectedSubEmotion == subEmotion;

                  return ListTile(
                    onTap: () => setState(() => _selectedSubEmotion = subEmotion),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    tileColor: selected
                        ? Theme.of(context).primaryColor.withOpacity(0.1)
                        : Colors.grey.shade100,
                    leading: Checkbox(
                      value: selected,
                      onChanged: (bool? value) {
                        setState(() {
                          _selectedSubEmotion = value! ? subEmotion : null;
                        });
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    title: Text(
                      subEmotion,
                      style: TextStyle(
                        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                        color: selected
                            ? Theme.of(context).primaryColor
                            : Colors.black87,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedSubEmotion == null
                    ? null
                    : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SelectReasonPage(
                        mainEmotion: widget.mainEmotion,
                        subEmotion: _selectedSubEmotion!,
                      ),
                    ),
                  );
                },
                child: const Text("Siguiente"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}