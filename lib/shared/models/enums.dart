/// Shared domain enums with JSON-safe (de)serialisation helpers.
library;

enum Gender {
  male,
  female,
  other,
  preferNotToSay;

  String get label => switch (this) {
        Gender.male => 'Male',
        Gender.female => 'Female',
        Gender.other => 'Other',
        Gender.preferNotToSay => 'Prefer not to say',
      };

  static Gender fromName(String? name) => Gender.values.firstWhere(
        (Gender g) => g.name == name,
        orElse: () => Gender.preferNotToSay,
      );
}

/// Ride categories offered on the home screen.
enum RideCategory {
  mini,
  sedan,
  suv,
  auto,
  bike,
  premium;

  String get label => switch (this) {
        RideCategory.mini => 'Mini',
        RideCategory.sedan => 'Sedan',
        RideCategory.suv => 'SUV',
        RideCategory.auto => 'Auto',
        RideCategory.bike => 'Bike',
        RideCategory.premium => 'Premium',
      };

  /// Base fare multiplier used by the mock fare engine.
  double get fareMultiplier => switch (this) {
        RideCategory.bike => 0.6,
        RideCategory.auto => 0.8,
        RideCategory.mini => 1.0,
        RideCategory.sedan => 1.3,
        RideCategory.suv => 1.6,
        RideCategory.premium => 2.2,
      };

  int get capacity => switch (this) {
        RideCategory.bike => 1,
        RideCategory.auto => 3,
        RideCategory.mini => 4,
        RideCategory.sedan => 4,
        RideCategory.suv => 6,
        RideCategory.premium => 4,
      };

  static RideCategory fromName(String? name) => RideCategory.values.firstWhere(
        (RideCategory c) => c.name == name,
        orElse: () => RideCategory.mini,
      );
}

/// Lifecycle of a ride/booking.
enum RideStatus {
  pending,
  searching,
  driverAssigned,
  driverArriving,
  tripStarted,
  tripCompleted,
  cancelled;

  String get label => switch (this) {
        RideStatus.pending => 'Pending',
        RideStatus.searching => 'Searching for drivers',
        RideStatus.driverAssigned => 'Driver assigned',
        RideStatus.driverArriving => 'Driver arriving',
        RideStatus.tripStarted => 'Trip started',
        RideStatus.tripCompleted => 'Trip completed',
        RideStatus.cancelled => 'Cancelled',
      };

  bool get isActive =>
      this != RideStatus.tripCompleted && this != RideStatus.cancelled;

  static RideStatus fromName(String? name) => RideStatus.values.firstWhere(
        (RideStatus s) => s.name == name,
        orElse: () => RideStatus.pending,
      );
}

/// Supported payment methods.
enum PaymentMethod {
  upi,
  creditCard,
  debitCard,
  wallet,
  cash;

  String get label => switch (this) {
        PaymentMethod.upi => 'UPI',
        PaymentMethod.creditCard => 'Credit Card',
        PaymentMethod.debitCard => 'Debit Card',
        PaymentMethod.wallet => 'WaveGo Wallet',
        PaymentMethod.cash => 'Cash',
      };

  static PaymentMethod fromName(String? name) => PaymentMethod.values.firstWhere(
        (PaymentMethod m) => m.name == name,
        orElse: () => PaymentMethod.cash,
      );
}

enum TransactionType {
  credit,
  debit;

  static TransactionType fromName(String? name) =>
      TransactionType.values.firstWhere(
        (TransactionType t) => t.name == name,
        orElse: () => TransactionType.debit,
      );
}

enum NotificationCategory {
  rideUpdate,
  promotion,
  payment,
  system;

  String get label => switch (this) {
        NotificationCategory.rideUpdate => 'Ride Updates',
        NotificationCategory.promotion => 'Promotions',
        NotificationCategory.payment => 'Payments',
        NotificationCategory.system => 'System Alerts',
      };

  static NotificationCategory fromName(String? name) =>
      NotificationCategory.values.firstWhere(
        (NotificationCategory c) => c.name == name,
        orElse: () => NotificationCategory.system,
      );
}

enum SupportTicketStatus {
  open,
  inProgress,
  resolved,
  closed;

  String get label => switch (this) {
        SupportTicketStatus.open => 'Open',
        SupportTicketStatus.inProgress => 'In Progress',
        SupportTicketStatus.resolved => 'Resolved',
        SupportTicketStatus.closed => 'Closed',
      };

  static SupportTicketStatus fromName(String? name) =>
      SupportTicketStatus.values.firstWhere(
        (SupportTicketStatus s) => s.name == name,
        orElse: () => SupportTicketStatus.open,
      );
}
