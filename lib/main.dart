import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

// MODÈLE MONTAGNE AVEC MARGES - VERSION CORRIGÉE
class Montagne {
  final String id;
  final String nom;
  final int altitude;
  final String localisation;
  final String difficulte;
  final String imageUrl;
  final bool estDebloquee;
  final DateTime? dateAscension;
  final String? photoPerso;
  final String description;
  final double latitude;
  final double longitude;
  final double rayonDeclenchement;
  final double altitudeMin;
  final double altitudeMax;

  Montagne({
    required this.id,
    required this.nom,
    required this.altitude,
    required this.localisation,
    required this.difficulte,
    required this.imageUrl,
    this.estDebloquee = false,
    this.dateAscension,
    this.photoPerso,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.rayonDeclenchement = 500,
    double margeAltitude = 100,
  }) : 
    altitudeMin = altitude - margeAltitude,
    altitudeMax = altitude + margeAltitude;

  bool estAltitudeValide(double altitudeUtilisateur) {
    return altitudeUtilisateur >= altitudeMin && altitudeUtilisateur <= altitudeMax;
  }
}

// SERVICE DE GEOLOCALISATION
class GeolocService {
  static Future<bool> _checkPermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return false;
    }
    
    return true;
  }

static Future<Position?> getCurrentPosition() async {
  if (!await _checkPermissions()) {
    return null;
  }
  
  try {
    // Essayer avec Internet (rapide)
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.best,
      timeLimit: const Duration(seconds: 10), // Timeout après 10s
    ).timeout(const Duration(seconds: 15));
  } catch (e) {
    // Essayer sans Internet (plus long)
    print('GPS avec Internet échoué, tentative sans Internet...');
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium, // Moins précis
      timeLimit: const Duration(seconds: 30), // Plus long timeout
    ).timeout(const Duration(seconds: 40));
  }
}

  static double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  static bool peutDebloquerMontagne(Position position, Montagne montagne) {
    double distance = calculateDistance(
      position.latitude,
      position.longitude,
      montagne.latitude,
      montagne.longitude,
    );
    
    bool altitudeOK = montagne.estAltitudeValide(position.altitude);
    
    return distance <= montagne.rayonDeclenchement && altitudeOK;
  }
}

// BASE DE DONNÉES TEST - VERSION CORRIGÉE
class BaseMontagnes {
  static final List<Montagne> montagnes = [
    Montagne(
      id: 'mont_blanc',
      nom: 'Mont Blanc',
      altitude: 4809,
      localisation: 'Alpes, France/Italie',
      difficulte: 'Difficile',
      imageUrl: 'assets/images/Mont_Blanc_depuis_Valmorel_2.jpeg',
      description: 'Point culminant des Alpes et de l\'Europe occidentale',
      latitude: 45.8326,
      longitude: 6.8652,
      rayonDeclenchement: 2000,
      margeAltitude: 200,
    ),
        Montagne(
      id: 'mont_maudit',
      nom: 'Mont Maudit',
      altitude: 4465,
      localisation: 'Alpes, Haute-Savoie',
      difficulte: 'Difficile',
      imageUrl: 'assets/images/mont_maudit.jpg',
      description: 'Troisième plus haut sommet de France. Le nom “Mont Maudit” remonte à une époque où le Mont-Blanc était lui-même appelé “la montagne maudite”. Curieusement, ce mont a été le théâtre du premier accident mortel lors d une expédition au Mont-Blanc en 1820. L\'origine exacte de son nom reste toutefois enveloppée de mystère. ',
      latitude: 45.8497,
      longitude: 6.8842,
      rayonDeclenchement: 1500,
      margeAltitude: 150,
    ),
         Montagne(
      id: 'dome_du_gouter',
      nom: 'Dôme du Goûter',
      altitude: 4304,
      localisation: 'Alpes, Haute-Savoie',
      difficulte: 'Difficile',
      imageUrl: 'assets/images/dome_du_gouter.webp',
      description: 'Point de passage classique pour l\'ascension du Mont Blanc par la voie normale. C\'est le troisième plus haut sommet des Alpes françaises',
      latitude: 45.8386,
      longitude: 6.8464,
      rayonDeclenchement: 1000,
      margeAltitude: 100,
    ),
        Montagne(
      id: 'grandes_jorasses',
      nom: 'Grandes Jorasses',
      altitude: 4208,
      localisation: 'Alpes, Haute-Savoie',
      difficulte: 'Difficile',
      imageUrl: 'assets/images/grandes_jorasses.jpg',
      description: 'Face nord légendaire, l\'une des plus grandes faces nord des Alpes .',
      latitude: 45.8692,
      longitude: 6.9828,
      rayonDeclenchement: 1500,
      margeAltitude: 150,
    ),
        Montagne(
      id: 'aiguille_verte',
      nom: 'Aiguille Verte',
      altitude: 4122,
      localisation: 'Alpes, Haute-Savoie',
      difficulte: 'Difficile',
      imageUrl: 'assets/images/aiguille_verte.jpg',
      description: 'Sommet emblématique du massif du Mont-Blanc, réputé pour ses voies techniques.On dit souvent que son nom proviendrait de la teinte bleu-vert que prend la glace qui recouvre le sommet lorsque le soleil l\'éclaire de profil. ',
      latitude: 45.9361,
      longitude: 6.9781,
      rayonDeclenchement: 1000,
      margeAltitude: 100,
    ),
    Montagne(
  id: 'grande_rocheuse',
  nom: 'Grande Rocheuse',
  altitude: 4102,  // La Grande Rocheuse fait partie du massif de la Barre des Écrins
  localisation: 'Alpes, Hautes-Alpes/Isère',
  difficulte: 'Difficile',
  imageUrl: 'assets/images/grande_rocheuse.jpg',
  description: 'Sommet majeur du massif des Écrins, voisine de la Barre des Écrins. Ascension glaciaire technique réservée aux alpinistes expérimentés.',
  latitude: 44.9208,  // Coordonnées proches de la Barre des Écrins
  longitude: 6.3556,
  rayonDeclenchement: 800,
  margeAltitude: 100,
),
    Montagne(
      id: 'barre_des_ecrins',
      nom: 'Barre des Écrins',
      altitude: 4102,
      localisation: 'Alpes, Hautes-Alpes',
      difficulte: 'Difficile',
      imageUrl: 'assets/images/barre_des_ecrins.jpg',
      description: 'Point culminant du massif des Écrins et des Alpes du Sud.',
      latitude: 44.9242,
      longitude: 6.3581,
      rayonDeclenchement: 1500,
      margeAltitude: 150,
    ),
    Montagne(
      id: 'dent_du_geant',
      nom: 'Dent du Géant',
      altitude: 4013,
      localisation: 'Alpes, Haute-Savoie (France)/Vallée d\'Aoste (Italie)',
      difficulte: 'Difficile',
      imageUrl: 'assets/images/dent_du_geant.jpg',
      description: 'Aiguille emblématique du massif du Mont-Blanc, célèbre pour sa silhouette dentelée et ses voies d\'escalade techniques. Première ascension en 1882.',
      latitude: 45.8622,
      longitude: 6.9269,
      rayonDeclenchement: 600,
      margeAltitude: 80,
),
Montagne(
  id: 'mont_pelat',
  nom: 'Mont Pelat',
  altitude: 3050,
  localisation: 'Alpes, Alpes-de-Haute-Provence',
  difficulte: 'Facile',
  imageUrl: 'assets/images/mont_pelat.jpg',
  description: 'Un des sommets du Mercantour et des Alpes du Sud offrant un panorama exceptionnel sur la Méditerranée et les Alpes. mont Pelat fait référence à son aspect dénudé, « pelé »',
  latitude: 44.3717,
  longitude: 6.7058,
  rayonDeclenchement: 600,
  margeAltitude: 80,
),
    Montagne(
      id: 'pic_midi_ossau',
      nom: 'Pic du Midi d\'Ossau',
      altitude: 2884,
      localisation: 'Pyrénées, France',
      difficulte: 'Modérée',
      imageUrl: 'assets/images/pic_midi_ossau.jpg',
      description: 'Sommet emblématique des Pyrénées',
      latitude: 42.8364,
      longitude: -0.4425,
      rayonDeclenchement: 500,
      margeAltitude: 100,
    ),
    Montagne(
      id: 'mont_ventoux',
      nom: 'Mont Ventoux',
      altitude: 1912,
      localisation: 'Provence, France',
      difficulte: 'Facile',
      imageUrl: 'assets/images/ventoux.jpg',
      description: 'Géant de Provence, célèbre pour le Tour de France',
      latitude: 44.1744,
      longitude: 5.2787,
      rayonDeclenchement: 500,
      margeAltitude: 100,
    ),
    Montagne(
      id: 'puy_de_dome',
      nom: 'Puy de Dôme',
      altitude: 1465,
      localisation: 'Auvergne, France',
      difficulte: 'Facile',
      imageUrl: 'assets/images/puy_de_dome.jpg',
      description: 'Volcan emblématique de la Chaîne des Puys',
      latitude: 45.7724,
      longitude: 2.9644,
      rayonDeclenchement: 300,
      margeAltitude: 500,
    ),
    Montagne(
      id: 'test_maison',
      nom: 'Point Test GPS',
      altitude:380,  
      localisation: 'Près de chez vous',
      difficulte: 'Test',
      imageUrl: 'assets/images/test_gps.jpg',  
      description: 'Point de test GPS pour vérifier le fonctionnement de l\'application. Rendez-vous à cette position pour débloquer ce sommet !',
      latitude:43.624849, 
      longitude:6.7723615,  
      rayonDeclenchement: 1000, 
      margeAltitude: 500,  
    ),
  ];
}

void main() async {
   WidgetsFlutterBinding.ensureInitialized();
  
  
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
// MENU PRINCIPAL - Avec profil et 3 cases
class MenuPrincipal extends StatelessWidget {
  const MenuPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, size: 40, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PageProfil()),
              );
            },
          ),
          const SizedBox(width: 10),
          // Icône GPS cachée - appui long pour accéder au test
GestureDetector(
  onLongPress: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PageTestGPS()),
    );
  },
  child: const Icon(
    Icons.gps_fixed,
    color: Colors.grey,
    size: 30,
  ),
),
        ],
      ),
      extendBodyBehindAppBar: true,
body: Stack( // ⬅️ Utiliser Stack au lieu de Container
  children: [
    // Image de fond qui prend TOUT l'écran
    Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/Mountain fond ecran.png'),
          fit: BoxFit.cover,
        ),
      ),
    ),
    // Contenu par-dessus l'image
    Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 100),
          const Text(
            'Menu Principal',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 40),
          
          // Case 1 - À GAUCHE
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.3,
            child: CaseMenu(
              titre: 'Ma Collection',
              icone: Icons.map,
              couleur: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PageCollection()),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          
          // Case 2 - À GAUCHE
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.3,
            child: CaseMenu(
              titre: 'Exploration',
              icone: Icons.hiking,
              couleur: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PageExploration ()),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          
          // Case 3 - À GAUCHE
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
  ],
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

// PAGE 1 
// PAGE COLLECTION DE MONTAGNES
class PageCollection extends StatefulWidget {
  const PageCollection({super.key});

  @override
  State<PageCollection> createState() => _PageCollectionState();
}

class _PageCollectionState extends State<PageCollection> {
  // REMPLACEZ la map par une méthode qui lit depuis SharedPreferences
  Future<Map<String, bool>> _getMontagnesDebloquees() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, bool> result = {};
    
    for (var montagne in BaseMontagnes.montagnes) {
      result[montagne.id] = prefs.getBool('montagne_${montagne.id}') ?? false;
    }
    
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ma Collection'),
      ),
      body: FutureBuilder<Map<String, bool>>(
        future: _getMontagnesDebloquees(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final montagnesDebloquees = snapshot.data ?? {};
          return _buildCollection(montagnesDebloquees);
        },
      ),
    );
  }

Widget _buildCollection(Map<String, bool> montagnesDebloquees) {
  // Diviser les montagnes par catégorie d'altitude
  final montagnes4000 = BaseMontagnes.montagnes.where((m) => m.altitude >= 4000).toList();
  final montagnes3000 = BaseMontagnes.montagnes.where((m) => m.altitude >= 3000 && m.altitude < 4000).toList();
  final montagnes2000 = BaseMontagnes.montagnes.where((m) => m.altitude >= 2000 && m.altitude < 3000).toList();
  final montagnes1000 = BaseMontagnes.montagnes.where((m) => m.altitude >= 1000 && m.altitude < 2000).toList();
  final montagnesBas = BaseMontagnes.montagnes.where((m) => m.altitude < 1000).toList();

  return ListView(
    padding: const EdgeInsets.all(12),
    children: [
      // === 4000m+ ===
      if (montagnes4000.isNotEmpty) ...[
        _buildSectionTitre('⛰️ Sommets 4000m+'),
        _buildGridMontagnes(montagnes4000, montagnesDebloquees),
        const SizedBox(height: 20),
      ],
      
      // === 3000m-3999m ===
      if (montagnes3000.isNotEmpty) ...[
        _buildSectionTitre(' Sommets 3000m+'),
        _buildGridMontagnes(montagnes3000, montagnesDebloquees),
        const SizedBox(height: 20),
      ],
      
      // === 2000m-2999m ===
      if (montagnes2000.isNotEmpty) ...[
        _buildSectionTitre(' Sommets 2000m+'),
        _buildGridMontagnes(montagnes2000, montagnesDebloquees),
        const SizedBox(height: 20),
      ],
      
      // === 1000m-1999m ===
      if (montagnes1000.isNotEmpty) ...[
        _buildSectionTitre(' Sommets 1000m+'),
        _buildGridMontagnes(montagnes1000, montagnesDebloquees),
        const SizedBox(height: 20),
      ],
      
      // === <1000m ===
      if (montagnesBas.isNotEmpty) ...[
        _buildSectionTitre(' Sommets <1000m'),
        _buildGridMontagnes(montagnesBas, montagnesDebloquees),
      ],
    ],
  );
}

Widget _buildSectionTitre(String titre) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4),
    child: Text(
      titre,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.green,
      ),
    ),
  );
}

Widget _buildGridMontagnes(List<Montagne> montagnes, Map<String, bool> montagnesDebloquees) {
  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 4,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 0.7,
    ),
    itemCount: montagnes.length,
itemBuilder: (context, index) {
  final montagne = montagnes[index];
  final estDebloquee = montagnesDebloquees[montagne.id] ?? false; // ⬅️ AJOUTEZ CETTE LIGNE
  return _buildCarteMontagne(montagne, estDebloquee); // ⬅️ AJOUTEZ LE PARAMÈTRE
},
  );
}
Color _getCouleurBadge(int altitude) {
  if (altitude >= 4000) return Colors.yellow[800]!;
  if (altitude >= 3000) return Colors.deepPurple[800]!;
  if (altitude >= 2000) return Colors.blue[700]!;
  if (altitude >= 1000) return Colors.green[700]!;
  return Colors.green[700]!;
}
  Widget _buildCarteMontagne(Montagne montagne, bool estDebloquee) {
    return GestureDetector(
      onTap: () {
        if (estDebloquee) {
          _voirDetails(montagne);
        } else {
          _montrerVerrouillee(montagne);
        }
      },
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        
        child: Stack(
          children: [
            // Image de fond avec effet grisé si non débloquée
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ColorFiltered(
                colorFilter: estDebloquee
                    ? ColorFilter.mode(Colors.transparent, BlendMode.multiply)
                    : ColorFilter.matrix([
                        0.5, 0.5, 0.5, 0, 0,   // Gris
                        0.5, 0.5, 0.5, 0, 0,
                        0.5, 0.5, 0.5, 0, 0,
                        0, 0, 0, 1, 0,
                      ]),
                child: Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(montagne.imageUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            
            // Overlay sombre pour le texte
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.8),
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(8),
                    bottomRight: Radius.circular(8),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      montagne.nom,
                      style: TextStyle(
                        color: estDebloquee ? Colors.white : Colors.grey[400],
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                        maxLines: 2, // Maximum 2 lignes
                    overflow: TextOverflow.ellipsis,
                    ),
                     const SizedBox(height: 2),
                    Text(
                      '${montagne.altitude}m - ${montagne.localisation}',
                      style: TextStyle(
                        color: estDebloquee ? Colors.white70 : Colors.grey[500],
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Badge "Verrouillé" si non débloquée
            if (!estDebloquee)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getCouleurBadge(montagne.altitude).withAlpha(230),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '🔒 Verrouillé',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            
            // Badge "Débloqué" si débloquée
            if (estDebloquee)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getCouleurBadge(montagne.altitude).withAlpha(230),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    '✓ Débloqué',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            
            // Icône de cadenas au centre si non débloquée
            if (!estDebloquee)
              Center(
                child: Icon(
                  Icons.lock,
                  size: 40,
                  color: const Color.fromRGBO(255, 255, 255, 204),
                ),
              ),
          ],
        ),
      ),
    );
  }

 void _voirDetails(Montagne montagne) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => PageDetailMontagne(montagne: montagne),
    ),
  );
}



  void _montrerVerrouillee(Montagne montagne) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Montagne verrouillée'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock, size: 50, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              montagne.nom,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Rendez-vous sur place pour débloquer cette montagne !',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                // Rediriger vers la page exploration
                // Navigator.push(...);
                             Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PageExploration()),
              );
              },
              icon: const Icon(Icons.explore),
              label: const Text('Aller à l\'exploration'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
// PAGE DE DÉTAIL D'UNE MONTAGNE
class PageDetailMontagne extends StatelessWidget {
  final Montagne montagne;
  
  const PageDetailMontagne({super.key, required this.montagne});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(montagne.nom),
        backgroundColor: Colors.green[700],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image en grand
            Container(
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: const Color.fromRGBO(0, 0, 0, 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                child: Image.asset(
                  montagne.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(
                          Icons.terrain,
                          size: 100,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            
            // Infos principales
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Titre
                  Text(
                    montagne.nom,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  
                  const SizedBox(height: 10),
                  
                  // Localisation
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.grey, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        montagne.localisation,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Cartes d'informations
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _infoCard('Altitude', '${montagne.altitude}m', Icons.terrain),
                      _infoCard('Difficulté', montagne.difficulte, Icons.flag),
                    ],
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Description
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    montagne.description,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Coordonnées GPS
                  const Text(
                    'Coordonnées GPS',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        children: [
                          _coordinateItem('Latitude', '${montagne.latitude}°'),
                          const SizedBox(height: 10),
                          _coordinateItem('Longitude', '${montagne.longitude}°'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(String titre, String valeur, IconData icone) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Icon(icone, size: 30, color: Colors.green),
            const SizedBox(height: 8),
            Text(
              titre,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            Text(
              valeur,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _coordinateItem(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// PAGE EXPLORATION - Pour débloquer les sommets sur place
// PAGE EXPLORATION - Pour débloquer les sommets sur place
class PageExploration extends StatefulWidget {
  const PageExploration({super.key});

  @override
  State<PageExploration> createState() => _PageExplorationState();
}

class _PageExplorationState extends State<PageExploration> {
  Position? _positionActuelle;
  List<Montagne> _montagnesProches = [];
  bool _scanEnCours = false;
   var _timer;
  int _montagnesTotal = BaseMontagnes.montagnes.length;
  int _montagnesDebloquees = 0;
  
  var Timer;

  @override
  void initState() {
    super.initState();
    _compterMontagnesDebloquees();
    _demarrerScan();
  }

  Future<void> _compterMontagnesDebloquees() async {
    final prefs = await SharedPreferences.getInstance();
    int count = 0;
    for (var montagne in BaseMontagnes.montagnes) {
      if (prefs.getBool('montagne_${montagne.id}') ?? false) {
        count++;
      }
    }
    if (mounted) {
      setState(() {
        _montagnesDebloquees = count;
      });
    }
  }

  Future<void> _demarrerScan() async {
    setState(() {
      _scanEnCours = true;
    });

    // Scanner toutes les 10 secondes
    const dureeScan = Duration(seconds: 10);
    
    _timer = Timer.periodic(dureeScan, (timer) async {
      if (!_scanEnCours) {
        timer.cancel();
        return;
      }
      await _verifierPosition();
    });
    
    // Première vérification immédiate
    await _verifierPosition();
  }

  Future<void> _verifierPosition() async {
    final position = await GeolocService.getCurrentPosition();
    
    if (position == null) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('GPS non disponible. Activez votre localisation.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (mounted) {
      setState(() {
        _positionActuelle = position;
      });
    }

    if (mounted) {
      _verifierMontagnesProches(position);
    }
  }

  void _verifierMontagnesProches(Position position) async {
    final montagnesDebloquables = <Montagne>[];
    
    for (var montagne in BaseMontagnes.montagnes) {
      if (GeolocService.peutDebloquerMontagne(position, montagne)) {
        montagnesDebloquables.add(montagne);
      }
    }

    if (!mounted) return;
    
    setState(() {
      _montagnesProches = montagnesDebloquables;
    });
    
    // Proposer de débloquer automatiquement
    for (var montagne in montagnesDebloquables) {
      if (!mounted) return;
      _proposerDeblocage(montagne);
    }
  }

  void _proposerDeblocage(Montagne montagne) async {
    if (!mounted) return;
    
    final prefs = await SharedPreferences.getInstance();
    final estDejaDebloquee = prefs.getBool('montagne_${montagne.id}') ?? false;
    
    if (!mounted) return;
    
    if (!estDejaDebloquee) {
      _montrerDialogDeblocage(montagne);
    }
  }

  void _montrerDialogDeblocage(Montagne montagne) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.green[50]!,
                Colors.white,
              ],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icône animée
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Colors.green[400]!,
                      Colors.green[600]!,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.flag,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              
              // Titre
              Text(
                '🎉 Sommet Détecté !',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[800],
                ),
              ),
              const SizedBox(height: 16),
              
              // Nom de la montagne
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  montagne.nom,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[900],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              
              // Informations
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.terrain, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${montagne.altitude}m',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    montagne.localisation,
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Message
              const Text(
                'Vous êtes à proximité de ce sommet !\nVoulez-vous le débloquer dans votre collection ?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              
              // Boutons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(color: Colors.grey[300]!),
                      ),
                      child: const Text(
                        'Plus tard',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _debloquerMontagne(montagne);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.flag, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Débloquer !',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _debloquerMontagne(Montagne montagne) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('montagne_${montagne.id}', true);
    await prefs.setString('date_${montagne.id}', DateTime.now().toIso8601String());
    
    await _compterMontagnesDebloquees();
    
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ ${montagne.nom} débloqué !'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
    
    if (mounted) {
      setState(() {
        _montagnesProches = _montagnesProches.where((m) => m.id != montagne.id).toList();
      });
    }
  }

  @override
  void dispose() {
    _scanEnCours = false;
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exploration GPS'),
        backgroundColor: Colors.green[700],
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(15),
          ),
        ),
        actions: [
          // Indicateur de statut GPS
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _scanEnCours ? Colors.green : Colors.grey,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(
                  _scanEnCours ? Icons.gps_fixed : Icons.gps_not_fixed,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 4),
                Text(
                  _scanEnCours ? 'ACTIF' : 'INACTIF',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          // CARTE DE PROGRESSION EN HAUT
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.green[700]!,
                  Colors.green[900]!,
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                const Row(
                  children: [
                    Icon(Icons.flag, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'PROGRESSION',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Barre de progression
                Stack(
                  children: [
                    Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(50),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        double progress = _montagnesTotal > 0
                            ? _montagnesDebloquees / _montagnesTotal
                            : 0;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          width: constraints.maxWidth * progress,
                          height: 10,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.yellow[400]!,
                                Colors.orange[400]!,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$_montagnesDebloquees/$_montagnesTotal sommets',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${((_montagnesDebloquees / _montagnesTotal) * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // CARTE DE STATUT GPS
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.gps_fixed, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'STATUT GPS',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildStatusIndicator(
                      active: _scanEnCours,
                      label: 'Scan',
                    ),
                    const SizedBox(width: 20),
                    _buildStatusIndicator(
                      active: _positionActuelle != null,
                      label: 'Position',
                    ),
                    const SizedBox(width: 20),
                    _buildStatusIndicator(
                      active: _montagnesProches.isNotEmpty,
                      label: 'Sommets détectés',
                    ),
                  ],
                ),
                if (_positionActuelle != null) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  _buildPositionInfo(),
                ],
              ],
            ),
          ),

          // TITRE DES SOMMETS DÉTECTÉS
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sommets à portée',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_montagnesProches.length} trouvé(s)',
                    style: TextStyle(
                      color: Colors.green[800],
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // LISTE DES SOMMETS
          Expanded(
            child: _montagnesProches.isEmpty
                ? _buildAucuneMontagne()
                : _buildListeMontagnesAmelioree(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          setState(() {
            _scanEnCours = !_scanEnCours;
          });
          if (_scanEnCours) {
            _demarrerScan();
          } else {
            _timer?.cancel();
          }
        },
        backgroundColor: _scanEnCours ? Colors.orange : Colors.green,
        icon: Icon(_scanEnCours ? Icons.pause : Icons.play_arrow),
        label: Text(_scanEnCours ? 'PAUSE' : 'SCANNER'),
        elevation: 4,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildStatusIndicator({required bool active, required String label}) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? Colors.green[100] : Colors.grey[100],
            border: Border.all(
              color: active ? Colors.green : Colors.grey,
              width: 2,
            ),
          ),
          child: Icon(
            active ? Icons.check : Icons.close,
            color: active ? Colors.green : Colors.grey,
            size: 24,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: active ? Colors.green[800] : Colors.grey[600],
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPositionInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Position actuelle:',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildCoordinateItem('Lat', _positionActuelle!.latitude.toStringAsFixed(6)),
            _buildCoordinateItem('Lon', _positionActuelle!.longitude.toStringAsFixed(6)),
            _buildCoordinateItem('Alt', '${_positionActuelle!.altitude.toStringAsFixed(0)}m'),
          ],
        ),
      ],
    );
  }

  Widget _buildCoordinateItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue[100]!),
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAucuneMontagne() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey[100],
                border: Border.all(color: Colors.grey[300]!, width: 2),
              ),
              child: const Icon(
                Icons.explore_outlined,
                size: 60,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Aucun sommet détecté',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Déplacez-vous près d\'un sommet pour le débloquer. Activez votre GPS et assurez-vous d\'avoir une bonne connexion.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _verifierPosition,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Vérifier maintenant'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListeMontagnesAmelioree() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      itemCount: _montagnesProches.length,
      itemBuilder: (context, index) {
        final montagne = _montagnesProches[index];
        return FutureBuilder<bool>(
          future: _estMontagneDebloquee(montagne.id),
          builder: (context, snapshot) {
            final estDebloquee = snapshot.data ?? false;
            
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    image: DecorationImage(
                      image: AssetImage(montagne.imageUrl),
                      fit: BoxFit.cover,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(50),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                title: Text(
                  montagne.nom,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: estDebloquee ? Colors.green[800] : Colors.grey[800],
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.terrain, size: 12, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          '${montagne.altitude}m',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.location_on, size: 12, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            montagne.localisation,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (estDebloquee) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.green[100]!),
                        ),
                        child: const Text(
                          '✓ Déjà débloqué',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                trailing: estDebloquee
                    ? const Icon(Icons.check_circle, color: Colors.green, size: 30)
                    : ElevatedButton(
                        onPressed: () => _debloquerMontagne(montagne),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                        child: const Text(
                          'Débloquer',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
              ),
            );
          },
        );
      },
    );
  }

  Future<bool> _estMontagneDebloquee(String montagneId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('montagne_$montagneId') ?? false;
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



// PAGE DE TEST GPS POUR TOUS VOS SOMMETS
class PageTestGPS extends StatefulWidget {
  const PageTestGPS({super.key});

  @override
  State<PageTestGPS> createState() => _PageTestGPSState();
}

class _PageTestGPSState extends State<PageTestGPS> {
  Position? _positionActuelle;
  final Map<String, bool> _resultatsTest = {};

  // Liste de TOUS vos sommets pour tester
  final List<Map<String, dynamic>> _sommetsTest = [
    {
      'nom': 'Mont Blanc',
      'lat': 45.8326,
      'lon': 6.8652,
      'alt': 4809,
      'montagneId': 'mont_blanc',
    },
    {
      'nom': 'Mont Maudit',
      'lat': 45.8497,
      'lon': 6.8842,
      'alt': 4465,
      'montagneId': 'mont_maudit',
    },
    {
      'nom': 'Dôme du Goûter',
      'lat': 45.8386,
      'lon': 6.8464,
      'alt': 4304,
      'montagneId': 'dome_du_gouter',
    },
    {
      'nom': 'Grandes Jorasses',
      'lat': 45.8692,
      'lon': 6.9828,
      'alt': 4208,
      'montagneId': 'grandes_jorasses',
    },
    {
      'nom': 'Aiguille Verte',
      'lat': 45.9361,
      'lon': 6.9781,
      'alt': 4122,
      'montagneId': 'aiguille_verte',
    },
    {
      'nom': 'Grande Rocheuse',
      'lat': 44.9208,
      'lon': 6.3556,
      'alt': 4102,
      'montagneId': 'grande_rocheuse',
    },
    {
      'nom': 'Barre des Écrins',
      'lat': 44.9242,
      'lon': 6.3581,
      'alt': 4102,
      'montagneId': 'barre_des_ecrins',
    },
    {
      'nom': 'Dent du Géant',
      'lat': 45.8622,
      'lon': 6.9269,
      'alt': 4013,
      'montagneId': 'dent_du_geant',
    },
    {
      'nom': 'Mont Pelat',
      'lat': 44.3717,
      'lon': 6.7058,
      'alt': 3050,
      'montagneId': 'mont_pelat',
    },
    {
      'nom': 'Pic du Midi d\'Ossau',
      'lat': 42.8364,
      'lon': -0.4425,
      'alt': 2884,
      'montagneId': 'pic_midi_ossau',
    },
    {
      'nom': 'Mont Ventoux',
      'lat': 44.1744,
      'lon': 5.2787,
      'alt': 1912,
      'montagneId': 'mont_ventoux',
    },
    {
      'nom': 'Puy de Dôme',
      'lat': 45.7724,
      'lon': 2.9644,
      'alt': 1465,
      'montagneId': 'puy_de_dome',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test GPS - Tous les Sommets'),
        backgroundColor: Colors.blue[800],
      ),
      body: Column(
        children: [
          // En-tête avec statistiques
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text(
                    'Test de détection GPS',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statCard('Sommets', _sommetsTest.length.toString()),
                      _statCard(
                        'Tests réussis',
                        '${_resultatsTest.values.where((r) => r).length}/${_sommetsTest.length}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Position simulée
          if (_positionActuelle != null)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    const Text(
                      'Position simulée actuelle',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text('Lat: ${_positionActuelle!.latitude.toStringAsFixed(4)}°'),
                        Text('Lon: ${_positionActuelle!.longitude.toStringAsFixed(4)}°'),
                        Text('Alt: ${_positionActuelle!.altitude.toStringAsFixed(0)}m'),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          // Liste des sommets à tester
          Expanded(
            child: ListView.builder(
              itemCount: _sommetsTest.length,
              itemBuilder: (context, index) {
                final sommet = _sommetsTest[index];
                final montagne = _trouverMontagneParId(sommet['montagneId']);
                final testReussi = _resultatsTest[sommet['montagneId']] ?? false;

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    leading: _getIconAltitude(sommet['alt']),
                    title: Text(
                      sommet['nom'],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getCouleurAltitude(sommet['alt']),
                      ),
                    ),
                    subtitle: Text('${sommet['alt']}m - ${montagne.difficulte}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Indicateur résultat
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: testReussi ? Colors.green[100] : Colors.grey[200],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            testReussi ? '✅ OK' : '❌ À tester',
                            style: TextStyle(
                              color: testReussi ? Colors.green[800] : Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Bouton test
                        IconButton(
                          icon: const Icon(Icons.play_arrow, color: Colors.blue),
                          tooltip: 'Tester ce sommet',
                          onPressed: () => _testerSommet(sommet),
                        ),
                      ],
                    ),
                    onTap: () => _testerSommet(sommet),
                  ),
                );
              },
            ),
          ),

          // Boutons d'action
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Test rapide de tous les sommets
                ElevatedButton.icon(
                  onPressed: _testerTousLesSommets,
                  icon: const Icon(Icons.assistant_navigation),
                  label: const Text('Tester automatiquement tous les sommets'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.blue,
                  ),
                ),
                const SizedBox(height: 10),
                // Test avec variations
                OutlinedButton.icon(
                  onPressed: _testerVariations,
                  icon: const Icon(Icons.bar_chart),
                  label: const Text('Tests approfondis avec variations'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String titre, String valeur) {
    return Column(
      children: [
        Text(
          titre,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        Text(
          valeur,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Icon _getIconAltitude(int altitude) {
    if (altitude >= 4000) return const Icon(Icons.landscape, color: Colors.red);
    if (altitude >= 3000) return const Icon(Icons.terrain, color: Colors.orange);
    if (altitude >= 2000) return const Icon(Icons.landscape, color: Colors.purple);
    if (altitude >= 1000) return const Icon(Icons.terrain, color: Colors.blue);
    return const Icon(Icons.landscape, color: Colors.green);
  }

  Color _getCouleurAltitude(int altitude) {
    if (altitude >= 4000) return Colors.red[800]!;
    if (altitude >= 3000) return Colors.orange[800]!;
    if (altitude >= 2000) return Colors.purple[700]!;
    if (altitude >= 1000) return Colors.blue[700]!;
    return Colors.green[700]!;
  }

  Montagne _trouverMontagneParId(String id) {
    return BaseMontagnes.montagnes.firstWhere((m) => m.id == id);
  }

  void _testerSommet(Map<String, dynamic> sommet) {
    final position = Position(
      longitude: sommet['lon'],
      latitude: sommet['lat'],
      timestamp: DateTime.now(),
      accuracy: 5.0,
      altitude: sommet['alt'].toDouble(),
      altitudeAccuracy: 2.0,
      heading: 0.0,
      headingAccuracy: 0.0,
      speed: 0.0,
      speedAccuracy: 0.0,
    );

    setState(() {
      _positionActuelle = position;
    });

    final montagne = _trouverMontagneParId(sommet['montagneId']);
    final peutDebloquer = GeolocService.peutDebloquerMontagne(position, montagne);
    final distance = GeolocService.calculateDistance(
      position.latitude,
      position.longitude,
      montagne.latitude,
      montagne.longitude,
    );

    _resultatsTest[sommet['montagneId']] = peutDebloquer;

    _montrerResultatDetaille(sommet['nom'], montagne, peutDebloquer, distance);
  }

void _testerTousLesSommets() async {
  for (var sommet in _sommetsTest) {
    await Future.delayed(const Duration(milliseconds: 300));
    // VÉRIFICATION DE mounted avant chaque test
    if (!mounted) return;
    _testerSommet(sommet);
  }
  if (!mounted) return;
    // Résumé final
  final reussis = _resultatsTest.values.where((r) => r).length;
  final total = _sommetsTest.length;

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Résumé: $reussis/$total tests réussis'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Détails par sommet:'),
            const SizedBox(height: 10),
            ..._sommetsTest.map((sommet) {
              final reussi = _resultatsTest[sommet['montagneId']] ?? false;
              return Row(
                children: [
                  Icon(reussi ? Icons.check : Icons.close, 
                       size: 16, 
                       color: reussi ? Colors.green : Colors.red),
                  const SizedBox(width: 8),
                  Expanded(child: Text(sommet['nom'])),
                ],
              );
            }),
            const SizedBox(height: 20),
            if (reussis < total)
              const Text(
                'Conseil: Augmentez les paramètres suivants pour les sommets non détectés:\n'
                '• rayonDeclenchement (ex: 500 → 1000)\n'
                '• margeAltitude (ex: 100 → 200)',
                style: TextStyle(color: Colors.orange),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _testerVariations() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tests avec variations'),
        content: const Text(
          'Choisissez un sommet pour tester différentes positions:\n\n'
          '• Exactement au sommet\n'
          '• À différentes distances\n'
          '• À différentes altitudes\n'
          '• À la limite du rayon de déclenchement',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _testerAvecVariationsAvancees();
            },
            child: const Text('Continuer'),
          ),
        ],
      ),
    );
  }

  void _testerAvecVariationsAvancees() {
    // Ici vous pourriez implémenter des tests plus avancés
    // Pour l'instant, on teste juste tous les sommets
    _testerTousLesSommets();
  }

  void _montrerResultatDetaille(String nomSommet, Montagne montagne, bool reussi, double distance) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(reussi ? '✅ $nomSommet' : '❌ $nomSommet'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Altitude: ${montagne.altitude}m'),
            Text('Rayon: ${montagne.rayonDeclenchement}m'),
            Text('Marge altitude: ±${(montagne.altitudeMax - montagne.altitude) ~/ 2}m'),
            const SizedBox(height: 10),
            Text('Distance calculée: ${distance.toStringAsFixed(0)}m'),
            Text('Altitude simulée: ${_positionActuelle!.altitude.toStringAsFixed(0)}m'),
            const SizedBox(height: 10),
            Text(
              reussi
                  ? '✅ Ce sommet serait débloqué sur le terrain!'
                  : '❌ Ce sommet ne serait PAS débloqué',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: reussi ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
          if (!reussi)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _suggereParametres(montagne, distance);
              },
              child: const Text('Ajuster paramètres'),
            ),
        ],
      ),
    );
  }

  void _suggereParametres(Montagne montagne, double distance) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajustement des paramètres'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pour que ce sommet soit détecté:'),
            const SizedBox(height: 10),
            if (distance > montagne.rayonDeclenchement)
              Text('→ Augmentez rayonDeclenchement à: ${(distance + 100).toStringAsFixed(0)}m'),
            if ((_positionActuelle!.altitude < montagne.altitudeMin) ||
                (_positionActuelle!.altitude > montagne.altitudeMax))
              Text('→ Augmentez margeAltitude à: ${((_positionActuelle!.altitude - montagne.altitude).abs() + 50).toStringAsFixed(0)}m'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}