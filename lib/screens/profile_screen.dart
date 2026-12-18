import 'package:flutter/material.dart';

import '../services/auth/auth_repository.dart';
import '../theme/app_theme.dart';

/// حسابي — بيانات الحساب وخروج.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.account, required this.onSignOut});

  final Account account;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('حسابي', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
        foregroundColor: AppColors.ink,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [BoxShadow(color: Color(0x0F12211B), blurRadius: 10, offset: Offset(0, 2))],
            ),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                        colors: [AppColors.g600, AppColors.g900],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
                  ),
                  alignment: Alignment.center,
                  child: Text(account.name.isEmpty ? 'م' : account.name.characters.first,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(account.name,
                          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                      Text(account.email,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                              fontSize: 11.5, color: AppColors.muted, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _row(Icons.phone_outlined, 'واتساب', account.phone),
          _row(Icons.work_outline, 'الوظيفة', account.job.isEmpty ? '—' : account.job),
          _row(Icons.place_outlined, 'العنوان', account.address.isEmpty ? '—' : account.address),
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () async {
                await onSignOut();
                if (context.mounted) Navigator.of(context).pop();
              },
              icon: const Icon(Icons.logout, size: 18, color: AppColors.red),
              label: const Text('خروج',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.red)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.redLight, width: 1.6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'الحساب على السيرفر (Supabase) — نفس الحساب بيفتح على الموبايل والويب.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10.5, color: Color(0xFF9AA79F), fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          const Text(
            'الإصدار 0.4.0',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10.5, color: Color(0xFF9AA79F), fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1EBDE)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.g600),
          const SizedBox(width: 10),
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w700)),
          const Spacer(),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.left,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
