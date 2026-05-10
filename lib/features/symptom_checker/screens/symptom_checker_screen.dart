import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../services/symptom_api_service.dart';


class SymptomCheckerPage extends StatefulWidget {
  const SymptomCheckerPage({Key? key}) : super(key: key);

  @override
  State<SymptomCheckerPage> createState() => _SymptomCheckerPageState();
}

class _SymptomCheckerPageState extends State<SymptomCheckerPage> {
  final TextEditingController symptomsController = TextEditingController();
  final TextEditingController durationController = TextEditingController();

  String result = "";
  bool loading = false;

  String? selectedAgeGroup;


 Future<void> checkSymptoms() async {
  final symptoms = symptomsController.text.trim();
  final duration = durationController.text.trim();

  if (symptoms.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please describe your symptoms.")),
    );
    return;
  }

  setState(() {
    loading = true;
    result = "";
  });

  final extraContext = StringBuffer();
  if (selectedAgeGroup != null) {
    extraContext.write("Age group: $selectedAgeGroup. ");
  }
  if (duration.isNotEmpty) {
    extraContext.write("Duration of symptoms: $duration. ");
  }

  final combinedText = "$symptoms. $extraContext";

  try {
    final apiResult =
        await SymptomApiService.checkSymptoms(combinedText);

    setState(() {
      result = apiResult;
    });
  } catch (e) {
    setState(() {
      result = "Unable to connect to server.";
    });
  } finally {
    setState(() {
      loading = false;
    });
  }
}


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Medical Symptom Checker"),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ⭐ NEW: LOTTIE ANIMATION AT TOP ⭐
            Center(
              child: Lottie.asset(
                'assets/lottie/chk.json',
                height: 240,
                repeat: true,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Describe your symptoms",
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: symptomsController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "e.g. fever, stomach pain, vomiting...",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              "Duration",
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),

            TextField(
              controller: durationController,
              decoration: InputDecoration(
                hintText: "e.g. 3 days, 1 week",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              "Age group",
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: selectedAgeGroup,
              items: const [
                DropdownMenuItem(
                  value: "Child",
                  child: Text("Child (0–12)"),
                ),
                DropdownMenuItem(
                  value: "Teen",
                  child: Text("Teen (13–19)"),
                ),
                DropdownMenuItem(
                  value: "Adult",
                  child: Text("Adult (20–59)"),
                ),
                DropdownMenuItem(
                  value: "Senior",
                  child: Text("Senior (60+)"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedAgeGroup = value;
                });
              },
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Center(
              child: ElevatedButton(
                onPressed: loading ? null : checkSymptoms,
                child: Text(
                  "Check Causes",
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            if (loading)
              Center(
                child: Column(
                  children: [
                    Lottie.asset(
                      'assets/lottie/loader.json',
                      height: 140,
                    ),
                    const SizedBox(height: 8),
                    const Text("Analyzing your symptoms..."),
                  ],
                ),
              ),

            if (!loading && result.isNotEmpty)
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                margin: const EdgeInsets.only(top: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    result,
                    style: textTheme.bodyMedium,
                  ),
                ),
              ),

            const SizedBox(height: 16),

            Text(
              "Disclaimer: This tool is for educational purposes only and "
              "does not replace professional medical advice. "
              "Always consult a doctor for serious or persistent symptoms.",
              style: textTheme.bodySmall?.copyWith(
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
