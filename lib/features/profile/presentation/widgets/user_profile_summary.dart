import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'package:my_madec/core/l10n/price_format.dart';
import 'package:my_madec/features/auth/domain/entities/auth_user_entity.dart';

class UserProfileSummary extends StatelessWidget {
  const UserProfileSummary({
    super.key,
    required this.user,
    this.compact = false,
  });

  final AuthUserEntity? user;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final name = user?.fullName ?? context.s.get('profile_default_user');
    final matricule = user?.matricule;
    final email = user?.email;
    final subtitle = (matricule != null && matricule.isNotEmpty)
        ? matricule
        : (email != null && email.isNotEmpty ? email : '');
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    if (compact) {
      return Row(
        children: [
          _Avatar(initial: initial, radius: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Inter',
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                      fontFamily: 'Inter',
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Avatar(initial: initial, radius: 32),
        const SizedBox(height: 12),
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: 'Inter',
          ),
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 14,
              fontFamily: 'Inter',
            ),
          ),
        ],
        if (user != null) ...[
          const SizedBox(height: 12),
          ..._detailRows(context, user!),
        ],
      ],
    );
  }

  List<Widget> _detailRows(BuildContext context, AuthUserEntity user) {
    final rows = <Widget>[];

    void addRow(String label, String? value) {
      if (value == null || value.isEmpty) return;
      rows.add(_DetailRow(label: label, value: value));
    }

    addRow(context.s.get('profile_matricule'), user.matricule);
    addRow(context.s.get('profile_company'), user.societe);
    addRow(context.s.get('profile_agency'), user.agence);
    addRow(context.s.get('profile_phone'), user.phone);
    if (user.plafondMensuel != null) {
      addRow(
        context.s.get('plafond_monthly'),
        PriceFormat.dh(user.plafondMensuel!, decimals: 0),
      );
    }

    return rows;
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial, required this.radius});

  final String initial;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white.withValues(alpha: 0.2),
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.75,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 12,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
