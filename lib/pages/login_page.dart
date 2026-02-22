import 'package:flutter/material.dart';

import '../state/user_store.dart';
import 'customer_dashboard.dart';
import 'dashboard_page.dart';
import 'station_dashboard.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const Color skyBlue = Color(0xFF4FC3F7);

  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController(); // email OR admin/station
  final _passwordCtrl = TextEditingController();

  bool _hidePassword = true;
  bool _loading = false;

  // ✅ Demo staff accounts
  static const Map<String, String> demoAccounts = {
    "admin": "1234",
    "station": "1234",
  };

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  void _goToRoleDashboard(String username, UserRole role) {
    final page = (role == UserRole.customer)
        ? CustomerDashboard(username: username)
        : StationDashboard(username: username);

    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _login() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 300));

    final uRaw = _usernameCtrl.text.trim();
    final u = uRaw.toLowerCase();
    final p = _passwordCtrl.text;

    // =========================
    // 1) STAFF LOGIN (admin/station)
    // =========================
    final staffPass = demoAccounts[u];
    if (staffPass != null) {
      if (p != staffPass) {
        if (!mounted) return;
        _toast("Invalid username or password");
        setState(() => _loading = false);
        return;
      }

      if (!mounted) return;

      if (u == "station") {
        UserStore.setRole(u, UserRole.station);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => StationDashboard(username: uRaw)),
        );
      } else {
        // admin
        final savedRole = UserStore.getRole(u);
        if (savedRole != null) {
          _goToRoleDashboard(uRaw, savedRole);
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => DashboardPage(username: uRaw)),
          );
        }
      }

      if (mounted) setState(() => _loading = false);
      return;
    }

    // =========================
    // 2) CUSTOMER LOGIN (email + password from signup)
    // =========================
    final customer = UserStore.loginCustomer(email: u, password: p);

    if (!mounted) return;

    if (customer == null) {
      _toast("Account not found or wrong password. Please sign up.");
      setState(() => _loading = false);
      return;
    }

    UserStore.setRole(u, UserRole.customer);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerDashboard(username: customer.name),
      ),
    );

    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                elevation: 1,
                color: Colors.white,
                surfaceTintColor: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      const Text(
                        "Smart Water Refilling",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "Login",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 14),

                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _usernameCtrl,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: "Username / Email",
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? "Username is required"
                                  : null,
                            ),
                            const SizedBox(height: 12),

                            TextFormField(
                              controller: _passwordCtrl,
                              obscureText: _hidePassword,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _login(),
                              decoration: InputDecoration(
                                labelText: "Password",
                                prefixIcon: const Icon(Icons.lock),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _hidePassword = !_hidePassword,
                                  ),
                                  icon: Icon(
                                    _hidePassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                ),
                              ),
                              validator: (v) => (v == null || v.isEmpty)
                                  ? "Password is required"
                                  : null,
                            ),
                            const SizedBox(height: 16),

                            SizedBox(
                              height: 48,
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _loading ? null : _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: skyBlue,
                                  disabledBackgroundColor: skyBlue.withOpacity(
                                    0.5,
                                  ),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  elevation: 0,
                                ),
                                child: _loading
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                Colors.white,
                                              ),
                                        ),
                                      )
                                    : const Text(
                                        "LOGIN",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            // ✅ SIGN UP BUTTON
                            OutlinedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SignUpPage(),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: skyBlue,
                                side: const BorderSide(color: skyBlue),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text("Create Account"),
                            ),

                            const SizedBox(height: 10),

                            const Text(
                              "Demo:\nadmin / 1234\nstation / 1234\n",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
