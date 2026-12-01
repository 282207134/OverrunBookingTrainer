import 'package:flutter/material.dart';

import '../core/session.dart';
import '../core/ui.dart';

class DiscoveryPage extends StatelessWidget {
  const DiscoveryPage(this.board, {super.key});
  final Board board;

  @override
  Widget build(BuildContext context) => switch (board) {
    Board.home || Board.homeFull => _Home(expanded: board == Board.homeFull),
    Board.studios => const _Studios(),
    Board.map => const _StudioMap(),
    Board.studio => const _StudioDetail(),
    Board.explore => const _Explore(),
    Board.filters => const _Filters(),
    Board.classes => const _Classes(),
    Board.classDetails ||
    Board.classPreview => _ClassDetails(reading: board == Board.classPreview),
    Board.search => const _Search(),
    _ => throw StateError('Invalid discovery board'),
  };
}

void _openClasses(BuildContext context, [String query = '']) {
  final session = context.session;
  session.update(() {
    session.classQuery = query.trim();
    session.filteredClasses = null;
  });
  context.open(Board.classes);
}

class _Home extends StatelessWidget {
  const _Home({required this.expanded});
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final name = context.session.name.trim().split(' ').first.toUpperCase();
    final featured = Padding(
      padding: gutter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel('Upcoming Schedule'),
          gap16,
          Panel(
            onTap: () => context.open(Board.reservation),
            child: const Column(
              children: [
                ClipRRect(
                  borderRadius: corners,
                  child: Img('cycle', width: double.infinity, height: 100),
                ),
                gap16,
                EventRow(
                  day: 10,
                  color: coral,
                  title: 'Fitness class',
                  studio: '111 Fitness',
                  time: '6:00 AM',
                ),
              ],
            ),
          ),
          gap24,
          SectionLabel('Suggested Class', onTap: () => _openClasses(context)),
          const ClassCard(2),
          gap20,
          const ClassCard(3),
        ],
      ),
    );
    return PageFrame(
      underStatus: true,
      padding: EdgeInsets.zero,
      tab: expanded ? null : Board.home,
      children: [
        SizedBox(
          height: 510,
          child: Stack(
            children: [
              const Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 375,
                child: Img('hero'),
              ),
              Positioned(
                left: 24,
                right: 24,
                top: 206,
                child: Headline(
                  'WELCOME BACK!',
                  name,
                  color: Colors.white,
                  stacked: true,
                  size: 36,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 322,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: gutter,
                  child: Row(
                    children: [
                      for (final (top, bottom) in [
                        ('BEAUTY', 'FITNESS'),
                        ('WELLNESS', 'CLASSES'),
                        ('ACTIVITIES', 'CONCERTS'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: SizedBox(
                            width: 140,
                            child: Column(
                              children: [
                                _CategoryButton(top),
                                gap12,
                                _CategoryButton(bottom),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (expanded)
                Positioned(
                  top: MediaQuery.paddingOf(context).top + 2,
                  left: 12,
                  child: IconButton(
                    tooltip: 'Back',
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.back(),
                  ),
                ),
            ],
          ),
        ),
        gap24,
        featured,
        gap32,
        SizedBox(
          height: 393,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Img('event'),
              ColoredBox(color: ink.withValues(alpha: .48)),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Headline(
                      'SPREAD',
                      'THE LOVE',
                      color: Colors.white,
                      stacked: true,
                      size: 34,
                    ),
                    gap16,
                    const Text(
                      'Working out makes you feel more fit, which makes you feel better about yourself.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    gap24,
                    ActionButton(
                      'INVITE FRIENDS',
                      () => context.notice(
                        'You’re invited to train with Overrun.',
                      ),
                      outline: true,
                      color: Colors.white,
                      height: 48,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        gap32,
        Padding(
          padding: gutter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionLabel(
                'Latest news',
                onTap: () => context.open(Board.blog),
              ),
              const NewsFeature(),
              if (!expanded) ...[
                gap12,
                TextButton(
                  onPressed: () => context.open(Board.homeFull),
                  child: const Text('View full home'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Panel(
    padding: EdgeInsets.zero,
    onTap: () => switch (text) {
      'CLASSES' => _openClasses(context),
      'FITNESS' => _openClasses(context, 'fitness'),
      'CONCERTS' => context.open(Board.blog),
      _ => context.open(Board.studios),
    },
    child: SizedBox(
      height: 84,
      child: Center(
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    ),
  );
}

class EventRow extends StatelessWidget {
  const EventRow({
    super.key,
    required this.day,
    required this.color,
    required this.title,
    required this.studio,
    required this.time,
    this.month = 'Dec',
  });
  final int day;
  final Color color;
  final String title;
  final String studio;
  final String time;
  final String month;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 64,
        height: 60,
        decoration: BoxDecoration(color: color, borderRadius: corners),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$day',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
            Text(
              month,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            Row(
              children: [
                const Icon(Icons.home_outlined, size: 13),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    studio,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      Text(time, style: const TextStyle(fontSize: 12)),
    ],
  );
}

class NewsFeature extends StatelessWidget {
  const NewsFeature({super.key});

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.all(19),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Reasons why you should exercise every day.',
          style: TextStyle(
            fontSize: 22,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        gap12,
        const Text(
          'Working out makes you feel more fit, which makes you feel better about yourself, which makes you feel sexier…',
          style: TextStyle(height: 1.5),
        ),
        gap16,
        const Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: corners,
                child: Img('news1', height: 155),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: corners,
                    child: Img('news2', height: 71),
                  ),
                  gap12,
                  ClipRRect(
                    borderRadius: corners,
                    child: Img('news3', height: 72),
                  ),
                ],
              ),
            ),
          ],
        ),
        gap16,
        Center(
          child: SizedBox(
            width: 154,
            child: ActionButton(
              'READ FULL',
              () => context.open(Board.article),
              color: coral,
              height: 46,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Studios extends StatelessWidget {
  const _Studios();

  @override
  Widget build(BuildContext context) => PageFrame(
    header: PageHeading(
      'OUR',
      'STUDIOS',
      actions: [
        IconButton(
          tooltip: 'Search for classes',
          onPressed: () => context.open(Board.search),
          icon: const Icon(Icons.search),
        ),
        IconButton(
          tooltip: 'Map',
          onPressed: () => context.open(Board.map),
          icon: const Icon(Icons.near_me_outlined),
        ),
      ],
    ),
    children: [
      for (var i = 0; i < studios.length; i++) ...[
        Stack(
          clipBehavior: Clip.none,
          children: [
            if (i == 0)
              const Positioned.fill(
                left: 7,
                top: 7,
                right: -7,
                bottom: -7,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: coral,
                    borderRadius: corners,
                  ),
                ),
              ),
            _StudioCard(studios[i]),
            if (i < 3)
              Positioned(
                left: -12,
                top: -12,
                child: Octagon(
                  child: ColoredBox(
                    color: i == 0 ? coral : ink,
                    child: SizedBox.square(
                      dimension: 29,
                      child: Center(
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        gap24,
      ],
    ],
  );
}

class _StudioCard extends StatelessWidget {
  const _StudioCard(this.studio, {this.onTap});
  final StudioInfo studio;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => PhotoCard(
    image: studio.image,
    title: studio.title,
    lines: const [
      (null, '44 Swanson Dr. Hamden'),
      (null, '5:30 – 21:00'),
      (Icons.star, '4.8'),
    ],
    onTap:
        onTap ??
        () {
          final session = context.session;
          session.update(() => session.studio = studio.title);
          context.open(Board.studio);
        },
  );
}

class _StudioMap extends StatelessWidget {
  const _StudioMap();

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final selected = studios.firstWhere(
      (item) => item.title == session.studio,
      orElse: () => studios[3],
    );
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Img('map'),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                children: [
                  for (final (index, left, top) in [
                    (0, .57, .20),
                    (1, .13, .40),
                    (2, .76, .45),
                    (3, .22, .65),
                    (4, .78, .63),
                  ])
                    Positioned(
                      left: box.maxWidth * left,
                      top: box.maxHeight * top,
                      child: GestureDetector(
                        onTap: () => session.update(
                          () => session.studio = studios[index].title,
                        ),
                        child: Semantics(
                          button: true,
                          label: studios[index].title,
                          child: Avatar(
                            studios[index].image,
                            size: selected == studios[index] ? 45 : 40,
                          ),
                        ),
                      ),
                    ),
                  const Align(
                    alignment: Alignment(0, -.04),
                    child: Icon(Icons.my_location, size: 27, color: coral),
                  ),
                  TopLine(
                    title: 'Map',
                    actions: [
                      IconButton(
                        tooltip: 'Close map',
                        onPressed: () => context.back(Board.studios),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: 18,
                    child: _StudioCard(selected),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudioDetail extends StatelessWidget {
  const _StudioDetail();

  @override
  Widget build(BuildContext context) {
    final studio = studios.firstWhere(
      (item) => item.title == context.session.studio,
      orElse: () => studios[3],
    );
    return PageFrame(
      underStatus: true,
      padding: EdgeInsets.zero,
      children: [
        SizedBox(
          height: 470,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 375,
                child: Img(studio == studios[3] ? 'studioHero' : studio.image),
              ),
              Positioned(
                left: 12,
                right: 12,
                top: MediaQuery.paddingOf(context).top,
                child: TopLine(onBack: () => context.back()),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 0,
                child: _StudioCard(
                  studio,
                  onTap: () => context.open(Board.services),
                ),
              ),
            ],
          ),
        ),
        gap24,
        Padding(
          padding: gutter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionLabel(
                'Schedule',
                bullet: true,
                action: '→',
                onTap: () => context.open(Board.services),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final (label, count) in [
                      ('Salon', 12),
                      ('Facials', 9),
                      ('Waxing', 11),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: SizedBox(
                          width: 138,
                          child: Panel(
                            onTap: () {
                              final session = context.session;
                              session.update(() => session.service = label);
                              context.open(Board.staff);
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                gap12,
                                Text(
                                  '$count appointments',
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              gap24,
              const _Contact(),
              gap20,
              SectionLabel(
                'Location',
                bullet: true,
                action: 'Map',
                onTap: () => context.open(Board.map),
              ),
              const Text('231 Glenholme Road Allentown'),
              gap12,
              ClipRRect(
                borderRadius: corners,
                child: GestureDetector(
                  onTap: () => context.open(Board.map),
                  child: const Img('chatMap', height: 140),
                ),
              ),
              gap24,
              const SectionLabel('Amenities', bullet: true),
              gap12,
              const Wrap(
                spacing: 12,
                children: [
                  Chip(
                    label: Text('Shower'),
                    avatar: Icon(Icons.shower_outlined),
                  ),
                  Chip(label: Text('Keeper'), avatar: Icon(Icons.lock_outline)),
                ],
              ),
              gap24,
              const SectionLabel('Upcoming Class', bullet: true),
              gap16,
              const ClassCard(0),
              gap20,
              const ClassCard(1),
              gap24,
              SectionLabel(
                'Reviews',
                bullet: true,
                action: 'Write review',
                onTap: () => context.open(Board.review),
              ),
              const Panel(
                child: Text(
                  'Marley Workman\n★★★★★\nA welcoming studio for private yoga and group classes.',
                ),
              ),
              gap12,
              const Panel(
                child: Text(
                  'Tiana Philips\n★★★★★\nFriendly staff and a great space to train.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Contact extends StatelessWidget {
  const _Contact();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionLabel('Contact Us', bullet: true),
      gap12,
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text('Hotline'), Text('+783490923')],
      ),
      gap8,
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text('Website'), Text('masstudio.com')],
      ),
    ],
  );
}

class _Explore extends StatelessWidget {
  const _Explore();

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    bottomNavigationBar: const BottomTabs(Board.explore),
    body: SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, size) {
          final scale = size.maxWidth / 375;
          return SingleChildScrollView(
            child: SizedBox(
              height: 665 * scale + 86,
              child: Stack(
                children: [
                  for (final (label, image, x, y, side) in [
                    ('BEAUTY', 'beauty', -27, 0, 240),
                    ('SPORTS', 'sport', 213, 163, 169),
                    ('FITNESS', 'fit', 68, 290, 145),
                    ('YOGA', 'yogaExplore', 222, 392, 208),
                    ('SWIM', 'swim', -43, 454, 169),
                  ])
                    Positioned(
                      left: x * scale,
                      top: y * scale,
                      width: side * scale,
                      height: side * scale,
                      child: GestureDetector(
                        onTap: () {
                          final session = context.session;
                          session.update(() => session.exploreCategory = label);
                          context.open(Board.filters);
                        },
                        child: Semantics(
                          button: true,
                          label: label,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Img(image),
                              Positioned(
                                left: x < 0 ? -x * scale : 0,
                                right: x > 200
                                    ? (x + side - 375).clamp(0, side) * scale
                                    : 0,
                                bottom: side * .14 * scale,
                                child: Center(
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      fontFamily: 'Righteous',
                                      fontSize: side * .118 * scale,
                                      color: Colors.white,
                                      shadows: const [
                                        Shadow(color: ink, blurRadius: 6),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _Filters extends StatefulWidget {
  const _Filters();

  @override
  State<_Filters> createState() => _FiltersState();
}

class _FiltersState extends State<_Filters> {
  static const filters = [
    ('Best time', ['Morning', 'Afternoon', 'Evening']),
    ('Frequency', ['Three times a week', 'Once a week', 'Every day']),
    ('Practise in', ['30 minutes', '45 minutes', '60 minutes']),
    ('Distance', ['Current location', 'Within 5 km', 'Within 15 km']),
  ];
  final choices = <int, int>{};

  void _apply(BuildContext context) {
    final session = context.session;
    final matches = [
      for (final (index, item) in classes.indexed)
        if ((session.exploreCategory.isEmpty ||
                session.exploreCategory == item.category) &&
            choices.entries.every(
              (entry) => item.preferences[entry.key] == entry.value,
            ))
          index,
    ];
    session.update(() {
      session.classQuery = '';
      session.filteredClasses = matches;
    });
    context.open(Board.classes);
  }

  @override
  Widget build(BuildContext context) => PageFrame(
    header: const PageHeading('TODAY,', 'I WANT TO…'),
    children: [
      gap16,
      for (final (index, (label, options)) in filters.indexed) ...[
        Text(label, style: const TextStyle(color: muted, fontSize: 13)),
        gap8,
        DropdownButtonFormField<int>(
          initialValue: choices[index] ?? 0,
          isExpanded: true,
          items: [
            for (final (index, option) in options.indexed)
              DropdownMenuItem(value: index, child: Text(option)),
          ],
          onChanged: (value) => setState(() {
            if (value == null || value == 0) {
              choices.remove(index);
            } else {
              choices[index] = value;
            }
          }),
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(borderRadius: corners),
          ),
        ),
        gap20,
      ],
      gap12,
      ActionButton('EXPLORE', () => _apply(context)),
    ],
  );
}

class _Classes extends StatelessWidget {
  const _Classes();

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final query = session.classQuery.toLowerCase();
    final matches =
        session.filteredClasses ??
        [
          for (var i = 0; i < classes.length; i++)
            if (query.isEmpty ||
                '${classes[i].title} ${classes[i].studio}'
                    .toLowerCase()
                    .contains(query))
              i,
        ];
    return PageFrame(
      header: PageHeading(
        'CLASS',
        'LIST',
        actions: [
          IconButton(
            tooltip: 'Search for classes',
            onPressed: () => context.open(Board.search),
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: 'Studio map',
            onPressed: () => context.open(Board.map),
            icon: const Icon(Icons.near_me_outlined),
          ),
        ],
      ),
      children: [
        if (matches.isEmpty) ...[
          Text(
            query.isEmpty
                ? 'No classes match these preferences.'
                : 'No classes match “${session.classQuery}”.',
          ),
          gap12,
          ActionButton('SHOW ALL CLASSES', () {
            session.update(() {
              session.classQuery = '';
              session.filteredClasses = null;
            });
          }, outline: true),
        ],
        for (final index in matches) ...[ClassCard(index), gap24],
      ],
    );
  }
}

class _Search extends StatelessWidget {
  const _Search();

  @override
  Widget build(BuildContext context) => PageFrame(
    header: const PageHeading('SEARCH', 'FOR CLASSES'),
    children: [
      Input(
        '',
        key: const ValueKey('class-search'),
        icon: Icons.search,
        hint: 'Search for…',
        onSubmitted: (query) => _openClasses(context, query),
      ),
      gap16,
      for (final (label, query) in [
        ('Yoga class', 'yoga'),
        ('Beauty & Make up', 'beauty'),
        ('Wellness', 'fitness'),
      ])
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => _openClasses(context, query),
            style: TextButton.styleFrom(
              foregroundColor: ink,
              padding: EdgeInsets.zero,
            ),
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
    ],
  );
}

class _ClassDetails extends StatelessWidget {
  const _ClassDetails({required this.reading});
  final bool reading;

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    final index = session.selectedClass;
    final info = classes[index];
    const description =
        'We are a full service salon and spa, dedicating to providing our clients with the absolute best';
    return PageFrame(
      header: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: TopLine(
          onBack: () => context.back(Board.classes),
          actions: [
            IconButton(
              tooltip: session.favourites.contains(index)
                  ? 'Remove favourite'
                  : 'Save favourite',
              icon: Icon(
                session.favourites.contains(index)
                    ? Icons.favorite
                    : Icons.favorite_border,
                size: 21,
              ),
              color: session.favourites.contains(index) ? coral : ink,
              onPressed: () => session.update(() {
                if (!session.favourites.add(index)) {
                  session.favourites.remove(index);
                }
              }),
            ),
          ],
        ),
      ),
      footer: reading
          ? null
          : SizedBox(
              width: double.infinity,
              child: ActionButton('BOOK NOW', () {
                session.update(() {
                  session.service = info.title;
                  session.studio = info.studio;
                });
                context.open(Board.staff);
              }),
            ),
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(
            builder: (context, box) => Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  width: box.maxWidth * .82,
                  height: box.maxWidth * .82,
                  child: ClipRRect(
                    borderRadius: corners,
                    child: Img(index == 0 ? 'classHero' : info.image),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  width: box.maxWidth * .36,
                  height: box.maxWidth * .39,
                  child: const ClipRRect(
                    borderRadius: corners,
                    child: Img('mountain'),
                  ),
                ),
                const Positioned(
                  left: 0,
                  bottom: 18,
                  child: Text(
                    '6:00 AM  •  DEC 11',
                    style: TextStyle(fontSize: 12, letterSpacing: 1.2),
                  ),
                ),
              ],
            ),
          ),
        ),
        gap32,
        Headline(
          info.title.toUpperCase(),
          'LIMITTED TRAINING',
          stacked: true,
          size: 26,
        ),
        gap24,
        const Row(
          children: [
            Avatar('paityn'),
            SizedBox(width: 16),
            Text(
              'Marley Workman',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        gap32,
        const SectionLabel('Description', bullet: true),
        gap12,
        Text(
          reading
              ? '$description service. Our trainers can help you prepare for class and develop your practice.'
              : '$description…',
          style: const TextStyle(height: 1.55),
        ),
        if (!reading) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => context.open(Board.classPreview),
              child: const Text('Read more'),
            ),
          ),
          gap16,
          const _Contact(),
          gap16,
          SectionLabel(
            'Location',
            bullet: true,
            action: 'Map',
            onTap: () => context.open(Board.map),
          ),
          const Text('231 Glenholme Road Allentown'),
        ],
      ],
    );
  }
}
