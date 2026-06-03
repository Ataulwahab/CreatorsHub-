import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/app_state.dart';
import '../widgets/custom_widgets.dart';
import 'upload_screen.dart';
import 'select_platforms_screen.dart';
import 'results_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _pageTransitionController;

  @override
  void initState() {
    super.initState();
    _pageTransitionController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _pageTransitionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: AppColors.deepCharcoal,
      body: SafeArea(
        child: Stack(
          children: [
            // Main Content
            Column(
              children: [
                Expanded(
                  child: _buildCurrentScreen(appState),
                ),
                // Bottom Navigation Bar
                _buildBottomNavBar(context, appState),
              ],
            ),

            // Loading Overlay
            if (appState.isGenerating)
              LoadingOverlay(statusText: appState.generationStatus),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentScreen(AppState appState) {
    switch (appState.currentScreen) {
      case AppScreen.upload:
        return const UploadScreen();
      case AppScreen.select:
        return const SelectPlatformsScreen();
      case AppScreen.generating:
        return const SizedBox(); // Handled by overlay
      case AppScreen.results:
        return const ResultsScreen();
    }
  }

  Widget _buildBottomNavBar(BuildContext context, AppState appState) {
    final canGoBack = appState.currentScreen != AppScreen.upload;
    final selectedCount = appState.selectedPlatformCount;
    final canProceed = appState.currentScreen == AppScreen.select
        ? appState.activeMedia != null && selectedCount > 0
        : true;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkGray,
        border: Border(
          top: BorderSide(color: AppColors.mediumGray),
        ),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      child: Row(
        children: [
          // Back Button
          if (canGoBack)
            GestureDetector(
              onTap: appState.previousScreen,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.mediumGray,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    color: AppColors.electricPurple,
                    size: 20,
                  ),
                ),
              ),
            )
          else
            SizedBox(width: 48),

          const SizedBox(width: 12),

          // Status Info
          if (appState.currentScreen == AppScreen.select)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Selected Platforms',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.electricPurple,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(
                          child: Text(
                            '$selectedCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        selectedCount == 1 ? 'platform' : 'platforms',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            const Spacer(),

          const SizedBox(width: 12),

          // Next/Action Button
          GestureDetector(
            onTap: canProceed ? appState.nextScreen : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: canProceed
                    ? AppColors.electricPurple
                    : AppColors.mediumGray,
                borderRadius: BorderRadius.circular(8),
                boxShadow: canProceed
                    ? [
                        BoxShadow(
                          color: AppColors.electricPurple.withOpacity(0.3),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ]
                    : [],
              ),
              child: Text(
                _getActionButtonText(appState.currentScreen),
                style: TextStyle(
                  color: canProceed
                      ? Colors.white
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getActionButtonText(AppScreen screen) {
    switch (screen) {
      case AppScreen.upload:
        return 'Next';
      case AppScreen.select:
        return 'Generate';
      case AppScreen.generating:
        return 'Generating...';
      case AppScreen.results:
        return 'Done';
    }
  }
}