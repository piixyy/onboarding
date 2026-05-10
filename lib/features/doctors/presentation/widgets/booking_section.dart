import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../data/doctor_model.dart';
import '../../data/doctor_service.dart';
import '../screens/notification_service.dart';
import '../screens/payment_processing_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingSection extends StatefulWidget {
  final DoctorModel doctor;
  const BookingSection({super.key, required this.doctor});

  @override
  State<BookingSection> createState() => _BookingSectionState();
}

class _BookingSectionState extends State<BookingSection> {
  DateTime selectedDate = DateTime.now();
  String? selectedSlot;
  String selectedPayment = "Pay at Clinic";
  bool isDiscountApplied = false;
  final DoctorService _service = DoctorService();

  @override
  void initState() {
    super.initState();
   

  }

  Future<void> updateDoctorSlots() async {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  
  // Define your default working hours
  final List<String> defaultSlots = [
    "09:00 AM", "10:00 AM", "11:00 AM", 
    "12:00 PM", "02:00 PM", "03:00 PM", 
    "04:00 PM", "05:00 PM"
  ];

  try {
    // 1. Get all doctors
    final querySnapshot = await firestore.collection('doctors').get();

    // 2. Loop through and update each one
    for (var doc in querySnapshot.docs) {
      await doc.reference.update({
        'availableSlots': defaultSlots,
      });
    }
    
    debugPrint("Successfully updated ${querySnapshot.docs.length} doctors!");
  } catch (e) {
    debugPrint("Error updating slots: $e");
  }
}

  @override
  void dispose() {
   
    super.dispose();
  }

  

  void _handleBooking() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {

      print("🙂 Doctor ID being saved: ${widget.doctor.id}");
      await _service.bookAppointment(
        doctorId: widget.doctor.id,
        doctorName: widget.doctor.name,      // ✅ ADD
        doctorImage: widget.doctor.imageUrl,
        userId: user.uid,
        date: selectedDate,
        timeSlot: selectedSlot!,
      );

      await AppointmentNotificationService.scheduleAppointmentReminder(
        id: widget.doctor.id.hashCode,
        doctorName: widget.doctor.name,
        appointmentDate: selectedDate,
        timeSlot: selectedSlot!,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Booking Successful!"), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

 @override
Widget build(BuildContext context) {
  final now = DateTime.now();
  final bool isToday = DateUtils.isSameDay(selectedDate, now);

  // 1. Filter logic
  final List<String> filteredSlots = widget.doctor.availableSlots.where((slot) {
    if (!isToday) return true;
    try {
      final DateFormat slotFormat = DateFormat.jm();
      final DateTime parsedSlot = slotFormat.parse(slot);
      final DateTime fullSlotDateTime = DateTime(
          now.year, now.month, now.day, parsedSlot.hour, parsedSlot.minute);
      return fullSlotDateTime.isAfter(now);
    } catch (e) {
      return true;
    }
  }).toList();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // --- THE MISSING CALENDAR SECTION ---
      const Text("Select Date", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 12),
      InkWell(
        onTap: () async {
          final date = await showDatePicker(
            context: context,
            initialDate: selectedDate,
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 30)),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(primary: Color(0xFF1A237E)),
                ),
                child: child!,
              );
            },
          );
          if (date != null) {
            setState(() {
              selectedDate = date;
              selectedSlot = null; // Reset slot when date changes
            });
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_outlined, color: Color(0xFF1A237E), size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isToday ? "Today, ${DateFormat('MMM d').format(selectedDate)}" 
                          : DateFormat('EEEE, MMM d').format(selectedDate),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
            ],
          ),
        ),
      ),

      const SizedBox(height: 24),
      const Text("Available Slots", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 12),

      // --- DYNAMIC TIME GRID ---
      SizedBox(
        key: ValueKey(selectedDate), 
        height: 110,
        child: filteredSlots.isEmpty
            ? const Center(
                child: Text("No more slots available for this day",
                    style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
              )
            : GridView.builder(
                scrollDirection: Axis.horizontal,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.5,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: filteredSlots.length,
                itemBuilder: (context, index) {
                  final slot = filteredSlots[index];
                  final isSelected = selectedSlot == slot;

                  return InkWell(
                    onTap: () => setState(() => selectedSlot = slot),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF1A237E) : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF1A237E) : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        slot,
                        style: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF1A237E),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
      
      const SizedBox(height: 32),
      
      // --- BOOKING BUTTON ---
      SizedBox(
        width: double.infinity,
        height: 55,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: (selectedSlot == null) ? Colors.grey.shade300 : const Color(0xFF1A237E),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
          onPressed: (selectedSlot == null) ? null : () => _showBookingSummary(context),
          child: Text(
            "Book Appointment", 
            style: TextStyle(
              fontSize: 16, 
              fontWeight: FontWeight.bold,
              color: (selectedSlot == null) ? Colors.grey.shade600 : Colors.white,
            ),
          ),
        ),
      ),
    ],
  );
}

  void _showBookingSummary(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            double fee = 500.0;
            double tax = 50.0;
            double discount = isDiscountApplied ? 50.0 : 0.0;
            double total = fee + tax - discount;

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Booking Summary", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const Divider(),
                  _buildSummaryRow("Doctor", widget.doctor.name),
                  _buildSummaryRow("Time", selectedSlot!),
                  const Divider(),
                  _buildSummaryRow("Total Amount", "₹$total", isBold: true),
                  const SizedBox(height: 20),
                  RadioListTile<String>(
                    title: const Text("Pay at Clinic"),
                    value: "Pay at Clinic",
                    groupValue: selectedPayment,
                    onChanged: (val) => setSheetState(() => selectedPayment = val!),
                  ),
                  RadioListTile<String>(
                    title: const Text("Online Payment"),
                    value: "Online Payment",
                    groupValue: selectedPayment,
                    onChanged: (val) => setSheetState(() => selectedPayment = val!),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A237E)),
                      onPressed: () {
                        Navigator.pop(context);
                        if (selectedPayment == "Online Payment") {
                          Navigator.push(context, MaterialPageRoute(
                            builder: (context) => PaymentProcessingScreen(onPaymentSuccess: _handleBooking)));
                        } else {
                          _handleBooking();
                        }
                      },
                      child: const Text("Confirm Booking", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}