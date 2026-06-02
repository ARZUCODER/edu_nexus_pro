import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/question_model.dart';
import '../bloc/quiz_generator_bloc.dart';
import '../../../../injection_container.dart';

class QuizGeneratorPage extends StatefulWidget {
  final String centerId;
  final String teacherId;

  const QuizGeneratorPage({
    super.key,
    required this.centerId,
    required this.teacherId,
  });

  @override
  State<QuizGeneratorPage> createState() => _QuizGeneratorPageState();
}

class _QuizGeneratorPageState extends State<QuizGeneratorPage> {
  final TextEditingController _topicController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  List<QuestionModel> _generatedQuestions = [];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<QuizGeneratorBloc>(),
      child: Scaffold(
        appBar: AppBar(title: const Text("AI Test Generator")),
        body: BlocConsumer<QuizGeneratorBloc, QuizGeneratorState>(
          listener: (context, state) {
            if (state is QuizGeneratorFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message), backgroundColor: AppColors.error),
              );
            } else if (state is QuizGeneratedSuccess) {
              _generatedQuestions = state.questions;
            } else if (state is QuizPublishedSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Test muvaffaqiyatli saqlandi!"), backgroundColor: AppColors.success),
              );
              Navigator.pop(context);
            }
          },
          builder: (context, state) {
            if (state is QuizGeneratorLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            // 1-QADAM: Matn kiritish
            if (_generatedQuestions.isEmpty) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      "Mavzu matnini kiriting, AI sizga test tuzib beradi.",
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _topicController,
                      decoration: const InputDecoration(
                        labelText: "Mavzu nomi (Masalan: Ingliz tili Present Simple)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _contentController,
                      maxLines: 10,
                      decoration: const InputDecoration(
                        labelText: "Matnni shu yerga tashlang...",
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (_contentController.text.isNotEmpty && _topicController.text.isNotEmpty) {
                          context.read<QuizGeneratorBloc>().add(
                            GenerateQuizFromText(_contentController.text),
                          );
                        }
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text("Testni Generatsiya Qilish"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ],
                ),
              );
            }

            // 2-QADAM: Natijani ko'rish va saqlash
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Savollar: ${_generatedQuestions.length} ta", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ElevatedButton(
                        onPressed: () {
                          context.read<QuizGeneratorBloc>().add(
                            SaveAndPublishQuiz(
                              topic: _topicController.text,
                              centerId: widget.centerId,
                              teacherId: widget.teacherId,
                              questions: _generatedQuestions,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                        child: const Text("Tasdiqlash va Yuborish"),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    itemCount: _generatedQuestions.length,
                    separatorBuilder: (c, i) => const Divider(),
                    itemBuilder: (context, index) {
                      final q = _generatedQuestions[index];
                      return ExpansionTile(
                        title: Text("${index + 1}. ${q.questionText}"),
                        children: [
                          ...q.options.asMap().entries.map((entry) {
                            final isCorrect = entry.key == q.correctOptionIndex;
                            return ListTile(
                              leading: Icon(
                                isCorrect ? Icons.check_circle : Icons.circle_outlined,
                                color: isCorrect ? AppColors.success : Colors.grey,
                              ),
                              title: Text(entry.value),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}