import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/database/db_helper.dart';
import '../core/theme/app_theme.dart';
import '../models/quiz_models.dart';
import 'quiz_engine_screen.dart';
import 'creator_studio_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _coins = 0;
  int _totalQuizzes = 0;
  
  late AnimationController _animationController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _refreshDashboard();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _refreshDashboard() async {
    int coinData = await DbHelper.instance.getCoins();
    var quizList = await DbHelper.instance.fetchQuizzes();
    setState(() {
      _coins = coinData;
      _totalQuizzes = quizList.length;
    });
  }

  String _determineRank() {
    if (_coins >= 2000) return 'Legenda';
    if (_coins >= 1000) return 'Master';
    if (_coins >= 600) return 'Petualang';
    return 'Pemula';
  }

  // FUNGSI BARU: Dialog konfirmasi hapus kuis
  void _confirmDeleteQuiz(int quizId, String quizTitle) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: QuizTheme.primaryDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.redAccent.withOpacity(0.5), width: 1),
          ),
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
              const SizedBox(width: 8),
              Text('Hapus Kuis', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(
            'Apakah kamu yakin ingin menghapus kuis "$quizTitle"? Tindakan ini tidak dapat dibatalkan.',
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Batal', style: GoogleFonts.poppins(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                Navigator.pop(context);
                // Pastikan kamu memiliki method deleteQuiz(id) di DbHelper
                await DbHelper.instance.deleteQuiz(quizId);
                _refreshDashboard();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Kuis "$quizTitle" berhasil dihapus.'),
                    backgroundColor: Colors.redAccent,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: Text('Hapus', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showRankDetail(BuildContext context) {
    int nextRankTarget = 0;
    if (_coins < 600) nextRankTarget = 600;
    else if (_coins < 1000) nextRankTarget = 1000;
    else if (_coins < 2000) nextRankTarget = 2000;
    else nextRankTarget = _coins;

    double progress = nextRankTarget > 0 && _coins < 2000 ? _coins / nextRankTarget : 1.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SingleChildScrollView( 
          child: Container(
            decoration: BoxDecoration(
              color: QuizTheme.cardBg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            ),
            padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.military_tech, color: Colors.amber, size: 28),
                    const SizedBox(width: 8),
                    Text('Sistem Rank', style: GoogleFonts.fredoka(fontSize: 24, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 24),
                
                _buildRankRow('Pemula', '0 - 599 Koin', _coins < 600, Icons.star_border_rounded),
                _buildRankRow('Petualang', '600 - 999 Koin', _coins >= 600 && _coins < 1000, Icons.explore_rounded),
                _buildRankRow('Master', '1000 - 1999 Koin', _coins >= 1000 && _coins < 2000, Icons.shield_rounded),
                _buildRankRow('Legenda', '2000+ Koin', _coins >= 2000, Icons.emoji_events_rounded),
                
                const SizedBox(height: 24),
                
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.monetization_on, color: Colors.amber, size: 24),
                          const SizedBox(width: 8),
                          Text('Koinmu saat ini: $_coins', style: GoogleFonts.poppins(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 18)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_coins < 2000) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.black45,
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.cyanAccent),
                            minHeight: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Kumpulkan ${nextRankTarget - _coins} koin lagi untuk naik rank!', 
                          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                          textAlign: TextAlign.center,
                        ),
                      ] else ...[
                        Text('🎉 Rank Tertinggi Dicapai!', style: GoogleFonts.poppins(color: Colors.cyanAccent, fontSize: 16, fontWeight: FontWeight.bold)),
                      ]
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRankRow(String rank, String range, bool isCurrentRank, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: isCurrentRank ? Colors.cyanAccent.withOpacity(0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrentRank ? Colors.cyanAccent.withOpacity(0.5) : Colors.transparent,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isCurrentRank ? Colors.cyanAccent.withOpacity(0.2) : Colors.white10,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: isCurrentRank ? Colors.cyanAccent : Colors.white54, size: 20),
              ),
              const SizedBox(width: 16),
              Text(
                rank, 
                style: GoogleFonts.poppins(
                  color: isCurrentRank ? Colors.cyanAccent : Colors.white70, 
                  fontWeight: isCurrentRank ? FontWeight.bold : FontWeight.w500,
                  fontSize: 15,
                )
              ),
            ],
          ),
          Text(
            range, 
            style: GoogleFonts.poppins(
              color: isCurrentRank ? Colors.cyanAccent : Colors.white54, 
              fontWeight: isCurrentRank ? FontWeight.bold : FontWeight.normal,
              fontSize: 13,
            )
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QuizTheme.primaryDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text('TAHU ', style: GoogleFonts.fredoka(fontSize: 34, color: Colors.amber, fontWeight: FontWeight.bold)),
                      Text('GAK?', style: GoogleFonts.fredoka(fontSize: 34, color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: QuizTheme.cardBg, 
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.amber.withOpacity(0.3), width: 1)
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.monetization_on, color: Colors.amber, size: 20),
                        const SizedBox(width: 6),
                        Text('$_coins', style: GoogleFonts.fredoka(color: Colors.white, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 24),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [QuizTheme.accentNeon.withOpacity(0.8), QuizTheme.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: QuizTheme.accentNeon, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('🚀 TANTANGAN HARI INI', style: GoogleFonts.poppins(color: QuizTheme.neonGreen, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.2)),
                    const SizedBox(height: 6),
                    Text('Asah Otakmu & Lipat Gandakan Koin!', style: GoogleFonts.fredoka(color: Colors.white, fontSize: 18)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildMiniStat(Icons.extension, '$_totalQuizzes Kuis'),
                        const SizedBox(width: 16),
                        
                        GestureDetector(
                          onTap: () => _showRankDetail(context),
                          child: AnimatedBuilder(
                            animation: _glowAnimation,
                            builder: (context, child) {
                              return Opacity(
                                opacity: _glowAnimation.value,
                                child: Row(
                                  children: [
                                    const Icon(Icons.workspace_premium, color: Colors.cyanAccent, size: 16),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Rank: ${_determineRank()}', 
                                      style: GoogleFonts.poppins(
                                        color: Colors.cyanAccent, 
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        shadows: [
                                          Shadow(
                                            blurRadius: 10 * _glowAnimation.value,
                                            color: Colors.cyanAccent,
                                          )
                                        ]
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: QuizTheme.accentNeon, 
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))
                      ),
                      icon: const Icon(Icons.dashboard_customize, color: Colors.white),
                      label: Text('Creator Studio', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => CreatorStudioScreen())).then((_) {
                          _refreshDashboard();
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              
              Text('Daftar Trivia Tersedia:', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              
              Expanded(
                child: FutureBuilder<List<Map<String, dynamic>>>(
                  future: DbHelper.instance.fetchQuizzes(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.import_contacts, color: Colors.white30, size: 60),
                            const SizedBox(height: 12),
                            Text('Belum ada kuis trivia.', style: GoogleFonts.poppins(color: Colors.white60)),
                          ],
                        ),
                      );
                    }
                    
                    return ListView.builder(
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) {
                        var qz = snapshot.data![index];
                        int safeQuizId = int.parse(qz['id'].toString());
                        String quizTitle = qz['title']?.toString() ?? 'Kuis Tanpa Judul';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: QuizTheme.cardBg,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              )
                            ]
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: QuizTheme.primaryDark,
                                borderRadius: BorderRadius.circular(12)
                              ),
                              child: const Icon(Icons.emoji_events, color: Colors.amber, size: 26),
                            ),
                            title: Text(quizTitle, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text('Kategori: ${qz['category'] ?? 'Umum'}', style: GoogleFonts.poppins(color: Colors.white60, fontSize: 12)),
                            ),
                            
                            // MODIFIKASI TRAILING: Menambahkan tombol Hapus di sebelah tombol Play
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min, // Penting agar Row tidak memakan seluruh ruang
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.white54),
                                  splashRadius: 24,
                                  onPressed: () => _confirmDeleteQuiz(safeQuizId, quizTitle),
                                ),
                                const SizedBox(width: 4),
                                const CircleAvatar(
                                  backgroundColor: QuizTheme.neonGreen,
                                  radius: 18,
                                  child: Icon(Icons.play_arrow_rounded, color: Colors.black, size: 24),
                                ),
                              ],
                            ),
                            onTap: () async {
                              var rawData = await DbHelper.instance.fetchQuizData(safeQuizId);
                              var questions = Question.fromRawJoin(rawData);
                              
                              if (questions.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Kuis ini belum memiliki soal!'))
                                );
                                return;
                              }
                              
                              Navigator.push(
                                context, 
                                MaterialPageRoute(builder: (_) => QuizEngineScreen(questions: questions))
                              ).then((_) {
                                _refreshDashboard();
                              });
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 16),
        const SizedBox(width: 6),
        Text(text, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
      ],
    );
  }
}