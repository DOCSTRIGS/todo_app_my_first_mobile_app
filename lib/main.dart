import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

// App color palette (base pour le clair)
const Color kPrimary = Color(0xFF1565C0); // bleu
const Color kAccent = Color(0xFFFFA726);  // orange
const Color kBackground = Color(0xFFF3F6FB); // gris bleuté très clair
const Color kSurface = Color(0xFFFFFFFF);
const Color kText = Color(0xFF263238);

// ---------- THEME MODE NOTIFIER ----------
final ValueNotifier<ThemeMode> themeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.light);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  ThemeData _buildLightTheme() {
    final baseColorScheme = ColorScheme.fromSeed(
      seedColor: kPrimary,
      brightness: Brightness.light,
      primary: kPrimary,
      secondary: kAccent,
      surface: kBackground,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: kText,
    );

    return ThemeData(
      brightness: Brightness.light,
      colorScheme: baseColorScheme,
      scaffoldBackgroundColor: kBackground,
      cardColor: kSurface,
      textTheme: GoogleFonts.poppinsTextTheme().apply(bodyColor: kText),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          backgroundColor: kPrimary,
          foregroundColor: Colors.white,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: kPrimary,
        actionTextColor: Colors.white,
        contentTextStyle: TextStyle(color: Colors.white),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: kAccent,
        elevation: 4,
        foregroundColor: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 2,
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
      ),
      iconTheme: const IconThemeData(color: kPrimary),
    );
  }

  ThemeData _buildDarkTheme() {
    // Palette sombre cohérente partout
    const darkBackground = Color(0xFF10151B);
    const darkSurface = Color(0xFF1E252F);
    const darkText = Color(0xFFE0E6F0);

    final darkColorScheme = ColorScheme.fromSeed(
      seedColor: kPrimary,
      brightness: Brightness.dark,
      primary: const Color(0xFF90CAF9),
      secondary: const Color(0xFFFFB74D),
      background: darkBackground,
      surface: darkSurface,
      onBackground: darkText,
      onSurface: darkText,
      onPrimary: Colors.black,
      onSecondary: Colors.black,
    );

    return ThemeData(
      brightness: Brightness.dark,
      colorScheme: darkColorScheme,
      scaffoldBackgroundColor: darkBackground,
      cardColor: darkSurface,
      textTheme: GoogleFonts.poppinsTextTheme().apply(
        bodyColor: darkText,
        displayColor: darkText,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          backgroundColor: darkColorScheme.primary,
          foregroundColor: Colors.black,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.black87,
        actionTextColor: Colors.white,
        contentTextStyle: TextStyle(color: Colors.white),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: darkColorScheme.secondary,
        elevation: 4,
        foregroundColor: Colors.black,
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 2,
        backgroundColor: const Color(0xFF1C2331),
        foregroundColor: darkText,
      ),
      iconTheme: IconThemeData(color: darkColorScheme.primary),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.all(darkColorScheme.secondary),
        trackColor:
            MaterialStateProperty.all(darkColorScheme.secondary.withOpacity(0.4)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Gestion des ventes',
          theme: _buildLightTheme(),
          darkTheme: _buildDarkTheme(),
          themeMode: mode,
          home: const LoginPage(),
        );
      },
    );
  }
}

// ---------- MODEL ----------
class Sale {
  final String seller;
  final String product;
  final double price;
  final DateTime date;

  Sale({
    required this.seller,
    required this.product,
    required this.price,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'seller': seller,
        'product': product,
        'price': price,
        'date': date.toIso8601String(),
      };

  static Sale fromJson(Map<dynamic, dynamic> json) => Sale(
        seller: json['seller'] as String? ?? '',
        product: json['product'] as String? ?? '',
        price: (json['price'] is num)
            ? (json['price'] as num).toDouble()
            : double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
        date: DateTime.tryParse(json['date']?.toString() ?? '') ??
            DateTime.now(),
      );
}

// ---------- LOGIN PAGE AVEC FIREBASE AUTH ----------
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _loading = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  late AnimationController _logoController;
  late Animation<double> _logoScale;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _logoScale =
        CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack);
    _logoController.forward();
  }

  @override
  void dispose() {
    _logoController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    try {
      UserCredential cred;
      if (_isLogin) {
        cred = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        cred = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }

      final user = cred.user;
      if (user != null && mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 400),
            pageBuilder: (_, animation, __) => FadeTransition(
              opacity: animation,
              child: HomePage(vendorName: user.email ?? 'Vendeur'),
            ),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Erreur d’authentification')),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Color _faded(Color c, double op) =>
      c.withValues(alpha: op, red: c.red / 255, green: c.green / 255, blue: c.blue / 255);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseTextColor = isDark ? Colors.white : kText;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF0D1B2A), const Color(0xFF1B263B)]
                : [const Color(0xFF0D47A1), const Color(0xFF1976D2)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ScaleTransition(
              scale: _logoScale,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Card(
                  elevation: 8,
                  color: Theme.of(context).cardColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 28,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.storefront_rounded,
                          size: 56,
                          color: isDark ? Theme.of(context).colorScheme.primary : kPrimary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _isLogin ? 'Connexion vendeur' : 'Créer un compte',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: isDark ? baseTextColor : kPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Gérez vos ventes d’appareils électroniques',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _faded(baseTextColor, 0.6),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              TextFormField(
                                key: const Key('login_email'),
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: Icon(
                                    Icons.email_outlined,
                                    color: kPrimary,
                                  ),
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Veuillez saisir un email';
                                  }
                                  if (!v.contains('@')) {
                                    return 'Email invalide';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                key: const Key('login_password'),
                                controller: _passwordController,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'Mot de passe',
                                  prefixIcon: Icon(
                                    Icons.lock_outline,
                                    color: kPrimary,
                                  ),
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Veuillez saisir un mot de passe';
                                  }
                                  if (v.length < 6) {
                                    return 'Au moins 6 caractères';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            key: const Key('login_button'),
                            onPressed: _loading ? null : _submit,
                            child: _loading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _isLogin ? 'Se connecter' : 'S’inscrire',
                                    style: const TextStyle(fontSize: 16),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: _loading
                              ? null
                              : () {
                                  setState(() {
                                    _isLogin = !_isLogin;
                                  });
                                },
                          child: Text(
                            _isLogin
                                ? 'Pas de compte ? Créer un compte'
                                : 'Déjà un compte ? Se connecter',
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
      ),
    );
  }
}

// ---------- DATE FILTER ----------
enum DateFilter { today, last7, last30, all }

// ---------- HOME PAGE ----------
class HomePage extends StatefulWidget {
  final String vendorName;
  const HomePage({super.key, required this.vendorName});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final List<Sale> _sales = [];
  final TextEditingController _saleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  static const _prefsKey = 'sales_list';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _searchQuery = '';
  bool _onlyMySales = true;
  DateFilter _dateFilter = DateFilter.all;

  late AnimationController _listAnimController;

  @override
  void initState() {
    super.initState();
    _listAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _loadSalesFromFirestore();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _saleController.dispose();
    _priceController.dispose();
    _searchController.dispose();
    _listAnimController.dispose();
    super.dispose();
  }

  // ---------- CHARGEMENT / SAUVEGARDE ----------

  Future<void> _loadSalesFromFirestore() async {
    try {
      final snap = await _firestore.collection('sales').get();
      final list =
          snap.docs.map((doc) => Sale.fromJson(doc.data())).toList();
      setState(() {
        _sales
          ..clear()
          ..addAll(list);
      });
      await _saveSalesLocal();
      _listAnimController.forward(from: 0);
    } catch (_) {
      await _loadSalesLocal();
      _listAnimController.forward(from: 0);
    }
  }

  Future<void> _loadSalesLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_prefsKey);
    if (jsonStr == null) return;
    try {
      final List list = jsonDecode(jsonStr) as List<dynamic>;
      setState(() {
        _sales
          ..clear()
          ..addAll(
            list
                .map(
                  (e) => Sale.fromJson(e as Map<dynamic, dynamic>),
                )
                .toList(),
          );
      });
    } catch (_) {}
  }

  Future<void> _saveSalesLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr =
        jsonEncode(_sales.map((s) => s.toJson()).toList());
    await prefs.setString(_prefsKey, jsonStr);
  }

  Future<void> _addSaleToFirestore(Sale sale) async {
    await _firestore.collection('sales').add(sale.toJson());
  }

  Future<void> _updateSaleInFirestore(Sale sale) async {
    final query = await _firestore
        .collection('sales')
        .where('seller', isEqualTo: sale.seller)
        .where('product', isEqualTo: sale.product)
        .where('price', isEqualTo: sale.price)
        .where('date', isEqualTo: sale.date.toIso8601String())
        .limit(1)
        .get();
    if (query.docs.isNotEmpty) {
      await query.docs.first.reference.update(sale.toJson());
    }
  }

  Future<void> _deleteSaleFromFirestore(Sale sale) async {
    final query = await _firestore
        .collection('sales')
        .where('seller', isEqualTo: sale.seller)
        .where('product', isEqualTo: sale.product)
        .where('price', isEqualTo: sale.price)
        .where('date', isEqualTo: sale.date.toIso8601String())
        .limit(1)
        .get();
    if (query.docs.isNotEmpty) {
      await query.docs.first.reference.delete();
    }
  }

  // ---------- FILTRES / STATS ----------

  bool _matchDateFilter(Sale s) {
    final now = DateTime.now();
    final saleDate = DateTime(s.date.year, s.date.month, s.date.day);
    final today = DateTime(now.year, now.month, now.day);

    switch (_dateFilter) {
      case DateFilter.today:
        return saleDate == today;
      case DateFilter.last7:
        final from = today.subtract(const Duration(days: 7));
        return saleDate.isAtSameMomentAs(from) ||
            (saleDate.isAfter(from) && saleDate.isBefore(today.add(const Duration(days: 1))));
      case DateFilter.last30:
        final from = today.subtract(const Duration(days: 30));
        return saleDate.isAtSameMomentAs(from) ||
            (saleDate.isAfter(from) && saleDate.isBefore(today.add(const Duration(days: 1))));
      case DateFilter.all:
        return true;
    }
  }

  List<Sale> get _filteredSales {
    Iterable<Sale> data = _sales;

    if (_onlyMySales) {
      data = data.where((s) => s.seller == widget.vendorName);
    }

    data = data.where(_matchDateFilter);

    if (_searchQuery.isNotEmpty) {
      data = data.where(
        (s) =>
            s.product.toLowerCase().contains(_searchQuery) ||
            s.seller.toLowerCase().contains(_searchQuery),
      );
    }

    return data.toList();
  }

  double get _totalAmount {
    return _filteredSales.fold(
      0.0,
      (prev, sale) => prev + sale.price,
    );
  }

  double get _averageAmount {
    final list = _filteredSales;
    if (list.isEmpty) return 0.0;
    return _totalAmount / list.length;
  }

  String get _topProduct {
    final list = _filteredSales;
    if (list.isEmpty) return '-';
    final Map<String, double> totalsByProduct = {};
    for (final s in list) {
      totalsByProduct[s.product] =
          (totalsByProduct[s.product] ?? 0) + s.price;
    }
    String best = totalsByProduct.keys.first;
    double bestVal = totalsByProduct[best]!;
    totalsByProduct.forEach((key, value) {
      if (value > bestVal) {
        best = key;
        bestVal = value;
      }
    });
    return best;
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  // ---------- ACTIONS ----------

  void _showAddSaleDialog() {
    final productController = TextEditingController();
    final priceController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Ajouter une vente'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('dialog_add_product'),
                controller: productController,
                decoration: const InputDecoration(
                  labelText: 'Produit (ex: iPhone 12 Pro Max)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('dialog_add_price'),
                controller: priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Prix (ex: 499.99)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final product = productController.text.trim();
              final priceText = priceController.text.trim();
              final price = double.tryParse(
                    priceText.replaceAll(',', '.'),
                  ) ??
                  -1;

              if (product.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Produit obligatoire')),
                );
                return;
              }
              if (price <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Prix invalide')),
                );
                return;
              }

              final added = Sale(
                seller: widget.vendorName,
                product: product,
                price: price,
                date: DateTime.now(),
              );
              setState(() => _sales.add(added));
              await _addSaleToFirestore(added);
              await _saveSalesLocal();
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Vente ajoutée : ${added.product} (${added.price.toStringAsFixed(2)} €)',
                  ),
                ),
              );
              _listAnimController.forward(from: 0);

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _addSale() async {
    final product = _saleController.text.trim();
    final priceText = _priceController.text.trim();
    final price =
        double.tryParse(priceText.replaceAll(',', '.')) ?? -1;

    if (product.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produit obligatoire')),
      );
      return;
    }
    if (price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prix invalide')),
      );
      return;
    }

    final added = Sale(
      seller: widget.vendorName,
      product: product,
      price: price,
      date: DateTime.now(),
    );
    setState(() {
      _sales.add(added);
      _saleController.clear();
      _priceController.clear();
    });
    await _addSaleToFirestore(added);
    await _saveSalesLocal();

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Vente ajoutée : ${added.product} (${added.price.toStringAsFixed(2)} €)',
        ),
      ),
    );
    _listAnimController.forward(from: 0);
  }

  Future<void> _confirmAndRemoveSale(
      int index, List<Sale> currentFiltered) async {
    final removed = currentFiltered[index];
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Supprimer la vente'),
        content: SingleChildScrollView(
          child: Text(
            'Voulez-vous vraiment supprimer la vente "${removed.product}" ?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final globalIndex = _sales.indexOf(removed);
    if (globalIndex < 0) return;

    setState(() => _sales.removeAt(globalIndex));
    await _deleteSaleFromFirestore(removed);
    await _saveSalesLocal();

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Vente supprimée : ${removed.product} (${removed.price.toStringAsFixed(2)} €)',
        ),
      ),
    );
  }

  void _editSale(int index, List<Sale> currentFiltered) {
    final old = currentFiltered[index];
    final globalIndex = _sales.indexOf(old);
    if (globalIndex < 0) return;

    final productController = TextEditingController(text: old.product);
    final priceController =
        TextEditingController(text: old.price.toStringAsFixed(2));
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Modifier la vente'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('dialog_edit_product'),
                controller: productController,
                decoration: const InputDecoration(
                  labelText: 'Produit',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('dialog_edit_price'),
                controller: priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Prix',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newProduct = productController.text.trim();
              final newPriceText = priceController.text.trim();
              final newPrice = double.tryParse(
                    newPriceText.replaceAll(',', '.'),
                  ) ??
                  -1;

              if (newProduct.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Produit obligatoire')),
                );
                return;
              }
              if (newPrice <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Prix invalide')),
                );
                return;
              }

              if (newProduct != old.product || newPrice != old.price) {
                final updated = Sale(
                  seller: old.seller,
                  product: newProduct,
                  price: newPrice,
                  date: old.date,
                );
                setState(() => _sales[globalIndex] = updated);
                await _updateSaleInFirestore(updated);
                await _saveSalesLocal();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).clearSnackBars();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vente modifiée')),
                  );
                }
                _listAnimController.forward(from: 0);
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> _showProfileDialog() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Profil'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Email connecté :',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(widget.vendorName),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredSales;
    final total = _totalAmount;
    final avg = _averageAmount;
    final topProduct = _topProduct;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color faded(Color c, double op) =>
        c.withValues(alpha: op, red: c.red / 255, green: c.green / 255, blue: c.blue / 255);

    final baseTextColor = isDark ? Colors.white : kText;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Gestion des ventes'),
        actions: [
          // Switch thème
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              themeModeNotifier.value =
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
            tooltip: isDark ? 'Mode clair' : 'Mode sombre',
          ),
          // Profil (tap pour voir l'email)
          InkWell(
            borderRadius: BorderRadius.circular(40),
            onTap: _showProfileDialog,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: CircleAvatar(
                radius: 16,
                backgroundColor:
                    isDark ? Colors.white12 : Colors.white,
                child: Text(
                  (widget.vendorName.isNotEmpty
                          ? widget.vendorName[0].toUpperCase()
                          : '?'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : kPrimary,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Se déconnecter',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: TextField(
              key: const Key('search_field'),
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher (produit ou vendeur)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  kToolbarHeight -
                  64,
            ),
            child: Column(
              children: [
                // Carte résumé avec stats avancées
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Résumé des ventes',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${filtered.length} vente(s) affichée(s)',
                                    style: TextStyle(
                                      color: faded(baseTextColor, 0.7),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Total: ${total.toStringAsFixed(2)} €',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .secondary,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                const Text('Mes ventes'),
                                Switch(
                                  value: _onlyMySales,
                                  activeTrackColor:
                                      Theme.of(context)
                                          .colorScheme
                                          .secondary
                                          .withOpacity(0.4),
                                  activeThumbColor:
                                      Theme.of(context)
                                          .colorScheme
                                          .secondary,
                                  onChanged: (v) {
                                    setState(() => _onlyMySales = v);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Moyenne: ${avg.toStringAsFixed(2)} €',
                                style: TextStyle(
                                  color: faded(baseTextColor, 0.8),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'Top produit: $topProduct',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: faded(baseTextColor, 0.8),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Filtres de période
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildDateFilterChip(
                                  label: 'Aujourd\'hui',
                                  value: DateFilter.today),
                              const SizedBox(width: 4),
                              _buildDateFilterChip(
                                  label: '7 jours',
                                  value: DateFilter.last7),
                              const SizedBox(width: 4),
                              _buildDateFilterChip(
                                  label: '30 jours',
                                  value: DateFilter.last30),
                              const SizedBox(width: 4),
                              _buildDateFilterChip(
                                  label: 'Tout',
                                  value: DateFilter.all),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Ligne d'ajout rapide (produit + prix)
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            key: const Key('new_sale_field'),
                            controller: _saleController,
                            decoration: const InputDecoration(
                              labelText: 'Produit (ex: TV Samsung 32")',
                              prefixIcon: Icon(
                                Icons.shopping_cart_outlined,
                                color: kPrimary,
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            key: const Key('new_price_field'),
                            controller: _priceController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Prix',
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          key: const Key('add_sale_button'),
                          onPressed: _addSale,
                          icon: const Icon(Icons.add),
                          label: const Text('Ajouter'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Liste des ventes
                SizedBox(
                  height: 400,
                  child: filtered.isEmpty
                      ? Center(
                          child: Text(
                            'Aucune vente trouvée.',
                            style: TextStyle(
                              color: faded(baseTextColor, 0.6),
                            ),
                          ),
                        )
                      : AnimatedBuilder(
                          animation: _listAnimController,
                          builder: (context, child) {
                            final value = _listAnimController.value;
                            return ListView.builder(
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final sale = filtered[index];
                                final opacity =
                                    value.clamp(0.0, 1.0);
                                final dy = (1.0 - value) * 12;
                                return Opacity(
                                  opacity: opacity,
                                  child: Transform.translate(
                                    offset: Offset(0, dy),
                                    child: Dismissible(
                                      key: Key(
                                        '${sale.seller}_${sale.product}_${sale.price}_${sale.date.toIso8601String()}_$index',
                                      ),
                                      direction:
                                          DismissDirection.endToStart,
                                      background: Container(
                                        alignment:
                                            Alignment.centerRight,
                                        padding:
                                            const EdgeInsets.only(
                                                right: 20.0),
                                        decoration: BoxDecoration(
                                          color: Colors.red[600],
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.delete_forever,
                                          color: Colors.white,
                                        ),
                                      ),
                                      confirmDismiss: (_) =>
                                          _showConfirmDialogForDismiss(
                                              index, filtered),
                                      onDismissed: (direction) {},
                                      child: Card(
                                        margin:
                                            const EdgeInsets.symmetric(
                                          vertical: 6,
                                          horizontal: 2,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        elevation: 2,
                                        child: ListTile(
                                          key:
                                              Key('sale_tile_$index'),
                                          leading: CircleAvatar(
                                            backgroundColor:
                                                faded(Theme.of(context)
                                                    .colorScheme
                                                    .secondary, 0.12),
                                            foregroundColor:
                                                Theme.of(context)
                                                    .colorScheme
                                                    .secondary,
                                            child: const Icon(
                                              Icons
                                                  .shopping_bag_outlined,
                                            ),
                                          ),
                                          title: Text(
                                            sale.product,
                                            style: const TextStyle(
                                              fontWeight:
                                                  FontWeight.w600,
                                            ),
                                          ),
                                          subtitle: Text(
                                            'Vendu par ${sale.seller} • ${sale.price.toStringAsFixed(2)} € • ${_formatDate(sale.date)}',
                                            style: TextStyle(
                                              color: faded(
                                                  baseTextColor, 0.7),
                                            ),
                                          ),
                                          trailing: Row(
                                            mainAxisSize:
                                                MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                key: Key(
                                                    'edit_button_$index'),
                                                icon: const Icon(
                                                  Icons.edit,
                                                  color: kPrimary,
                                                ),
                                                onPressed: () =>
                                                    _editSale(
                                                        index,
                                                        filtered),
                                                tooltip: 'Modifier',
                                              ),
                                              IconButton(
                                                key: Key(
                                                    'delete_button_$index'),
                                                icon: const Icon(
                                                  Icons.delete_outline,
                                                  color: Colors.red,
                                                ),
                                                onPressed: () =>
                                                    _confirmAndRemoveSale(
                                                        index,
                                                        filtered),
                                                tooltip: 'Supprimer',
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('fab_add'),
        onPressed: _showAddSaleDialog,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
    );
  }

  // Chip pour le filtre de date
  Widget _buildDateFilterChip({
    required String label,
    required DateFilter value,
  }) {
    final bool selected = _dateFilter == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: selected ? Colors.white : kText,
        ),
      ),
      selected: selected,
      selectedColor: kPrimary,
      backgroundColor: Colors.grey.shade300,
      onSelected: (_) {
        setState(() => _dateFilter = value);
      },
    );
  }

  Future<bool?> _showConfirmDialogForDismiss(
      int index, List<Sale> list) async {
    final removed = list[index];
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Supprimer la vente'),
        content: SingleChildScrollView(
          child: Text(
            'Voulez-vous vraiment supprimer la vente "${removed.product}" ?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _confirmAndRemoveSale(index, list);
    }
    return confirm;
  }
}
