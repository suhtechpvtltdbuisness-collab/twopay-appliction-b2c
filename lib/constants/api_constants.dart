class ApiConstants {
  /// Override for another server:
  /// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api/v1`
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://customer.twopaygo.com/api/v1',
  );

  // Auth and profile
  static const String sendOtp = '/b2c/auth/send-otp';
  static const String resendOtp = '/b2c/auth/resend-otp';
  static const String verifyOtp = '/b2c/auth/verify-otp';
  static const String me = '/b2c/auth/me';
  static const String refreshToken = '/b2c/auth/refresh-token';
  static const String logout = '/b2c/auth/logout';
  static const String profile = '/b2c/profile';

  // Flights and buses
  static const String airports = '/b2c/flights/airports';
  static const String flightSearch = '/b2c/flights/search';
  static const String flightFares = '/b2c/flights/fares';
  static const String flightSeats = '/b2c/flights/seats';
  static const String flightBookings = '/b2c/flights/bookings';
  static const String busCities = '/b2c/buses/cities';
  static const String busSearch = '/b2c/buses/search';
  static const String busSeats = '/b2c/buses/seats';
  static const String busBookings = '/b2c/buses/bookings';

  // Recharge
  static const String rechargeOperators = '/b2c/recharge/operators';
  static const String rechargePlans = '/b2c/recharge/plans';
  static const String rechargeOrders = '/b2c/recharge/orders';

  // Bills (Bharat Connect)
  static const String billCategories = '/b2c/bills/categories';
  static const String billers = '/b2c/bills/billers';
  static const String billFetch = '/b2c/bills/fetch';
  static const String billValidate = '/b2c/bills/validate';
  static const String billOrders = '/b2c/bills/orders';
  static const String billLookupSendOtp = '/b2c/bills/lookup/send-otp';
  static const String billLookupVerifyOtp = '/b2c/bills/lookup/verify-otp';
  static const String billTransactions = '/b2c/bills/transactions';
  static const String complaintDispositions = '/b2c/bills/complaint-dispositions';
  static const String complaints = '/b2c/bills/complaints';

  // Account
  static const String orders = '/b2c/orders';
  static const String passengers = '/b2c/passengers';
  static const String offers = '/b2c/offers';
  static const String offerPreview = '/b2c/offers/preview';
  static const String contact = '/b2c/contact';
  static const String tickets = '/b2c/support/tickets';
  static const String destinations = '/b2c/content/destinations';
  static const String faqs = '/b2c/content/faqs';

  static const String healthLive = '/health/live';
  static const String healthReady = '/health/ready';
}
