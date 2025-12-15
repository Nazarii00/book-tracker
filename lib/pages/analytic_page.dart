import 'dart:math';
import 'package:flutter/material.dart';
import 'package:book_tracker/providers/analytics_provider.dart';
import 'package:provider/provider.dart';
import 'package:book_tracker/models/author.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Analytics',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            _TopStatsRow(),
            SizedBox(height: 20),
            _ReadingActivity(),
            SizedBox(height: 24),
            _BooksByGenres(),
            SizedBox(height: 24),
            RatingAndAuthors(),
          ],
        ),
      ),
    );
  }
}


class _TopStatsRow extends StatelessWidget {
  const _TopStatsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        _StatCard(value: "6", label: "books read"),
        SizedBox(width: 10),
        _StatCard(value: "2346", label: "pages read"),
        SizedBox(width: 10),
        _StatCard(value: "3", label: "books per day"),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;

  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 150,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadingActivity extends StatelessWidget {
  const _ReadingActivity();

  @override
  Widget build(BuildContext context) {
    final data = [4, 6, 5, 2, 3, 7, 4];
    final labels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            "Reading Activity",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 28,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 160,
                child: _BarChartWithValues(data: data),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: labels
                    .map((label) => Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ))
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BarChartWithValues extends StatelessWidget {
  final List<int> data;

  const _BarChartWithValues({required this.data});

  @override
  Widget build(BuildContext context) {
    final maxVal = data.reduce(max).toDouble();

    return LayoutBuilder(
      builder: (context, constraints) {
        final valueHeight = 20.0;
        final availableHeight = constraints.maxHeight - valueHeight - 4;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: data.map((value) {
            final barHeight = (value / maxVal) * availableHeight;
            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                  height: valueHeight,
                  child: Center(
                    child: Text(
                      value.toString(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 14,
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            );
          }).toList(),
        );
      },
    );
  }
}

class _BooksByGenres extends StatelessWidget {
  const _BooksByGenres();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Text(
            "Books by genres",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 28,
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    _LegendItem(color: Colors.orange, text: "Fantasy"),
                    SizedBox(height: 8),
                    _LegendItem(color: Colors.red, text: "Science Fiction"),
                    SizedBox(height: 8),
                    _LegendItem(color: Color(0xFF533F3C), text: "Mystery"),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            const SizedBox(
              width: 130,
              height: 130,
              child: _PieChart(),
            ),
          ],
        ),
      ],
    );
  }
}


class _LegendItem extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendItem({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _PieChart extends StatelessWidget {
  const _PieChart();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PieChartPainter(),
    );
  }
}

class _PieChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;

    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 20;

    final values = [40.0, 35.0, 25.0];
    final colors = [Colors.orange, Colors.red, Color(0xFF533F3C)];

    double startAngle = -pi / 2;

    for (int i = 0; i < values.length; i++) {
      final sweep = (values[i] / 100) * 2 * pi;
      paint.color = colors[i];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 6),
        startAngle,
        sweep,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RatingAndAuthors extends StatelessWidget {
  const RatingAndAuthors({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        AverageRatingSection(),
        SizedBox(height: 24),
        TopAuthorsSection(),
      ],
    );
  }
}

class AverageRatingSection extends StatelessWidget {
  const AverageRatingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        return Stack(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: 0),
                    child: Text(
                      "Average rating",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 30,
                      ),
                    ),
                  ),
                  Text(
                    provider.averageRating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  StarsRow(
                    rating: provider.averageRating,
                    color: Colors.grey,
                    size: 22,
                  ),
                ],
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Icon(
                Icons.menu_book,
                size: 48,
                color: Colors.black26,
              ),
            ),
          ],
        );
      },
    );
  }
}

class StarsRow extends StatelessWidget {
  final double rating;
  final Color color;
  final double size;

  const StarsRow({required this.rating, this.color = Colors.orange, this.size = 18, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return Icon(Icons.star, color: color, size: size);
        } else if (index + 1 > rating && index < rating) {
          return Icon(Icons.star_half, color: color, size: size);
        } else {
          return Icon(Icons.star_border, color: color, size: size);
        }
      }),
    );
  }
}

class TopAuthorsSection extends StatelessWidget {
  const TopAuthorsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final topAuthors =
    context.select<AnalyticsProvider, List<AuthorData>>(
          (p) => p.topAuthors,
    );

    return Container(
      padding: const EdgeInsets.only(top: 16, right: 16, bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              "Top Authors",
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 28),
            ),
          ),

          _AuthorsList(topAuthors),

          const SizedBox(height: 12),
          _ShowAllButton(authors: topAuthors),
        ],
      ),
    );
  }
}

class _AuthorsList extends StatelessWidget {
  final List<AuthorData> authors;

  const _AuthorsList(this.authors);

  @override
  Widget build(BuildContext context) {
    final topAuthors = authors.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: topAuthors.asMap().entries.map((entry) {
        final index = entry.key;
        final a = entry.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${index + 1}. ${a.name} – ${a.books} books",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (index != authors.length - 1)
              Divider(
                color: Colors.grey[400],
                thickness: 2,
              ),
          ],
        );
      }).toList(),
    );
  }
}

class _ShowAllButton extends StatelessWidget {
  final List<AuthorData> authors;

  const _ShowAllButton({required this.authors});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => _FullAuthorsDialog(authors: authors),
          );
        },
        child: const Text(
          "Show all",
          style: TextStyle(fontSize: 25, color: Colors.white),
        ),
      ),
    );
  }
}

class _FullAuthorsDialog extends StatelessWidget {
  final List<AuthorData> authors;

  const _FullAuthorsDialog({required this.authors});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "All Authors",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white, size: 24),
                    onPressed: () => Navigator.of(context).pop(),
                    splashRadius: 20,
                  ),
                )
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: authors.length,
                separatorBuilder: (_, __) => Divider(
                  color: Colors.grey[400],
                  thickness: 1,
                ),
                itemBuilder: (context, index) {
                  final a = authors[index];
                  return Text(
                    "${index + 1}. ${a.name} – ${a.books} books",
                    style: const TextStyle(fontSize: 18),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
