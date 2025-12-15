import 'package:flutter/material.dart';

class SocialButtonsRow extends StatelessWidget {
  const SocialButtonsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Facebook
        _SocialButton(
          color: Colors.blue[800]!,
          icon: Icons.facebook,
          onPressed: () {

          },
        ),

        // Google
        _SocialButton(
          color: Colors.red,
          icon: Icons.g_mobiledata,
          onPressed: () {

          },
        ),

        // X
        _SocialButton(
          color: Colors.black,
          icon: Icons.close,
          onPressed: () {
            // Дія для X
          },
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final Color color;
  final IconData icon;
  final VoidCallback onPressed;

  const _SocialButton({
    required this.color,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 32),
        onPressed: onPressed,
      ),
    );
  }
}
