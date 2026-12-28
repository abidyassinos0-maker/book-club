import 'package:flutter/material.dart';

import '../services/book_club_repository.dart';
import '../models/book_club_models.dart';
import 'catalogue_screen.dart';
import 'admin_books_screen.dart';
import 'accounts_screen.dart';
import 'book_validation_screen.dart';
import 'favorites_screen.dart';
import 'events_screen.dart';
import 'groups_screen.dart';
import 'my_books_screen.dart';
import 'my_reviews_screen.dart';
import 'profile_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    required this.repository,
    required this.user,
    required this.onSignOut,
    required this.onUserUpdated,
    required this.isDarkMode,
    required this.onDarkModeChanged,
    super.key,
  });

  final BookClubRepository repository;
  final AuthUser user;
  final VoidCallback onSignOut;
  final ValueChanged<AuthUser> onUserUpdated;
  final bool isDarkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.user.role.toUpperCase().contains('ADMIN');
    final pages = isAdmin
        ? [
            CatalogueScreen(
              repository: widget.repository,
              canReview: false,
              isAdmin: true,
            ),
            EventsScreen(repository: widget.repository, isAdmin: true),
            AdminBooksScreen(repository: widget.repository),
            BookValidationScreen(repository: widget.repository),
            AccountsScreen(
              repository: widget.repository,
              currentUser: widget.user,
            ),
          ]
        : [
            CatalogueScreen(repository: widget.repository),
            FavoritesScreen(repository: widget.repository),
            GroupsScreen(repository: widget.repository),
            EventsScreen(repository: widget.repository, isAdmin: false),
            MyReviewsScreen(repository: widget.repository),
          ];
    final destinations = isAdmin
        ? const [
            NavigationDestination(
              icon: Icon(Icons.auto_stories_outlined),
              selectedIcon: Icon(Icons.auto_stories),
              label: 'Livres',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event),
              label: 'Événements',
            ),
            NavigationDestination(
              icon: Icon(Icons.library_books_outlined),
              selectedIcon: Icon(Icons.library_books),
              label: 'Gérer les livres',
            ),
            NavigationDestination(
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check),
              label: 'À valider',
            ),
            NavigationDestination(
              icon: Icon(Icons.manage_accounts_outlined),
              selectedIcon: Icon(Icons.manage_accounts),
              label: 'Comptes',
            ),
          ]
        : const [
            NavigationDestination(
              icon: Icon(Icons.auto_stories_outlined),
              selectedIcon: Icon(Icons.auto_stories),
              label: 'Livres',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Favoris',
            ),
            NavigationDestination(
              icon: Icon(Icons.groups_outlined),
              selectedIcon: Icon(Icons.groups),
              label: 'Groupes',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event),
              label: 'Événements',
            ),
            NavigationDestination(
              icon: Icon(Icons.rate_review_outlined),
              selectedIcon: Icon(Icons.rate_review),
              label: 'Mes avis',
            ),
          ];
    final titles = destinations.map((item) => item.label).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_selectedIndex],
          style: const TextStyle(
            fontFamily: 'serif',
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: widget.user.displayName,
            onSelected: (value) {
              if (value == 'logout') widget.onSignOut();
              if (value == 'theme') {
                widget.onDarkModeChanged(!widget.isDarkMode);
              }
              if (value == 'myBooks' && !isAdmin) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        MyBooksScreen(repository: widget.repository),
                  ),
                );
              }
              if (value == 'profile') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ProfileScreen(
                      repository: widget.repository,
                      user: widget.user,
                      onUpdated: widget.onUserUpdated,
                    ),
                  ),
                );
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                enabled: false,
                value: 'account',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.user.displayName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      widget.user.email,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'profile',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.manage_accounts_outlined),
                  title: Text('Mon profil'),
                ),
              ),
              PopupMenuItem<String>(
                value: 'theme',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    widget.isDarkMode
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                  title: Text(widget.isDarkMode ? 'Mode clair' : 'Mode sombre'),
                ),
              ),
              if (!isAdmin)
                const PopupMenuItem<String>(
                  value: 'myBooks',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.menu_book_outlined),
                    title: Text('Mes livres'),
                  ),
                ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.logout),
                  title: Text('Se déconnecter'),
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: const Color(0xFF16324F),
                child: Text(
                  widget.user.firstName.isEmpty
                      ? 'L'
                      : widget.user.firstName.characters.first.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: destinations,
      ),
    );
  }
}
