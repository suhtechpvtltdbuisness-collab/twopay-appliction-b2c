/// Every demo value shown in the Figma. Replace through the repository when the
/// API is available.
library;

import 'models.dart';

const hyderabad = Airport('HYD', 'Hyderabad', 'Rajiv Gandhi International Airport');
const delhi = Airport('DEL', 'New Delhi', 'Indira Gandhi International Airport');
const mumbai = Airport('BOM', 'Mumbai', 'Chhatrapati Shivaji Maharaj International Airport');
const airports = [hyderabad, delhi, mumbai];

final departureDate = DateTime(2026, 12, 20);
final returnDate = DateTime(2026, 12, 24);

const outboundFlights = [
  Flight('IndiGo', '6E 6121', '06:10', '08:25', '2h 15m', 5000),
  Flight('Air India', 'AI 541', '11:40', '14:00', '2h 20m', 5400),
  Flight('Akasa Air', 'QP 1417', '18:05', '20:30', '2h 25m', 5800),
];

const returnFlights = [
  Flight('IndiGo', '6E 2134', '17:45', '20:00', '2h 15m', 4600),
  Flight('Air India', 'AI 543', '08:35', '10:55', '2h 20m', 5100),
  Flight('Akasa Air', 'QP 1421', '20:20', '22:30', '2h 10m', 5500),
];

const passengers = [Passenger('Aanya Rao'), Passenger('Rohan Shah')];
const contactEmail = 'aanya.rao@example.com';
const demoMobile = '+91 98765 43210';
const demoOtp = '482619';
const walletBalance = 6000;

const outboundOccupied = {
  '8A', '8E', '9B', '9F', '10D', '11A', '11E', '12C', '12F', '13D', '14B', '14E',
};
const returnOccupied = {
  '9A', '9E', '10C', '10F', '11D', '12B', '12E', '13C', '14A', '14D',
};

const billCategories = [
  BillCategory('Electricity', 'TGSPDCL', 'Account ending 4628', 1240, 'TPB-4628'),
  BillCategory('Water', 'Hyderabad Metro Water', 'CAN ending 8914', 480, 'TPB-8914'),
  BillCategory('Gas', 'Indraprastha Gas', 'Account ending 2271', 896, 'TPB-2271'),
  BillCategory('Broadband', 'ACT Fibernet', 'Account ending 1489', 799, 'TPB-1489'),
  BillCategory('FASTag', 'ICICI Bank FASTag', 'Vehicle ending 4827', 500, 'TPB-4827'),
];

const operators = ['Airtel', 'Jio', 'Vi', 'BSNL'];
const rechargePlans = [
  RechargePlan(299, '1.5 GB/day · 28 days', 'Unlimited calls · 100 SMS/day', 'TPR-5299'),
  RechargePlan(599, '2 GB/day · 56 days', 'Unlimited calls · 100 SMS/day', 'TPR-5899'),
];

const boardingPoints = ['Main bus station', 'City centre', 'Airport junction'];
const busSeatsBooked = {'L2', 'L6', 'L7'};
const busFare = 650;

PaymentOrder billOrder(BillCategory b) => PaymentOrder(
  kind: PaymentKind.bill,
  amount: b.amount,
  reference: b.reference,
  title: '${b.name} bill',
  kicker: 'BHARAT CONNECT',
  subtitle: 'Review your demo bill before paying.',
  details: [
    (label: 'BILLER', value: b.biller, note: b.account),
    (label: 'BILL PERIOD', value: 'December 2026', note: 'Demo bill · No convenience fee'),
  ],
  doneTitle: b.name == 'Broadband' ? 'Broadband payment' : '${b.name} bill confirmed',
  doneLabel: 'BILLER',
  doneValue: b.biller,
  doneNote: b.account,
  historyTitle: '${b.name} bill',
);

PaymentOrder rechargeOrder(RechargePlan p, String mobile, String operator) =>
    PaymentOrder(
      kind: PaymentKind.recharge,
      amount: p.price,
      reference: p.reference,
      title: 'Mobile recharge',
      kicker: 'SERVICES  /  RECHARGE',
      subtitle: '$operator prepaid demo plan',
      details: [
        (label: 'MOBILE NUMBER', value: mobile, note: '$operator prepaid'),
        (label: 'PLAN', value: p.data, note: p.benefits),
      ],
      doneTitle: 'Recharge confirmed',
      doneLabel: 'MOBILE NUMBER',
      doneValue: mobile,
      doneNote: '$operator prepaid',
      historyTitle: 'Mobile recharge',
    );

PaymentOrder busOrder(String boardingPoint, String seat) => PaymentOrder(
  kind: PaymentKind.bus,
  amount: busFare,
  reference: 'TPBUS-6K2',
  title: 'Bus booking',
  kicker: 'TRAVEL  /  BUS',
  subtitle: 'Hyderabad → Vijayawada · 22 Dec 2026',
  details: [
    (label: 'DEMO SERVICE', value: 'APSRTC Super Luxury', note: '22 Dec · 21:30–03:20 (+1 day)'),
    (label: 'BOARDING POINT', value: boardingPoint, note: 'Seat $seat · ${passengers.first.name}'),
  ],
  doneTitle: 'Bus booking confirmed',
  doneLabel: 'DEMO SERVICE',
  doneValue: 'APSRTC Super Luxury',
  doneNote: '22 Dec · 21:30–03:20 (+1 day)',
  historyTitle: 'Bus booking',
);
