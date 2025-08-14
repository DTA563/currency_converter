import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/currency_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/currency_card.dart';
import '../widgets/amount_input.dart';
import '../widgets/swap_button.dart';
import '../widgets/currency_selector.dart';
import '../widgets/theme_toggle_button.dart';

class CurrencyConverterScreen extends StatefulWidget {
  const CurrencyConverterScreen({super.key});

  @override
  State<CurrencyConverterScreen> createState() => _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends State<CurrencyConverterScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CurrencyProvider>().loadCurrencies();
    });
  }

  void _showCurrencySelector(bool isFromCurrency) {
    HapticFeedback.lightImpact();
    final provider = context.read<CurrencyProvider>();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => CurrencySelector(
          currencies: provider.availableCurrencies,
          selectedCurrency: isFromCurrency ? provider.fromCurrency : provider.toCurrency,
          onCurrencySelected: (currency) {
            if (isFromCurrency) {
              provider.setFromCurrency(currency);
            } else {
              provider.setToCurrency(currency);
            }
          },
          getCurrencyName: provider.getCurrencyName,
          getCurrencyFlag: provider.getCurrencyFlag,
          getCurrencyCountry: provider.getCurrencyCountry,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: const [
          ThemeToggleButton(),
        ],
      ),
      floatingActionButton: Consumer<CurrencyProvider>(
        builder: (context, provider, child) {
          if (provider.currencies.isEmpty) return const SizedBox.shrink();
          
          return FloatingActionButton(
            onPressed: provider.isLoading ? null : provider.loadCurrencies,
            backgroundColor: Colors.blue.shade600,
            child: provider.isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.refresh, color: Colors.white),
          ).animate()
            .scale(duration: 600.ms, delay: 1000.ms)
            .fadeIn(duration: 600.ms, delay: 1000.ms);
        },
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppThemes.getBackgroundGradient(isDark),
        ),
        child: SafeArea(
          child: Consumer<CurrencyProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading && provider.currencies.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2D2D2D) : Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
                            strokeWidth: 3,
                          ),
                        ),
                      ).animate(onPlay: (controller) => controller.repeat())
                        .rotate(duration: 2000.ms),
                      const SizedBox(height: 24),
                      Text(
                        'Loading currencies...',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppThemes.getTextColor(isDark),
                        ),
                      ).animate()
                        .fadeIn(duration: 800.ms)
                        .slideY(begin: 0.3, duration: 800.ms),
                      const SizedBox(height: 8),
                      Text(
                        'Getting latest exchange rates',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppThemes.getSubtitleColor(isDark),
                        ),
                      ).animate()
                        .fadeIn(duration: 800.ms, delay: 200.ms)
                        .slideY(begin: 0.3, duration: 800.ms, delay: 200.ms),
                    ],
                  ),
                );
              }

              if (provider.error != null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading currencies',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          provider.error!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: provider.loadCurrencies,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: provider.loadCurrencies,
                color: Colors.blue.shade600,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                  // Header
                  SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                      child: Column(
                        children: [
                          Text(
                            'Currency Converter',
                            style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppThemes.getTextColor(isDark),
                            ),
                          ).animate()
                            .fadeIn(duration: 600.ms)
                            .slideY(begin: -0.3, duration: 600.ms),
                          const SizedBox(height: 8),
                          Consumer<CurrencyProvider>(
                            builder: (context, provider, child) {
                              return Text(
                                provider.currencies.isNotEmpty 
                                    ? 'Tap currencies to change • Pull to refresh'
                                    : 'Real-time exchange rates',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: AppThemes.getSubtitleColor(isDark),
                                ),
                                textAlign: TextAlign.center,
                              );
                            },
                          ).animate()
                            .fadeIn(duration: 600.ms, delay: 200.ms)
                            .slideY(begin: -0.3, duration: 600.ms, delay: 200.ms),
                        ],
                      ),
                    ),
                  ),

                  // Main Content
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      children: [
                        // Amount Input
                        AmountInput(
                          amount: provider.amount,
                          onAmountChanged: provider.setAmount,
                        ),

                        // From Currency Card
                        CurrencyCard(
                          title: 'From',
                          currencyCode: provider.fromCurrency,
                          currencyName: provider.getCurrencyName(provider.fromCurrency),
                          currencyFlag: provider.getCurrencyFlag(provider.fromCurrency),
                          amount: provider.amount,
                          onTap: () => _showCurrencySelector(true),
                          isFrom: true,
                        ),

                        // Swap Button
                        SwapButton(
                          onSwap: provider.swapCurrencies,
                        ),

                        // To Currency Card
                        CurrencyCard(
                          title: 'To',
                          currencyCode: provider.toCurrency,
                          currencyName: provider.getCurrencyName(provider.toCurrency),
                          currencyFlag: provider.getCurrencyFlag(provider.toCurrency),
                          amount: provider.convertedAmount,
                          onTap: () => _showCurrencySelector(false),
                          isFrom: false,
                        ),

                        const Spacer(),

                        // Bottom padding for floating action button
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}