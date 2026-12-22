import 'package:flutter/material.dart';

class PhotoCredit {
  const PhotoCredit({
    required this.title,
    required this.author,
    required this.license,
    required this.source,
    required this.licenseUrl,
  });
  final String title, author, license, source, licenseUrl;
}

const photoCredits = <String, PhotoCredit>{
  'gundem': PhotoCredit(
    title: "Historical peninsula and modern skyline of Istanbul.jpg",
    author: "Hunanuk",
    license: "CC0",
    source: "https://commons.wikimedia.org/wiki/File:Historical_peninsula_and_modern_skyline_of_Istanbul.jpg",
    licenseUrl: "http://creativecommons.org/publicdomain/zero/1.0/deed.en",
  ),
  'spor': PhotoCredit(
    title: "Adidas soccer ball on a grass pitch (Unsplash).jpg",
    author: "Peter Glaser baraida",
    license: "CC0",
    source: "https://commons.wikimedia.org/wiki/File:Adidas_soccer_ball_on_a_grass_pitch_(Unsplash).jpg",
    licenseUrl: "http://creativecommons.org/publicdomain/zero/1.0/deed.en",
  ),
  'magazin': PhotoCredit(
    title: "Beach-Please-2022-crowd-stage-lights-night-performance.jpg",
    author: "PinkBeachPlanet",
    license: "CC BY-SA 4.0",
    source: "https://commons.wikimedia.org/wiki/File:Beach-Please-2022-crowd-stage-lights-night-performance.jpg",
    licenseUrl: "https://creativecommons.org/licenses/by-sa/4.0",
  ),
  'teknoloji': PhotoCredit(
    title: "Circuit Board (260854457).jpeg",
    author: "Tobias Hanf",
    license: "CC BY-SA 3.0",
    source: "https://commons.wikimedia.org/wiki/File:Circuit_Board_(260854457).jpeg",
    licenseUrl: "https://creativecommons.org/licenses/by-sa/3.0",
  ),
  'saglik': PhotoCredit(
    title: "Stethoscope-ja-2019.jpg",
    author: "melvil",
    license: "CC BY-SA 4.0",
    source: "https://commons.wikimedia.org/wiki/File:Stethoscope-ja-2019.jpg",
    licenseUrl: "https://creativecommons.org/licenses/by-sa/4.0",
  ),
  'yazilim': PhotoCredit(
    title: "Laptop coding programs (Unsplash).jpg",
    author: "Tirza van Dijk tirzavandijk",
    license: "CC0",
    source: "https://commons.wikimedia.org/wiki/File:Laptop_coding_programs_(Unsplash).jpg",
    licenseUrl: "http://creativecommons.org/publicdomain/zero/1.0/deed.en",
  ),
  'siber-guvenlik': PhotoCredit(
    title: "Closeup-photography-of-white-gate-with-brass-colored-padlock-846288.jpg",
    author: "Bich Tran",
    license: "CC0",
    source: "https://commons.wikimedia.org/wiki/File:Closeup-photography-of-white-gate-with-brass-colored-padlock-846288.jpg",
    licenseUrl: "http://creativecommons.org/publicdomain/zero/1.0/deed.en",
  ),
  'games': PhotoCredit(
    title: "Chess game Staunton No. 6 perfil view 8.jpg",
    author: "Wilfredo Rodríguez (Wilfredor)",
    license: "CC0",
    source: "https://commons.wikimedia.org/wiki/File:Chess_game_Staunton_No._6_perfil_view_8.jpg",
    licenseUrl: "http://creativecommons.org/publicdomain/zero/1.0/deed.en",
  ),
  'quizzes': PhotoCredit(
    title: "Cup of coffee on café table.jpg",
    author: "Ssu",
    license: "CC BY-SA 4.0",
    source: "https://commons.wikimedia.org/wiki/File:Cup_of_coffee_on_caf%C3%A9_table.jpg",
    licenseUrl: "https://creativecommons.org/licenses/by-sa/4.0",
  ),
  'astrology': PhotoCredit(
    title: "Beneath the Milky Way.jpg",
    author: "ESO/Luis Calçada/Herbert Zodet",
    license: "CC BY 4.0",
    source: "https://commons.wikimedia.org/wiki/File:Beneath_the_Milky_Way.jpg",
    licenseUrl: "https://creativecommons.org/licenses/by/4.0",
  ),
  'weekend': PhotoCredit(
    title: "Ergaki, Mountain lake Skazka, Rock formations, Sayan Mountains, Russia.jpg",
    author: "Vyacheslav Argenberg",
    license: "CC BY 4.0",
    source: "https://commons.wikimedia.org/wiki/File:Ergaki,_Mountain_lake_Skazka,_Rock_formations,_Sayan_Mountains,_Russia.jpg",
    licenseUrl: "https://creativecommons.org/licenses/by/4.0",
  ),
  'team': PhotoCredit(
    title: "Thirty-five rowers on a long racing pirogue in Laos.jpg",
    author: "Basile Morin",
    license: "CC BY-SA 4.0",
    source: "https://commons.wikimedia.org/wiki/File:Thirty-five_rowers_on_a_long_racing_pirogue_in_Laos.jpg",
    licenseUrl: "https://creativecommons.org/licenses/by-sa/4.0",
  ),
};

const _newsArtwork = {
  'gundem',
  'spor',
  'magazin',
  'teknoloji',
  'saglik',
  'yazilim',
  'siber-guvenlik',
};
String artworkForCategory(String slug) =>
    'assets/illustrations/${_newsArtwork.contains(slug) ? slug : 'gundem'}-photo.jpg';

/// Generic editorial photographs never claim to depict the current news event.
class CategoryArtwork extends StatelessWidget {
  const CategoryArtwork({
    super.key,
    required this.slug,
    required this.categoryName,
  });
  final String slug, categoryName;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: LocalPhoto(
      slug: _newsArtwork.contains(slug) ? slug : 'gundem',
      height: 136,
      description: '$categoryName kategorisi için temsili fotoğraf',
    ),
  );
}

/// Bundled photo plus keyboard/screen-reader accessible attribution dialog.
class LocalPhoto extends StatelessWidget {
  const LocalPhoto({
    super.key,
    required this.slug,
    required this.height,
    this.description = 'Temsili fotoğraf',
  });
  final String slug, description;
  final double height;
  @override
  Widget build(BuildContext context) {
    final name = photoCredits.containsKey(slug) ? slug : 'gundem';
    final credit = photoCredits[name]!;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/illustrations/$name-photo.jpg',
            fit: BoxFit.cover,
            semanticLabel: description,
            cacheWidth: 1100,
            errorBuilder: (_, error, stack) => const ColoredBox(
              color: Color(0xFF20373D),
              child: Center(
                child: Text(
                  'Fotoğraf yüklenemedi',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ),
          Positioned(
            left: 8,
            bottom: 8,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xE60B1018),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                child: Text(
                  'Temsili fotoğraf',
                  style: TextStyle(color: Color(0xFFE0E7E4), fontSize: 10),
                ),
              ),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 2,
            child: IconButton(
              tooltip: 'Fotoğraf kaynak ve lisans bilgisi',
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xE60B1018),
                foregroundColor: Colors.white,
                minimumSize: const Size(44, 44),
              ),
              icon: const Icon(Icons.info_outline, size: 18),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Fotoğraf kaynak ve lisans bilgisi'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Temsili fotoğraf; haberdeki olayı göstermez. Fotoğraftaki kişi veya kuruluşların Mergen ile bağlantısı ya da desteği ima edilmez.',
                        ),
                        const SizedBox(height: 12),
                        SelectableText('Eser: ${credit.title}'),
                        SelectableText('Fotoğrafçı: ${credit.author}'),
                        SelectableText('Lisans: ${credit.license}'),
                        const Text(
                          'Değişiklik: boyutlandırma, JPEG sıkıştırması ve kapak kırpması. CC BY-SA türev fotoğraflar aynı kaynak lisansıyla sunulur.',
                        ),
                        const SizedBox(height: 12),
                        SelectableText('Kaynak: ${credit.source}'),
                        SelectableText('Lisans metni: ${credit.licenseUrl}'),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Kapat'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
