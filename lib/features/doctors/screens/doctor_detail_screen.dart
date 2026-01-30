 import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../screens/video_consult_screen.dart';
import '../screens/clinic_booking_screen.dart';
import '../widgets/custom_card.dart';

  

  class DoctorDetailScreen extends StatelessWidget {
    const DoctorDetailScreen({Key? key}) : super(key: key);

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Appointment'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDoctorCard(),
              const SizedBox(height: 24),
              _buildClinicDetails(),
              const SizedBox(height: 24),
              _buildPatientStories(),
              const SizedBox(height: 24),
              _buildBookingOptions(context),
              const SizedBox(height: 24),
              _buildTimeSlots(),
              const SizedBox(height: 24),
              _buildBookAppointmentButton(context),
            ],
          ),
        ),
      );
    }

    Widget _buildDoctorCard() {
      return CustomCard(
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(40),
              ),
              child: Center(
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: Colors.blue[300],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dr. Savannah Nguyen',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'General Physician',
                    style: AppTextStyles.specialty,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 16,
                            color: AppColors.rating,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '4.5',
                            style: AppTextStyles.rating,
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.successLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Available Now',
                          style: AppTextStyles.availability,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget _buildClinicDetails() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Clinic Details', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 16),
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Southern California Hospital',
                  style: AppTextStyles.doctorName,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '1234 Health Street, Los Angeles, CA 90001',
                        style: AppTextStyles.specialty,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      size: 18,
                      color: AppColors.rating,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '4.5',
                      style: AppTextStyles.rating,
                    ),
                    const SizedBox(width: 16),
                    const Icon(
                      Icons.access_time,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Mon - Sun 08:00 AM - 10:00 PM',
                        style: AppTextStyles.specialty,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    child: const Text('Contact Clinic'),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    Widget _buildPatientStories() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Patient Stories', style: AppTextStyles.sectionTitle),
              Text(
                '+250',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildPatientStoryCard('Afsar Hossen', 4.9, 'Great experience! The doctor was very professional and helpful.'),
          _buildPatientStoryCard('Fahad Ibn Sayeed', 4.0, 'Good consultation. The doctor listened carefully to my concerns.'),
          _buildPatientStoryCard('Nasir Uddin', 4.5, 'Very satisfied with the treatment. Highly recommended.'),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: () {},
              child: const Text(
                'Read All Stories >',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      );
    }

    Widget _buildPatientStoryCard(String name, double rating, String comment) {
      return CustomCard(
        margin: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.person,
                      size: 24,
                      color: Colors.blue[300],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppTextStyles.doctorName,
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 16,
                            color: AppColors.rating,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            rating.toString(),
                            style: AppTextStyles.rating,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              comment,
              style: AppTextStyles.specialty,
            ),
          ],
        ),
      );
    }

    Widget _buildBookingOptions(BuildContext context) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Booking Options', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 16),
          CustomCard(
            child: Row(
              children: [
                Expanded(
                  child: _buildBookingOptionCard(
                    'Video Consult',
                    '\$50',
                    Icons.video_camera_front,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const VideoConsultScreen()),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildBookingOptionCard(
                    'Clinic Visit',
                    '\$50',
                    Icons.local_hospital,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ClinicBookingScreen()),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    Widget _buildBookingOptionCard(String title, String price, IconData icon, VoidCallback onTap) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 40,
                color: AppColors.primary,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                price,
                style: AppTextStyles.price,
              ),
            ],
          ),
        ),
      );
    }

    Widget _buildTimeSlots() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Available Time Slots', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 16),
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Today',
                  style: AppTextStyles.doctorName,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _buildTimeSlot('09:30 AM'),
                    _buildTimeSlot('10:00 AM'),
                    _buildTimeSlot('10:30 AM'),
                    _buildTimeSlot('11:00 AM'),
                    _buildTimeSlot('11:30 AM'),
                    _buildTimeSlot('12:00 PM'),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Tomorrow',
                  style: AppTextStyles.doctorName,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _buildTimeSlot('09:30 AM'),
                    _buildTimeSlot('10:00 AM'),
                    _buildTimeSlot('10:30 AM'),
                    _buildTimeSlot('11:00 AM'),
                    _buildTimeSlot('11:30 AM'),
                    _buildTimeSlot('12:00 PM'),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    }

    Widget _buildTimeSlot(String time) {
      return InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FA),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            time,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      );
    }

    Widget _buildBookAppointmentButton(BuildContext context) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const VideoConsultScreen()),
            );
          },
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text(
            'Book Appointment',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }
  }
