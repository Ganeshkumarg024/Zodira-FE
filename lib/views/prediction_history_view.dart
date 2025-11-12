import 'package:flutter/material.dart';
import '../models/prediction_models.dart';
import '../theme/app_theme.dart';
import '../utils/navigation_utils.dart';

/// Custom widget for displaying star ratings
class StarRating extends StatelessWidget {
  final double rating;
  final double size;
  final Color color;

  const StarRating({
    super.key,
    required this.rating,
    this.size = 20.0,
    this.color = AppTheme.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        double starValue = rating - index;
        IconData iconData;

        if (starValue >= 1.0) {
          iconData = Icons.star;
        } else if (starValue >= 0.5) {
          iconData = Icons.star_half;
        } else {
          iconData = Icons.star_border;
        }

        return Icon(
          iconData,
          size: size,
          color: color,
        );
      }),
    );
  }
}

/// Prediction History Screen
class PredictionHistoryView extends StatelessWidget {
  const PredictionHistoryView({super.key});

  // Mock data for demonstration
  static const List<Prediction> mockPredictions = [
    Prediction(
      title: "Yesterday's Prediction",
      date: "December 16, 2024",
      accuracy: 0.95,
      rating: 5.0,
      description:
          "Predicted financial gains through unexpected opportunities. The analysis showed strong planetary alignments favoring wealth accumulation.",
      overallRatingText: "Excellent",
      actionText: "View Details",
    ),
    Prediction(
      title: "Last Week's Prediction",
      date: "December 9-15, 2024",
      accuracy: 0.87,
      rating: 4.5,
      description:
          "Weekly forecast indicated career advancement and personal growth. Key transits supported professional development initiatives.",
      overallRatingText: "Very Good",
      actionText: "Read More",
    ),
    Prediction(
      title: "Last Month's Prediction",
      date: "November 2024",
      accuracy: 0.78,
      rating: 4.0,
      description:
          "Monthly overview highlighted relationship developments and emotional healing. Venus transit brought harmony in personal connections.",
      overallRatingText: "Good",
      actionText: "View Details",
    ),
    Prediction(
      title: "Yesterday's Prediction",
      date: "December 15, 2024",
      accuracy: 0.92,
      rating: 4.8,
      description:
          "Daily insights revealed opportunities for creative expression and artistic pursuits. Mercury's position enhanced communication skills.",
      overallRatingText: "Excellent",
      actionText: "Read More",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < 360;
    final isSmallScreen = screenWidth < 600;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(
            Icons.arrow_back,
            color: AppTheme.textPrimary,
            size: isVerySmallScreen ? 20 : 24,
          ),
          onPressed: () => NavigationUtils.goBackOrDashboard(context),
        ),
        title: Text(
          'Prediction History',
          style: TextStyle(
            fontSize: isVerySmallScreen
                ? 18
                : isSmallScreen
                    ? 20
                    : 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Handle View All action
            },
            child: Text(
              'View All',
              style: TextStyle(
                fontSize: isVerySmallScreen ? 12 : 14,
                color: AppTheme.secondaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16.0),
        itemCount: mockPredictions.length,
        itemBuilder: (context, index) {
          final prediction = mockPredictions[index];
          return Card(
            margin: EdgeInsets.only(bottom: isVerySmallScreen ? 12 : 16.0),
            elevation: 2,
            shadowColor: Colors.grey.withOpacity(0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                  isVerySmallScreen ? 8 : AppTheme.mediumBorderRadius),
            ),
            child: Padding(
              padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row: Date/Icon on left, Accuracy/Stars on right
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Section: Icon and Date
                      Expanded(
                        flex: 2,
                        child: Row(
                          children: [
                            Container(
                              width: isVerySmallScreen ? 32 : 40,
                              height: isVerySmallScreen ? 32 : 40,
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                    isVerySmallScreen ? 6 : 8.0),
                              ),
                              child: Icon(
                                Icons.calendar_today,
                                color: AppTheme.primaryColor,
                                size: isVerySmallScreen ? 18 : 24,
                              ),
                            ),
                            SizedBox(width: isVerySmallScreen ? 8 : 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    prediction.title,
                                    style: TextStyle(
                                      fontSize: isVerySmallScreen
                                          ? 14
                                          : isSmallScreen
                                              ? 16
                                              : 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: isVerySmallScreen ? 2 : 4),
                                  Text(
                                    prediction.date,
                                    style: TextStyle(
                                      fontSize: isVerySmallScreen
                                          ? 10
                                          : isSmallScreen
                                              ? 12
                                              : 14,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Right Section: Accuracy Badge and Stars
                      Expanded(
                        flex: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: isVerySmallScreen ? 6 : 8,
                                vertical: isVerySmallScreen ? 2 : 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.successColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                    isVerySmallScreen ? 8 : 12),
                              ),
                              child: Text(
                                '${(prediction.accuracy * 100).toInt()}% Accurate',
                                style: TextStyle(
                                  fontSize: isVerySmallScreen ? 10 : 12,
                                  color: AppTheme.successColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            SizedBox(height: isVerySmallScreen ? 6 : 8),
                            StarRating(
                              rating: prediction.rating,
                              size: isVerySmallScreen ? 14 : 16,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: isVerySmallScreen ? 8 : 12),
                  // Description
                  Text(
                    prediction.description,
                    style: TextStyle(
                      fontSize: isVerySmallScreen
                          ? 12
                          : isSmallScreen
                              ? 13
                              : 14,
                      color: AppTheme.textPrimary,
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: isVerySmallScreen ? 8 : 12),
                  // Footer: Overall Rating and Action Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Overall Rating: ${prediction.overallRatingText}',
                        style: TextStyle(
                          fontSize: isVerySmallScreen
                              ? 10
                              : isSmallScreen
                                  ? 12
                                  : 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // Handle action
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          prediction.actionText,
                          style: TextStyle(
                            fontSize: isVerySmallScreen ? 10 : 12,
                            color: AppTheme.secondaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
