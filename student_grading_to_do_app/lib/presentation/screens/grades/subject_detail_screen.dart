// lib/presentation/screens/grades/subject_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/student.dart';

class SubjectDetailScreen extends StatelessWidget {
  final SubjectGrade grade;

  const SubjectDetailScreen({super.key, required this.grade});

  @override
  Widget build(BuildContext context) {
    final color = _gradeColor(grade.letterGrade);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text(grade.subject),
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildGradeBanner(color),
          const SizedBox(height: 20),
          _buildBarChart(),
          const SizedBox(height: 20),
          _buildComponentsGrid(),
          const SizedBox(height: 20),
          _buildWeightTable(),
        ],
      ),
    );
  }

  Widget _buildGradeBanner(Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.2),
            AppColors.surfaceCard,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FINAL GRADE',
                style: GoogleFonts.spaceMono(
                  fontSize: 10,
                  color: AppColors.textMuted,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${grade.finalGrade.toStringAsFixed(1)}%',
                style: GoogleFonts.syne(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              Text(
                grade.subject,
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2.5),
              color: color.withValues(alpha: 0.1),
            ),
            child: Center(
              child: Text(
                grade.letterGrade,
                style: GoogleFonts.syne(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    final data = [
      ('Quiz', grade.quizAverage, AppColors.accent),
      ('Exam', grade.examAverage, const Color(0xFF7C4DFF)),
      ('Activity', grade.activityAverage, AppColors.accentWarm),
      ('Project', grade.projectAverage, const Color(0xFF26C6DA)),
      ('Oral', grade.oralAverage, const Color(0xFFFFD54F)),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      height: 220,
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: AppColors.primaryLight.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'COMPONENT SCORES',
            style: GoogleFonts.spaceMono(
              fontSize: 10,
              color: AppColors.textMuted,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 25,
                      getTitlesWidget: (val, meta) => Text(
                        '${val.toInt()}',
                        style: GoogleFonts.spaceMono(
                            fontSize: 8, color: AppColors.textMuted),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        if (idx >= 0 && idx < data.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              data[idx].$1,
                              style: GoogleFonts.spaceMono(
                                  fontSize: 8, color: AppColors.textSecondary),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 25,
                  getDrawingHorizontalLine: (val) => FlLine(
                    color: AppColors.primaryLight.withValues(alpha: 0.2),
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: data.asMap().entries.map((e) {
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value.$2,
                        color: e.value.$3,
                        width: 20,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComponentsGrid() {
    final items = [
      ('Quizzes', grade.quizAverage, Icons.quiz_outlined, AppColors.accent),
      (
        'Exams',
        grade.examAverage,
        Icons.assignment_outlined,
        const Color(0xFF7C4DFF)
      ),
      (
        'Activities',
        grade.activityAverage,
        Icons.edit_note_outlined,
        AppColors.accentWarm
      ),
      (
        'Projects',
        grade.projectAverage,
        Icons.folder_outlined,
        const Color(0xFF26C6DA)
      ),
      (
        'Oral Recitation',
        grade.oralAverage,
        Icons.record_voice_over_outlined,
        const Color(0xFFFFD54F)
      ),
      (
        'Attendance',
        grade.attendanceRate,
        Icons.calendar_today_outlined,
        AppColors.gradeB
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.7,
      children: items
          .map((item) => _ComponentTile(
                label: item.$1,
                value: item.$2,
                icon: item.$3,
                color: item.$4,
              ))
          .toList(),
    );
  }

  Widget _buildWeightTable() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: AppColors.primaryLight.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GRADE WEIGHTS',
            style: GoogleFonts.spaceMono(
              fontSize: 10,
              color: AppColors.textMuted,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          const _WeightRow('Exams', 35),
          const _WeightRow('Quizzes', 20),
          const _WeightRow('Projects', 20),
          const _WeightRow('Activities', 15),
          const _WeightRow('Oral Recitation', 10),
        ],
      ),
    );
  }

  Color _gradeColor(String letter) {
    switch (letter) {
      case 'A':
        return AppColors.gradeA;
      case 'B':
        return AppColors.gradeB;
      case 'C':
        return AppColors.gradeC;
      case 'D':
        return AppColors.gradeD;
      default:
        return AppColors.gradeF;
    }
  }
}

class _ComponentTile extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  final Color color;

  const _ComponentTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.spaceGrotesk(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Text(
            '${value.toStringAsFixed(1)}%',
            style: GoogleFonts.syne(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightRow extends StatelessWidget {
  final String label;
  final int weight;

  const _WeightRow(this.label, this.weight);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
              border:
                  Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
            ),
            child: Text(
              '$weight%',
              style: GoogleFonts.spaceMono(
                fontSize: 11,
                color: AppColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
