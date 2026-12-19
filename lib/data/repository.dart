import 'demo_data.dart';
import 'models.dart';

/// Everything the UI needs from the backend. For API integration, implement
/// this with ApiService.dio and override [repositoryProvider].
abstract class TwoPayRepository {
  Future<void> sendOtp(String mobile);
  Future<bool> verifyOtp(String mobile, String otp);
  Future<List<Flight>> searchFlights({required bool returnLeg});
  Future<Booking> bookFlight(List<Leg> legs, List<Passenger> passengers);
  Future<void> pay(PaymentOrder order);
  Future<String> raiseTicket(String category, String message);
}

class MockRepository implements TwoPayRepository {
  final Duration delay;
  const MockRepository({this.delay = const Duration(milliseconds: 300)});

  Future<void> _wait() => Future<void>.delayed(delay);

  @override
  Future<void> sendOtp(String mobile) => _wait();

  @override
  Future<bool> verifyOtp(String mobile, String otp) async {
    await _wait();
    return otp == demoOtp;
  }

  @override
  Future<List<Flight>> searchFlights({required bool returnLeg}) async {
    await _wait();
    return returnLeg ? returnFlights : outboundFlights;
  }

  @override
  Future<Booking> bookFlight(List<Leg> legs, List<Passenger> passengers) async {
    await _wait();
    return Booking(legs.length == 2 ? 'TP7K2Q' : 'TP4M8R', legs, passengers);
  }

  @override
  Future<void> pay(PaymentOrder order) => _wait();

  @override
  Future<String> raiseTicket(String category, String message) async {
    await _wait();
    return 'TPHELP-371';
  }
}
