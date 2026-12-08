import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'user_preferences.dart';

class UserNameTitle extends StatelessWidget {
  const UserNameTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final preferences = UserPreferences(SharedPreferencesAsync());
    return FutureBuilder<String>(
      future: preferences.readName(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Text('Tareas');
        return Text('Tareas de ${snapshot.data}');
      },
    );
  }
}
