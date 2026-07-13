import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../models/quiz_models.dart'; // Pastikan import model Question
import 'quiz_engine_screen.dart';   // Import QuizEngineScreen untuk mengulang kuis

class ResultScreen extends StatelessWidget {
  final int score;
  final int totalQuestions;
  final List<Question> questions; // 1. Tambahkan parameter ini

  // 2. Masukkan parameter questions ke constructor wajib (required)
  const ResultScreen({
    required this.score, 
    required this.totalQuestions, 
    required this.questions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QuizTheme.primaryDark,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('SKOR AKHIR', style: GoogleFonts.fredoka(color: Colors.amber, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 2)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(color: QuizTheme.cardBg, borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white12)),
                child: Column(
                  children: [
                    const Icon(Icons.stars, size: 80, color: Colors.amber),
                    const SizedBox(height: 16),
                    Text('Total Poin Trivia:', style: GoogleFonts.poppins(color: Colors.white60, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('$score', style: GoogleFonts.fredoka(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Menyelesaikan kuis berisi $totalQuestions soal', style: GoogleFonts.poppins(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              
              // 3. TOMBOL BARU: ULANGI KUIS SEKARANG JUGA
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: QuizTheme.accentNeon, // Gunakan warna aksen studio/neon
                  minimumSize: const Size(double.infinity, 52), // Buat lebar penuh agar presisi
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: Text('ULANGI KUIS', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                onPressed: () {
                  // Hancurkan halaman result dan buka engine kuis baru dengan soal yang sama
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizEngineScreen(questions: questions),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 14),

              // 4. TOMBOL ASLI (DIUBAH SEDIKIT AGAR SEIMBANG): KEMBALI KE MENU UTAMA
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white24, width: 1.5),
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text('KEMBALI KE HOME', style: GoogleFonts.poppins(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 16)),
              )
            ],
          ),
        ),
      ),
    );
  }
}