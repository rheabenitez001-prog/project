import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../services/api_service.dart';
import '../models/product.dart';
import 'cart_screen.dart' as cart;
import 'product_list_screen.dart';
import 'category_list_screen.dart';
import 'profile_edit_screen.dart';

const double desktopBreakpoint = 600.0;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  List<Product> _products = [];
  bool _isLoading = true;

  final List<Widget> _widgetOptions = [
    const ProductListScreen(),
    const CategoryListScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  //data fetching
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchProducts();
    });
  }

  Future<void> _fetchProducts() async {
    if (!_isLoading && _products.isEmpty) {
      setState(() => _isLoading = true);
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      setState(() => _isLoading = false);
      if (mounted) context.read<AuthProvider>().logout();
      return;
    }

    try {
      final products = await ApiService.getProducts(token: token);
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error fetching products: $e')));
      }
      setState(() => _isLoading = false);
    }
  }

  Widget _buildCartIcon(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        final itemCount = cartProvider.cartItemCount;
        return Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.shopping_cart),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (ctx) => const cart.CartScreen()),
                );
              },
            ),
            if (itemCount > 0)
              Positioned(
                right: 5,
                top: 5,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    '$itemCount',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        return Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(color: Theme.of(context).primaryColor),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: Colors.brown),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (ctx) => const ProfileEditScreen(),
                        ),
                      );
                      if (MediaQuery.of(context).size.width <
                          desktopBreakpoint) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                auth.user?['name'] ?? 'FCustomer',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                auth.user?['email'] ?? 'Welcome!',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDrawerContent(BuildContext context) {
    final auth = context.read<AuthProvider>();
    return ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[
        _buildProfileHeader(context),
        ListTile(
          leading: const Icon(Icons.home),
          title: const Text('Home'),
          selected: _selectedIndex == 0,
          onTap: () {
            _onItemTapped(0);
            if (MediaQuery.of(context).size.width < desktopBreakpoint) {
              Navigator.pop(context);
            }
          },
        ),
        ListTile(
          leading: const Icon(Icons.category),
          title: const Text('Categories'),
          selected: _selectedIndex == 1,
          onTap: () {
            _onItemTapped(1);
            if (MediaQuery.of(context).size.width < desktopBreakpoint) {
              Navigator.pop(context);
            }
          },
        ),

        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Logout'),
          onTap: () {
            auth.logout();
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        Widget mainContent = Provider.value(
          value: _products,
          child: _widgetOptions.elementAt(_selectedIndex),
        );
        // mobile
        if (constraints.maxWidth < desktopBreakpoint) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Feedtrack Shop'),
              actions: [_buildCartIcon(context)],
            ),
            drawer: Drawer(child: _buildDrawerContent(context)),
            body: RefreshIndicator(
              onRefresh: _fetchProducts,
              child: mainContent,
            ),
          );
        }
        //desktop
        else {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Feedtrack Shop '),
              elevation: 4,
              actions: [_buildCartIcon(context)],
            ),
            body: Row(
              children: <Widget>[
                SizedBox(
                  width: 250,
                  child: Drawer(
                    elevation: 0,
                    child: _buildDrawerContent(context),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _fetchProducts,
                    child: mainContent,
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }
}
