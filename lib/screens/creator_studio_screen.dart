import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/database/db_helper.dart';
import '../core/theme/app_theme.dart';

class CreatorStudioScreen extends StatefulWidget {
  @override
  _CreatorStudioScreenState createState() => _CreatorStudioScreenState();
}

class _CreatorStudioScreenState extends State<CreatorStudioScreen> {
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  
  final _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = List.generate(4, (_) => TextEditingController());
  
  int _correctOptionIndex = 0;
  final List<Map<String, dynamic>> _temporaryQuestions = [];

  bool _isQuestionFormFilled() {
    return _questionController.text.isNotEmpty || 
           _optionControllers.any((c) => c.text.isNotEmpty);
  }

  bool _addQuestionToList() {
    if (_questionController.text.isEmpty || 
        _optionControllers.any((c) => c.text.isEmpty)) {
      return false;
    }

    List<Map<String, dynamic>> optionsData = [];
    for (int i = 0; i < 4; i++) {
      optionsData.add({
        "text": _optionControllers[i].text,
        "is_correct": i == _correctOptionIndex ? 1 : 0,
      });
    }

    setState(() {
      _temporaryQuestions.add({
        "question_text": _questionController.text,
        "options": optionsData,
      });
    });

    _questionController.clear();
    for (var controller in _optionControllers) {
      controller.clear();
    }
    _correctOptionIndex = 0;
    
    // Sembunyikan keyboard setelah berhasil tambah soal
    FocusScope.of(context).unfocus();
    return true;
  }

  void _saveAllToDatabase() async {
    if (_titleController.text.isEmpty || _categoryController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Judul Kuis dan Kategori tidak boleh kosong!')),
      );
      return;
    }

    if (_isQuestionFormFilled()) {
      bool success = _addQuestionToList();
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ Pertanyaan terakhirmu belum lengkap (Isi soal & 4 opsi)!')),
        );
        return;
      }
    }

    if (_temporaryQuestions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Tambahkan minimal 1 pertanyaan terlebih dahulu!')),
      );
      return;
    }

    try {
      int quizId = await DbHelper.instance.createCustomQuiz(
        _titleController.text, 
        _categoryController.text
      );
      
      for (var q in _temporaryQuestions) {
        List<Map<String, dynamic>> secureOptions = 
            List<Map<String, dynamic>>.from(q["options"]);
            
        await DbHelper.instance.addQuestion(
          quizId, 
          q["question_text"].toString(), 
          secureOptions
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 Kuis Kustom Berhasil Disimpan & Siap Dimainkan!'),
          backgroundColor: QuizTheme.neonGreen,
        ),
      );
      
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Gagal menyimpan ke database: $e')),
      );
    }
  }

  // --- WIDGET HELPER UNTUK UI YANG LEBIH BERSIH --- //
  
  InputDecoration _buildInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white30, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.white54, size: 20),
      filled: true,
      fillColor: Colors.black.withOpacity(0.2),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: QuizTheme.accentNeon, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QuizTheme.primaryDark,
      appBar: AppBar(
        // PENAMBAHAN TOMBOL BACK CUSTOM DI SINI
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 22),
          tooltip: 'Kembali',
          onPressed: () {
            Navigator.pop(context); // Kembali ke halaman utama
          },
        ),
        title: Text('Creator Studio', style: GoogleFonts.fredoka(fontWeight: FontWeight.w600, color: Colors.white)),
        backgroundColor: Colors.transparent, // Mengembalikan ke transparan agar menyatu dengan background scaffold
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- BAGIAN 1: INFO KUIS ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: QuizTheme.cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.amber, size: 22),
                      const SizedBox(width: 8),
                      Text('Info Utama Kuis', style: GoogleFonts.fredoka(color: Colors.amber, fontSize: 18)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _titleController,
                    style: const TextStyle(color: Colors.white),
                    textInputAction: TextInputAction.next,
                    decoration: _buildInputDecoration('Judul Kuis (Contoh: Sejarah Anime)', Icons.title_rounded),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _categoryController,
                    style: const TextStyle(color: Colors.white),
                    textInputAction: TextInputAction.next,
                    decoration: _buildInputDecoration('Kategori (Contoh: Hiburan)', Icons.category_rounded),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // --- BAGIAN 2: BUAT PERTANYAAN ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: QuizTheme.cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: QuizTheme.accentNeon.withOpacity(0.3), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.edit_note_rounded, color: Colors.cyanAccent, size: 24),
                          const SizedBox(width: 8),
                          Text('Buat Pertanyaan', style: GoogleFonts.fredoka(color: Colors.cyanAccent, fontSize: 18)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: QuizTheme.accentNeon.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${_temporaryQuestions.length} Soal', 
                          style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Kolom Pertanyaan
                  TextField(
                    controller: _questionController,
                    style: const TextStyle(color: Colors.white),
                    maxLines: 3,
                    minLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Ketik isi pertanyaan "Tahu gak...?" di sini',
                      hintStyle: const TextStyle(color: Colors.white30, fontSize: 14),
                      filled: true,
                      fillColor: Colors.black.withOpacity(0.2),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: QuizTheme.accentNeon)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  Text('Isi Opsi & Pilih Satu Jawaban Benar:', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),

                  // List Opsi Jawaban
                  Column(
                    children: List.generate(4, (index) {
                      bool isSelected = _correctOptionIndex == index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? QuizTheme.neonGreen.withOpacity(0.1) : Colors.black.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? QuizTheme.neonGreen : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Radio<int>(
                              value: index,
                              groupValue: _correctOptionIndex,
                              activeColor: QuizTheme.neonGreen,
                              onChanged: (val) {
                                setState(() => _correctOptionIndex = val!);
                              },
                            ),
                            Expanded(
                              child: TextField(
                                controller: _optionControllers[index],
                                style: TextStyle(color: isSelected ? QuizTheme.neonGreen : Colors.white, fontSize: 14),
                                decoration: InputDecoration(
                                  hintText: 'Pilihan Jawab ${String.fromCharCode(65 + index)}',
                                  hintStyle: const TextStyle(color: Colors.white30),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Tombol Tambah Soal
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: QuizTheme.accentNeon.withOpacity(0.8), width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        backgroundColor: QuizTheme.accentNeon.withOpacity(0.1),
                      ),
                      icon: const Icon(Icons.add_circle_outline, color: Colors.cyanAccent),
                      label: Text('TAMBAH SOAL INI KEDALAM KUIS', style: GoogleFonts.poppins(color: Colors.cyanAccent, fontWeight: FontWeight.w600)),
                      onPressed: () {
                        bool success = _addQuestionToList();
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('✅ Pertanyaan berhasil ditambahkan ke daftar!')),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('⚠️ Lengkapilah text pertanyaan beserta ke-4 opsinya!')),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // --- TOMBOL FINALISASI ---
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: QuizTheme.neonGreen,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                shadowColor: QuizTheme.neonGreen.withOpacity(0.5),
              ),
              onPressed: _saveAllToDatabase,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.save_rounded, color: Colors.black, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    'SIMPAN KUIS KE SQLITE',
                    style: GoogleFonts.poppins(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}