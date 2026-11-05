/// API endpoint constants
class ApiConstants {
  ApiConstants._(); // Private constructor to prevent instantiation

  // Base URL Configuration

  // Current Configuration: Android Emulator
  static const String siteUrl = 'https://srbcomputers.co.in';
  static const String baseUrl = 'https://srbcomputers.co.in/api/v1';

  /// Converts API media paths such as `uploads/products/image.jpg` into a
  /// complete URL. Absolute URLs are returned unchanged.
  static String resolveImageUrl(dynamic path) {
    final value = path?.toString().trim() ?? '';
    if (value.isEmpty) return '';

    final normalized = value.replaceAll('\\', '/');
    final uri = Uri.tryParse(normalized);
    if (uri != null && uri.hasScheme && uri.host.isNotEmpty) {
      return normalized;
    }

    final relativePath = normalized.replaceFirst(RegExp(r'^/+'), '');
    return '$siteUrl/$relativePath';
  }

  static const String staticTermsAndConditions =
      '$baseUrl/static/t_n_c_amc_remote';
  static const String staticTermsAndConditionsonsite =
      '$baseUrl/static/t_n_c_amc_Onsite';
  static const String staticTermsAndConditionorder =
      '$baseUrl/static/t_n_c_ecommerce_order';
  static const String staticTermsAndConditionquick =
      '$baseUrl/static/ t_n_c_quick';
  static const String staticTermsAndConditioninstallation =
      '$baseUrl/static/t_n_c_installation';
  static const String staticTermsAndConditionrepair =
      '$baseUrl/static/t_n_c_repair';

  // Authentication Endpoints
  static const String login = '$baseUrl/send-otp';
  static const String verifyOtp = '$baseUrl/verify-otp';
  static const String emailPasswordLogin = '$baseUrl/email-pass-login';
  static const String forgotPasswordSendCode =
      '$baseUrl/forgot-password/send-code';
  static const String forgotPasswordVerifyCode =
      '$baseUrl/forgot-password/verify-code';
  static const String forgotPasswordReset = '$baseUrl/forgot-password/reset';
  static const String refreshToken = '$baseUrl/refresh-token';
  static const String signup = '$baseUrl/signup';
  static const String logout = '$baseUrl/logout';
  static const String deviceToken = '$baseUrl/device-token';
  static const String productlist = '$baseUrl/product';
  static const String profile = '$baseUrl/profile';
  static const String addresses = '$baseUrl/addresses';
  static const String address = '$baseUrl/address';
  static const String aadharCard = '$baseUrl/aadhar-card';
  static const String panCard = '$baseUrl/customer-pan-card';
  static const String company = '$baseUrl/company-details';
  static const String banners = '$baseUrl/banners';
  static const String quickservices = '$baseUrl/quick-services';
  static const String submitQuickService =
      '$baseUrl/submit-quick-service-request';
  static const String servicesList = '$baseUrl/services-list';
  static const String services = '$baseUrl/services';
  static const String givefeedback = '$baseUrl/give-feedback';
  static const String getallfeedback = '$baseUrl/get-all-feedback';
  static const String notifications = '$baseUrl/notifications';
  static const String amcPlans = '$baseUrl/amc-plans';
  static const String amcPlanDetails = '$baseUrl/amc-plan-details';
  static const String customerAmcs = '$baseUrl/customer-amcs';
  static const String customerAmcDetail = '$baseUrl/customer-amc';
  static const String product_category = '$baseUrl/product/categories';
  static const String productdetail = '$baseUrl/product';
  static const String product_buy = '$baseUrl/buy-product';
  static const String checkoutOrders = '$baseUrl/checkout/orders';
  static const String razorpayVerify = '$baseUrl/checkout/razorpay/verify';
  static const String razorpayWebhook = '$baseUrl/webhooks/razorpay';
  static const String payments = '$baseUrl/payments';
  static const String order_list = '$baseUrl/order';
  static const String service_request_list = '$baseUrl/all-service-requests';
  static const String service_request_details =
      '$baseUrl/service-request-details';
  static const String service_detail = '$baseUrl/service-details';
  static const String service_request_product_diagnostics =
      '$baseUrl/service-request-product-diagnostics';
  static const String service_request_approval =
      '$baseUrl/customer-approve-reject-part';
  static const String service_request_pickup_approval =
      '$baseUrl/customer-approve-reject-pickup';
  static const String quotation_list = '$baseUrl/service-request-quotations';
  static const String quotation_detail =
      '$baseUrl/service-request-quotation-details';
  static const String quotation_accept =
      '$baseUrl/service-request-quotations/{id}/accept';
  static const String quotation_reject =
      '$baseUrl/service-request-quotations{id}/reject';
  static const String invoice_list = '$baseUrl/service-request-invoices';
  static const String invoice_detail = '$baseUrl/service-request-invoice/{id}';
  static const String invoice_accept =
      '$baseUrl/service-request-invoice/{id}/accept';
  static const String invoice_reject =
      '$baseUrl/service-request-invoice/{id}/reject';
  static const String invoice_payment = '$baseUrl/invoice-payment/{id}';
  static const String cancelorder = '$baseUrl/cancel-order/{id}';
  static const String returnorder = '$baseUrl/return-order/{id}';

  static const String googlelogin = '$baseUrl/google-login';
  static const String couponapply = '$baseUrl/part-apply-coupon';

  static const String FCM = '$baseUrl/part-apply-coupon';
  static const String viewreward = '$baseUrl/orders/{id}/claim-reward';

  static const String rewardslist = '$baseUrl/rewards';
  static const String myorderdetail = '$baseUrl/order/{id}';
  static const String devicetype = '$baseUrl/devices-types';

  static const String servicedetails = '$baseUrl/service-details';

  // Request Timeout
  static const Duration requestTimeout = Duration(seconds: 30);

  // Country Code
  static const String defaultCountryCode = '+91';
}
