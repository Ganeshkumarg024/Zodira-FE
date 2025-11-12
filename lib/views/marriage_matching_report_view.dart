import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// Import models
import '../models/marriage_matching_models.dart';

// Import providers
import '../providers/marriage_matching_provider.dart';

// Import widgets
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';

// Import theme
import '../theme/app_theme.dart';
import '../utils/navigation_utils.dart';

class MarriageMatchingReportView extends StatefulWidget {
  const MarriageMatchingReportView({super.key});

  @override
  State<MarriageMatchingReportView> createState() =>
      _MarriageMatchingReportViewState();
}

class _MarriageMatchingReportViewState
    extends State<MarriageMatchingReportView> {
  @override
  Widget build(BuildContext context) {
    return Consumer<MarriageMatchingProvider>(
      builder: (context, provider, child) {
        if (provider.currentMatch == null) {
          return Scaffold(
            body: const Center(
              child: Text('No match data available'),
            ),
          );
        }

        final match = provider.currentMatch!;
        return Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(match),
                _buildCompatibilityOverview(match),
                _buildDetailedAnalysis(match),
                if (provider.aiAnalysis != null)
                  _buildAiNarrative(provider.aiAnalysis!),
                _buildRecommendations(match),
                _buildActionButtons(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(MarriageMatch match) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: SafeArea(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => NavigationUtils.goBackOrDashboard(context),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                Text(
                  'Compatibility Report',
                  style: AppTheme.titleLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    FontAwesomeIcons.share,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildProfileCard(match.maleProfile, Colors.blue),
                const SizedBox(width: 16),
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: AppTheme.pinkGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    FontAwesomeIcons.heart,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                _buildProfileCard(match.femaleProfile, AppTheme.pinkColor),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${match.overallScore}/36 Gunas',
              style: AppTheme.displayMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              match.overallScore >= 18 ? 'Excellent Match!' : 'Needs Review',
              style: AppTheme.titleMedium.copyWith(
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompatibilityOverview(MarriageMatch match) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: CustomCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Compatibility Overview',
              style: AppTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildCompatibilityMeter('Overall Match', match.overallScore / 36),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildAspectScore('Mental', match.mentalCompatibility),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildAspectScore(
                      'Physical', match.physicalCompatibility),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildAspectScore(
                      'Emotional', match.emotionalCompatibility),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedAnalysis(MarriageMatch match) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detailed Analysis',
            style: AppTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _buildGunaBreakdown(match),
          const SizedBox(height: 16),
          _buildDoshaAnalysis(match),
        ],
      ),
    );
  }

  Widget _buildRecommendations(MarriageMatch match) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: CustomCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recommendations',
              style: AppTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            if (match.overallScore >= 18) ...[
              _buildRecommendationItem(
                FontAwesomeIcons.checkCircle,
                'Excellent Match',
                'This is a highly compatible match with strong potential for a successful marriage.',
                AppTheme.successColor,
              ),
            ] else ...[
              _buildRecommendationItem(
                FontAwesomeIcons.exclamationTriangle,
                'Needs Attention',
                'Some aspects need improvement. Consider consulting an astrologer for remedies.',
                AppTheme.warningColor,
              ),
            ],
            const SizedBox(height: 12),
            _buildRecommendationItem(
              FontAwesomeIcons.pray,
              'Suggested Remedies',
              'Perform specific pujas and wear recommended gemstones for better harmony.',
              AppTheme.primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Row(
        children: [
          Expanded(
            child: CustomButton(
              text: 'Save Report',
              onPressed: () {},
              icon: Icons.bookmark_border,
              variant: ButtonVariant.outline,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: CustomButton(
              text: 'Share',
              onPressed: () {},
              icon: Icons.share,
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods
  Widget _buildProfileCard(MarriagePersonProfile profile, Color color) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: Icon(
            profile.gender == Gender.male
                ? FontAwesomeIcons.mars
                : FontAwesomeIcons.venus,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          profile.name,
          style: AppTheme.bodyMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          profile.zodiacSign ?? 'Unknown',
          style: AppTheme.bodySmall.copyWith(
            color: Colors.white.withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildCompatibilityMeter(String label, double percentage) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTheme.titleSmall.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${(percentage * 100).toInt()}%',
              style: AppTheme.titleSmall.copyWith(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: percentage,
            child: Container(
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAspectScore(String label, double score) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            '${(score * 100).toInt()}%',
            style: AppTheme.titleMedium.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGunaBreakdown(MarriageMatch match) {
    return CustomCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '36 Guna Matching',
            style: AppTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _buildGunaItem('Varna (Caste)', match.varnaScore, 1),
          const SizedBox(height: 12),
          _buildGunaItem('Vashya (Attraction)', match.vashyaScore, 2),
          const SizedBox(height: 12),
          _buildGunaItem('Tara (Star)', match.taraScore, 3),
          const SizedBox(height: 12),
          _buildGunaItem('Yoni (Nature)', match.yoniScore, 4),
          const SizedBox(height: 12),
          _buildGunaItem('Graha Maitri (Friendship)', match.grahaMaitriScore, 5),
          const SizedBox(height: 12),
          _buildGunaItem('Gana (Temperament)', match.ganaScore, 6),
          const SizedBox(height: 12),
          _buildGunaItem('Bhakoot (Love)', match.bhakootScore, 7),
          const SizedBox(height: 12),
          _buildGunaItem('Nadi (Health)', match.nadiScore, 8),
        ],
      ),
    );
  }

  Widget _buildGunaItem(String label, int score, int maxScore) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTheme.bodyMedium,
        ),
        Row(
          children: [
            Text(
              '$score/$maxScore',
              style: AppTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: score == maxScore
                    ? AppTheme.successColor
                    : AppTheme.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              score == maxScore
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: score == maxScore
                  ? AppTheme.successColor
                  : AppTheme.textSecondary,
              size: 16,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDoshaAnalysis(MarriageMatch match) {
    return CustomCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manglik Dosha Analysis',
            style: AppTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: match.hasManglikDosha
                  ? AppTheme.errorColor.withOpacity(0.1)
                  : AppTheme.successColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: match.hasManglikDosha
                    ? AppTheme.errorColor
                    : AppTheme.successColor,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  match.hasManglikDosha
                      ? FontAwesomeIcons.exclamationTriangle
                      : FontAwesomeIcons.checkCircle,
                  color: match.hasManglikDosha
                      ? AppTheme.errorColor
                      : AppTheme.successColor,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        match.hasManglikDosha
                            ? 'Manglik Dosha Present'
                            : 'No Manglik Dosha',
                        style: AppTheme.titleSmall.copyWith(
                          fontWeight: FontWeight.bold,
                          color: match.hasManglikDosha
                              ? AppTheme.errorColor
                              : AppTheme.successColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        match.hasManglikDosha
                            ? 'Remedies are recommended to neutralize the dosha effects.'
                            : 'No dosha-related concerns found in this matching.',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationItem(
      IconData icon, String title, String description, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            icon,
            color: color,
            size: 16,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.titleSmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAiNarrative(String analysis) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: CustomCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'AI Marriage Prediction Match',
                  style: AppTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 12),
            SelectableText(
              analysis,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
