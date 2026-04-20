import 'package:flutter/material.dart';

class AppColors {
  static const primary    = Color(0xFF1A237E);
  static const accent     = Color(0xFF283593);
  static const bg         = Color(0xFFF0F2F8);
  static const cardBg     = Colors.white;
  static const adminColor = Color(0xFF4A148C); // deep purple for admin
  static const userColor  = Color(0xFF1A237E); // indigo for user
}

InputDecoration inputDeco(String label, IconData icon,
    {Widget? suffix, Color color = AppColors.primary}) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: color),
    suffixIcon: suffix,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );
}

Widget buildElevatedBtn(String label, VoidCallback? onTap,
    {bool loading = false, Color color = AppColors.primary}) {
  return SizedBox(
    width: double.infinity,
    height: 52,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onTap,
      child: loading
          ? const SizedBox(width: 22, height: 22,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    ),
  );
}
