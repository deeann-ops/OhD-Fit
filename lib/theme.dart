import 'package:flutter/material.dart';

class AppColors {
	static const purple = Color(0xFF8B5CF6);
	static const purpleDeep = Color(0xFF6D3FE0);
	static const rust = Color(0xFFD9622B);
	static const teal = Color(0xFF2DD4BF);
	static const navy = Color(0xFF0B1026);
	static const navyCard = Color(0xFF151B3B);
}

final ThemeData darkTheme = ThemeData(
	useMaterial3: true,
	brightness: Brightness.dark,
	scaffoldBackgroundColor: AppColors.navy,
	colorScheme: const ColorScheme.dark(
		primary: AppColors.purple,
		secondary: AppColors.rust,
		tertiary: AppColors.teal,
		surface: AppColors.navyCard,
		onSurface: Color(0xFFF2F0FF),
	),
	appBarTheme: const AppBarTheme(
		backgroundColor: AppColors.navy,
		elevation: 0,
	),
);

final ThemeData lightTheme = ThemeData(
	useMaterial3: true,
	brightness: Brightness.light,
	scaffoldBackgroundColor: const Color(0xFFF6F4FF),
	colorScheme: const ColorScheme.light(
		primary: AppColors.purpleDeep,
		secondary: Color(0xFFB94A1F),
		tertiary: Color(0xFF14A394),
		surface: Colors.white,
		onSurface: Color(0xFF14183A),
	),
	appBarTheme: const AppBarTheme(
		backgroundColor: Color(0xFFF6F4FF),
		elevation: 0,
	),
);
