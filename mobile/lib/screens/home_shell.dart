import 'package:flutter/material.dart';

import '../services/book_club_repository.dart';
import '../models/book_club_models.dart';
import 'catalogue_screen.dart';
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
    final pages = [
      CatalogueScreen(
        repository: widget.repository,
        canReview: !widget.user.role.toUpperCase().contains('ADMIN'),
      ),
      FavoritesScreen(repository: widget.repository),
      GroupsScreen(repository: widget.repository),
      EventsScreen(
        repository: widget.repository,
        isAdmin: widget.user.role.toUpperCase().contains('ADMIN'),
      ),
      MyReviewsScreen(repository: widget.repository),
    ];
    final titles = [
      'Bibliothèque',
      'Mes favoris',
      'Groupes',
      'Événements',
      'Mes avis',
    ];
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
              if (value == 'myBooks') {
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
              if (value == 'accounts') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AccountsScreen(
                      repository: widget.repository,
                      currentUser: widget.user,
                    ),
                  ),
                );
              }
              if (value == 'validation') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        BookValidationScreen(repository: widget.repository),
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
              const PopupMenuItem<String>(
                value: 'myBooks',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.menu_book_outlined),
                  title: Text('Mes livres'),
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
              if (widget.user.role.toUpperCase().contains('ADMIN')) ...[
                const PopupMenuDivider(),
                const PopupMenuItem<String>(
                  value: 'accounts',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.group_outlined),
                    title: Text('Gestion des comptes'),
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'validation',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.fact_check_outlined),
                    title: Text('Valider les livres'),
                  ),
                ),
              ],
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
        destinations: const [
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
        ],
      ),
    );
  }
}
