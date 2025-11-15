import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidivu_app/theme/neon_mode.dart';
import '/theme/dark_mode.dart';

import 'light_mode.dart';

class ThemeCubit extends Cubit<ThemeData> {
  bool _isDarkMode;

  ThemeCubit()
      : _isDarkMode =
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark,
        super(WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark
            ? neonMode
            : lightMode);

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;

    if (isDarkMode) {
      emit(neonMode);
    }
    else {
      emit(lightMode);
    }
  }
}
