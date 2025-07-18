import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran/data/models/mistake_model.dart';
import 'package:quran/presentation/blocs/mistake/mistake_bloc.dart';
import 'package:quran/presentation/blocs/mistake/mistake_state.dart';
import 'package:quran/data/models/session_error_model.dart';

class AddErrorBottomSheet extends StatefulWidget {
  const AddErrorBottomSheet({Key? key}) : super(key: key);

  @override
  State<AddErrorBottomSheet> createState() => _AddErrorBottomSheetState();
}

class _AddErrorBottomSheetState extends State<AddErrorBottomSheet> {
  final TextEditingController pageController = TextEditingController();
  Mistake? selectedMistake;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        right: 16,
        left: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              "إضافة خطأ",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              "الأخطاء (Mistakes)",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 150,
              child: BlocBuilder<MistakeBloc, MistakeState>(
                builder: (context, state) {
                  if (state is MistakeLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is MistakeLoaded) {
                    final mistakes = state.mistakes;
                    if (mistakes.isEmpty) {
                      return const Center(child: Text('لا يوجد أخطاء'));
                    }
                    return ListView.builder(
                      itemCount: mistakes.length,
                      itemBuilder: (context, index) {
                        final mistake = mistakes[index];
                        return RadioListTile<Mistake>(
                          title: Text(mistake.title),
                          value: mistake,
                          groupValue: selectedMistake,
                          onChanged: (value) =>
                              setState(() => selectedMistake = value),
                        );
                      },
                    );
                  } else if (state is MistakeError) {
                    return Center(child: Text(state.message));
                  }
                  return const SizedBox();
                },
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: pageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'رقم الصفحة',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (selectedMistake == null || pageController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("اختر الخطأ وأدخل رقم الصفحة"),
                      ),
                    );
                    return;
                  }
                  final int page = int.tryParse(pageController.text) ?? 0;
                  Navigator.pop(
                    context,
                    SessionErrorModel(
                      id: selectedMistake!.id,
                      campaignId: selectedMistake!.campaignId,
                      title: selectedMistake!.title,
                      reducedMarks: selectedMistake!.reducedMarks,
                      isRelated: selectedMistake!.isRelated,
                      pageNumber: page,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  "إضافة",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
