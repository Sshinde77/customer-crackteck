import 'package:srb_computers_customer/screens/address_screen.dart';
import 'package:srb_computers_customer/screens/company_screen.dart';
import 'package:srb_computers_customer/screens/documents_screen.dart';
import 'package:srb_computers_customer/screens/feedback_screen.dart';
import 'package:srb_computers_customer/screens/forgot_password_flow.dart';
import 'package:srb_computers_customer/screens/my_product_orders_screen.dart';
import 'package:srb_computers_customer/screens/my_service_request_screen.dart';
import 'package:srb_computers_customer/screens/notification.dart';
import 'package:srb_computers_customer/screens/personal_detail_screen.dart';
import 'package:srb_computers_customer/screens/quick_service_details.dart';
import 'package:srb_computers_customer/screens/quotation_screen.dart';
import 'package:srb_computers_customer/screens/service_enquiry.dart';
import 'package:srb_computers_customer/screens/service_request_details_screen.dart';
import 'package:srb_computers_customer/screens/splash_screen.dart';
import 'package:srb_computers_customer/screens/work_progress_tracker_screen.dart';
import 'package:srb_computers_customer/signup_screen.dart';
import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../login.dart';

import '../otp_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/personal_info_screen.dart';
import 'app_routes.dart';

// Centralized route generator for the application
class RouteGenerator {
  RouteGenerator._(); // Private constructor to prevent instantiation

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );

      case AppRoutes.login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(roleId: AppStrings.roleId),
          settings: settings,
        );

      case AppRoutes.forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordScreen(),
          settings: settings,
        );

      case AppRoutes.forgotPasswordOtp:
        final args = settings.arguments as ForgotPasswordOtpArguments?;
        if (args == null) {
          return _errorRoute('Forgot password OTP arguments missing');
        }
        return MaterialPageRoute(
          builder: (_) => ForgotPasswordOtpScreen(args: args),
          settings: settings,
        );

      case AppRoutes.resetPassword:
        final args = settings.arguments as ResetPasswordArguments?;
        if (args == null) {
          return _errorRoute('Reset password arguments missing');
        }
        return MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(args: args),
          settings: settings,
        );

      case AppRoutes.otpVerification:
        final args = settings.arguments as OtpArguments?;
        if (args == null) {
          return _errorRoute('OTP arguments missing');
        }
        return MaterialPageRoute(
          builder: (_) => OtpVerificationScreen(args: args),
          settings: settings,
        );

      case AppRoutes.hometab:
        return MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
          settings: settings,
        );

      case AppRoutes.adminDashboard:
      case AppRoutes.residentDashboard:
      case AppRoutes.salespersonDashboard:
        return MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
          settings: settings,
        );

      case AppRoutes.signUp:
        return MaterialPageRoute(
          builder: (_) => const SignUpScreen(),
          settings: settings,
        );
      case AppRoutes.notification:
        return MaterialPageRoute(
          builder: (_) => const NotificationScreen(),
          settings: settings,
        );

      case AppRoutes.quickServiceDetails:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => QuickServiceDetailsScreen(serviceData: args ?? {}),
          settings: settings,
        );

      case AppRoutes.serviceEnquiry:
        return MaterialPageRoute(
          builder: (_) => const QuickServicesScreen(),
          settings: settings,
        );

      case AppRoutes.personalInfo:
        return MaterialPageRoute(
          builder: (_) => const PersonalInfoScreen(),
          settings: settings,
        );

      case AppRoutes.personalDetail:
        return MaterialPageRoute(
          builder: (_) => const PersonalDetailScreen(),
          settings: settings,
        );

      case AppRoutes.address:
        return MaterialPageRoute(
          builder: (_) => const AddressScreen(),
          settings: settings,
        );

      case AppRoutes.documents:
        return MaterialPageRoute(
          builder: (_) => const DocumentsScreen(),
          settings: settings,
        );

      case AppRoutes.company:
        return MaterialPageRoute(
          builder: (_) => const CompanyScreen(),
          settings: settings,
        );

      case AppRoutes.myProductOrders:
        return MaterialPageRoute(
          builder: (_) => const MyProductOrdersScreen(),
          settings: settings,
        );

      case AppRoutes.workProgressTracker:
        return MaterialPageRoute(
          builder: (_) => const WorkProgressTrackerScreen(),
          settings: settings,
        );

      case AppRoutes.myServiceRequest:
        return MaterialPageRoute(
          builder: (_) => const MyServiceRequestScreen(),
          settings: settings,
        );

      case AppRoutes.quotation:
        return MaterialPageRoute(
          builder: (_) => const QuotationScreen(),
          settings: settings,
        );

      case AppRoutes.feedback:
        return MaterialPageRoute(
          builder: (_) => const FeedbackScreen(),
          settings: settings,
        );

      case AppRoutes.serviceRequestDetails:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) =>
              ServiceRequestDetailsScreen(requestData: args ?? const {}),
          settings: settings,
        );

      default:
        return _errorRoute(settings.name);
    }
  }

  static Route<dynamic> _errorRoute(String? routeName) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('No route defined for $routeName')),
      ),
    );
  }
}

class LoginArguments {
  final int roleId;
  LoginArguments({this.roleId = AppStrings.roleId});
}

class OtpArguments {
  final int roleId;
  final String phoneNumber;

  OtpArguments({required this.roleId, required this.phoneNumber});
}
