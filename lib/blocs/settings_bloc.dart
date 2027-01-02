import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class SettingsEvent {}

/// Load persisted preferences at startup.
class LoadSettings extends SettingsEvent {}

/// Change the text scale by a delta (clamped to 0.9–1.5).
class ChangeFontScale extends SettingsEvent {
  final double delta;
  ChangeFontScale(this.delta);
}

class ToggleHighContrast extends SettingsEvent {}

class SettingsState {
  final double fontScale;
  final bool highContrast;

  const SettingsState(this.fontScale, this.highContrast);
}

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  static const _kFontScale = 'fontScale';
  static const _kHighContrast = 'highContrast';

  SettingsBloc() : super(const SettingsState(1.0, false)) {
    on<LoadSettings>(_onLoad);
    on<ChangeFontScale>(_onFontScale);
    on<ToggleHighContrast>(_onToggleContrast);
  }

  Future<void> _onLoad(LoadSettings event, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    emit(SettingsState(
      prefs.getDouble(_kFontScale) ?? 1.0,
      prefs.getBool(_kHighContrast) ?? false,
    ));
  }

  Future<void> _onFontScale(
      ChangeFontScale event, Emitter<SettingsState> emit) async {
    final scale = (state.fontScale + event.delta).clamp(0.9, 1.5);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kFontScale, scale);
    emit(SettingsState(scale, state.highContrast));
  }

  Future<void> _onToggleContrast(
      ToggleHighContrast event, Emitter<SettingsState> emit) async {
    final value = !state.highContrast;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHighContrast, value);
    emit(SettingsState(state.fontScale, value));
  }
}
