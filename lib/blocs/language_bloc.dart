import 'package:flutter_bloc/flutter_bloc.dart';

import '../utils/enum_types.dart';

/// Language of the info bottom sheet. Scoped inside the sheet (BlocProvider
/// in the sheet builder), like the old LanguageProvider.
class LanguageBloc extends Bloc<LanguageEvent, LanguageState> {
  LanguageBloc() : super(const LanguageState(LanguageEnum.en)) {
    on<ChangeLanguage>((event, emit) =>
        emit(LanguageState(event.next)));
  }
}

class LanguageEvent {}

class ChangeLanguage extends LanguageEvent {
  final LanguageEnum next;
  ChangeLanguage(this.next);
}

class LanguageState {
  final LanguageEnum language;
  const LanguageState(this.language);
}
