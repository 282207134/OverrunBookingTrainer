import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'session.dart';

const ink = Color(0xFF01040D);
const mist = Color(0xFFF4F5F6);
const muted = Color(0xFF75818F);
const coral = Color(0xFFE04949);
const mint = Color(0xFF41C4A9);
const lilac = Color(0xFFAB98F4);

const gap8 = SizedBox(height: 8);
const gap12 = SizedBox(height: 12);
const gap16 = SizedBox(height: 16);
const gap20 = SizedBox(height: 20);
const gap24 = SizedBox(height: 24);
const gap32 = SizedBox(height: 32);
const gutter = EdgeInsets.symmetric(horizontal: 24);
const corners = BorderRadius.all(Radius.circular(8));

class Img extends StatelessWidget {
  const Img(
    this.name, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });
  final String name;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/$name.webp',
    width: width,
    height: height,
    fit: fit,
  );
}

class Octagon extends StatelessWidget {
  const Octagon({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ClipPath(clipper: const _OctagonClip(), child: child);
}

class _OctagonClip extends CustomClipper<Path> {
  const _OctagonClip();

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    const inset = .29;
    return Path()
      ..moveTo(w * inset, 0)
      ..lineTo(w * (1 - inset), 0)
      ..lineTo(w, h * inset)
      ..lineTo(w, h * (1 - inset))
      ..lineTo(w * (1 - inset), h)
      ..lineTo(w * inset, h)
      ..lineTo(0, h * (1 - inset))
      ..lineTo(0, h * inset)
      ..close();
  }

  @override
  bool shouldReclip(_OctagonClip oldClipper) => false;
}

class Headline extends StatelessWidget {
  const Headline(
    this.outlined,
    this.solid, {
    super.key,
    this.stacked = false,
    this.size = 28,
    this.color = ink,
    this.align = TextAlign.start,
  });

  final String outlined;
  final String solid;
  final bool stacked;
  final double size;
  final Color color;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: 'Righteous',
      fontSize: size,
      height: 1.15,
    );
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(
            text: outlined,
            style: TextStyle(
              foreground: Paint()
                ..color = color
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1,
            ),
          ),
          if (solid.isNotEmpty)
            TextSpan(
              text: '${stacked ? '\n' : ' '}$solid',
              style: TextStyle(color: color),
            ),
        ],
      ),
      textAlign: align,
    );
  }
}

class TopLine extends StatelessWidget {
  const TopLine({
    super.key,
    this.onBack,
    this.title,
    this.actions = const [],
    this.light = false,
  });
  final VoidCallback? onBack;
  final String? title;
  final List<Widget> actions;
  final bool light;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 60,
    child: Row(
      children: [
        if (onBack != null)
          IconButton(
            tooltip: 'Back',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, size: 21),
            color: light ? Colors.white : ink,
          ),
        Expanded(
          child: title == null
              ? const SizedBox()
              : Center(
                  child: Text(
                    title!,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: light ? Colors.white : ink,
                    ),
                  ),
                ),
        ),
        ...actions,
      ],
    ),
  );
}

class PageHeading extends StatelessWidget {
  const PageHeading(
    this.first,
    this.second, {
    super.key,
    this.back = true,
    this.actions = const [],
    this.light = false,
    this.size = 28,
  });
  final String first;
  final String second;
  final bool back;
  final bool light;
  final double size;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (back || actions.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TopLine(
            onBack: back ? () => context.back() : null,
            actions: actions,
            light: light,
          ),
        )
      else
        const SizedBox(height: 44),
      Padding(
        padding: gutter,
        child: Headline(
          first,
          second,
          size: size,
          color: light ? Colors.white : ink,
        ),
      ),
      gap24,
    ],
  );
}

class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.tab,
    this.padding = gutter,
    this.background = Colors.white,
    this.underStatus = false,
  });
  final List<Widget> children;
  final Widget? header;
  final Widget? footer;
  final Board? tab;
  final EdgeInsets padding;
  final Color background;
  final bool underStatus;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: background == ink
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark,
    child: Scaffold(
      backgroundColor: background,
      extendBody: tab != null,
      body: SafeArea(
        top: !underStatus,
        bottom: tab == null,
        child: Column(
          children: [
            ?header,
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: padding.copyWith(
                  bottom: padding.bottom + (tab == null ? 16 : 106),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: footer!,
              ),
          ],
        ),
      ),
      bottomNavigationBar: tab == null ? null : BottomTabs(tab!),
    ),
  );
}

class BottomTabs extends StatelessWidget {
  const BottomTabs(this.selected, {super.key});
  final Board selected;
  static const tabs = [
    (Board.home, Icons.home_filled, 'Home'),
    (Board.explore, Icons.explore, 'Explore'),
    (Board.schedule, Icons.calendar_month_rounded, 'Schedule'),
    (Board.notifications, Icons.notifications, 'Notifications'),
    (Board.account, Icons.account_circle, 'Account'),
  ];

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(16, 0, 16, 4),
    child: ClipRRect(
      borderRadius: corners,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .94),
            border: Border.all(color: mist),
            borderRadius: corners,
          ),
          child: Row(
            children: [
              for (final (board, icon, label) in tabs)
                Expanded(
                  child: SizedBox(
                    height: 76,
                    child: Center(
                      child: Semantics(
                        selected: selected == board,
                        child: IconButton(
                          tooltip: label,
                          onPressed: () {
                            if (selected != board) context.start(board);
                          },
                          icon: selected == board
                              ? Octagon(
                                  child: ColoredBox(
                                    color: coral,
                                    child: SizedBox.square(
                                      dimension: 44,
                                      child: Icon(
                                        icon,
                                        color: Colors.white,
                                        size: 19,
                                      ),
                                    ),
                                  ),
                                )
                              : Icon(icon, color: ink, size: 19),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.label,
    this.onPressed, {
    super.key,
    this.outline = false,
    this.height = 60,
    this.color = ink,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool outline;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size.fromHeight(height)),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: corners),
      ),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    );
    return outline
        ? OutlinedButton(
            onPressed: onPressed,
            style: style.merge(
              OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color),
              ),
            ),
            child: Text(label, textAlign: TextAlign.center),
          )
        : FilledButton(
            onPressed: onPressed,
            style: style.merge(
              FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
              ),
            ),
            child: Text(label, textAlign: TextAlign.center),
          );
  }
}

class Input extends StatelessWidget {
  const Input(
    this.label, {
    super.key,
    this.icon,
    this.controller,
    this.initial,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.keyboard,
    this.suffix,
    this.hint,
    this.obscure = false,
    this.lines = 1,
    this.maxLength,
  });

  final String label;
  final IconData? icon;
  final TextEditingController? controller;
  final String? initial;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboard;
  final Widget? suffix;
  final String? hint;
  final bool obscure;
  final int lines;
  final int? maxLength;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label.isNotEmpty) ...[
        Text(label, style: const TextStyle(fontSize: 13, color: muted)),
        gap8,
      ],
      TextFormField(
        controller: controller,
        initialValue: initial,
        onChanged: onChanged,
        onFieldSubmitted: onSubmitted,
        validator: validator,
        keyboardType: keyboard,
        obscureText: obscure,
        maxLines: lines,
        maxLength: maxLength,
        style: const TextStyle(
          color: ink,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: muted),
          counterText: '',
          prefixIcon: icon == null ? null : Icon(icon, size: 20, color: ink),
          suffixIcon: suffix,
          border: const OutlineInputBorder(borderRadius: corners),
          enabledBorder: const OutlineInputBorder(
            borderRadius: corners,
            borderSide: BorderSide(color: ink),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: corners,
            borderSide: BorderSide(color: ink, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 15,
          ),
        ),
      ),
    ],
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(15),
    this.color = Colors.white,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    shape: const RoundedRectangleBorder(
      side: BorderSide(color: ink),
      borderRadius: corners,
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.text, {
    super.key,
    this.onTap,
    this.action = 'See all',
    this.bullet = false,
  });
  final String text;
  final VoidCallback? onTap;
  final String action;
  final bool bullet;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (bullet)
        const Padding(
          padding: EdgeInsets.only(right: 8),
          child: Icon(Icons.circle, size: 8),
        ),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      if (onTap != null)
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(foregroundColor: ink),
          child: Text(action),
        ),
    ],
  );
}

class Avatar extends StatelessWidget {
  const Avatar(this.image, {super.key, this.size = 40});
  final String image;
  final double size;

  @override
  Widget build(BuildContext context) => Octagon(
    child: Img(image, width: size, height: size),
  );
}

class ClassCard extends StatelessWidget {
  const ClassCard(this.index, {super.key});
  final int index;

  @override
  Widget build(BuildContext context) {
    final item = classes[index];
    return PhotoCard(
      image: item.image,
      title: item.title,
      lines: [
        (Icons.home_outlined, item.studio),
        (Icons.calendar_today_outlined, '6:00 am • Dec 11'),
      ],
      onTap: () {
        final session = context.session;
        session.update(() => session.selectedClass = index);
        context.open(Board.classDetails);
      },
    );
  }
}

class PhotoCard extends StatelessWidget {
  const PhotoCard({
    super.key,
    required this.image,
    required this.title,
    required this.lines,
    this.onTap,
  });
  final String image;
  final String title;
  final List<(IconData?, String)> lines;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Panel(
    onTap: onTap,
    child: Row(
      children: [
        ClipRRect(
          borderRadius: corners,
          child: Img(image, width: 68, height: 92),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              for (final (icon, value) in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 14),
                        const SizedBox(width: 5),
                      ],
                      Expanded(
                        child: Text(
                          value,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
