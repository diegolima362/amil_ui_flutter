import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

typedef FontBuilder = TextStyle Function({TextStyle? textStyle});

/// Uma fonte do Google Fonts e a chamada que aparece no código gerado.
enum CatalogFont {
  anton('Anton', GoogleFonts.anton),
  bagelFatOne('Bagel Fat One', GoogleFonts.bagelFatOne),
  dmSans('DM Sans', GoogleFonts.dmSans),
  figtree('Figtree', GoogleFonts.figtree),
  fredoka('Fredoka', GoogleFonts.fredoka),
  geist('Geist', GoogleFonts.geist),
  gloock('Gloock', GoogleFonts.gloock),
  gowunBatang('Gowun Batang', GoogleFonts.gowunBatang),
  grenze('Grenze', GoogleFonts.grenze),
  ibmPlexSans('IBM Plex Sans', GoogleFonts.ibmPlexSans),
  inter('Inter', GoogleFonts.inter),
  josefinSans('Josefin Sans', GoogleFonts.josefinSans),
  lora('Lora', GoogleFonts.lora),
  manrope('Manrope', GoogleFonts.manrope),
  martianMono('Martian Mono', GoogleFonts.martianMono),
  michroma('Michroma', GoogleFonts.michroma),
  newsreader('Newsreader', GoogleFonts.newsreader),
  nunito('Nunito', GoogleFonts.nunito),
  outfit('Outfit', GoogleFonts.outfit),
  overpass('Overpass', GoogleFonts.overpass),
  plusJakartaSans('Plus Jakarta Sans', GoogleFonts.plusJakartaSans),
  sourceSans3('Source Sans 3', GoogleFonts.sourceSans3),
  workSans('Work Sans', GoogleFonts.workSans);

  const CatalogFont(this.label, this.builder);

  static CatalogFont? of(FontBuilder? builder) =>
      values.where((font) => font.builder == builder).firstOrNull;

  final String label;
  final FontBuilder builder;
}
