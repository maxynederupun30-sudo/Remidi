  import 'package:flutter/material.dart';

  import 'services.dart';
  import 'widgets.dart';
  import 'welcome.dart';

  class RegisterScreen extends StatefulWidget {
    const RegisterScreen({super.key});

    @override
    State<RegisterScreen> createState() => _RegisterScreenState();
  }

  class _RegisterScreenState extends State<RegisterScreen> {
    final nameC = TextEditingController();
    final emailC = TextEditingController();
    final passC = TextEditingController();

    final AuthService auth = AuthService();
    final SessionService session = SessionService();

    bool loading = false;

    void register() async {
      setState(() => loading = true);

      final res = await auth.register(
        name: nameC.text,
        email: emailC.text,
        password: passC.text,
      );

      setState(() => loading = false);

      if (res == null) {
        await session.saveLogin();

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const WelcomeScreen(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res)),
        );
      }
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                const SizedBox(height: 20),
                const Center(child: AppLogo(size: 100)),
                const SizedBox(height: 20),

                const Text(
                  "Register",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 20),

                CustomTextField(
                  controller: nameC,
                  hint: "Nama",
                  icon: Icons.person,
                ),

                const SizedBox(height: 12),

                CustomTextField(
                  controller: emailC,
                  hint: "Email",
                  icon: Icons.email,
                ),

                const SizedBox(height: 12),

                CustomTextField(
                  controller: passC,
                  hint: "Password",
                  icon: Icons.lock,
                  obscureText: true,
                ),

                const SizedBox(height: 20),

                loading
                    ? const LoadingWidget()
                    : PrimaryButton(
                        title: "Daftar",
                        onPressed: register,
                      ),

                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("Sudah punya akun? Login"),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  // ================= LOGIN =================

  class LoginScreen extends StatefulWidget {
    const LoginScreen({super.key});

    @override
    State<LoginScreen> createState() => _LoginScreenState();
  }

  class _LoginScreenState extends State<LoginScreen> {
    final emailC = TextEditingController();
    final passC = TextEditingController();

    final AuthService auth = AuthService();
    final SessionService session = SessionService();

    bool loading = false;

    void login() async {
      setState(() => loading = true);

      final res = await auth.login(
        email: emailC.text,
        password: passC.text,
      );

      setState(() => loading = false);

      if (res == null) {
        await session.saveLogin();

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const WelcomeScreen(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res)),
        );
      }
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                const SizedBox(height: 30),
                const Center(child: AppLogo(size: 100)),

                const SizedBox(height: 20),

                const Text(
                  "Login",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                CustomTextField(
                  controller: emailC,
                  hint: "Email",
                  icon: Icons.email,
                ),

                const SizedBox(height: 12),

                CustomTextField(
                  controller: passC,
                  hint: "Password",
                  icon: Icons.lock,
                  obscureText: true,
                ),

                const SizedBox(height: 10),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const ForgotPasswordScreen(),
                        ),
                      );
                    },
                    child: const Text("Forgot Password?"),
                  ),
                ),

                const SizedBox(height: 10),

                loading
                    ? const LoadingWidget()
                    : PrimaryButton(
                        title: "Login",
                        onPressed: login,
                      ),

                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const RegisterScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    "Belum punya akun? Daftar",
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  // ================= FORGOT PASSWORD =================

  class ForgotPasswordScreen extends StatefulWidget {
    const ForgotPasswordScreen({super.key});

    @override
    State<ForgotPasswordScreen> createState() =>
        _ForgotPasswordScreenState();
  }

  class _ForgotPasswordScreenState
      extends State<ForgotPasswordScreen> {
    final emailC = TextEditingController();
    final AuthService auth = AuthService();

    bool loading = false;

    void sendReset() async {
      setState(() => loading = true);

      final res = await auth.resetPassword(emailC.text);

      setState(() => loading = false);

      if (res == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Email reset terkirim"),
          ),
        );

        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res)),
        );
      }
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Forgot Password"),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 20),

              CustomTextField(
                controller: emailC,
                hint: "Email",
                icon: Icons.email,
              ),

              const SizedBox(height: 20),

              loading
                  ? const LoadingWidget()
                  : PrimaryButton(
                      title: "Send to Email",
                      onPressed: sendReset,
                    ),
            ],
          ),
        ),
      );
    }
  }