import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'amc_mode_selection_screen.dart';
import 'service_request_screen.dart';

class QuickServicesScreen extends StatelessWidget {
  const QuickServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      /// AppBar
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Service Enquiry',
          style: TextStyle(color: Colors.white),
        ),
      ),

      /// Body
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _serviceCard(
                context: context,
                title: 'Installations Request',
                baseColor: AppColors.primary,
                icon: Icons.build_circle_outlined,
              ),
              const SizedBox(height: 14),
              _serviceCard(
                context: context,
                title: 'Repairing Service Request',
                baseColor: Colors.deepOrange,
                icon: Icons.handyman_outlined,
              ),
              const SizedBox(height: 14),
              _serviceCard(
                context: context,
                title: 'AMC Service Request',
                baseColor: AppColors.secondary,
                icon: Icons.home_repair_service_outlined,
              ),
              const SizedBox(height: 14),
              _serviceCard(
                context: context,
                title: 'Quick Service Request',
                baseColor: Colors.teal,
                icon: Icons.support_agent_outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Placeholder Service Card
  Widget _serviceCard({
    required BuildContext context,
    required String title,
    required Color baseColor,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: () {
        final url = 'No API call from service_enquiry.dart';
        final body = {'selected_service': title};
        final response = 'Navigating to next screen';

        print("API URL: $url");
        print("Request Body: $body");
        print("Response: $response");

        final Widget destination = title == 'AMC Service Request'
            ? const AmcModeSelectionScreen()
            : ServiceRequestScreen(title: title);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => destination),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 110,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                baseColor.withValues(alpha: 0.95),
                baseColor.withValues(alpha: 0.75),
                baseColor.withValues(alpha: 0.55),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: Stack(
            children: [
              /// Decorative Icon Placeholder
              Positioned(
                right: -10,
                top: -10,
                child: Icon(
                  icon,
                  size: 110,
                  color: Colors.white.withValues(alpha: 0.15),
                ),
              ),

              /// Title
              Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
