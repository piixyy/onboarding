import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class WorkoutDetailScreen extends StatefulWidget {
  final Map<String, dynamic> workout;

  const WorkoutDetailScreen({super.key, required this.workout});

  @override
  _WorkoutDetailScreenState createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  @override
  Widget build(BuildContext context) {
    // Get lists from the AI response
    final List<dynamic> videoList = widget.workout['videos'] ?? [];
    final List<dynamic> exerciseList = widget.workout['exercises'] ?? [];

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Basic Stats
                  Text(
                    widget.workout['title'] ?? "AI Workout",
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  _buildStatsRow(),
                  const SizedBox(height: 25),

                  // --- PROFESSIONAL SUMMARY CARDS (Like Image 1) ---
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          "Duration", 
                          "${widget.workout['totalDuration'] ?? widget.workout['duration'] ?? '15'} mins",
                          Icons.timer_outlined
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: _buildSummaryCard(
                          "Exercises", 
                          "${exerciseList.length} items",
                          Icons.fitness_center_outlined
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // --- EXERCISE LIST SECTION (Like Image 2) ---
                  const Text(
                    "Exercises", 
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 15),
                  
                  // This maps the exercises into the list rows
                  ...exerciseList.map((ex) => _buildExerciseRow(ex)).toList(),

                  const SizedBox(height: 25),
                  _buildCoachNote(widget.workout['coachNote'] ?? "Keep your core tight!"),
                  
                  // Instructions Section
                  const Text("Instructions", 
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    widget.workout['instructions'] ?? "Follow the guides below.",
                    style: TextStyle(fontSize: 16, color: Colors.grey[700], height: 1.5),
                  ),
                  
                  const SizedBox(height: 30),
                  const Text("Video Guides", 
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),

                  // VIDEO LIST
                  ...videoList.map((videoData) => VideoCard(
                    url: videoData['url'] ?? "",
                    title: videoData['videoTitle'] ?? "Workout Video",
                    description: videoData['description'] ?? "",
                  )).toList(),

                  const SizedBox(height: 30),
                  _buildCompleteButton(context),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- UI HELPER METHODS ---

  Widget _buildSummaryCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.blue[50]!.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.blueAccent, size: 24),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildExerciseRow(Map<String, dynamic> ex) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.reorder, color: Colors.black26),
          const SizedBox(width: 15),
          Container(
            width: 70, height: 55,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.play_circle_fill, color: Colors.blueAccent),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ex['name'] ?? "Exercise", 
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(ex['durationOrReps'] ?? "00:30", 
                  style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              ],
            ),
          ),
          const Icon(Icons.swap_horiz, color: Colors.black26),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.blueAccent, Colors.lightBlue],
            ),
          ),
          child: const Icon(Icons.fitness_center, color: Colors.white, size: 70),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _buildChip(Icons.timer, "${widget.workout['duration'] ?? 15} min"),
        const SizedBox(width: 10),
        _buildChip(Icons.flash_on, widget.workout['difficulty'] ?? "Intermediate"),
      ],
    );
  }

  Widget _buildCompleteButton(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blueAccent,
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
      ),
      onPressed: () => Navigator.pop(context),
      child: const Text("Start Workout", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(12)),
      child: Row(children: [Icon(icon, size: 16, color: Colors.black54), const SizedBox(width: 5), Text(label)]),
    );
  }

  Widget _buildCoachNote(String note) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.amber[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.amber[100]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.tips_and_updates, color: Colors.amber[800], size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(note, style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 14))),
        ],
      ),
    );
  }
}

// --- VIDEO CARD COMPONENT ---

class VideoCard extends StatefulWidget {
  final String url;
  final String title;
  final String description;

  const VideoCard({super.key, required this.url, required this.title, required this.description});

  @override
  State<VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<VideoCard> {
  late YoutubePlayerController _controller;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    String? videoId = YoutubePlayer.convertUrlToId(widget.url);
    if (videoId != null) {
      _controller = YoutubePlayerController(
        initialVideoId: videoId,
        flags: const YoutubePlayerFlags(autoPlay: false, mute: false),
      );
      _isReady = true;
    }
  }

  @override
  void dispose() {
    if (_isReady) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isReady) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: YoutubePlayer(controller: _controller),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 5),
                Text(widget.description, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}