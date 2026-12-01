import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/session.dart';
import '../core/ui.dart';
import 'discovery.dart' show EventRow;

class BookingPage extends StatelessWidget {
  const BookingPage(this.board, {super.key});
  final Board board;

  @override
  Widget build(BuildContext context) => switch (board) {
    Board.services => const _Services(),
    Board.staff => const _Staff(),
    Board.date => const _PickDate(),
    Board.times => const _PickTime(),
    Board.booked ||
    Board.reservation => _Confirmation(isBooking: board == Board.booked),
    Board.schedule || Board.agenda => _Schedule(agenda: board == Board.agenda),
    _ => throw StateError('Invalid booking board'),
  };
}

class _Services extends StatelessWidget {
  const _Services();

  @override
  Widget build(BuildContext context) => PageFrame(
    header: const PageHeading('CHOOSE', 'A SERVICE'),
    children: [
      for (final (service, count) in [
        ('Salon', 10),
        ('Facials', 10),
        ('Waxing', 21),
        ('Tanning', 8),
        ('Lash Extensions', 10),
        ('Permanents', 33),
        ('Massage', 23),
      ]) ...[
        InkWell(
          onTap: () {
            final session = context.session;
            session.update(() => session.service = service);
            context.open(Board.staff);
          },
          child: SizedBox(
            height: 65,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    service,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text('${count.toString().padLeft(2, '0')} appointments'),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        gap12,
      ],
    ],
  );
}

class _Staff extends StatelessWidget {
  const _Staff();

  @override
  Widget build(BuildContext context) => PageFrame(
    header: const PageHeading('PICK', 'A STAFF'),
    children: [
      for (final (name, rating, photo) in trainers) ...[
        PhotoCard(
          image: photo,
          title: name,
          lines: [(Icons.star, rating), (null, 'View info and schedule  →')],
          onTap: () {
            final session = context.session;
            session.update(() => session.trainer = name);
            context.open(Board.date);
          },
        ),
        gap20,
      ],
    ],
  );
}

const weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
const weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const calendarYear = 2020;

class _PickDate extends StatefulWidget {
  const _PickDate();

  @override
  State<_PickDate> createState() => _PickDateState();
}

class _PickDateState extends State<_PickDate> {
  int month = 12;
  int week = 1;

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final names = session.trainer.split(' ');
    final image = trainers.firstWhere((item) => item.$1 == session.trainer).$3;
    final firstDayOfMonth = DateTime(calendarYear, month).weekday;
    final first = DateTime(calendarYear, month, 2 - firstDayOfMonth + 7 * week);
    return PageFrame(
      header: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: TopLine(onBack: () => context.back(Board.staff)),
      ),
      children: [
        Center(
          child: image == 'alena'
              ? const Img(
                  'staffHero',
                  width: 240,
                  height: 240,
                  fit: BoxFit.contain,
                )
              : Avatar(image, size: 221),
        ),
        gap24,
        Headline(
          names.first.toUpperCase(),
          names.skip(1).join(' ').toUpperCase(),
          size: 27,
          align: TextAlign.center,
        ),
        const Center(child: Text('4 years experience')),
        gap24,
        const Divider(height: 1),
        Row(
          children: [
            const Expanded(child: Text('Available')),
            IconButton(
              tooltip: 'Previous week',
              onPressed: () => _moveWeek(-1),
              icon: const Icon(Icons.chevron_left, size: 20),
            ),
            Text(
              months[month - 1],
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            IconButton(
              tooltip: 'Next week',
              onPressed: () => _moveWeek(1),
              icon: const Icon(Icons.chevron_right, size: 20),
            ),
          ],
        ),
        gap12,
        const _WeekLabels(),
        gap8,
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    '${first.add(Duration(days: i)).day}'.padLeft(2, '0'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
          ],
        ),
        gap8,
        for (final (group, letter) in [
          'Morning',
          'Afternoon',
          'Evening',
        ].indexed)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Builder(
                      builder: (context) {
                        final date = first.add(Duration(days: i));
                        final enabled = (i + group * 2) % 3 == 1;
                        return Semantics(
                          label:
                              '$letter, ${months[date.month - 1]} ${date.day}',
                          button: true,
                          enabled: enabled,
                          child: IconButton(
                            onPressed: !enabled
                                ? null
                                : () {
                                    session.update(() {
                                      session.day = date.day;
                                      session.month = date.month;
                                      session.time = switch (group) {
                                        0 => '6:00 AM',
                                        1 => '1:00 PM',
                                        _ => '7:00 PM',
                                      };
                                    });
                                    context.open(Board.times);
                                  },
                            icon: Octagon(
                              child: ColoredBox(
                                color: enabled ? ink : mist,
                                child: SizedBox.square(
                                  dimension: 31,
                                  child: Center(
                                    child: Text(
                                      letter[0],
                                      style: TextStyle(
                                        color: enabled ? Colors.white : muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  void _moveWeek(int direction) => setState(() {
    week += direction;
    final last = DateTime(calendarYear, month + 1, 0);
    final maxWeek = (DateTime(calendarYear, month).weekday + last.day - 2) ~/ 7;
    if (week < 0) {
      month = month == 1 ? 12 : month - 1;
      final end = DateTime(calendarYear, month + 1, 0).day;
      week = (DateTime(calendarYear, month).weekday + end - 2) ~/ 7;
    } else if (week > maxWeek) {
      month = month == 12 ? 1 : month + 1;
      week = 0;
    }
  });
}

class _WeekLabels extends StatelessWidget {
  const _WeekLabels();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final day in weekdays)
        Expanded(
          child: Text(
            day,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: muted,
              fontSize: 10,
              letterSpacing: .3,
            ),
          ),
        ),
    ],
  );
}

class _PickTime extends StatelessWidget {
  const _PickTime();

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final date = DateTime(calendarYear, session.month, session.day);
    final name = weekdayNames[date.weekday - 1].toUpperCase();
    final month = months[session.month - 1].substring(0, 3).toUpperCase();
    return PageFrame(
      header: PageHeading('$name,', '$month ${session.day}'),
      footer: SizedBox(
        width: double.infinity,
        child: ActionButton('BOOK NOW', () {
          context.open(Board.booked, arguments: session.saveBooking());
        }),
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (label, hour, afternoon) in [
              ('MORNING', 5, false),
              ('AFTERNOON', 11, true),
              ('EVENING', 18, true),
            ])
              Expanded(
                child: Column(
                  children: [
                    Text(
                      label,
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                    gap8,
                    for (var i = 0; i < 12; i++)
                      Builder(
                        builder: (context) {
                          final clock = hour + i ~/ 2;
                          final value =
                              '${clock % 12 == 0 ? 12 : clock % 12}:${i.isEven ? '00' : '30'} ${afternoon && clock >= 12 ? 'PM' : 'AM'}';
                          final selected = session.time == value;
                          return SizedBox(
                            height: 42,
                            child: TextButton(
                              onPressed: () =>
                                  session.update(() => session.time = value),
                              style: TextButton.styleFrom(
                                backgroundColor: selected
                                    ? coral
                                    : Colors.transparent,
                                foregroundColor: selected ? Colors.white : ink,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: corners,
                                ),
                              ),
                              child: Text(
                                value,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Confirmation extends StatelessWidget {
  const _Confirmation({required this.isBooking});
  final bool isBooking;

  @override
  Widget build(BuildContext context) {
    final booking = ModalRoute.of(context)?.settings.arguments as Booking?;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Img(isBooking ? 'booked' : 'crossfit'),
            Align(
              alignment: Alignment.bottomCenter,
              child: ClipPath(
                clipper: const _AngledSheet(),
                child: ColoredBox(
                  color: Colors.white.withValues(alpha: .92),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 72, 24, 22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Headline(
                            isBooking ? 'BOOKING' : 'GYM CLASSES',
                            isBooking
                                ? 'SUCCESSFULLY!'
                                : booking?.service.toUpperCase() ?? 'CROSSFIT',
                            stacked: true,
                          ),
                          gap24,
                          if (isBooking || booking != null) ...[
                            if (isBooking)
                              Text(
                                (booking?.service ?? 'Private yoga class')
                                    .toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            Text(
                              booking?.studio ?? 'Msmof Fitness',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                          gap8,
                          Text(
                            booking == null
                                ? 'Thurs, May 8 • 5:30 am – 7:00 am'
                                : '${months[booking.month - 1]} ${booking.day} • ${booking.time}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          if (isBooking) ...[gap16, const Divider(height: 1)],
                          gap16,
                          Row(
                            children: [
                              const Avatar('paityn'),
                              const SizedBox(width: 14),
                              Text(
                                booking?.trainer ?? 'Marley Workman',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          if (!isBooking) ...[
                            gap24,
                            ActionButton(
                              'SEND REQUEST',
                              () => context.open(Board.chat),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: IconButton(
                    tooltip: 'Close',
                    onPressed: () {
                      if (isBooking) {
                        context.start(
                          Board.schedule,
                          arguments: booking?.month,
                        );
                      } else {
                        context.back(Board.schedule);
                      }
                    },
                    color: Colors.white,
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AngledSheet extends CustomClipper<Path> {
  const _AngledSheet();

  @override
  Path getClip(Size size) => Path()
    ..lineTo(size.width * .57, 0)
    ..lineTo(size.width, size.width * .43)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(_AngledSheet oldClipper) => false;
}

class _Schedule extends StatefulWidget {
  const _Schedule({required this.agenda});
  final bool agenda;

  @override
  State<_Schedule> createState() => _ScheduleState();
}

class _ScheduleState extends State<_Schedule> {
  late int month = ModalRoute.settingsOf(context)?.arguments as int? ?? 12;
  int day = 24;
  bool selectedDay = false;

  static const demo = [
    (
      studio: '111 Fitness',
      service: 'Fitness class',
      trainer: 'Marley Workman',
      month: 12,
      day: 10,
      time: '6:00 AM',
    ),
    (
      studio: '111 Fitness',
      service: 'Fitness class',
      trainer: 'Marley Workman',
      month: 12,
      day: 11,
      time: '6:00 AM',
    ),
    (
      studio: '111 Fitness',
      service: 'Fitness class',
      trainer: 'Marley Workman',
      month: 12,
      day: 20,
      time: '6:00 AM',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final agenda = widget.agenda;
    final entries = [
      ...session.bookings.where(
        (booking) =>
            booking.month == month && (!selectedDay || booking.day == day),
      ),
      ...demo.where(
        (booking) =>
            booking.month == month && (!selectedDay || booking.day == day),
      ),
    ]..sort((a, b) => a.day.compareTo(b.day));
    return PageFrame(
      tab: Board.schedule,
      header: PageHeading(
        'MY',
        'SCHEDULE',
        back: false,
        actions: [
          IconButton(
            tooltip: agenda ? 'Calendar view' : 'List view',
            icon: Icon(
              agenda
                  ? Icons.calendar_month_outlined
                  : Icons.format_list_bulleted,
            ),
            onPressed: () => context.start(
              agenda ? Board.schedule : Board.agenda,
              arguments: month,
            ),
          ),
        ],
        size: 40,
      ),
      children: [
        if (agenda) ...[
          Text(
            '${months[month - 1].toUpperCase()}, $calendarYear',
            style: const TextStyle(fontSize: 13),
          ),
          gap16,
        ] else ...[
          Row(
            children: [
              IconButton(
                tooltip: 'Previous month',
                onPressed: () => _move(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  months[month - 1],
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: () => _move(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const _WeekLabels(),
          gap8,
          _MonthDays(
            month: month,
            day: day,
            onSelected: (value) => setState(() {
              day = value;
              selectedDay = true;
            }),
          ),
          gap16,
          const Divider(height: 1),
          gap24,
        ],
        if (!agenda && !selectedDay && month == 12) ...[
          const ClassCard(1),
          gap16,
          const ClassCard(2),
          gap16,
        ],
        if (entries.isEmpty) const Text('No bookings for this date.'),
        for (final (index, item) in entries.indexed) ...[
          _AgendaCard(item, [mint, const Color(0xFFEC996F), lilac][index % 3]),
          gap14,
        ],
      ],
    );
  }

  void _move(int direction) => setState(() {
    month = (month - 1 + direction) % 12 + 1;
    day = 1;
    selectedDay = false;
  });
}

const gap14 = SizedBox(height: 14);

class _MonthDays extends StatelessWidget {
  const _MonthDays({
    required this.month,
    required this.day,
    required this.onSelected,
  });
  final int month;
  final int day;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final offset = DateTime(calendarYear, month).weekday - 1;
    final last = DateTime(calendarYear, month + 1, 0).day;
    return Column(
      children: [
        for (var start = 1 - offset; start <= last; start += 7)
          Row(
            children: [
              for (var value = start; value < start + 7; value++)
                Expanded(
                  child: value < 1 || value > last
                      ? const SizedBox()
                      : SizedBox(
                          height: 42,
                          child: IconButton(
                            tooltip: '${months[month - 1]} $value',
                            padding: EdgeInsets.zero,
                            onPressed: () => onSelected(value),
                            icon: Octagon(
                              child: ColoredBox(
                                color: day == value ? ink : Colors.transparent,
                                child: SizedBox.square(
                                  dimension: 31,
                                  child: Center(
                                    child: Text(
                                      '$value'.padLeft(2, '0'),
                                      style: TextStyle(
                                        color: day == value
                                            ? Colors.white
                                            : ink,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
            ],
          ),
      ],
    );
  }
}

class _AgendaCard extends StatelessWidget {
  const _AgendaCard(this.booking, this.color);
  final Booking booking;
  final Color color;

  @override
  Widget build(BuildContext context) => Panel(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        InkWell(
          onTap: () => context.open(Board.reservation, arguments: booking),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: EventRow(
              day: booking.day,
              month: months[booking.month - 1].substring(0, 3),
              color: color,
              title: booking.service,
              studio: booking.studio,
              time: booking.time,
            ),
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  booking.trainer,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'Message trainer',
                onPressed: () => context.open(Board.chat),
                icon: const Icon(Icons.chat_bubble_outline),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
