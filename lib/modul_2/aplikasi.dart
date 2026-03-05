import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../modul_3/core/theme/app_theme.dart';

void main() => runApp(const DashboardApp());

class DashboardApp extends StatelessWidget {
  const DashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      home: const DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  // Warna demo untuk setiap section
  static const List<Color> _rowColors = [
    Color(0xFF7C3AED),
    Color(0xFF6D28D9),
  ];
  static const List<Color> _columnColors = [
    Color(0xFF5B21B6),
    Color(0xFF4C1D95),
  ];
  static const List<Color> _listColors = [
    Color(0xFF7C3AED),
    Color(0xFF6D28D9),
    Color(0xFF5B21B6),
    Color(0xFF4C1D95),
    Color(0xFF3B0764),
  ];
  static const List<Color> _gridColors = [
    Color(0xFF7C3AED),
    Color(0xFF4ADE80),
    Color(0xFFF87171),
    Color(0xFFFBBF24),
    Color(0xFF38BDF8),
    Color(0xFFF472B6),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ROW Example
            Text('Row Layout', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: cs.onSurface)),
            Text('Arranges widgets horizontally', style: GoogleFonts.inter(fontSize: 12, color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 70,
                    decoration: BoxDecoration(
                      color: _rowColors[0],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(child: Text('Item 1', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w500))),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    height: 70,
                    decoration: BoxDecoration(
                      color: _rowColors[1],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(child: Text('Item 2', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w500))),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Divider(thickness: 1, color: cs.outline),
            const SizedBox(height: 16),

            // COLUMN with Containers Example
            Text('Column with Containers', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: cs.onSurface)),
            Text('Stacks widgets vertically', style: GoogleFonts.inter(fontSize: 12, color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            Container(
              width: 200,
              height: 80,
              decoration: BoxDecoration(
                color: _columnColors[0],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text('Container 1', style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: 200,
              height: 80,
              decoration: BoxDecoration(
                color: _columnColors[1],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text('Container 2', style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
              ),
            ),

            const SizedBox(height: 16),
            Divider(thickness: 1, color: cs.outline),
            const SizedBox(height: 16),

            // STACK Example
            Text('Stack Layout', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: cs.onSurface)),
            Text('Overlays widgets on top of each other', style: GoogleFonts.inter(fontSize: 12, color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.accentColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Text('Background Layer', style: GoogleFonts.inter(color: Colors.white, fontSize: 14)),
                  ),
                  Positioned(
                    bottom: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: cs.outline),
                      ),
                      child: Text('Overlay', style: GoogleFonts.inter(color: cs.onSurface, fontSize: 12, fontWeight: FontWeight.w500)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            Divider(thickness: 1, color: cs.outline),
            const SizedBox(height: 16),

            // LISTVIEW Example
            Text('ListView (Horizontal)', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: cs.onSurface)),
            Text('Scrollable list of items', style: GoogleFonts.inter(fontSize: 12, color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            SizedBox(
              height: 70,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 5,
                itemBuilder: (context, index) {
                  return Container(
                    width: 70,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: _listColors[index],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(child: Text('${index + 1}', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700))),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),
            Divider(thickness: 1, color: cs.outline),
            const SizedBox(height: 16),

            // GRIDVIEW Example
            Text('GridView', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: cs.onSurface)),
            Text('2D grid of widgets', style: GoogleFonts.inter(fontSize: 12, color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            SizedBox(
              height: 140,
              child: GridView.count(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                physics: const NeverScrollableScrollPhysics(),
                children: List.generate(6, (index) {
                  return Container(
                    decoration: BoxDecoration(
                      color: _gridColors[index],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text('${index + 1}', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}