import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/center_model.dart';

// Events
abstract class ThemeEvent extends Equatable {
  const ThemeEvent();
  @override
  List<Object> get props => [];
}

class UpdateThemeEvent extends ThemeEvent {
  final CenterModel center;
  const UpdateThemeEvent(this.center);
  @override
  List<Object> get props => [center];
}

class ResetThemeEvent extends ThemeEvent {}

// States
class ThemeState extends Equatable {
  final Color primaryColor;
  final String? logoUrl;
  final String centerName;

  const ThemeState({
    required this.primaryColor,
    this.logoUrl,
    required this.centerName,
  });

  factory ThemeState.initial() {
    return const ThemeState(
      primaryColor: AppColors.defaultPrimary,
      centerName: 'EduNexus',
    );
  }

  ThemeState copyWith({
    Color? primaryColor,
    String? logoUrl,
    String? centerName,
  }) {
    return ThemeState(
      primaryColor: primaryColor ?? this.primaryColor,
      logoUrl: logoUrl ?? this.logoUrl,
      centerName: centerName ?? this.centerName,
    );
  }

  @override
  List<Object?> get props => [primaryColor, logoUrl, centerName];
}

// BLoC
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(ThemeState.initial()) {
    on<UpdateThemeEvent>((event, emit) {
      final color = _hexToColor(event.center.primaryColorHex);
      emit(state.copyWith(
        primaryColor: color,
        logoUrl: event.center.logoUrl,
        centerName: event.center.name,
      ));
    });

    on<ResetThemeEvent>((event, emit) {
      emit(ThemeState.initial());
    });
  }

  Color _hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) {
      hex = 'FF$hex';
    }
    return Color(int.parse(hex, radix: 16));
  }
}