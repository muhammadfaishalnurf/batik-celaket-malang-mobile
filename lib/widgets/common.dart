import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:batik_celaket/core/theme.dart';
import 'package:batik_celaket/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:batik_celaket/features/shell/viewmodels/shell_viewmodel.dart';
import 'store_logo.dart';
import 'package:batik_celaket/features/chatbot/views/chatbot_screen.dart';
import 'package:batik_celaket/features/auth/views/login_screen.dart';
import 'package:batik_celaket/features/auth/views/profile_screen.dart';

void showSoon(BuildContext context,
    [String message = 'Fitur ini segera hadir.']) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    content: Text(message, style: sans(13, color: Colors.white)),
    backgroundColor: BC.brown,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    duration: const Duration(seconds: 2),
  ));
}

/// Bilah atas: logo + nama toko + tombol profil.
class BcTopBar extends StatelessWidget {
  final bool showProfile;
  final Widget? trailing;
  const BcTopBar({super.key, this.showProfile = true, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: BC.cream,
        border: Border(bottom: BorderSide(color: Color(0xFFF1E8D3))),
      ),
      child: Row(
        children: [
          const StoreLogo(
              size: 32,
              color: BC.goldLight,
              background: BC.brown,
              circle: true),
          const SizedBox(width: 10),
          Text('Batik Celaket', style: serif(18, w: FontWeight.w700)),
          const Spacer(),
          if (trailing != null)
            trailing!
          else if (showProfile)
            CircleIconButton(
              icon: Icons.person_outline,
              onTap: () {
                final auth = context.read<AuthViewModel>();
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => auth.isLoggedIn
                      ? const ProfileScreen()
                      : const LoginScreen(),
                ));
              },
            ),
        ],
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const CircleIconButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BC.chip,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
            width: 40, height: 40, child: Icon(icon, size: 22, color: BC.ink)),
      ),
    );
  }
}

class MenuIconButton extends StatelessWidget {
  final VoidCallback onTap;
  const MenuIconButton({super.key, required this.onTap});
  @override
  Widget build(BuildContext context) =>
      CircleIconButton(icon: Icons.menu, onTap: onTap);
}

/// Pita judul halaman (krem) dengan tombol kembali opsional.
class PageTitleBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final String? subtitle;
  const PageTitleBar(
      {super.key, required this.title, this.onBack, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(onBack != null ? 8 : 20, 16, 20, 16),
      decoration: const BoxDecoration(
        color: BC.band,
        border: Border(bottom: BorderSide(color: Color(0xFFEFE4CC))),
      ),
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back, color: BC.ink)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: serif(18, w: FontWeight.w600)),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitle!, style: sans(11.5, color: BC.muted)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BcBottomNav extends StatelessWidget {
  /// null = tidak ada tab yang aktif (mis. di halaman Profil)
  final int? current;
  const BcBottomNav({super.key, required this.current});

  static const _items = <(IconData, String)>[
    (Icons.home_outlined, 'Beranda'),
    (Icons.shopping_bag_outlined, 'Produk'),
    (Icons.shopping_cart_outlined, 'Keranjang'),
    (Icons.receipt_long_outlined, 'Pesanan'),
    (Icons.help_outline, 'Tentang Kami'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: BC.cream,
        boxShadow: [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 10, offset: Offset(0, -2))
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () {
                      context.read<ShellViewModel>().goTo(i);
                      Navigator.of(context).popUntil((r) => r.isFirst);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_items[i].$1,
                            size: 24, color: current == i ? BC.gold : BC.ink),
                        const SizedBox(height: 3),
                        Text(
                          _items[i].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: sans(10.5,
                              w: current == i
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: current == i ? BC.gold : BC.ink),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final double size;
  const SectionHeader(
      {super.key,
      required this.title,
      this.action,
      this.onAction,
      this.size = 20});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: Text(title, style: serif(size, w: FontWeight.w700))),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(action!,
                  style: sans(12.5, w: FontWeight.w700, color: BC.gold)),
            ),
          ),
      ],
    );
  }
}

class BcCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double radius;
  const BcCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color = Colors.white,
    this.borderColor = BC.border,
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}

class TagChip extends StatelessWidget {
  final String text;
  const TagChip(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
          color: const Color(0xD94A2F1C),
          borderRadius: BorderRadius.circular(8)),
      child: Text(text,
          style: sans(9.5,
              w: FontWeight.w700,
              color: const Color(0xFFF6EBD0),
              spacing: 0.6)),
    );
  }
}

enum BcButtonStyle { dark, gold, goldSoft, light, white, dangerOutline }

class BcButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final BcButtonStyle style;
  final double height;
  final double radius;
  final IconData? trailingIcon;
  final IconData? leadingIcon;
  final bool loading;
  final bool expand;
  final double fontSize;

  const BcButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = BcButtonStyle.dark,
    this.height = 48,
    this.radius = 10,
    this.trailingIcon,
    this.leadingIcon,
    this.loading = false,
    this.expand = true,
    this.fontSize = 13.5,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color? border;
    switch (style) {
      case BcButtonStyle.dark:
        bg = BC.brownDeep;
        fg = const Color(0xFFF6EBD0);
        break;
      case BcButtonStyle.gold:
        bg = BC.gold;
        fg = BC.ink;
        break;
      case BcButtonStyle.goldSoft:
        bg = BC.goldSoft;
        fg = BC.ink;
        break;
      case BcButtonStyle.light:
        bg = BC.chip;
        fg = BC.ink;
        break;
      case BcButtonStyle.white:
        bg = const Color(0xFFFBF8F3);
        fg = BC.ink;
        break;
      case BcButtonStyle.dangerOutline:
        bg = Colors.transparent;
        fg = BC.danger;
        border = BC.danger;
        break;
    }
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: enabled || loading ? 1 : 0.55,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: enabled ? onPressed : null,
          child: Container(
            height: height,
            width: expand ? double.infinity : null,
            padding: expand ? null : const EdgeInsets.symmetric(horizontal: 18),
            decoration: border == null
                ? null
                : BoxDecoration(
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(color: border)),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (loading)
                  SizedBox(
                      width: 18,
                      height: 18,
                      child:
                          CircularProgressIndicator(strokeWidth: 2, color: fg))
                else ...[
                  if (leadingIcon != null) ...[
                    Icon(leadingIcon, size: 18, color: fg),
                    const SizedBox(width: 8)
                  ],
                  Text(label,
                      style: sans(fontSize,
                          w: FontWeight.w700,
                          color: fg,
                          spacing: style == BcButtonStyle.dark ? 0.8 : 0)),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: 8),
                    Icon(trailingIcon, size: 18, color: fg)
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BcSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const BcSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 46,
        height: 26,
        padding: const EdgeInsets.all(3),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: value ? BC.gold : const Color(0xFFE8DECB),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Container(
          width: 20,
          height: 20,
          decoration:
              const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

/// Tombol chatbot di pojok kanan bawah.
class ChatbotFab extends StatelessWidget {
  const ChatbotFab({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const ChatbotScreen())),
      child: SizedBox(
        width: 64,
        height: 64,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: BC.gold,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 10,
                      offset: Offset(0, 4))
                ],
              ),
              child: const Icon(Icons.chat_bubble_outline,
                  size: 27, color: BC.brown),
            ),
            const Positioned(
                top: -4,
                right: -2,
                child: Icon(Icons.auto_awesome, size: 20, color: BC.brown)),
          ],
        ),
      ),
    );
  }
}

/// Kolom input bergaya desain (latar krem, ikon di kiri).
class BcField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final String? errorText;
  final TextInputAction? action;
  final ValueChanged<String>? onSubmitted;

  const BcField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.suffix,
    this.errorText,
    this.action,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: c),
        );
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      textInputAction: action,
      onSubmitted: onSubmitted,
      style: sans(14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: sans(14, color: const Color(0xFFA39080)),
        errorText: errorText,
        errorStyle: sans(11.5, color: BC.danger),
        filled: true,
        fillColor: BC.field,
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFFC09A50)),
        suffixIcon: suffix,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        enabledBorder: border(const Color(0xFFDCCDAE)),
        focusedBorder: border(BC.gold),
        errorBorder: border(BC.danger),
        focusedErrorBorder: border(BC.danger),
      ),
    );
  }
}
