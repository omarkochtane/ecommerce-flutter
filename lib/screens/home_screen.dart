import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/product.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/cart_actions.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'settings_screen.dart';

/// Product list — visible to everyone, logged in or not.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Product>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = context.read<ApiService>().fetchProducts();
  }

  Future<void> _reload() async {
    final future = context.read<ApiService>().fetchProducts();
    setState(() => _future = future);
    await future.catchError((_) => <Product>[]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('appTitle')),
        actions: const [CartIconButton()],
      ),
      drawer: const _AppDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: context.tr('search'),
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return _ErrorView(onRetry: _reload);
                }
                final products = (snapshot.data ?? [])
                    .where((p) =>
                        _query.isEmpty || p.title.toLowerCase().contains(_query))
                    .toList();
                return RefreshIndicator(
                  onRefresh: _reload,
                  child: products.isEmpty
                      ? ListView(children: [
                          const SizedBox(height: 120),
                          Center(child: Text(context.tr('noResults'))),
                        ])
                      : GridView.builder(
                          padding: const EdgeInsets.all(12),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 240,
                            childAspectRatio: 0.68,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                          itemCount: products.length,
                          itemBuilder: (_, i) =>
                              ProductCard(product: products[i]),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off, size: 56),
          const SizedBox(height: 12),
          Text(context.tr('loadError')),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.tr('retry')),
          ),
        ],
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer();

  void _go(BuildContext context, Widget page) {
    Navigator.of(context).pop(); // close the drawer
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(user?.name ?? context.tr('guest')),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundImage: (user != null && user.avatar.startsWith('http'))
                  ? NetworkImage(user.avatar)
                  : null,
              child: user == null ? const Icon(Icons.person) : null,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.storefront),
            title: Text(context.tr('products')),
            onTap: () => Navigator.of(context).pop(),
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart_outlined),
            title: Text(context.tr('myCart')),
            onTap: () => _go(context, const CartScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: Text(context.tr('settings')),
            onTap: () => _go(context, const SettingsScreen()),
          ),
          const Divider(),
          if (user == null) ...[
            ListTile(
              leading: const Icon(Icons.login),
              title: Text(context.tr('login')),
              onTap: () => _go(context, const LoginScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.person_add_alt),
              title: Text(context.tr('register')),
              onTap: () => _go(context, const RegisterScreen()),
            ),
          ] else
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(context.tr('logout')),
              onTap: () {
                Navigator.of(context).pop();
                context.read<AuthProvider>().logout();
              },
            ),
        ],
      ),
    );
  }
}
