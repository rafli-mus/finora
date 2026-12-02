import 'package:material_ui/material_ui.dart';

import '../core/constants/app_colors.dart';
import '../models/user_profile.dart';

/// Avatar profil berupa inisial nama dengan warna pilihan pengguna.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, this.size = 44});

  final UserProfile? user;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color =
        user == null ? AppColors.primary : Color(user!.avatarColor);
    return Semantics(
      label: 'Avatar ${user?.name ?? 'pengguna'}',
      image: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, Color.lerp(color, Colors.black, 0.25)!],
          ),
          border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.8),
            width: size > 60 ? 3 : 2,
          ),
        ),
        child: ExcludeSemantics(
          child: Text(
            user?.initials ?? '?',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: size * 0.36,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
