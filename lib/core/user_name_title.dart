import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'user_preferences.dart';

class UserNameTitle extends StatefulWidget {
  const UserNameTitle({super.key});

  @override
  State<UserNameTitle> createState() => _UserNameTitleState();
}

class _UserNameTitleState extends State<UserNameTitle> {
  @override
  void initState() {
    super.initState();
    UserPreferences(SharedPreferencesAsync()).readName();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: UserPreferences.currentName,
      builder: (context, name, _) => Text('Tareas de $name'),
    );
  }
}
