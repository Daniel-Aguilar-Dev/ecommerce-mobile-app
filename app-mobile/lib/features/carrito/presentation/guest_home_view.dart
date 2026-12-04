import 'package:ecommerce_app/features/auth/presentation/login_view.dart';
import 'package:ecommerce_app/features/carrito/presentation/carrito_page.dart';
import 'package:ecommerce_app/features/carrito/presentation/main_menu.dart';
import 'package:flutter/material.dart';

class GuestHomeView extends StatefulWidget {
  const GuestHomeView({super.key});

  @override
  State<GuestHomeView> createState() => _GuestHomeViewState();
}

class _GuestHomeViewState extends State<GuestHomeView> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(_index == 0 ? 'Catálogo' : 'Tu carrito'),
          actions: [
            TextButton.icon(
              onPressed: () => Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => const LoginView(returnOnSuccess: true),
                ),
              ),
              icon: const Icon(Icons.login),
              label: const Text('Iniciar sesión'),
            ),
          ],
        ),
        body: IndexedStack(
          index: _index,
          children: const [MainMenu(), CarritoPage(guest: true)],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'Catálogo'),
            NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), label: 'Carrito'),
          ],
        ),
      );
}
