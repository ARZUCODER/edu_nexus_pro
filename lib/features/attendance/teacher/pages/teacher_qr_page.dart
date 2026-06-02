import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/teacher_qr_bloc.dart';
import '../../../../injection_container.dart';

class TeacherQrPage extends StatelessWidget {
  final String centerId;

  const TeacherQrPage({super.key, required this.centerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<TeacherQrBloc>()..add(StartQrGeneration(centerId)),
      child: Scaffold(
        appBar: AppBar(title: const Text("Davomatni Boshlash")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "O'quvchilar skanerlashi uchun QR kod:",
                style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: BlocBuilder<TeacherQrBloc, TeacherQrState>(
                  builder: (context, state) {
                    if (state.qrData == null) {
                      return const CircularProgressIndicator();
                    }
                    return QrImageView(
                      data: state.qrData!,
                      version: QrVersions.auto,
                      size: 250.0,
                      backgroundColor: Colors.white,
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Kod har 5 soniyada yangilanadi",
                style: TextStyle(color: AppColors.success),
              ),
            ],
          ),
        ),
      ),
    );
  }
}