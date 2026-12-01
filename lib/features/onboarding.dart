import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/session.dart';
import '../core/ui.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage(this.board, {super.key, required this.splashDelay});
  final Board board;
  final Duration? splashDelay;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final form = GlobalKey<FormState>();
  final password = TextEditingController();
  final code = List.generate(4, (_) => TextEditingController());
  final hidden = [true, true];
  String name = '';
  String email = '';
  String phone = '';
  Timer? splash;

  @override
  void initState() {
    super.initState();
    if (widget.board == Board.splash && widget.splashDelay != null) {
      splash = Timer(widget.splashDelay!, () {
        if (mounted) context.start(Board.introOne);
      });
    }
  }

  @override
  void dispose() {
    splash?.cancel();
    password.dispose();
    for (final field in code) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => switch (widget.board) {
    Board.splash => AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: coral,
        body: Center(
          child: InkWell(
            onTap: () {
              splash?.cancel();
              context.start(Board.introOne);
            },
            child: const Img('logo', width: 88, height: 88),
          ),
        ),
      ),
    ),
    Board.introOne || Board.introTwo || Board.introThree => _intro(context),
    Board.signIn ||
    Board.register ||
    Board.verifyPhone ||
    Board.otp => _auth(context),
    Board.topics => _topics(context),
    Board.identity || Board.goal => _choices(context),
    _ => throw StateError('Invalid onboarding board'),
  };

  Widget _intro(BuildContext context) {
    final step = widget.board.index - Board.introOne.index;
    final next = step == 2
        ? Board.signIn
        : Board.values[widget.board.index + 1];
    final colors = [coral, mint, lilac];
    return PageFrame(
      padding: EdgeInsets.zero,
      header: Padding(
        padding: gutter,
        child: Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => context.start(Board.signIn),
            style: TextButton.styleFrom(foregroundColor: muted),
            child: const Text('Skip'),
          ),
        ),
      ),
      children: [
        GestureDetector(
          onHorizontalDragEnd: (details) {
            if ((details.primaryVelocity ?? 0) < 0) {
              context.open(next);
            } else if (step > 0) {
              context.back(Board.introOne);
            }
          },
          onTap: () => context.open(next),
          child: Column(
            children: [
              gap24,
              AspectRatio(
                aspectRatio: 375 / 397,
                child: Img('intro${step + 1}', fit: BoxFit.contain),
              ),
              const SizedBox(height: 48),
              const Text(
                'LABEL',
                style: TextStyle(fontFamily: 'Righteous', fontSize: 38),
              ),
              gap12,
              const Padding(
                padding: gutter,
                child: Text(
                  'Shopper allows customers to choose a product or service of their choice from any supplier anywhere in the world.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 1.6),
                ),
              ),
            ],
          ),
        ),
        gap8,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var index = 0; index < 3; index++)
              IconButton(
                tooltip: 'Introduction ${index + 1}',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 24, minHeight: 36),
                padding: const EdgeInsets.all(3),
                onPressed: () {
                  if (index != step) {
                    context.open(Board.values[Board.introOne.index + index]);
                  }
                },
                icon: Container(
                  width: step == index ? 24 : 5,
                  height: 4,
                  decoration: BoxDecoration(
                    color: step == index ? colors[step] : mist,
                    borderRadius: corners,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _auth(BuildContext context) {
    final board = widget.board;
    final session = context.session;
    final (first, second, hint) = switch (board) {
      Board.signIn => ('LOG IN TO', 'OVERRUN', ''),
      Board.register => ('SIGN UP TO', 'OVERRUN', ''),
      Board.verifyPhone => (
        'VERIFY',
        'PHONE NUMBER',
        'To continue, enter your phone number',
      ),
      _ => ('VERIFY', 'OTP CODE', 'We’ve sent a code to your phone number'),
    };
    return PageFrame(
      header: Padding(
        padding: gutter,
        child: SizedBox(
          height: 62,
          child: Align(
            alignment: Alignment.centerRight,
            child: board == Board.signIn || board == Board.register
                ? TextButton(
                    onPressed: () => context.open(
                      board == Board.signIn ? Board.register : Board.signIn,
                    ),
                    style: TextButton.styleFrom(foregroundColor: ink),
                    child: Text(board == Board.signIn ? 'Sign Up' : 'Log In'),
                  )
                : const SizedBox(),
          ),
        ),
      ),
      children: [
        gap8,
        const Align(alignment: Alignment.centerLeft, child: _BrandMark()),
        gap12,
        Headline(first, second, stacked: true, size: 38),
        if (hint.isNotEmpty) ...[
          gap12,
          Text(hint, style: const TextStyle(color: muted)),
        ],
        const SizedBox(height: 40),
        Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (board == Board.register) ...[
                Input(
                  'Full name',
                  icon: Icons.person_outline,
                  initial: session.name,
                  onChanged: (value) => name = value,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Enter your full name'
                      : null,
                ),
                gap20,
                Input(
                  'Email',
                  icon: Icons.mail_outline,
                  initial: session.email,
                  onChanged: (value) => email = value,
                  keyboard: TextInputType.emailAddress,
                  validator: (value) =>
                      RegExp(r'^\S+@\S+\.\S+$').hasMatch(value ?? '')
                      ? null
                      : 'Enter a valid email',
                ),
                gap20,
              ],
              if (board == Board.signIn || board == Board.verifyPhone)
                Input(
                  'Phone number',
                  icon: Icons.phone_outlined,
                  keyboard: TextInputType.phone,
                  onChanged: (value) => phone = value,
                  validator: (value) =>
                      (value ?? '').replaceAll(RegExp(r'\D'), '').length >= 7
                      ? null
                      : 'Enter a valid phone number',
                ),
              if (board == Board.signIn) gap20,
              if (board == Board.signIn || board == Board.register)
                _password('Password', 0),
              if (board == Board.register) ...[
                gap20,
                _password('Confirm Password', 1),
              ],
              if (board == Board.signIn)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.open(Board.verifyPhone),
                    style: TextButton.styleFrom(foregroundColor: ink),
                    child: const Text('Forgot your password?'),
                  ),
                ),
              if (board == Board.otp)
                Row(
                  children: [
                    for (var i = 0; i < code.length; i++) ...[
                      if (i > 0) const SizedBox(width: 14),
                      Expanded(
                        child: Semantics(
                          label: 'Digit ${i + 1}',
                          child: TextField(
                            controller: code[i],
                            maxLength: 1,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            onChanged: (value) {
                              if (value.isNotEmpty && i < code.length - 1) {
                                FocusScope.of(context).nextFocus();
                              }
                            },
                            decoration: const InputDecoration(
                              counterText: '',
                              border: OutlineInputBorder(
                                borderSide: BorderSide(color: ink),
                                borderRadius: corners,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              const SizedBox(height: 38),
              ActionButton(
                switch (board) {
                  Board.signIn => 'LOG IN',
                  Board.otp => 'VERIFY',
                  _ => 'CONTINUE',
                },
                () {
                  if (!form.currentState!.validate()) return;
                  FocusManager.instance.primaryFocus?.unfocus();
                  switch (board) {
                    case Board.signIn:
                      session.update(() => session.phone = phone.trim());
                      context.start(Board.home);
                    case Board.register:
                      session.update(() {
                        if (name.isNotEmpty) session.name = name.trim();
                        if (email.isNotEmpty) session.email = email.trim();
                      });
                      context.open(Board.verifyPhone);
                    case Board.verifyPhone:
                      session.update(() => session.phone = phone.trim());
                      context.open(Board.otp);
                    case Board.otp:
                      if (code.map((field) => field.text).join() == '1170') {
                        context.open(Board.topics);
                      } else {
                        context.notice(
                          'Enter the demo verification code 1170.',
                        );
                      }
                    default:
                      break;
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _password(String title, int index) => Input(
    title,
    icon: Icons.lock_outline,
    controller: index == 0 ? password : null,
    obscure: hidden[index],
    validator: (value) {
      if ((value ?? '').length < 6) return 'Use at least 6 characters';
      if (index == 1 && value != password.text) return 'Passwords must match';
      return null;
    },
    suffix: IconButton(
      tooltip: hidden[index] ? 'Show password' : 'Hide password',
      onPressed: () => setState(() => hidden[index] = !hidden[index]),
      icon: Icon(
        hidden[index]
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined,
        size: 20,
      ),
    ),
  );

  Widget _topics(BuildContext context) {
    final session = context.session;
    Widget tile(String label, String name, double height) => GestureDetector(
      onTap: () => session.update(() {
        if (!session.topics.add(label)) session.topics.remove(label);
      }),
      child: Semantics(
        button: true,
        selected: session.topics.contains(label),
        child: ClipRRect(
          borderRadius: corners,
          child: Stack(
            children: [
              Img(name, width: double.infinity, height: height),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.center,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, ink.withValues(alpha: .60)],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                bottom: 13,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Righteous',
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              ),
              if (session.topics.contains(label))
                const Positioned(
                  right: 10,
                  top: 10,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: ink,
                    child: Icon(Icons.check, color: Colors.white, size: 13),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return PageFrame(
      footer: SizedBox(
        width: double.infinity,
        child: ActionButton(
          'NEXT',
          session.topics.isEmpty ? null : () => context.open(Board.identity),
        ),
      ),
      children: [
        const _StepTitle(1, 'CHOOSE YOUR', 'FAVOURITE TOPICS'),
        gap24,
        Row(
          children: [
            Expanded(flex: 17, child: tile('RUNNING', 'runTopic', 234)),
            const SizedBox(width: 12),
            Expanded(
              flex: 10,
              child: Column(
                children: [
                  tile('HIKE', 'hikeTopic', 111),
                  gap12,
                  tile('YOGA', 'yogaTopic', 111),
                ],
              ),
            ),
          ],
        ),
        gap12,
        Row(
          children: [
            Expanded(
              flex: 10,
              child: Column(
                children: [
                  tile('BEAUTY', 'beautyTopic', 111),
                  gap12,
                  tile('SUP', 'supTopic', 111),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(flex: 17, child: tile('SWIMMING', 'swimTopic', 234)),
          ],
        ),
      ],
    );
  }

  Widget _choices(BuildContext context) {
    final identity = widget.board == Board.identity;
    final session = context.session;
    final list = identity
        ? ['Male', 'Female']
        : ['Being active', 'Gain muscle', 'Gain weight', 'Lose weight'];
    final selection = identity ? session.identity : session.goal;
    return PageFrame(
      footer: SizedBox(
        width: double.infinity,
        child: ActionButton('NEXT', () {
          if (selection.isEmpty) {
            context.notice('Choose an option to continue.');
          } else if (identity) {
            context.open(Board.goal);
          } else {
            context.start(Board.home);
          }
        }),
      ),
      children: [
        _StepTitle(
          identity ? 2 : 3,
          identity ? 'WHICH' : 'HOW',
          identity ? 'ONE ARE YOU?' : 'WE CAN HELP YOU?',
        ),
        gap16,
        Text(
          identity
              ? 'To give you a customized experience.\nWe need to know your gender.'
              : 'Choose your target.',
          style: const TextStyle(color: muted, height: 1.6),
        ),
        const SizedBox(height: 52),
        for (final value in list) ...[
          ActionButton(
            value,
            () => session.update(() {
              if (identity) {
                session.identity = value;
              } else {
                session.goal = value;
              }
            }),
            outline: selection != value,
          ),
          gap16,
        ],
      ],
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle(this.step, this.first, this.second);
  final int step;
  final String first;
  final String second;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      gap32,
      Text(
        'STEP $step/3',
        style: const TextStyle(
          color: coral,
          letterSpacing: 1.7,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      gap12,
      Headline(first, second, stacked: true),
    ],
  );
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) => ColorFiltered(
    colorFilter: const ColorFilter.mode(coral, BlendMode.srcIn),
    child: const Img('logo', width: 37, height: 37),
  );
}
