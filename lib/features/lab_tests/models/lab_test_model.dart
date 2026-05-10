class LabTest {
  final String id;
  final String title;
  final String imagePath;
  final String price;
  final String time;
  final String description;
  final bool fastingRequired;

  LabTest({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.price,
    required this.time,
    this.description = "Standard diagnostic procedure...",
    this.fastingRequired = false,
  });
}