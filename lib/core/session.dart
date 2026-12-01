import 'package:flutter/material.dart';

enum Board {
  splash,
  introOne,
  introTwo,
  introThree,
  signIn,
  register,
  verifyPhone,
  otp,
  topics,
  identity,
  goal,
  homeFull,
  home,
  studios,
  map,
  studio,
  services,
  staff,
  date,
  times,
  booked,
  explore,
  filters,
  classes,
  classDetails,
  classPreview,
  search,
  schedule,
  agenda,
  reservation,
  chat,
  review,
  notifications,
  blog,
  article,
  articlePreview,
  account,
  profile,
  emptyPayment,
  addCard,
  scanCard,
  cards,
  settings;

  static Board? fromRoute(String? route) {
    final index = int.tryParse(route?.replaceFirst('/', '') ?? '');
    return index != null && index >= 1 && index <= values.length
        ? values[index - 1]
        : null;
  }

  String get route => '/${index + 1}';
}

class Session extends ChangeNotifier {
  String name = 'Kianna Bothman';
  String email = 'masstudio.uiux@gmail.com';
  String phone = '+3456789875';
  String address = '432 W. Pheasant Rd.Esse';
  String studio = 'Harper Yoga';
  String service = 'Salon';
  String trainer = 'Alena Arcand';
  String time = '1:00 PM';
  int day = 22;
  int month = 12;
  int selectedClass = 0;
  String classQuery = '';
  String exploreCategory = '';
  List<int>? filteredClasses;
  String identity = '';
  String goal = '';
  final topics = <String>{'HIKE', 'SWIMMING', 'SUP'};
  final favourites = <int>{};
  final messages = <String>[];
  final bookings = <Booking>[];
  final reviews = <({int rating, String text})>[];
  bool hasCard = false;
  String cardName = 'Maria Geidt';
  String cardLastFour = '1107';
  bool notifications = true;
  bool faceId = false;

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  Booking saveBooking() {
    final booking = (
      studio: studio,
      service: service,
      trainer: trainer,
      month: month,
      day: day,
      time: time,
    );
    if (!bookings.contains(booking)) update(() => bookings.add(booking));
    return booking;
  }
}

typedef Booking = ({
  String studio,
  String service,
  String trainer,
  int month,
  int day,
  String time,
});
typedef ClassInfo = ({
  String title,
  String studio,
  String image,
  String category,
  List<int> preferences,
});
typedef StudioInfo = ({String title, String image});

const classes = <ClassInfo>[
  (
    title: 'Private yoga class',
    studio: 'Yoga world studio',
    image: 'yoga',
    category: 'YOGA',
    preferences: [0, 0, 0, 1],
  ),
  (
    title: 'Fitness class',
    studio: '111 Fitness',
    image: 'fitness',
    category: 'FITNESS',
    preferences: [1, 0, 1, 1],
  ),
  (
    title: 'Swimming class',
    studio: 'Ocean Sport',
    image: 'swimming',
    category: 'SWIM',
    preferences: [1, 1, 2, 2],
  ),
  (
    title: 'Running class',
    studio: 'Health Club',
    image: 'running',
    category: 'SPORTS',
    preferences: [0, 2, 1, 1],
  ),
  (
    title: 'Private yoga class. Limitted training',
    studio: 'Yoga world studio',
    image: 'mountain',
    category: 'YOGA',
    preferences: [2, 1, 2, 2],
  ),
  (
    title: 'Beauty & Make up',
    studio: 'Ocean Beauty',
    image: 'beautyTopic',
    category: 'BEAUTY',
    preferences: [1, 1, 1, 1],
  ),
];

const studios = <StudioInfo>[
  (title: 'Ocean Beauty', image: 'alena'),
  (title: 'Masspa', image: 'anika'),
  (title: 'Ciel Studio', image: 'ciel'),
  (title: 'Harper Yoga', image: 'studio'),
  (title: 'Yoga Life', image: 'yoga'),
];

const trainers = [
  ('Alena Arcand', '4.9', 'alena'),
  ('Paityn Workman', '4.8', 'paityn'),
  ('Anika Dias', '5.0', 'anika'),
  ('Cheyenne Bothman', '4.9', 'cheyenne'),
  ('Miracle Botosh', '4.8', 'miracle'),
];

const months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

class SessionScope extends InheritedNotifier<Session> {
  const SessionScope({
    super.key,
    required Session session,
    required super.child,
  }) : super(notifier: session);
}

extension AppContext on BuildContext {
  Session get session =>
      dependOnInheritedWidgetOfExactType<SessionScope>()!.notifier!;

  void open(Board board, {Object? arguments}) =>
      Navigator.of(this).pushNamed(board.route, arguments: arguments);

  void start(Board board, {Object? arguments}) => Navigator.of(this)
      .pushNamedAndRemoveUntil(board.route, (_) => false, arguments: arguments);

  void back([Board fallback = Board.home]) {
    final navigator = Navigator.of(this);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      start(fallback);
    }
  }

  void notice(String message) {
    final messenger = ScaffoldMessenger.of(this);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
