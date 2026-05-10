import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter/services.dart'; // For Clipboard
import 'package:onboarding/features/ai_diet/services/ai_service.dart';
import 'package:onboarding/features/ai_diet/models/user_model.dart';

class RecipeGeneratorScreen extends StatefulWidget {
  final UserModel user;

  const RecipeGeneratorScreen({super.key, required this.user});

  @override
  State<RecipeGeneratorScreen> createState() => _RecipeGeneratorScreenState();
}

class _RecipeGeneratorScreenState extends State<RecipeGeneratorScreen> {
  final TextEditingController _controller = TextEditingController();
  final AIService _aiService = AIService();
  bool _isLoading = false;
  String? _generatedRecipe;

  void _handleRecipeGeneration() async {
    if (_controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tell the chef what ingredients you have!")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await _aiService.generateCustomRecipe(_controller.text, widget.user);
      setState(() {
        _generatedRecipe = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Chef is stuck! Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Soft gradient background for a modern look
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.orange.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: _isLoading ? _buildLoadingView() : _buildContentView(),
        ),
      ),
    );
  }

  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Lottie.asset('assets/animations/cooking.json', height: 250),
          const SizedBox(height: 20),
          const Text(
            "Mixing ingredients...",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepOrange),
          ),
          const Text("Our AI Chef is writing your recipe", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildContentView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          Expanded(
            child: _generatedRecipe == null ? _buildInputForm() : _buildRecipeResult(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
        const Text(
          "AI Recipe Lab",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 40), // Balance the back button
      ],
    );
  }

  Widget _buildInputForm() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "What's in your kitchen?",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, height: 1.2),
          ),
          const SizedBox(height: 8),
          const Text(
            "List your ingredients, and we'll create a meal that fits your diet goals.",
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
          const SizedBox(height: 30),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.orange.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  maxLines: 5,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    hintText: "e.g. Chicken, spinach, mushrooms, and a bit of garlic...",
                    hintStyle: TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                  ),
                ),
                const Divider(),
                Row(
                  children: [
                    const Icon(Icons.bolt, color: Colors.orange),
                    const SizedBox(width: 8),
                    Text("Tailored for: ${widget.user.goal}", 
                      style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.orange)),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 5,
                shadowColor: Colors.deepOrange.withOpacity(0.4),
              ),
              onPressed: _handleRecipeGeneration,
              child: const Text("Generate Recipe ✨", 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeResult() {
    return Column(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.orange.shade100),
            ),
            child: Markdown(
              data: _generatedRecipe!,
              styleSheet: MarkdownStyleSheet(
                h1: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold, fontSize: 24),
                h2: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 20),
                p: const TextStyle(fontSize: 16, height: 1.5),
                listBullet: const TextStyle(color: Colors.deepOrange, fontSize: 18),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  side: const BorderSide(color: Colors.deepOrange),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _generatedRecipe!));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Copied to clipboard!")));
                },
                icon: const Icon(Icons.copy, color: Colors.deepOrange),
                label: const Text("Copy", style: TextStyle(color: Colors.deepOrange)),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () => setState(() => _generatedRecipe = null),
                icon: const Icon(Icons.refresh),
                label: const Text("New Recipe"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}