import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('en'),
  });
  final ThemeMode themeMode;
  final Locale locale;

  @override
  List<Object?> get props => [themeMode, locale];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(const SettingsState());

  void setThemeMode(ThemeMode mode) =>
      emit(SettingsState(themeMode: mode, locale: state.locale));

  void setLocale(Locale locale) =>
      emit(SettingsState(themeMode: state.themeMode, locale: locale));
}
