import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../core/theme/app_theme.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/order_provider.dart';
import '../data/models/clothing_model.dart';

import '../features/auth/login_page.dart';
import '../features/home/home_page.dart';
import '../features/catalog/catalog_page.dart';
import '../features/order/order_from_page.dart';
import '../features/order/custom_order_dialog.dart';
import '../features/order/tracking_page.dart';
import '../features/location/location_page.dart';

class JahitBatikApp extends StatelessWidget {
  const JahitBatikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JahitBatik',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
    );
  }
}

// Memeriksa apakah pengguna sudah login.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        if (auth.isCheckingAuth) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFF7900),
              ),
            ),
          );
        }

        if (auth.isLoggedIn) {
          return const MainNavigation();
        }

        return const LoginPage();
      },
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  Timer? trackingTimer;

  @override
  void initState() {
    super.initState();

    // Ambil pesanan dari Laravel saat aplikasi dibuka.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<OrderProvider>().fetchOrders();
      }
    });

    // Periksa progres setiap 5 detik ketika halaman Lacak dibuka.
    trackingTimer = Timer.periodic(
      const Duration(seconds: 5),
      (timer) {
        if (!mounted) return;

        if (selectedIndex == 3) {
          context.read<OrderProvider>().fetchOrders(
            showLoading: false,
          );
        }
      },
    );
  }

  @override
  void dispose() {
    trackingTimer?.cancel();
    super.dispose();
  }

  int selectedIndex = 0;

  ClothingModel? selectedClothing;

  void openCatalog() {
    setState(() {
      selectedIndex = 1;
    });
  }

  Future<void> openCustomOrder() async {
  final customClothing = await showDialog<ClothingModel>(
    context: context,
    builder: (_) => const CustomOrderDialog(),
  );

  if (customClothing != null) {
    openOrder(customClothing);
  }
}

  void openOrder(ClothingModel clothing) {
    setState(() {
      selectedClothing = clothing;
      selectedIndex = 2;
    });
  }

  Future<String?> submitOrder(
    Map<String, dynamic> body,
    XFile? referenceImage,
  ) async {
    final auth = context.read<AuthProvider>();

    if (!auth.isLoggedIn) {
      return 'Silakan login terlebih dahulu.';
    }

    final error = await context
        .read<OrderProvider>()
        .createOrder(
          body,
          referenceImage: referenceImage,
        );

    if (error == null && mounted) {
      setState(() {
        selectedIndex = 3;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesanan berhasil dikirim.'),
        ),
      );
    }

    return error;
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final activeOrder = orderProvider.activeOrder;

    final pages = [
      HomePage(
        onOrder: openCustomOrder,
        onCatalog: openCatalog,
        onTrack: () {
          setState(() {
            selectedIndex = 3;
          });

          context.read<OrderProvider>().fetchOrders(
            showLoading: false,
          );
        },
        // Diperbaiki: dulu menerima String dan diabaikan (hanya pindah tab).
        // Sekarang menerima ClothingModel utuh dan langsung membuka form pesanan
        // untuk item populer yang ditekan, sama seperti dari halaman Katalog.
        onPopular: (clothing) => openOrder(clothing),
      ),

      CatalogPage(
        onOrder: openOrder,
      ),

      selectedClothing == null
          ? const Center(
              child: Text('Silakan pilih model dari katalog.'),
            )
          : OrderFormPage(
              key: ValueKey(selectedClothing!.id),
              clothing: selectedClothing!,
              onSubmit: submitOrder,
            ),

      activeOrder == null
          ? const Center(
              child: Text('Belum ada pesanan untuk dilacak.'),
            )
          : TrackingPage(
              order: activeOrder,
            ),

      const LocationPage(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: openCustomOrder,
        backgroundColor: const Color(0xFFFF7900),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add, size: 30),
      ),

      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFF101A31),
        shape: const CircularNotchedRectangle(),
        notchMargin: 7,
        child: SizedBox(
          height: 62,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              navItem(Icons.home, 'Beranda', 0),
              navItem(Icons.checkroom, 'Katalog', 1),
              const SizedBox(width: 48),
              navItem(Icons.local_shipping, 'Status', 3),
              navItem(Icons.location_on, 'Lokasi', 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget navItem(
    IconData icon,
    String label,
    int index,
  ) {
    final active = selectedIndex == index;

    return InkWell(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
        if (index == 3) {
          context.read<OrderProvider>().fetchOrders(
            showLoading: false,
          );
        }
      },
      child: SizedBox(
        width: 62,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: active
                  ? const Color(0xFFFF7900)
                  : Colors.white,
              size: 21,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: active
                    ? const Color(0xFFFF7900)
                    : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}