import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fl_chart/fl_chart.dart';

void main() {
  runApp(const SentimentApp());
}

class SentimentApp extends StatelessWidget {
  const SentimentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ReviewPage(),
    );
  }
}

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final TextEditingController reviewController = TextEditingController();

  bool isDarkMode = false;

  String sentiment = "";
  double score = 0.0;

  int totalReviews = 0;
  int positiveReviews = 0;
  int negativeReviews = 0;
  int neutralReviews = 0;

  String bestHotel = "";
  double bestScore = 0.0;

  String worstHotel = "";
  double worstScore = 0.0;

  bool isReviewLoading = false;
  bool isDatasetLoading = false;

  Color get backgroundColor =>
      isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF5F7FB);

  Color get cardColor =>
      isDarkMode ? const Color(0xFF1E293B) : Colors.white;

  Color get textColor =>
      isDarkMode ? Colors.white : Colors.black87;

  Color get subtitleColor =>
      isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700;

  Future<void> analyzeReview() async {
    final reviewText = reviewController.text.trim();

    if (reviewText.isEmpty) return;

    setState(() {
      isReviewLoading = true;
    });

    try {
      final response = await http.post(
        Uri.parse(
          "http://127.0.0.1:8000/analyze?review=$reviewText",
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          sentiment = data["sentiment"];
          score = (data["score"] as num).toDouble();
        });
      }
    } finally {
      setState(() {
        isReviewLoading = false;
      });
    }
  }

  Future<void> loadHotelSummary() async {
    final response = await http.get(
      Uri.parse("http://127.0.0.1:8000/hotel-summary"),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        bestHotel = data["best_hotel"]["name"];
        bestScore =
            (data["best_hotel"]["average_sentiment"] as num).toDouble();

        worstHotel = data["worst_hotel"]["name"];
        worstScore =
            (data["worst_hotel"]["average_sentiment"] as num).toDouble();
      });
    }
  }

  Future<void> analyzeDataset() async {
    setState(() {
      isDatasetLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse("http://127.0.0.1:8000/analyze-dataset"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        setState(() {
          totalReviews = data["total_reviews"];
          positiveReviews = data["positive_reviews"];
          negativeReviews = data["negative_reviews"];
          neutralReviews = data["neutral_reviews"];
        });

        await loadHotelSummary();
      }
    } finally {
      setState(() {
        isDatasetLoading = false;
      });
    }
  }

  Color getSentimentColor() {
    if (sentiment == "positive") return Colors.green;
    if (sentiment == "negative") return Colors.red;
    if (sentiment == "neutral") return Colors.orange;

    return subtitleColor;
  }

  String getSummaryText() {
    if (totalReviews == 0) {
      return "Run dataset analysis to generate AI insights.";
    }

    if (positiveReviews > negativeReviews) {
      return "The dataset analysis indicates that most customers had a positive tourism experience.";
    }

    if (negativeReviews > positiveReviews) {
      return "The analysis detected increased negative sentiment in customer reviews.";
    }

    return "The dataset presents mixed customer sentiment patterns.";
  }

  List<PieChartSectionData> getSections() {
    if (totalReviews == 0) {
      return [
        PieChartSectionData(
          value: 1,
          title: "No Data",
          color: Colors.grey,
          radius: 90,
          titleStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ];
    }

    return [
      PieChartSectionData(
        value: positiveReviews.toDouble(),
        title: "Positive",
        color: Colors.green,
        radius: 90,
        titleStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      PieChartSectionData(
        value: negativeReviews.toDouble(),
        title: "Negative",
        color: Colors.red,
        radius: 90,
        titleStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      PieChartSectionData(
        value: neutralReviews.toDouble(),
        title: "Neutral",
        color: Colors.orange,
        radius: 90,
        titleStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    ];
  }

  Widget buildStatCard(
    String title,
    String value,
    Color color,
  ) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              blurRadius: 12,
              color: Colors.black.withOpacity(0.1),
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            color: Colors.black.withOpacity(
              isDarkMode ? 0.2 : 0.08,
            ),
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDarkMode
                ? [
                    const Color(0xFF020617),
                    const Color(0xFF0F172A),
                  ]
                : [
                    const Color(0xFFEAF2FF),
                    const Color(0xFFF7F9FC),
                  ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const SizedBox(height: 25),

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Tourism Review Analyzer",
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),

                  IconButton(
                    icon: Icon(
                      isDarkMode
                          ? Icons.light_mode
                          : Icons.dark_mode,
                      size: 30,
                      color: textColor,
                    ),
                    onPressed: () {
                      setState(() {
                        isDarkMode = !isDarkMode;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "AI-powered tourism sentiment dashboard",
                  style: TextStyle(
                    fontSize: 16,
                    color: subtitleColor,
                  ),
                ),
              ),

              const SizedBox(height: 35),

              buildCard(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Single Review Analysis",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    TextField(
                      controller: reviewController,
                      maxLines: 5,
                      style: TextStyle(
                        color: textColor,
                      ),
                      decoration: InputDecoration(
                        hintText:
                            "Write a hotel review...",
                        hintStyle: TextStyle(
                          color: subtitleColor,
                        ),
                        filled: true,
                        fillColor: isDarkMode
                            ? const Color(0xFF334155)
                            : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: isReviewLoading
                          ? null
                          : analyzeReview,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 45,
                          vertical: 18,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(16),
                        ),
                      ),
                      child: isReviewLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              "Analyze Review",
                              style: TextStyle(
                                fontSize: 16,
                              ),
                            ),
                    ),

                    const SizedBox(height: 25),

                    Text(
                      sentiment.isEmpty
                          ? "No result yet"
                          : sentiment.toUpperCase(),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: getSentimentColor(),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "Score: ${score.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontSize: 20,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              ElevatedButton.icon(
                onPressed: isDatasetLoading
                    ? null
                    : analyzeDataset,
                icon: const Icon(Icons.analytics),
                label: Text(
                  isDatasetLoading
                      ? "Analyzing..."
                      : "Analyze Dataset",
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDarkMode
                      ? Colors.white
                      : Colors.black,
                  foregroundColor: isDarkMode
                      ? Colors.black
                      : Colors.white,
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 35,
                    vertical: 18,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              Row(
                children: [
                  buildStatCard(
                    "Positive",
                    "$positiveReviews",
                    Colors.green,
                  ),
                  buildStatCard(
                    "Negative",
                    "$negativeReviews",
                    Colors.red,
                  ),
                  buildStatCard(
                    "Neutral",
                    "$neutralReviews",
                    Colors.orange,
                  ),
                ],
              ),

              const SizedBox(height: 35),

              buildCard(
                child: Column(
                  children: [
                    Text(
                      "Sentiment Distribution",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      height: 320,
                      child: PieChart(
                        PieChartData(
                          sections: getSections(),
                          centerSpaceRadius: 55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              buildCard(
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 38,
                      color: isDarkMode
                          ? Colors.amber
                          : Colors.blue,
                    ),

                    const SizedBox(width: 18),

                    Expanded(
                      child: Text(
                        getSummaryText(),
                        style: TextStyle(
                          fontSize: 17,
                          color: textColor,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              Row(
                children: [
                  Expanded(
                    child: Card(
                      color: isDarkMode
                          ? const Color(0xFF064E3B)
                          : Colors.green.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(22),
                      ),
                      child: Padding(
                        padding:
                            const EdgeInsets.all(25),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.emoji_events,
                              color: Colors.green,
                              size: 45,
                            ),

                            const SizedBox(height: 15),

                            Text(
                              "Best Hotel",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight:
                                    FontWeight.bold,
                                color: textColor,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              bestHotel.isEmpty
                                  ? "Not available"
                                  : bestHotel,
                              style: TextStyle(
                                color: textColor,
                              ),
                            ),

                            Text(
                              "Score: ${bestScore.toStringAsFixed(2)}",
                              style: TextStyle(
                                color: subtitleColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 20),

                  Expanded(
                    child: Card(
                      color: isDarkMode
                          ? const Color(0xFF7F1D1D)
                          : Colors.red.shade50,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(22),
                      ),
                      child: Padding(
                        padding:
                            const EdgeInsets.all(25),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.warning,
                              color: Colors.red,
                              size: 45,
                            ),

                            const SizedBox(height: 15),

                            Text(
                              "Worst Hotel",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight:
                                    FontWeight.bold,
                                color: textColor,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              worstHotel.isEmpty
                                  ? "Not available"
                                  : worstHotel,
                              style: TextStyle(
                                color: textColor,
                              ),
                            ),

                            Text(
                              "Score: ${worstScore.toStringAsFixed(2)}",
                              style: TextStyle(
                                color: subtitleColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}