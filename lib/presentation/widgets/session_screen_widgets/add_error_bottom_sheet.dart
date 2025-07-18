import 'package:flutter/material.dart';
import 'package:quran/data/models/session_error_model.dart';
import 'package:quran/data/repositories/session_repository.dart';
import 'package:quran/core/network/api_service.dart';
import 'package:quran/core/network/dio_helper.dart';

class AddErrorBottomSheet extends StatefulWidget {
  const AddErrorBottomSheet({Key? key}) : super(key: key);

  @override
  State<AddErrorBottomSheet> createState() => _AddErrorBottomSheetState();
}

class _AddErrorBottomSheetState extends State<AddErrorBottomSheet> {
  final TextEditingController pageController = TextEditingController();
  List<SessionErrorModel> errors = [];
  SessionErrorModel? selectedError;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchErrors();
  }

  Future<void> _fetchErrors() async {
    setState(() => isLoading = true);
    try {
      final repo = SessionRepository(ApiService(DioHelper.createDio()));
      final fetched = await repo.fetchErrors();
      setState(() {
        errors = fetched;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('فشل تحميل الأخطاء')));
    }
  }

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
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : errors.isEmpty
                  ? const Center(child: Text('لا يوجد أخطاء'))
                  : ListView.builder(
                      itemCount: errors.length,
                      itemBuilder: (context, index) {
                        final error = errors[index];
                        return RadioListTile<SessionErrorModel>(
                          title: Row(
                            children: [
                              Expanded(child: Text(error.title)),
                              Text(
                                '(-${error.reducedMarks})',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                              if (error.isRelated)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: Icon(
                                    Icons.link,
                                    size: 16,
                                    color: Colors.teal,
                                  ),
                                ),
                            ],
                          ),
                          value: error,
                          groupValue: selectedError,
                          onChanged: (value) =>
                              setState(() => selectedError = value),
                        );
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
                  if (selectedError == null || pageController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("اختر الخطأ وأدخل رقم الصفحة"),
                      ),
                    );
                    return;
                  }
                  final int page = int.tryParse(pageController.text) ?? 0;
                  final errorWithPage = SessionErrorModel(
                    id: selectedError!.id,
                    campaignId: selectedError!.campaignId,
                    title: selectedError!.title,
                    reducedMarks: selectedError!.reducedMarks,
                    isRelated: selectedError!.isRelated,
                    pageNumber: page,
                  );
                  Navigator.pop(context, errorWithPage);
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
