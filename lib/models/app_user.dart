import 'package:flutter/material.dart';

class AppUser {
  final String name;
  final String email;
  final String initials;
  final Color color;

  const AppUser({
    required this.name,
    required this.email,
    required this.initials,
    required this.color,
  });
}

const List<AppUser> fakeAccounts = [
  AppUser(
    name: 'Marcus Reid',
    email: 'm.reid@gmail.com',
    initials: 'MR',
    color: Color(0xFF4285F4),
  ),
  AppUser(
    name: 'Priya Nair',
    email: 'priya.nair@gmail.com',
    initials: 'PN',
    color: Color(0xFF34A853),
  ),
  AppUser(
    name: 'Admin Manager',
    email: 'admin@powerhouse.app',
    initials: 'AM',
    color: Color(0xFFEA4335),
  ),
];
