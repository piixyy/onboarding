import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/medicine_model.dart';
import '../services/medicine_service.dart';
import '../notifications/notification_manager.dart';

class AddMedicine extends StatefulWidget {
  final double height;
  final MedicineService service;
  final NotificationManager manager;

  const AddMedicine(this.height, this.service, this.manager, {super.key});

  @override
  State<AddMedicine> createState() => _AddMedicineState();
}

class _AddMedicineState extends State<AddMedicine> {
  final _formKey = GlobalKey<FormState>();

  String? _name;
  String? _dose;
  int _selectedIndex = 0;

  final List<String> _icons = [
    'assets/images/drug.png',
    'assets/images/inhaler.png',
    'assets/images/pill_rounded.png',
    'assets/images/pill.png',
    'assets/images/syringe.png',
    'assets/images/ointment.png',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: EdgeInsets.fromLTRB(
          25,
          20,
          25,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildHeader(),
            const SizedBox(height: 10),
            _buildForm(),
            const SizedBox(height: 20),
            _buildShapeSelector(),
            const SizedBox(height: 25),
            _buildAddButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Stack(
      alignment: Alignment.center,
      children: [
        const Text(
          'Add New Medicine',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TextFormField(
            decoration: const InputDecoration(labelText: 'Medicine Name'),
            validator: (value) =>
                value == null || value.length < 3 ? 'Enter valid name' : null,
            onSaved: (value) => _name = value,
          ),
          const SizedBox(height: 10),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Dose'),
            validator: (value) =>
                value == null || value.isEmpty ? 'Enter dose' : null,
            onSaved: (value) => _dose = value,
          ),
        ],
      ),
    );
  }

  Widget _buildShapeSelector() {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _icons.length,
        itemBuilder: (context, index) {
          final isSelected = index == _selectedIndex;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedIndex = index;
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.green.withValues(alpha: 0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(40),
              ),
              child: Image.asset(_icons[index], width: 45),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Text(
          'ADD MEDICINE',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) Navigator.pop(context);
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (selectedTime == null || !mounted) return;

    final notificationId = DateTime.now().millisecondsSinceEpoch % 100000;

    final medicine = Medicine(
      id: '',
      name: _name!,
      dose: _dose!,
      image: _icons[_selectedIndex],
      hour: selectedTime.hour,
      minute: selectedTime.minute,
      userId: user.uid,
      notificationId: notificationId,
    );

    await widget.service.addMedicine(medicine);
    await widget.manager.scheduleDailyNotification(
      id: notificationId,
      title: medicine.name,
      body: 'Dose: ${medicine.dose}',
      hour: medicine.hour,
      minute: medicine.minute,
    );

    if (mounted) Navigator.pop(context);
  }
}
