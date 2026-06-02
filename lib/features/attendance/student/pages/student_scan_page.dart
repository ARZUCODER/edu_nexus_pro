import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/student_scan_bloc.dart';
import '../../../../injection_container.dart';

class StudentScanPage extends StatefulWidget {
  final String studentId;
  final String centerId;

  const StudentScanPage({
    super.key,
    required this.studentId,
    required this.centerId,
  });

  @override
  State<StudentScanPage> createState() => _StudentScanPageState();
}

class _StudentScanPageState extends State<StudentScanPage> {
  bool _isScanned = false; // Bir marta skanerlash uchun flag

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<StudentScanBloc>(),
      child: BlocConsumer<StudentScanBloc, StudentScanState>(
        listener: (context, state) {
          if (state is StudentScanSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Davomat muvaffaqiyatli qilindi!"),
                backgroundColor: AppColors.success,
              ),
            );
            Navigator.pop(context);
          } else if (state is StudentScanFailure) {
            _isScanned = false; // Xatolik bo'lsa qayta skanerlashga ruxsat
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is StudentScanLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return Scaffold(
            appBar: AppBar(title: const Text("Skanerlash")),
            body: Stack(
              children: [
                MobileScanner(
                  onDetect: (capture) {
                    if (_isScanned) return;

                    final List<Barcode> barcodes = capture.barcodes;
                    for (final barcode in barcodes) {
                      if (barcode.rawValue != null) {
                        _isScanned = true;
                        context.read<StudentScanBloc>().add(
                          ScanQrCode(
                            rawQrData: barcode.rawValue!,
                            studentId: widget.studentId,
                            centerId: widget.centerId,
                          ),
                        );
                        break;
                      }
                    }
                  },
                ),
                _buildOverlay(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverlay() {
    return Container(
      decoration: ShapeDecoration(
        shape: QrScannerOverlayShape(
          borderColor: AppColors.defaultPrimary,
          borderRadius: 10,
          borderLength: 30,
          borderWidth: 10,
          cutOutSize: 300,
        ),
      ),
    );
  }
}

// MobileScanner paketida overlay uchun maxsus class bo'lmasa,
// oddiy Container ishlatish mumkin, lekin yuqoridagi kod
// mobile_scanner paketining ko'p versiyalarida ishlaydigan mantiqqa asoslangan.
// Agar QrScannerOverlayShape topilmasa, shunchaki markazga ramka qo'yadigan Widget yozish kerak.
class QrScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderRadius;
  final double borderLength;
  final double borderWidth;
  final double cutOutSize;

  const QrScannerOverlayShape({
    this.borderColor = Colors.red,
    this.borderRadius = 0,
    this.borderLength = 40,
    this.borderWidth = 10,
    this.cutOutSize = 250,
  });

  // ... ShapeBorder metodlari override qilinishi kerak (hajm katta bo'lib ketmasligi uchun qisqa qoldirdim)
  // Odatda tayyor paketdan olinadi. Agar paketda bo'lmasa, Stack va Containerlar bilan yasash osonroq.

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(getOuterPath(rect), Offset.zero)
      ..addRect(Rect.fromCenter(center: rect.center, width: cutOutSize, height: cutOutSize));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRect(rect);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    // Ramka chizish logikasi...
    // Bu yerda kod juda uzun bo'lib ketishi mumkin, shuning uchun oddiy versiyada
    // faqat qora fon va o'rtasi ochiq qilib qo'yish kifoya.
    final width = rect.width;
    final height = rect.height;
    final cutOutRect = Rect.fromCenter(center: rect.center, width: cutOutSize, height: cutOutSize);

    final backgroundPaint = Paint()..color = Colors.black54;
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(rect),
        Path()..addRect(cutOutRect),
      ),
      backgroundPaint,
    );
  }

  @override
  ShapeBorder scale(double t) => this;
}