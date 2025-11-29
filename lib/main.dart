import 'package:flutter/material.dart';

void main() {
  runApp(const MountainApp());
}

class MountainApp extends StatelessWidget {
  const MountainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mountain',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        brightness: Brightness.light,
      ),
      home: const PageAccueil(),
    );
  }
}

// PAGE D'ACCUEIL - Tapez n'importe où pour continuer
class PageAccueil extends StatelessWidget {
  const PageAccueil({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigation vers le menu principal
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MenuPrincipal()),
        );
      },
      child: Scaffold(
        backgroundColor: Colors.green[700],
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.landscape,
                size: 150,
                color: Colors.white,
              ),
              const SizedBox(height: 30),
              const Text(
                'MOUNTAIN',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 50),
              const Text(
                'Touchez l\'écran pour commencer',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// MENU PRINCIPAL - Avec profil et 3 cases
class MenuPrincipal extends StatelessWidget {
  const MenuPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
        automaticallyImplyLeading: false, // Enlève le bouton retour
        actions: [
          // Icône profil en haut à droite
          IconButton(
            icon: const Icon(Icons.account_circle, size: 40),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PageProfil()),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Menu Principal',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),
            // Les 3 cases cliquables
            SizedBox(
            width: MediaQuery.of(context).size.width * 0.3,
  child: CaseMenu(
              titre: 'Section 1',
              icone: Icons.map,
              couleur: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Page1()),
                );
              },
            ),
            ),
        
            const SizedBox(height: 20),
            SizedBox(
            width: MediaQuery.of(context).size.width * 0.3,
            child: CaseMenu(
              titre: 'Section 2',
              icone: Icons.hiking,
              couleur: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Page2()),
                );
              },
            ),
            ),
            
            const SizedBox(height: 20),
            SizedBox(
            width: MediaQuery.of(context).size.width * 0.3,
            child: CaseMenu(
              titre: 'Section 3',
              icone: Icons.terrain,
              couleur: Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Page3()),
                );
              },
            ),
            ),
          ],
        ),
      ),
    );
  }
}

// WIDGET CASE MENU (réutilisable)
class CaseMenu extends StatelessWidget {
  final String titre;
  final IconData icone;
  final Color couleur;
  final VoidCallback onTap;

  const CaseMenu({
    super.key,
    required this.titre,
    required this.icone,
    required this.couleur,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: couleur.withOpacity(0.1),
          border: Border.all(color: couleur, width: 2),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            const SizedBox(width: 30),
            Icon(
              icone,
              size: 60,
              color: couleur,
            ),
            const SizedBox(width: 30),
            Text(
              titre,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: couleur,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// PAGE PROFIL
class PageProfil extends StatelessWidget {
  const PageProfil({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.account_circle,
              size: 150,
              color: Colors.green,
            ),
            const SizedBox(height: 30),
            const Text(
              'Nom d\'utilisateur',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'email@example.com',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.edit),
              label: const Text('Modifier le profil'),
            ),
          ],
        ),
      ),
    );
  }
}

// PAGE 1 (à personnaliser plus tard)
class Page1 extends StatelessWidget {
  const Page1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Section 1'),
      ),
      body: const Center(
        child: Text(
          'Contenu de la Section 1',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}

// PAGE 2 (à personnaliser plus tard)
class Page2 extends StatelessWidget {
  const Page2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Section 2'),
      ),
      body: const Center(
        child: Text(
          'Contenu de la Section 2',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}

// PAGE 3 (à personnaliser plus tard)
class Page3 extends StatelessWidget {
  const Page3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Section 3'),
      ),
      body: const Center(
        child: Text(
          'Contenu de la Section 3',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}