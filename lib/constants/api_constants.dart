class ApiConstants {
  // TODO: replace with the real TwoPay customer API base URL.
  static const String baseUrl = 'https://customer.twopaygo.com/api';

  static const String sendOtp = '/auth/send-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String profile = '/customer/profile';
  static const String wallet = '/customer/wallet';
  static const String recharge = '/recharge';
  static const String billers = '/bills/billers';
  static const String payBill = '/bills/pay';
}
