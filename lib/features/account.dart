import 'package:flutter/material.dart';

import '../core/session.dart';
import '../core/ui.dart';

class AccountPage extends StatelessWidget {
  const AccountPage(this.board, {super.key});
  final Board board;

  @override
  Widget build(BuildContext context) => switch (board) {
    Board.account => const _Account(),
    Board.profile => const _Profile(),
    Board.emptyPayment ||
    Board.cards => _Payment(empty: board == Board.emptyPayment),
    Board.addCard ||
    Board.scanCard => _CardEditor(scan: board == Board.scanCard),
    Board.settings => const _Settings(),
    _ => throw StateError('Invalid account board'),
  };
}

class _Account extends StatelessWidget {
  const _Account();

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    return PageFrame(
      header: const PageHeading('MY', 'ACCOUNT', back: false, size: 40),
      tab: Board.account,
      children: [
        Semantics(
          button: true,
          label: 'Account info',
          child: GestureDetector(
            onTap: () => context.open(Board.profile),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ink,
                borderRadius: corners,
                boxShadow: [
                  BoxShadow(
                    color: ink.withValues(alpha: .19),
                    offset: const Offset(0, 6),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [Avatar('profile'), _Gold()],
                  ),
                  gap12,
                  Text(
                    session.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    session.email,
                    style: const TextStyle(color: muted, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 42),
        for (final row in [
          ['PAYMENT', 'HISTORY'],
          ['FAVOURITE', 'SETTINGS'],
          ['SUPPORT', 'LOG OUT'],
        ]) ...[
          Row(
            children: [
              for (final (index, label) in row.indexed) ...[
                if (index > 0) const SizedBox(width: 16),
                Expanded(
                  child: ActionButton(
                    label,
                    () => _choose(context, label),
                    outline: true,
                    height: 64,
                  ),
                ),
              ],
            ],
          ),
          gap16,
        ],
      ],
    );
  }

  void _choose(BuildContext context, String label) {
    final session = context.session;
    switch (label) {
      case 'PAYMENT':
        context.open(session.hasCard ? Board.cards : Board.emptyPayment);
      case 'HISTORY':
        context.open(Board.agenda);
      case 'SETTINGS':
        context.open(Board.settings);
      case 'FAVOURITE':
        showModalBottomSheet<void>(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          builder: (sheetContext) => DraggableScrollableSheet(
            expand: false,
            builder: (context, controller) => ListView(
              controller: controller,
              padding: const EdgeInsets.all(24),
              children: [
                const SectionLabel('Favourite classes'),
                gap16,
                if (session.favourites.isEmpty)
                  const Text('Tap the heart on any class to save it here.'),
                for (final index in session.favourites) ...[
                  PhotoCard(
                    image: classes[index].image,
                    title: classes[index].title,
                    lines: [(Icons.home_outlined, classes[index].studio)],
                    onTap: () {
                      Navigator.pop(sheetContext);
                      session.update(() => session.selectedClass = index);
                      context.open(Board.classDetails);
                    },
                  ),
                  gap16,
                ],
              ],
            ),
          ),
        );
      case 'SUPPORT':
        context.open(Board.chat);
      case 'LOG OUT':
        showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: const Text('Log out of Overrun?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: const Text('Log out'),
              ),
            ],
          ),
        ).then((confirmed) {
          if (confirmed == true && context.mounted) context.start(Board.signIn);
        });
    }
  }
}

class _Gold extends StatelessWidget {
  const _Gold();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(color: coral, borderRadius: corners),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Text(
        'GOLD',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    ),
  );
}

class _Profile extends StatelessWidget {
  const _Profile();

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    return PageFrame(
      header: const PageHeading('ACCOUNT', 'INFO'),
      children: [
        gap12,
        Column(
          children: [
            const Avatar('profile', size: 100),
            gap12,
            Text(
              session.name,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            Text(session.email, style: const TextStyle(color: muted)),
            gap12,
            const _Gold(),
          ],
        ),
        gap24,
        Input(
          'Full name',
          icon: Icons.person_outline,
          initial: session.name,
          onChanged: (value) {
            if (value.trim().isNotEmpty) {
              session.update(() => session.name = value.trim());
            }
          },
        ),
        gap20,
        Input(
          'Email',
          icon: Icons.email_outlined,
          initial: session.email,
          keyboard: TextInputType.emailAddress,
          onSubmitted: (value) {
            if (RegExp(r'^\S+@\S+\.\S+$').hasMatch(value.trim())) {
              session.update(() => session.email = value.trim());
            } else {
              context.notice('Enter a valid email address.');
            }
          },
        ),
        gap20,
        Input(
          'Phone number',
          icon: Icons.phone_outlined,
          initial: session.phone,
          keyboard: TextInputType.phone,
          onChanged: (value) =>
              session.update(() => session.phone = value.trim()),
        ),
        gap20,
        Input(
          'Address',
          icon: Icons.home_outlined,
          initial: session.address,
          onChanged: (value) =>
              session.update(() => session.address = value.trim()),
        ),
      ],
    );
  }
}

class _Payment extends StatelessWidget {
  const _Payment({required this.empty});
  final bool empty;

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    return PageFrame(
      header: const PageHeading('PAYMENT', 'METHODS'),
      padding: EdgeInsets.zero,
      footer: SizedBox(
        width: double.infinity,
        child: ActionButton(
          empty ? 'ADD YOUR CARD' : 'EDIT CARD',
          () => context.open(Board.addCard),
          outline: !empty,
        ),
      ),
      children: [
        gap20,
        if (empty)
          const Img('cardArt', height: 460, fit: BoxFit.contain)
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: gutter,
            child: Row(
              children: [
                _PaymentCard(
                  lilac,
                  'V',
                  session.cardName,
                  session.cardLastFour,
                  'profile',
                ),
                const SizedBox(width: 20),
                const _PaymentCard(
                  Color(0xFFFFA900),
                  'O',
                  'Charlie Mango',
                  '2118',
                  'paityn',
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard(
    this.color,
    this.letter,
    this.name,
    this.lastFour,
    this.image,
  );
  final Color color;
  final String letter;
  final String name;
  final String lastFour;
  final String image;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: corners,
    child: SizedBox(
      width: 271,
      child: Column(
        children: [
          SizedBox(
            height: 280,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: color),
                Align(
                  alignment: const Alignment(0, .12),
                  child: Text(
                    letter,
                    style: TextStyle(
                      color: ink.withValues(alpha: .15),
                      fontFamily: 'Righteous',
                      height: .75,
                      fontSize: 342,
                    ),
                  ),
                ),
                const Positioned(
                  top: 18,
                  left: 19,
                  child: Icon(
                    Icons.motion_photos_on_outlined,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 20,
                  child: Text(
                    '$lastFour  ****  ****  ****',
                    style: const TextStyle(
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ColoredBox(
            color: ink,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Avatar(image, size: 54),
                  const SizedBox(width: 17),
                  Expanded(
                    child: Text(
                      name.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _CardEditor extends StatefulWidget {
  const _CardEditor({required this.scan});
  final bool scan;

  @override
  State<_CardEditor> createState() => _CardEditorState();
}

class _CardEditorState extends State<_CardEditor> {
  final form = GlobalKey<FormState>();
  final holder = TextEditingController();
  final number = TextEditingController();

  @override
  void dispose() {
    holder.dispose();
    number.dispose();
    super.dispose();
  }

  void _save() {
    final session = context.session;
    if (!widget.scan && !form.currentState!.validate()) return;
    final digits = number.text.replaceAll(RegExp(r'\D'), '');
    session.update(() {
      session.hasCard = true;
      session.cardName = widget.scan ? 'Maria Geidt' : holder.text.trim();
      session.cardLastFour = widget.scan
          ? '4242'
          : digits.substring(digits.length - 4);
    });
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pushNamedAndRemoveUntil(
      Board.cards.route,
      (route) => route.settings.name == Board.account.route,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scan = widget.scan;
    return PageFrame(
      header: const PageHeading('ADD', 'YOUR CARD'),
      footer: SizedBox(
        width: double.infinity,
        child: ActionButton('SAVE', _save),
      ),
      children: [
        Row(
          children: [
            for (final (label, scanTab) in [
              ('Add card', false),
              ('Scan card', true),
            ])
              Expanded(
                child: Column(
                  children: [
                    TextButton(
                      onPressed: scanTab == scan
                          ? null
                          : () => Navigator.of(context).pushReplacementNamed(
                              scanTab
                                  ? Board.scanCard.route
                                  : Board.addCard.route,
                            ),
                      style: TextButton.styleFrom(
                        foregroundColor: ink,
                        disabledForegroundColor: ink,
                      ),
                      child: Text(label),
                    ),
                    Divider(
                      height: 1,
                      color: scanTab == scan ? ink : Colors.transparent,
                    ),
                  ],
                ),
              ),
          ],
        ),
        gap32,
        if (scan)
          Semantics(
            label: 'Demo card scanner. Select save to use the sample card.',
            child: AspectRatio(
              aspectRatio: 327 / 385,
              child: CustomPaint(
                painter: const _ScanCorners(),
                child: const ColoredBox(color: Color(0xFFF0F1F3)),
              ),
            ),
          )
        else
          Form(
            key: form,
            child: Column(
              children: [
                Input(
                  'Name on card',
                  icon: Icons.person_outline,
                  controller: holder,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Enter a sample name'
                      : null,
                ),
                gap20,
                Input(
                  'Card number',
                  icon: Icons.credit_card_outlined,
                  keyboard: TextInputType.number,
                  controller: number,
                  validator: (value) =>
                      RegExp(r'^\d{12,19}$')
                          .hasMatch((value ?? '').replaceAll(' ', ''))
                      ? null
                      : 'Enter 12–19 sample digits',
                ),
                gap20,
                Input(
                  'Expiration date',
                  icon: Icons.calendar_today_outlined,
                  hint: 'MM/YY',
                  validator: (value) =>
                      RegExp(r'^(0[1-9]|1[0-2])/\d{2}$').hasMatch(value ?? '')
                      ? null
                      : 'Use MM/YY',
                ),
                gap20,
                const Input(
                  'Security code',
                  icon: Icons.shield_outlined,
                  keyboard: TextInputType.number,
                  obscure: true,
                  maxLength: 4,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ScanCorners extends CustomPainter {
  const _ScanCorners();

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = ink
      ..strokeWidth = 1.25
      ..style = PaintingStyle.stroke;
    for (final (x, y) in [
      (0.0, 0.0),
      (size.width, 0.0),
      (0.0, size.height),
      (size.width, size.height),
    ]) {
      final dx = x == 0 ? 1 : -1;
      final dy = y == 0 ? 1 : -1;
      canvas.drawPath(
        Path()
          ..moveTo(x, y + 31 * dy)
          ..lineTo(x, y + 8 * dy)
          ..quadraticBezierTo(x, y, x + 8 * dx, y)
          ..lineTo(x + 31 * dx, y),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(_ScanCorners oldDelegate) => false;
}

class _Settings extends StatelessWidget {
  const _Settings();

  @override
  Widget build(BuildContext context) {
    final session = context.session;
    return PageFrame(
      header: const PageHeading('SET', 'TINGS'),
      children: [
        gap16,
        _Setting(
          'Notifications',
          trailing: Switch(
            value: session.notifications,
            onChanged: (value) =>
                session.update(() => session.notifications = value),
          ),
        ),
        gap16,
        _Setting(
          'Face ID',
          trailing: Switch(
            value: session.faceId,
            onChanged: (value) => session.update(() => session.faceId = value),
          ),
        ),
        gap16,
        _Setting(
          'Privacy Policy',
          onTap: () => _show(
            context,
            'Privacy Policy',
            'This demo keeps your edits in memory during the current session. Passwords and full card numbers are never saved.',
          ),
        ),
        gap16,
        _Setting(
          'Term of use',
          onTap: () => _show(
            context,
            'Terms of use',
            'Course bookings, verification, and payment methods are simulated for this demo.',
          ),
        ),
      ],
    );
  }

  void _show(BuildContext context, String title, String copy) =>
      showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(title),
          content: Text(copy),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Close'),
            ),
          ],
        ),
      );
}

class _Setting extends StatelessWidget {
  const _Setting(this.label, {this.trailing, this.onTap});
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Panel(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 15),
    child: SizedBox(
      height: 56,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          trailing ?? const Icon(Icons.chevron_right, size: 20),
        ],
      ),
    ),
  );
}
