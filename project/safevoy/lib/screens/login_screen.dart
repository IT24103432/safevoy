import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import 'main_shell.dart';

class _AuthColors {
  static const primary = Color(0xFF0D3B26);
  static const onPrimary = Color(0xFFFFFFFF);
  static const emeraldAccent = Color(0xFF11613E);
  static const goldAccent = Color(0xFFFBC02D);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceCard = Color(0xFFFFFFFF);
  static const surfaceInput = Color(0xFFF7FAF8);
  static const surfaceMuted = Color(0xFFEFF5F1);
  static const onSurface = Color(0xFF0F1F17);
  static const onSurfaceVariant = Color(0xFF3D5245);
  static const outline = Color(0xFF5C7365);
  static const outlineVariant = Color(0xFFDCE6DF);
  static const outlineInput = Color(0xFFC2D4C8);
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSignInMode = true;
  bool _isPortuguese = false;
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _t(String en, String pt) => _isPortuguese ? pt : en;

  Future<void> _submitAuth() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (!_isSignInMode && name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t('Full name is required', 'Nome completo é obrigatório'))),
      );
      return;
    }

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t('Email and password are required', 'E-mail e senha são obrigatórios'))),
      );
      return;
    }

    if (!email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t('Enter a valid email address', 'Digite um e-mail válido'))),
      );
      return;
    }

    if (!_isSignInMode && password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t('Password must be at least 6 characters', 'A senha deve ter pelo menos 6 caracteres'))),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isSignInMode) {
        final response = await SupabaseService.signInWithEmail(email, password);
        if (response.session != null && mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainShell()),
          );
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_t('Sign in failed: Please check your credentials', 'Falha ao entrar: verifique suas credenciais'))),
          );
        }
      } else {
        final response = await SupabaseService.signUpWithEmail(
          email,
          password,
          name: name,
        );
        if (response.user != null) {
          if (response.session != null) {
            await SupabaseService.syncUserToSupabase(
              id: response.user!.id,
              email: response.user!.email ?? email,
              name: name,
            );
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(_t('Account created! Welcome to SafeVoy.', 'Conta criada! Bem-vindo ao SafeVoy.'))),
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MainShell()),
              );
            }
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  _t(
                    'Account created! Check your email to confirm before signing in.',
                    'Conta criada! Verifique seu e-mail para confirmar antes de entrar.',
                  ),
                ),
              ),
            );
            setState(() => _isSignInMode = true);
          }
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_t('Registration failed: Unable to create account', 'Falha no cadastro: não foi possível criar a conta'))),
          );
        }
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t('Authentication failed: $e', 'Falha na autenticação: $e'))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _signInWithOAuth(OAuthProvider provider) async {
    setState(() => _isLoading = true);
    try {
      await SupabaseService.signInWithOAuth(provider);
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t('Social sign-in unavailable: $e', 'Login social indisponível: $e'))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetEmailController = TextEditingController(text: _emailController.text.trim());
    bool isSending = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: _AuthColors.surfaceCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: _AuthColors.outlineVariant),
              ),
              title: Text(
                _t('Reset Password', 'Redefinir Senha'),
                style: const TextStyle(color: _AuthColors.onSurface, fontWeight: FontWeight.w700),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _t(
                      'Enter your email address and we will send you a password reset link.',
                      'Digite seu e-mail e enviaremos um link para redefinir sua senha.',
                    ),
                    style: const TextStyle(color: _AuthColors.onSurfaceVariant, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: resetEmailController,
                    hint: 'name@voyage.com',
                    icon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSending ? null : () => Navigator.pop(dialogContext),
                  child: Text(
                    _t('Cancel', 'Cancelar'),
                    style: const TextStyle(color: _AuthColors.outline),
                  ),
                ),
                ElevatedButton(
                  onPressed: isSending
                      ? null
                      : () async {
                          final email = resetEmailController.text.trim();
                          if (email.isEmpty || !email.contains('@')) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(content: Text(_t('Please enter a valid email address', 'Digite um e-mail válido'))),
                            );
                            return;
                          }
                          setDialogState(() => isSending = true);
                          try {
                            await SupabaseService.sendPasswordResetEmail(email);
                            if (dialogContext.mounted) Navigator.pop(dialogContext);
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    _t(
                                      'Password reset email sent to $email',
                                      'E-mail de redefinição enviado para $email',
                                    ),
                                  ),
                                ),
                              );
                            }
                          } on AuthException catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(content: Text(e.message)),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                SnackBar(content: Text(_t('Failed to send reset email: $e', 'Erro ao enviar e-mail: $e'))),
                              );
                            }
                          } finally {
                            if (dialogContext.mounted) {
                              setDialogState(() => isSending = false);
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _AuthColors.primary,
                    foregroundColor: _AuthColors.onPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: isSending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          _t('Send Link', 'Enviar Link'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
    resetEmailController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AuthColors.surface,
      body: Column(
        children: [
          _buildTopHeader(),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildBrandLockup(),
                      const SizedBox(height: 16),
                      _buildAuthCard(),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _buildTrustFooter(),
        ],
      ),
    );
  }

  Widget _buildTopHeader() {
    return Container(
      width: double.infinity,
      color: _AuthColors.primary,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.35,
              child: Image.asset(
                'assets/auth_header_bg.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _AuthColors.primary.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: _AuthColors.onPrimary.withValues(alpha: 0.2)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.explore, size: 16, color: _AuthColors.goldAccent),
                        SizedBox(width: 4),
                        Text(
                          'Rio de Janeiro',
                          style: TextStyle(
                            color: _AuthColors.onPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _AuthColors.primary.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: _AuthColors.onPrimary.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildLangOption('EN', !_isPortuguese, () => setState(() => _isPortuguese = false)),
                        _buildLangOption('PT-BR', _isPortuguese, () => setState(() => _isPortuguese = true)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLangOption(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? _AuthColors.surfaceCard : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? _AuthColors.primary : _AuthColors.onPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  Widget _buildBrandLockup() {
    return Image.asset(
      'assets/logo.png',
      height: 150,
      fit: BoxFit.contain,
    );
  }

  Widget _buildAuthCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _AuthColors.surfaceCard,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _AuthColors.outlineVariant),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140B2D48),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
          BoxShadow(
            color: Color(0x0A0B2D48),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Segmented Mode Switcher
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: _AuthColors.surfaceMuted,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _AuthColors.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildModeTab(
                    label: _t('Sign In', 'Entrar'),
                    active: _isSignInMode,
                    onTap: () => setState(() => _isSignInMode = true),
                  ),
                ),
                Expanded(
                  child: _buildModeTab(
                    label: _t('Create Account', 'Criar Conta'),
                    active: !_isSignInMode,
                    onTap: () => setState(() => _isSignInMode = false),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Full Name (Create Account only)
          if (!_isSignInMode) ...[
            _buildFieldLabel(_t('Full name', 'Nome completo')),
            const SizedBox(height: 4),
            _buildTextField(
              controller: _nameController,
              hint: 'Clara Mendes',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
          ],

          // Email Field
          _buildFieldLabel(_t('Email address', 'E-mail')),
          const SizedBox(height: 4),
          _buildTextField(
            controller: _emailController,
            hint: 'name@voyage.com',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),

          // Password Field
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildFieldLabel(_t('Password', 'Senha')),
              if (_isSignInMode)
                TextButton(
                  onPressed: _isLoading ? null : _showForgotPasswordDialog,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    _t('Forgot password?', 'Esqueceu a senha?'),
                    style: const TextStyle(
                      color: _AuthColors.emeraldAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          _buildTextField(
            controller: _passwordController,
            hint: _t('Enter your password', 'Digite sua senha'),
            icon: Icons.lock_outline,
            obscure: _obscurePassword,
            isPassword: true,
            onTogglePassword: () => setState(() => _obscurePassword = !_obscurePassword),
          ),
          const SizedBox(height: 16),

          // Primary CTA
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submitAuth,
              style: ElevatedButton.styleFrom(
                backgroundColor: _AuthColors.primary,
                foregroundColor: _AuthColors.onPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isSignInMode
                              ? _t('Explore Brazil Safely', 'Explorar o Brasil com Segurança')
                              : _t('Create SafeVoy Account', 'Criar Conta SafeVoy'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 20, color: _AuthColors.goldAccent),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),

          // Divider
          Row(
            children: [
              const Expanded(child: Divider(color: _AuthColors.outlineVariant, thickness: 1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  _t('or continue with', 'ou continue com'),
                  style: const TextStyle(
                    color: _AuthColors.outline,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const Expanded(child: Divider(color: _AuthColors.outlineVariant, thickness: 1)),
            ],
          ),
          const SizedBox(height: 16),

          // Social Sign-In
          Row(
            children: [
              Expanded(
                child: _buildSocialBtn(
                  label: 'Google',
                  icon: _googleIcon(),
                  onTap: () => _signInWithOAuth(OAuthProvider.google),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSocialBtn(
                  label: 'Apple',
                  icon: const Icon(Icons.apple, color: _AuthColors.onSurface, size: 20),
                  onTap: () => _signInWithOAuth(OAuthProvider.apple),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        constraints: const BoxConstraints(minHeight: 40),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: active ? _AuthColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? _AuthColors.onPrimary : _AuthColors.onSurfaceVariant,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: _AuthColors.onSurface,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    bool isPassword = false,
    VoidCallback? onTogglePassword,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(
        color: _AuthColors.onSurface,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _AuthColors.outline, fontSize: 14),
        filled: true,
        fillColor: _AuthColors.surfaceInput,
        prefixIcon: Icon(icon, color: _AuthColors.outline, size: 20),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: _AuthColors.outline,
                  size: 20,
                ),
                onPressed: onTogglePassword,
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _AuthColors.outlineInput),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _AuthColors.outlineInput),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _AuthColors.emeraldAccent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }

  Widget _buildSocialBtn({
    required String label,
    required Widget icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: _isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: _AuthColors.surfaceInput,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _AuthColors.outlineInput),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: _AuthColors.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _googleIcon() {
    return Container(
      width: 18,
      height: 18,
      alignment: Alignment.center,
      child: const Text(
        'G',
        style: TextStyle(
          color: Color(0xFFEA4335),
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildTrustFooter() {
    return Container(
      width: double.infinity,
      color: _AuthColors.primary,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.30,
              child: Image.asset(
                'assets/auth_footer_bg.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.verified_user_outlined, size: 16, color: _AuthColors.goldAccent),
                  const SizedBox(width: 8),
                  Text(
                    _t('ENCRYPTED END-TO-END', 'CRIPTOGRAFIA DE PONTA A PONTA'),
                    style: const TextStyle(
                      color: _AuthColors.onPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
