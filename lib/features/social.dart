import 'package:flutter/material.dart';

import '../core/session.dart';
import '../core/ui.dart';
import 'discovery.dart' show NewsFeature;

class SocialPage extends StatelessWidget {
  const SocialPage(this.board, {super.key});
  final Board board;

  @override
  Widget build(BuildContext context) => switch (board) {
    Board.chat => const _Chat(),
    Board.review => const _Review(),
    Board.notifications => const _Notifications(),
    Board.blog => const _Blog(),
    Board.article ||
    Board.articlePreview => _Article(preview: board == Board.articlePreview),
    _ => throw StateError('Invalid social board'),
  };
}

class _Chat extends StatefulWidget {
  const _Chat();

  @override
  State<_Chat> createState() => _ChatState();
}

class _ChatState extends State<_Chat> {
  final message = TextEditingController();

  @override
  void dispose() {
    message.dispose();
    super.dispose();
  }

  void _send() {
    final value = message.text.trim();
    if (value.isEmpty) return;
    final session = context.session;
    session.update(() => session.messages.add(value));
    message.clear();
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) => PageFrame(
    header: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TopLine(
        title: 'Tatiana Franci',
        actions: [
          IconButton(
            tooltip: 'Close conversation',
            onPressed: () => context.back(Board.agenda),
            icon: const Icon(Icons.close, size: 20),
          ),
        ],
      ),
    ),
    footer: Row(
      children: [
        Expanded(
          child: Input(
            '',
            controller: message,
            hint: 'Message',
            onSubmitted: (_) => _send(),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox.square(
          dimension: 52,
          child: Octagon(
            child: Material(
              color: ink,
              child: IconButton(
                tooltip: 'Send message',
                onPressed: _send,
                icon: const Icon(
                  Icons.send_outlined,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    children: [
      gap8,
      const _Bubble(
        'Hi Ms.Workman\nI have a class with you tomorrow.',
        own: true,
      ),
      gap8,
      const _Bubble(
        'Can you please send me\nthe location?',
        own: true,
        time: '10:16',
      ),
      gap16,
      const _Bubble(
        'Hey,\nWhat are you doing?\nJoin a ride with me?',
        time: '10:15',
      ),
      gap16,
      Align(
        alignment: Alignment.centerLeft,
        child: InkWell(
          onTap: () => context.open(Board.map),
          child: ClipRRect(
            borderRadius: corners,
            child: SizedBox(
              width: 224,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const ColoredBox(
                    color: mint,
                    child: Padding(
                      padding: EdgeInsets.all(11),
                      child: Text(
                        'Shared a map',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const Img('chatMap', width: 224, height: 114),
                      Icon(
                        Icons.location_on,
                        color: coral.withValues(alpha: .8),
                        size: 29,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      const Text('10:15', style: TextStyle(color: muted, fontSize: 11)),
      for (final value in context.session.messages) ...[
        gap12,
        _Bubble(value, own: true, time: 'Just now'),
      ],
    ],
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.text, {this.own = false, this.time});
  final String text;
  final bool own;
  final String? time;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: own ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Container(
        constraints: const BoxConstraints(maxWidth: 270),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: own ? ink : const Color(0xFFE6E8EA),
          borderRadius: corners,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: own ? Colors.white : ink,
            fontSize: 15,
            height: 1.35,
          ),
        ),
      ),
      if (time != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            time!,
            style: const TextStyle(color: muted, fontSize: 11),
          ),
        ),
    ],
  );
}

class _Review extends StatefulWidget {
  const _Review();

  @override
  State<_Review> createState() => _ReviewState();
}

class _ReviewState extends State<_Review> {
  int rating = 0;
  String text = '';

  @override
  Widget build(BuildContext context) => PageFrame(
    header: const PageHeading('HOW', 'WAS YOUR CLASS?', size: 26),
    footer: SizedBox(
      width: double.infinity,
      child: ActionButton('SUBMIT REVIEW', () {
        if (rating == 0) {
          context.notice('Choose a star rating first.');
          return;
        }
        final session = context.session;
        session.update(
          () => session.reviews.add((rating: rating, text: text.trim())),
        );
        context.back(Board.notifications);
        context.notice('Your review was submitted.');
      }),
    ),
    children: [
      const ClipRRect(borderRadius: corners, child: Img('review', height: 140)),
      gap24,
      Text(
        '${classes[context.session.selectedClass].title.toUpperCase()}\nLIMITTED TRAINING',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          height: 1.3,
          fontSize: 19,
        ),
      ),
      gap24,
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var index = 1; index <= 5; index++)
            Flexible(
              child: IconButton(
                tooltip: 'Rate $index ${index == 1 ? 'star' : 'stars'}',
                onPressed: () => setState(() => rating = index),
                icon: Icon(
                  index <= rating ? Icons.star : Icons.star_border,
                  size: 36,
                ),
                color: index <= rating ? coral : ink,
              ),
            ),
        ],
      ),
      gap24,
      Input('Write something', onChanged: (value) => text = value, lines: 4),
    ],
  );
}

class _Notifications extends StatelessWidget {
  const _Notifications();

  @override
  Widget build(BuildContext context) => PageFrame(
    header: const PageHeading('MY', 'NOTI', back: false, size: 40),
    tab: Board.notifications,
    children: [
      const SectionLabel('Today'),
      gap12,
      if (context.session.bookings.isNotEmpty)
        const _Notice(
          'New booking confirmed',
          'View your schedule',
          'booked',
          Board.agenda,
        ),
      const _Notice(
        'Your schedule is upcoming!',
        'Fitness class',
        'paityn',
        Board.schedule,
      ),
      const _Notice(
        'Your booking is all done!',
        'View the booking',
        'swim',
        Board.reservation,
      ),
      const _Notice(
        'New articles are waiting for you',
        'View the articles',
        'beauty',
        Board.blog,
      ),
      gap8,
      const Divider(height: 1),
      gap16,
      const SectionLabel('Yesterday'),
      gap12,
      const _Notice(
        'Your booking is all done!',
        'Swimming class',
        'yoga',
        Board.reservation,
      ),
      const _Notice('Rate your class', 'Fitness class', null, Board.review),
      const _Notice(
        'New events for you',
        'Fitness class',
        'cycle',
        Board.classes,
      ),
      const _Notice(
        'Your schedule is upcoming!',
        'Fitness class',
        'sport',
        Board.schedule,
      ),
      const _Notice(
        'Your schedule is upcoming!',
        'Fitness class',
        'fitness',
        Board.schedule,
      ),
    ],
  );
}

class _Notice extends StatelessWidget {
  const _Notice(this.title, this.subtitle, this.image, this.board);
  final String title;
  final String subtitle;
  final String? image;
  final Board board;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.open(board),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          if (image == null)
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                border: Border.all(color: ink),
                borderRadius: corners,
              ),
              child: const Icon(Icons.star, color: Color(0xFFFFAC35), size: 20),
            )
          else
            ClipRRect(
              borderRadius: corners,
              child: Img(image!, width: 40, height: 40),
            ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Blog extends StatelessWidget {
  const _Blog();

  @override
  Widget build(BuildContext context) => PageFrame(
    background: ink,
    padding: EdgeInsets.zero,
    header: const PageHeading('THE', 'BLOGS', light: true),
    children: [
      const Padding(padding: gutter, child: NewsFeature()),
      gap32,
      ColoredBox(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
          child: Column(
            children: [
              for (final image in ['news1', 'cycle', 'articleBody']) ...[
                _NewsTile(image),
                gap16,
              ],
            ],
          ),
        ),
      ),
    ],
  );
}

class _NewsTile extends StatelessWidget {
  const _NewsTile(this.image);
  final String image;

  @override
  Widget build(BuildContext context) => Panel(
    onTap: () => context.open(Board.articlePreview),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: corners,
          child: Img(image, width: 67, height: 88),
        ),
        const SizedBox(width: 13),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'What makes workouts so…',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              gap8,
              Text(
                'High-intensity interval training strengthens the heart even more than moderate…',
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Article extends StatelessWidget {
  const _Article({required this.preview});
  final bool preview;

  @override
  Widget build(BuildContext context) => PageFrame(
    padding: EdgeInsets.zero,
    underStatus: true,
    children: [
      SizedBox(
        height: 375,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Img('articleHero'),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black54],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              top: MediaQuery.paddingOf(context).top,
              child: TopLine(
                onBack: () => context.back(Board.blog),
                light: true,
              ),
            ),
            const Positioned(
              left: 24,
              right: 24,
              bottom: 8,
              child: Headline(
                'BENEFITS OF YOGA',
                '',
                color: Colors.white,
                size: 27,
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '38 WAYS YOUR PRACTICE CAN IMPROVE YOUR LIFE.',
              style: TextStyle(
                fontFamily: 'Righteous',
                fontSize: 27,
                height: 1.25,
              ),
            ),
            gap24,
            const Row(
              children: [
                Avatar('paityn'),
                SizedBox(width: 14),
                Text(
                  'Marley Workman',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            gap24,
            const Text(
              'Maybe you’re sleeping better or just feeling more relaxed and at ease. If you’ve ever tried telling a newcomer about the benefits of yoga, you might find explanations about the flow of energy that are hard to put into words.',
              style: TextStyle(fontSize: 15, height: 1.55),
            ),
            gap16,
            const ClipRRect(
              borderRadius: corners,
              child: Img('articleBody', height: 140),
            ),
            if (preview) ...[
              gap20,
              ActionButton(
                'READ FULL',
                () => context.open(Board.article),
                outline: true,
              ),
            ] else ...[
              gap16,
              const Text(
                'A regular practice gives you a chance to slow down, pay attention to how you move, and build a routine you can return to. Start with a class that fits your experience and make room for rest between sessions.',
                style: TextStyle(fontSize: 15, height: 1.55),
              ),
              gap24,
              const SectionLabel('Stay on topic'),
              gap16,
              const _NewsTile('news1'),
              gap16,
              const _NewsTile('cycle'),
            ],
          ],
        ),
      ),
    ],
  );
}
