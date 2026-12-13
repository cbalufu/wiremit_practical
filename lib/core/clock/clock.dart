import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The time now. Tests override it to pin the date.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
