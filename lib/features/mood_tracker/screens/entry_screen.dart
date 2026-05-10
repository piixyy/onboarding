import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../services/storage_service.dart';

class EntryScreen extends StatefulWidget {
  final String selectedMood;

  const EntryScreen({super.key, required this.selectedMood});

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  final TextEditingController _textController = TextEditingController();
  final AIService _aiService = AIService();
  bool _isLoading = false;

  void _handleSave() async {
  if (_textController.text.isEmpty) return;
  
  setState(() => _isLoading = true);

  try {
    // 1. Fetch the Map from Groq
    final Map<String, dynamic> result = await _aiService.getRecommendation(
      widget.selectedMood,
      _textController.text,
    );

    // 2. Save to storage
    await StorageService().saveEntry(
      mood: widget.selectedMood,
      thoughts: _textController.text,
      insight: result['insight'],
      activities: List<String>.from(result['activities']),
    );

    // --- FIX FOR ASYNC GAP ---
    // This checks if the screen is still visible before showing the dialog
    if (!mounted) return;

    setState(() => _isLoading = false);

    // 3. Show the dialog (Make sure this function now accepts a Map!)
    _showAIResultDialog(result); 
    
  } catch (e) {
    // Check mounted again before updating UI in catch block
    if (!mounted) return;
    
    setState(() => _isLoading = false);
    debugPrint("Error saving entry: $e");
  }
}

  // UPDATED: Now accepts the result Map and shows activities as Chips
void _showAIResultDialog(Map<String, dynamic> result) {
    // We capture the "outer" context (EntryScreen context) to use inside the button
    // This ensures we navigate back correctly even after the sheet is built.
    final scaffoldContext = context;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome_rounded, color: Colors.deepPurple, size: 40),
            const SizedBox(height: 10),
            const Text(
              "AI Insight",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Text(
              result['insight']?.toString() ?? "Take a deep breath.",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 25),
            const Text(
              "Try these activities:",
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black54),
            ),
            const SizedBox(height: 15),
            
            // Display Activities as Chips with proper Type Casting
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: ((result['activities'] as List? ?? [])).map((activity) {
                return Chip(
                  label: Text(activity.toString()),
                  backgroundColor: Colors.deepPurple.withValues(alpha: 0.1),
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 30),
            
            SFixedButton(
              onPressed: () {
                // 1. Close the BottomSheet using the modal's own context
                Navigator.pop(modalContext);
                
                // 2. Return to Home Screen using the scaffold's context
                // We check 'mounted' to fix the "Async Gap" warning
                if (mounted) {
                  Navigator.pop(scaffoldContext);
                }
              },
              child: const Text("Done & Save"),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text("Feeling ${widget.selectedMood}"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _textController,
              maxLines: 10,
              style: const TextStyle(fontSize: 16),
              decoration: InputDecoration(
                hintText: "What's on your mind?",
                fillColor: Colors.white.withValues(alpha: 0.9),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(20),
              ),
            ),
            const SizedBox(height: 25),
            SFixedButton(
              onPressed: _isLoading ? null : _handleSave,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text("Get AI Insight & Save", 
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

class SFixedButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  const SFixedButton({super.key, this.onPressed, required this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        onPressed: onPressed,
        child: child,
      ),
    );
  }
}