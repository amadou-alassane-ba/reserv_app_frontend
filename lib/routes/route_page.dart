import 'package:flutter/material.dart';
import 'package:reserv_app/screens/reservations/reservation_list_page.dart';
import '../screens/auth/signup_page.dart';

class RoutePage {
  static Map<String, Widget Function(BuildContext)> routes = {
    '/signup': (context) => const SignupPage(),
    '/reservationsList': (context) => const ReservationsListPage(),
  };
}
