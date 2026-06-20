import '../models/driver_model.dart';
import '../models/enums.dart';
import '../models/location_model.dart';
import '../models/notification_model.dart';
import '../models/payment_model.dart';
import '../models/promotion_model.dart';
import '../models/support_models.dart';
import '../models/transaction_model.dart';
import '../models/vehicle_model.dart';
import '../models/wallet_model.dart';

/// Seed data used by the mock repositories. Centralised so the whole app shows
/// a consistent, demo-friendly dataset.
class MockData {
  MockData._();

  static const LatLngModel cityCenter = LatLngModel(12.9716, 77.5946);

  static const PlaceModel currentLocation = PlaceModel(
    id: 'cur',
    title: 'Current location',
    subtitle: 'MG Road, Bengaluru',
    location: LatLngModel(12.9756, 77.6068),
  );

  static const List<PlaceModel> recentPlaces = <PlaceModel>[
    PlaceModel(
      id: 'r1',
      title: 'Kempegowda Intl. Airport',
      subtitle: 'Devanahalli, Bengaluru',
      location: LatLngModel(13.1986, 77.7066),
    ),
    PlaceModel(
      id: 'r2',
      title: 'Phoenix Marketcity',
      subtitle: 'Whitefield, Bengaluru',
      location: LatLngModel(12.9959, 77.6963),
    ),
    PlaceModel(
      id: 'r3',
      title: 'Lalbagh Botanical Garden',
      subtitle: 'Mavalli, Bengaluru',
      location: LatLngModel(12.9507, 77.5848),
    ),
  ];

  static const List<PlaceModel> savedPlaces = <PlaceModel>[
    PlaceModel(
      id: 's1',
      title: 'Home',
      subtitle: 'Indiranagar, Bengaluru',
      location: LatLngModel(12.9719, 77.6412),
      label: 'Home',
      isSaved: true,
    ),
    PlaceModel(
      id: 's2',
      title: 'Work',
      subtitle: 'Manyata Tech Park',
      location: LatLngModel(13.0440, 77.6206),
      label: 'Work',
      isSaved: true,
    ),
  ];

  static const List<PlaceModel> searchablePlaces = <PlaceModel>[
    ...recentPlaces,
    ...savedPlaces,
    PlaceModel(
      id: 'p4',
      title: 'Cubbon Park',
      subtitle: 'Sampangi Rama Nagara',
      location: LatLngModel(12.9763, 77.5929),
    ),
    PlaceModel(
      id: 'p5',
      title: 'UB City Mall',
      subtitle: 'Vittal Mallya Road',
      location: LatLngModel(12.9719, 77.5957),
    ),
    PlaceModel(
      id: 'p6',
      title: 'Bengaluru City Railway',
      subtitle: 'Majestic, Bengaluru',
      location: LatLngModel(12.9783, 77.5707),
    ),
  ];

  static const List<PromotionModel> promotions = <PromotionModel>[
    PromotionModel(
      id: 'promo1',
      title: '50% OFF your next ride',
      subtitle: 'Use code WAVE50 • up to ₹100',
      ctaLabel: 'Apply',
      colorHex: '0xFF2563EB',
    ),
    PromotionModel(
      id: 'promo2',
      title: 'Refer & earn ₹150',
      subtitle: 'Invite friends to WaveGo',
      ctaLabel: 'Invite',
      colorHex: '0xFF14B8A6',
    ),
  ];

  static List<DriverModel> nearbyDrivers() => <DriverModel>[
        DriverModel(
          id: 'd1',
          name: 'Rahul Verma',
          phone: '+919812345678',
          rating: 4.9,
          photoUrl: 'https://i.pravatar.cc/150?img=12',
          totalTrips: 3421,
          vehicle: const VehicleModel(
            id: 'v1',
            model: 'Maruti Swift',
            plateNumber: 'KA 01 AB 1234',
            category: RideCategory.mini,
            color: 'White',
          ),
          location: const LatLngModel(12.9760, 77.6010),
        ),
        DriverModel(
          id: 'd2',
          name: 'Sana Khan',
          phone: '+919898765432',
          rating: 4.8,
          photoUrl: 'https://i.pravatar.cc/150?img=45',
          totalTrips: 1890,
          vehicle: const VehicleModel(
            id: 'v2',
            model: 'Honda City',
            plateNumber: 'KA 05 CD 5678',
            category: RideCategory.sedan,
            color: 'Silver',
          ),
          location: const LatLngModel(12.9730, 77.6090),
        ),
        DriverModel(
          id: 'd3',
          name: 'Arjun Mehta',
          phone: '+919811122233',
          rating: 4.7,
          photoUrl: 'https://i.pravatar.cc/150?img=33',
          totalTrips: 980,
          vehicle: const VehicleModel(
            id: 'v3',
            model: 'Toyota Innova',
            plateNumber: 'KA 03 EF 9012',
            category: RideCategory.suv,
            color: 'Grey',
          ),
          location: const LatLngModel(12.9700, 77.5990),
        ),
      ];

  static const WalletModel wallet =
      WalletModel(balance: 1250.50, cashbackEarned: 340.0);

  static List<TransactionModel> transactions() => <TransactionModel>[
        TransactionModel(
          id: 't1',
          title: 'Ride to Airport',
          amount: 642.0,
          type: TransactionType.debit,
          method: PaymentMethod.wallet,
          createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        ),
        TransactionModel(
          id: 't2',
          title: 'Wallet top-up',
          amount: 1000.0,
          type: TransactionType.credit,
          method: PaymentMethod.upi,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        TransactionModel(
          id: 't3',
          title: 'Cashback • WAVE50',
          amount: 100.0,
          type: TransactionType.credit,
          method: PaymentMethod.wallet,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          isCashback: true,
        ),
      ];

  static const List<SavedCard> savedCards = <SavedCard>[
    SavedCard(
      id: 'c1',
      holderName: 'Alex Rider',
      last4: '4242',
      brand: 'Visa',
      expiry: '08/27',
      isDefault: true,
    ),
    SavedCard(
      id: 'c2',
      holderName: 'Alex Rider',
      last4: '5588',
      brand: 'Mastercard',
      expiry: '11/26',
      method: PaymentMethod.debitCard,
    ),
  ];

  static const List<CouponModel> coupons = <CouponModel>[];

  static List<NotificationModel> notifications() => <NotificationModel>[
        NotificationModel(
          id: 'n1',
          title: 'Your driver is arriving',
          body: 'Rahul is 2 minutes away in a White Maruti Swift.',
          category: NotificationCategory.rideUpdate,
          createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
        NotificationModel(
          id: 'n2',
          title: '50% OFF this weekend!',
          body: 'Use WAVE50 on your next 3 rides.',
          category: NotificationCategory.promotion,
          createdAt: DateTime.now().subtract(const Duration(hours: 6)),
        ),
        NotificationModel(
          id: 'n3',
          title: 'Payment successful',
          body: '₹642 paid via WaveGo Wallet for your airport ride.',
          category: NotificationCategory.payment,
          createdAt: DateTime.now().subtract(const Duration(hours: 7)),
          isRead: true,
        ),
        NotificationModel(
          id: 'n4',
          title: 'New safety features',
          body: 'Share your live trip with trusted contacts.',
          category: NotificationCategory.system,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          isRead: true,
        ),
      ];

  static const List<FaqItem> faqs = <FaqItem>[
    FaqItem(
      question: 'How do I book a ride?',
      answer:
          'Open the app, set your pickup and destination, choose a ride type '
          'and tap Confirm Booking.',
    ),
    FaqItem(
      question: 'How are fares calculated?',
      answer:
          'Fares are based on distance, ride category and live demand (surge). '
          'You always see an estimate before confirming.',
    ),
    FaqItem(
      question: 'Is my payment information secure?',
      answer:
          'Yes. Tokens are stored in the device keystore and all traffic uses '
          'TLS with SSL pinning support.',
    ),
    FaqItem(
      question: 'How do I use the SOS feature?',
      answer:
          'Tap the SOS button during a ride to alert your emergency contact '
          'and share your live location.',
    ),
  ];
}
