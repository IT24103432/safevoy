import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TranslationScreen extends StatefulWidget {
  final Function(int) onNavTap;
  const TranslationScreen({super.key, required this.onNavTap});

  @override
  State<TranslationScreen> createState() => _TranslationScreenState();
}

class _TranslationScreenState extends State<TranslationScreen> {
  bool _footballSlangMode = true;
  bool _showPriceAlert = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            if (_showPriceAlert) _buildPriceAlert(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    _buildVendorBubble(),
                    const SizedBox(height: 12),
                    _buildTravelerBubble(),
                    const SizedBox(height: 12),
                    _buildSuggestionChip(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            _buildFootballToggle(),
            _buildVoiceBar(),
            _buildActionRow(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            Container(width: 26, height: 26, decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(6)), child: const Icon(Icons.shield, color: Colors.black, size: 14)),
            const SizedBox(width: 8),
            const Text('SafeVoy', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
          ]),
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.border, width: 1.5), color: const Color(0xFF2A3A2A)),
            child: const Icon(Icons.person, color: AppColors.textMuted, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceAlert() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(16)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 44, height: 44, decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.12), shape: BoxShape.circle), child: const Icon(Icons.monetization_on_outlined, color: Colors.black, size: 22)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                Text('FAIR PRICE ALERT', style: TextStyle(color: Colors.black54, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                SizedBox(height: 4),
                Text("Standard price for 'Coconut Water' is R\$ 8 - 12. You are being quoted R\$ 25.", style: TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.w700, height: 1.4)),
              ]),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => setState(() => _showPriceAlert = false),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)),
                child: const Text('Verify', style: TextStyle(color: AppColors.yellow, fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVendorBubble() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border, width: 0.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('VENDOR • MARKET STALL #42', style: TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
        const SizedBox(height: 12),
        const Text('Olá, turista! Água de coco bem gelada por 25 reais hoje. Coisa fina!', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600, height: 1.4)),
        const SizedBox(height: 8),
        const Text('"Hello traveler! Cold coconut water for 25 reais today. High quality!"', style: TextStyle(color: AppColors.textItalic, fontSize: 13, fontStyle: FontStyle.italic, height: 1.4)),
      ]),
    );
  }

  Widget _buildTravelerBubble() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.bubbleGreen, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF2A4A3A), width: 0.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Align(alignment: Alignment.centerRight, child: Text('YOU • TRAVELER', style: TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.8))),
        const SizedBox(height: 12),
        const Text("No way, that's too expensive.\nMy app says it should be much less.", style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600, height: 1.4)),
        const SizedBox(height: 8),
        const Text('"De jeito nenhum, isso é muito caro. Meu aplicativo diz que deveria ser bem menos."', style: TextStyle(color: AppColors.textItalic, fontSize: 13, fontStyle: FontStyle.italic, height: 1.4)),
      ]),
    );
  }

  Widget _buildSuggestionChip() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: AppColors.forestGreen, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF2A5A3A), width: 0.5)),
      child: Row(children: const [
        Icon(Icons.lightbulb_outline, color: AppColors.green, size: 16),
        SizedBox(width: 8),
        Text('Suggestion: Ask for "Preço do local"', style: TextStyle(color: AppColors.green, fontSize: 13, fontWeight: FontWeight.w500)),
      ]),
    );
  }

  Widget _buildFootballToggle() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: AppColors.cardDark, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border, width: 0.5)),
      child: Row(children: [
        Container(width: 32, height: 32, decoration: BoxDecoration(color: AppColors.forestGreen, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.sports_soccer, color: AppColors.textMuted, size: 16)),
        const SizedBox(width: 12),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Football Slang Mode', style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
          Text('Make your Portuguese more authentic', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
        ])),
        Switch(value: _footballSlangMode, onChanged: (val) => setState(() => _footballSlangMode = val), activeThumbColor: AppColors.green, activeTrackColor: AppColors.darkGreen, inactiveThumbColor: AppColors.textMuted, inactiveTrackColor: const Color(0xFF2A2F2A)),
      ]),
    );
  }

  Widget _buildVoiceBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: AppColors.cardDark, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border, width: 0.5)),
      child: Row(children: [
        const Expanded(child: Text("Tap 'Listen' to start translating...", style: TextStyle(color: AppColors.textMuted, fontSize: 14, fontStyle: FontStyle.italic))),
        const SizedBox(width: 12),
        Container(width: 52, height: 52, decoration: const BoxDecoration(color: AppColors.yellow, shape: BoxShape.circle), child: const Icon(Icons.mic, color: Colors.black, size: 24)),
      ]),
    );
  }

  Widget _buildActionRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _actionItem(Icons.camera_alt_outlined, 'Scan Sign'),
          _actionItem(Icons.keyboard_outlined, 'Type'),
          _actionItem(Icons.history, 'History'),
        ],
      ),
    );
  }

  Widget _actionItem(IconData icon, String label) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: AppColors.textMuted, size: 22),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w500)),
    ]);
  }
}