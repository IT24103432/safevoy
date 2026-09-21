import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  final Function(int) onNavTap;
  const HomeScreen({super.key, required this.onNavTap});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildTopBar(),
              const SizedBox(height: 20),
              _buildBadge(),
              const SizedBox(height: 14),
              _buildHeading(),
              const SizedBox(height: 20),
              _buildCTAButtons(context),
              const SizedBox(height: 24),
              _buildHeroImage(),
              const SizedBox(height: 32),
              _buildPillarsHeader(),
              const SizedBox(height: 16),
              _buildTranslationCard(),
              const SizedBox(height: 12),
              _buildFairPriceCard(),
              const SizedBox(height: 12),
              _buildScamMapCard(),
              const SizedBox(height: 12),
              _buildLearningCard(),
              const SizedBox(height: 32),
              _buildBottomCTA(context),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          width: 26, height: 26,
          decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(6)),
          child: const Icon(Icons.shield, color: Colors.black, size: 14),
        ),
        const SizedBox(width: 8),
        const Text('SafeVoy', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
      ],
    );
  }

  Widget _buildBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.green.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.green, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          const Text('TRAVEL WITH CONFIDENCE', style: TextStyle(color: AppColors.green, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
        ],
      ),
    );
  }

  Widget _buildHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Navigate the\nworld like a\nlocal expert.', style: TextStyle(color: AppColors.textPrimary, fontSize: 34, fontWeight: FontWeight.w800, height: 1.1, letterSpacing: -0.8)),
        const SizedBox(height: 12),
        const Text('SafeVoy protects your journey with real-time data, instant translation, and fair price insights. Inspired by Brazilian hospitality and vigilance.', style: TextStyle(color: AppColors.textMuted, fontSize: 14, height: 1.6)),
      ],
    );
  }

  Widget _buildCTAButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity, height: 50,
          child: ElevatedButton(
            onPressed: () => onNavTap(0),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4E8D8), foregroundColor: Colors.black, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Get Started', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity, height: 50,
          child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.textPrimary, side: const BorderSide(color: AppColors.border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Learn More', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          Container(
            height: 180, width: double.infinity,
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1A3A2A), Color(0xFF0A1510)])),
            child: const Center(child: Icon(Icons.landscape, color: Color(0xFF2A5A3A), size: 60)),
          ),
          Positioned.fill(child: Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xDD000000)])))),
          Positioned(
            bottom: 12, left: 12,
            child: Row(
              children: [
                Container(width: 28, height: 28, decoration: BoxDecoration(color: AppColors.green.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.green.withValues(alpha: 0.4))), child: const Icon(Icons.location_on, color: AppColors.green, size: 14)),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Verified Safe Zone', style: TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
                    Text('Copacabana — Reported 2m ago', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPillarsHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text('Four Pillars of Safety', style: TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
        SizedBox(height: 6),
        Text('Engineered for immediate utility and professional reliability.', style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.5)),
      ],
    );
  }

  Widget _buildTranslationCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.cardPurple, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF2A2740), width: 0.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF2A275A), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.translate, color: Color(0xFF818CF8), size: 20)),
          const SizedBox(height: 14),
          const Text('Real-time Translation', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text('Break language barriers instantly with voice and text translation tuned for local dialects.', style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.5)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF16133A), borderRadius: BorderRadius.circular(10)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
              Text('"How much does this cost?"', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              SizedBox(height: 4),
              Text('"Quanto custa isso?"', style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildFairPriceCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border, width: 0.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF2A2010), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.monetization_on_outlined, color: AppColors.yellow, size: 20)),
          const SizedBox(height: 14),
          const Text('Fair Price Detection', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text('Know if you\'re getting the local price or the "tourist tax" in seconds.', style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.5)),
          const SizedBox(height: 14),
          Row(children: [
            _tag('Trusted', AppColors.darkGreen, AppColors.green),
            const SizedBox(width: 8),
            _tag('Overpriced', AppColors.redDark, AppColors.red),
          ]),
        ],
      ),
    );
  }

  Widget _buildScamMapCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border, width: 0.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.forestGreen, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.location_on_outlined, color: AppColors.green, size: 20)),
          const SizedBox(height: 14),
          const Text('Scam Hotspot Map', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text('Avoid common street scams with crowdsourced, verified safety alerts updated live.', style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.5)),
          const SizedBox(height: 14),
          Container(height: 80, decoration: BoxDecoration(color: const Color(0xFF1A2520), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)), child: const Center(child: Icon(Icons.map_outlined, color: Color(0xFF3A5A3A), size: 32))),
        ],
      ),
    );
  }

  Widget _buildLearningCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border, width: 0.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.forestGreen, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.school_outlined, color: AppColors.green, size: 20)),
          const SizedBox(height: 14),
          const Text('Passive Learning', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text('Pick up essential phrases automatically as you use the app, building your local confidence.', style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.5)),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [
            Text('Daily Progress', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            Text('85%', style: TextStyle(color: AppColors.green, fontSize: 12, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 8),
          ClipRRect(borderRadius: BorderRadius.circular(4), child: const LinearProgressIndicator(value: 0.85, backgroundColor: Color(0xFF2A2F2A), valueColor: AlwaysStoppedAnimation<Color>(AppColors.yellow), minHeight: 6)),
        ],
      ),
    );
  }

  Widget _buildBottomCTA(BuildContext context) {
    return Column(
      children: [
        const Text('Ready for a safer voyage?', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        const Text('Join thousands of travelers who trust SafeVoy to navigate unfamiliar cities with the wisdom of a local guide.', style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.5), textAlign: TextAlign.center),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity, height: 52,
          child: OutlinedButton(
            onPressed: () => onNavTap(0),
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.green, side: const BorderSide(color: Color(0xFF2A5A3A), width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('Get Started for Free', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              SizedBox(width: 6),
              Icon(Icons.arrow_forward, size: 16),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        const Text('NO CREDIT CARD REQUIRED  ·  24/7 SECURITY SUPPORT', style: TextStyle(color: AppColors.textMuted, fontSize: 10, letterSpacing: 0.5), textAlign: TextAlign.center),
      ],
    );
  }

  Widget _tag(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}