import 'package:flutter/material.dart';
import '../models/lab_test_model.dart';
import 'package:intl/intl.dart';

class TestDetailsScreen extends StatefulWidget {
  final LabTest test;

  const TestDetailsScreen({super.key, required this.test});

  @override
  State<TestDetailsScreen> createState() => _TestDetailsScreenState();
}

class _TestDetailsScreenState extends State<TestDetailsScreen> {
  DateTime selectedDate = DateTime.now();
  String selectedSlot = "";

  // 🔹 Define the slots properly
  final List<String> allTimeSlots = [
    "08:00 AM",
    "09:30 AM",
    "11:00 AM",
    "01:30 PM",
    "03:00 PM",
    "04:30 PM",
    "06:00 PM",
  ];

  /// 🔹 Logic to check if a time slot is still valid for today
  bool _isSlotAvailable(String slot) {
    DateTime now = DateTime.now();

    // If selected date is in the future, all slots are available
    if (selectedDate.day != now.day ||
        selectedDate.month != now.month ||
        selectedDate.year != now.year) {
      return true;
    }

    try {
      DateFormat format = DateFormat.jm(); // Matches "09:30 AM"
      DateTime slotTime = format.parse(slot);

      // Create a DateTime object for today at that slot time
      DateTime comparisonTime = DateTime(
        now.year,
        now.month,
        now.day,
        slotTime.hour,
        slotTime.minute,
      );

      return comparisonTime.isAfter(now);
    } catch (e) {
      return false;
    }

    
  }

  void _showBookingSummary(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true, // Allows the sheet to expand if needed
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Takes only half the screen
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Handle bar for aesthetics
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Booking Summary",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          // 🔹 Appointment Details Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xffF8FAFD),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              children: [
                _buildSummaryRow("Test", widget.test.title),
                const Divider(height: 24),
                _buildSummaryRow("Date", DateFormat('dd MMM, yyyy').format(selectedDate)),
                const Divider(height: 24),
                _buildSummaryRow("Time Slot", selectedSlot),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // 🔹 Payment Details
          const Text("Payment Details", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildSummaryRow("Consultation Fee", widget.test.price),
          _buildSummaryRow("Service Charge", "₹50"), // Example extra fee
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Total Amount", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(
                widget.test.price, // You could parse and add fees here
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xff1E88E5)),
              ),
            ],
          ),
          const SizedBox(height: 30),

          // 🔹 Final Pay Button
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close sheet
              // Add your final navigation to a Success Screen here
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff1E88E5),
              minimumSize: const Size(double.infinity, 55),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: const Text(
              "Confirm & Pay",
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    ),
  );
}

// Helper for summary rows
Widget _buildSummaryRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Test Details",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.share_outlined)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔹 Header Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      widget.test.imagePath,
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 🔹 Title & Price Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.test.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        widget.test.price,
                        style: const TextStyle(
                          fontSize: 22,
                          color: Color(0xff1E88E5),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 🔹 Quick Info Chips
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildQuickInfo(
                        Icons.fastfood_outlined,
                        widget.test.fastingRequired ? "Fasting" : "No Fasting",
                      ),
                      _buildQuickInfo(Icons.history, widget.test.time),
                      _buildQuickInfo(Icons.science_outlined, "Home Visit"),
                    ],
                  ),

                  const SizedBox(height: 30),
                  const Text(
                    "Select Date",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // 🔹 Horizontal Date Picker
                  SizedBox(
                    height: 90,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 14, // Next 2 weeks
                      itemBuilder: (context, index) {
                        DateTime date = DateTime.now().add(
                          Duration(days: index),
                        );
                        bool isSelected =
                            date.day == selectedDate.day &&
                            date.month == selectedDate.month;

                        return GestureDetector(
                          onTap: () => setState(() {
                            selectedDate = date;
                            selectedSlot = ""; // Reset slot on date change
                          }),
                          child: Container(
                            width: 70,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xff1E88E5)
                                  : const Color(0xffF8FAFD),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.transparent
                                    : const Color(0xffEEF5FF),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('EEE').format(date),
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white70
                                        : Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  date.day.toString(),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 30),
                  const Text(
                    "Select Time Slot",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // 🔹 Timing Grid with Validation
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: allTimeSlots.map((slot) {
                      bool isAvailable = _isSlotAvailable(slot);
                      bool isSelected = selectedSlot == slot;

                      return ChoiceChip(
                        label: Text(slot),
                        selected: isSelected,
                        onSelected: isAvailable
                            ? (bool selected) {
                                setState(() {
                                  selectedSlot = selected ? slot : "";
                                });
                              }
                            : null, // Disables chip if time passed
                        selectedColor: const Color(0xff1E88E5),
                        disabledColor: Colors.grey.withValues(alpha: 0.1),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : (isAvailable ? Colors.black87 : Colors.grey),
                          fontWeight: FontWeight.w500,
                          decoration: isAvailable
                              ? TextDecoration.none
                              : TextDecoration.lineThrough,
                        ),
                        backgroundColor: const Color(0xffEEF5FF),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    "Description",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "This test is used to monitor your overall health and detect a wide range of disorders, including anemia, infection and leukemia.",
                    style: TextStyle(color: Colors.grey[600], height: 1.5),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // 🔹 Bottom Booking Button
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: selectedSlot.isEmpty
                    ? null
                    : () {
                        _showBookingSummary(context);
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff1E88E5),
                  disabledBackgroundColor: Colors.grey[300],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "Book Appointment",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickInfo(IconData icon, String text) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xffF8FAFD),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xffEEF5FF)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xff1E88E5), size: 24),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
