import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/database/db_helper.dart';
import '../core/theme/app_theme.dart';
import '../models/quiz_models.dart';
import 'result_screen.dart';

class QuizEngineScreen extends StatefulWidget {
  final List<Question> questions;
  const QuizEngineScreen({required this.questions});

  @override
  _QuizEngineScreenState createState() => _QuizEngineScreenState();
}

class _QuizEngineScreenState extends State<QuizEngineScreen> {
  int _currentIndex = 0;
  int _score = 0;
  int _streak = 0;
  
  // LOGIKA BARU: Timer Global dan Manajemen Review Soal
  int _totalTimeLeft = 0;
  int _maxDuration = 0; 
  Timer? _globalTimer;
  Option? _selectedOption;
  bool _isAnswered = false;

  List<Question> _activeQuestionPool = []; 
  List<Question> _wrongQuestions = [];      
  bool _isReviewPhase = false;             

  // Power-Ups & Koin Status State
  int _item5050Count = 0;
  bool _is5050Used = false;
  int _currentCoins = 0; // State untuk melacak koin secara real-time

  // Konfigurasi Biaya/Denda Koin
  final int _wrongAnswerPenalty = 5; 
  final int _revealAnswerCost = 20;

  @override
  void initState() {
    super.initState();
    _loadItems();
    
    _activeQuestionPool = List.from(widget.questions);
    _maxDuration = widget.questions.length * 5;
    _totalTimeLeft = _maxDuration;
    
    _startGlobalTimer();
  }

  void _loadItems() async {
    var inv = await DbHelper.instance.getInventory();
    // Asumsi kamu memiliki fungsi getCoins() di DbHelper.
    // Jika mengambil dari tabel user, sesuaikan dengan kodemu (misal: inv['coins'])
    int coins = await DbHelper.instance.getCoins(); 
    
    setState(() {
      _item5050Count = inv['5050'] ?? 0;
      _currentCoins = coins;
    });
  }

  void _startGlobalTimer() {
    _globalTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_totalTimeLeft > 0) {
        setState(() => _totalTimeLeft--);
      } else {
        _globalTimer?.cancel();
        _finishQuiz(); 
      }
    });
  }

  void _checkAnswer(Option option) {
    if (_isAnswered) return;

    setState(() {
      _selectedOption = option;
      _isAnswered = true;

      if (option.isCorrect) {
        _streak++;
        _score += 100 + (_streak * 15);
      } else {
        _streak = 0;
        
        // PENALTI KOIN JIKA SALAH
        if (_currentCoins >= _wrongAnswerPenalty) {
          _currentCoins -= _wrongAnswerPenalty;
          DbHelper.instance.updateCoins(-_wrongAnswerPenalty);
        } else if (_currentCoins > 0) {
          DbHelper.instance.updateCoins(-_currentCoins);
          _currentCoins = 0;
        }

        if (!_wrongQuestions.contains(_activeQuestionPool[_currentIndex])) {
          _wrongQuestions.add(_activeQuestionPool[_currentIndex]);
        }
      }
    });

    _goToNextQuestion();
  }

  // FUNGSI BARU: Menggunakan koin untuk melihat/menjawab benar secara otomatis
  void _useRevealAnswer() async {
    if (_isAnswered) return;

    if (_currentCoins < _revealAnswerCost) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('⚠️ Koin tidak cukup! Butuh $_revealAnswerCost koin.'),
          backgroundColor: QuizTheme.neonRed,
        ),
      );
      return;
    }

    // Potong koin
    setState(() {
      _currentCoins -= _revealAnswerCost;
    });
    await DbHelper.instance.updateCoins(-_revealAnswerCost);

    // Cari opsi yang benar dan otomatis jawab
    final correctOption = _activeQuestionPool[_currentIndex].options.firstWhere((opt) => opt.isCorrect);
    
    // Panggil checkAnswer dengan jawaban yang benar agar skor & streak tetap bertambah
    _checkAnswer(correctOption);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('💡 Jawaban benar otomatis dipilih!'),
        backgroundColor: Colors.blueAccent,
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _goToNextQuestion() {
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      
      if (_currentIndex < _activeQuestionPool.length - 1) {
        setState(() {
          _currentIndex++;
          _isAnswered = false;
          _selectedOption = null;
          _is5050Used = false;
        });
      } else {
        if (_wrongQuestions.isNotEmpty && _totalTimeLeft > 0) {
          setState(() {
            _isReviewPhase = true;
            _activeQuestionPool = List.from(_wrongQuestions); 
            _wrongQuestions.clear();                          
            _currentIndex = 0;
            _isAnswered = false;
            _selectedOption = null;
            _is5050Used = false;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Mengulang soal-soal yang salah!'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          _finishQuiz();
        }
      }
    });
  }

  void _finishQuiz() {
    _globalTimer?.cancel();
    DbHelper.instance.updateCoins((_score ~/ 10));
    
    Navigator.pushReplacement(
      context, 
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          score: _score, 
          totalQuestions: widget.questions.length,
          questions: widget.questions,
        ),
      ),
    );
  }

  void _usePowerUp5050() async {
    if (_item5050Count <= 0 || _is5050Used || _isAnswered) return;
    await DbHelper.instance.useItem('5050');
    setState(() {
      _item5050Count--;
      _is5050Used = true;
      
      var currentOptions = _activeQuestionPool[_currentIndex].options;
      int removed = 0;
      for (var opt in currentOptions) {
        if (!opt.isCorrect && removed < 2) {
          removed++;
        }
      }
    });
  }

  @override
  void dispose() {
    _globalTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_activeQuestionPool.isEmpty) return const Scaffold();

    final currentQuestion = _activeQuestionPool[_currentIndex];

    return Scaffold(
      backgroundColor: QuizTheme.primaryDark,
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: _totalTimeLeft / _maxDuration,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(_totalTimeLeft < 10 ? QuizTheme.neonRed : QuizTheme.neonGreen),
              minHeight: 8,
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isReviewPhase 
                              ? 'Mengulang: ${_currentIndex + 1}/${_activeQuestionPool.length}' 
                              : 'Soal: ${_currentIndex + 1}/${_activeQuestionPool.length}', 
                          style: TextStyle(color: _isReviewPhase ? Colors.orangeAccent : Colors.white70, fontWeight: FontWeight.bold)
                        ),
                        Text('Waktu Global: $_totalTimeLeft s', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                      ],
                    ),
                  ),
                  if (_streak > 1)
                    Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(12)),
                      child: Text('🔥 X$_streak', style: GoogleFonts.fredoka(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  // INDIKATOR KOIN & SKOR
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.monetization_on_rounded, color: Colors.amberAccent, size: 16),
                          const SizedBox(width: 4),
                          Text('$_currentCoins', style: GoogleFonts.fredoka(color: Colors.amberAccent, fontSize: 14, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Text('Skor: $_score', style: GoogleFonts.fredoka(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.all(24),
                child: Text(currentQuestion.text, textAlign: TextAlign.center, style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              ),
            ),
            Expanded(
              flex: 4,
              child: GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 1.3,
                padding: const EdgeInsets.all(16),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: currentQuestion.options.map((option) {
                  Color btnColor = QuizTheme.cardBg;
                  if (_isAnswered) {
                    if (option.isCorrect) {
                      btnColor = QuizTheme.neonGreen;
                    } else if (_selectedOption == option) {
                      btnColor = QuizTheme.neonRed;
                    }
                  }

                  return InkWell(
                    onTap: () => _checkAnswer(option),
                    borderRadius: BorderRadius.circular(16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(color: btnColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white12)),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(12),
                      child: Text(option.text, textAlign: TextAlign.center, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  );
                }).toList(),
              ),
            ),
            // TOMBOL BANTUAN
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              color: QuizTheme.cardBg.withOpacity(0.5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: _is5050Used ? Colors.grey : Colors.blueGrey),
                    icon: const Icon(Icons.star_half, color: Colors.white, size: 18),
                    label: Text('50:50 ($_item5050Count)', style: const TextStyle(color: Colors.white)),
                    onPressed: _usePowerUp5050,
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[700]),
                    icon: const Icon(Icons.lightbulb_outline, color: Colors.white, size: 18),
                    label: Text('Tebak Otomatis (-$_revealAnswerCost Koin)', style: const TextStyle(color: Colors.white, fontSize: 12)),
                    onPressed: _useRevealAnswer,
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}