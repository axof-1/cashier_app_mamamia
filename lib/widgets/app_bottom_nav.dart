import 'package:material_ui/material_ui.dart';
import '../pages/home.dart';
import '../pages/catalog.dart';
import '../pages/profile.dart';
import '../pages/history.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.email,
  });

  final int currentIndex;
  final String email;

  void _onItemTapped(BuildContext context, int index) {
    if (index == currentIndex) return; // Tidak melakukan apa-apa jika tab sama

    Widget targetPage;
    switch (index) {
      case 0:
        targetPage = HomePage(email: email);
        break;
      case 1:
        targetPage = CatalogPage(email: email);
        break;
      case 2:
        targetPage = HistoryPage(email: email);
        break;
      case 3:
        targetPage = ProfilePage(email: email);
        break;
      default:
        targetPage = HomePage(email: email);
    }

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation1, animation2) => targetPage,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (index) => _onItemTapped(context, index),
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: const Color.fromARGB(255, 87, 47, 161),
      unselectedItemColor: Colors.grey,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.qr_code_scanner),
          label: 'Kasir',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          activeIcon: Icon(Icons.receipt_long),
          label: 'Pesanan',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profil',
        ),
      ],
    );
  }
}