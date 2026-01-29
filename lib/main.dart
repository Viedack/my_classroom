// lib/main.dart
// ignore_for_file: constant_identifier_names

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'excel_downloader.dart';

// === Config del servidor ===
const String SERVER_BASE = "http://10.26.231.5:5001";

const Color colorGuinda = Color(0xFF9C0033);
const Color fondoBlanco = Colors.white;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Classroom',
      debugShowCheckedModeBanner: false,
      // Español
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        scaffoldBackgroundColor: fondoBlanco,
        appBarTheme: const AppBarTheme(
          backgroundColor: fondoBlanco,
          foregroundColor: colorGuinda,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: colorGuinda,
            foregroundColor: Colors.white,
          ),
        ),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

/* =========================================================
 *         WIDGET BANNER RESPONSIVO (proporcional)
 * ========================================================= */

class BannerUT extends StatelessWidget {
  final double widthFactor; // porcentaje del ancho de pantalla
  const BannerUT({super.key, this.widthFactor = 0.7});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Center(
      child: SizedBox(
        width: w * widthFactor,
        child: Image.asset(
          'assets/images/bannerut.png',
          fit: BoxFit.contain, // mantiene proporción
        ),
      ),
    );
  }
}

/* =========================================================
 *                SESIÓN (en memoria, demo)
 * ========================================================= */

class AppSession extends ChangeNotifier {
  static final AppSession I = AppSession._();
  AppSession._();

  String? _docenteActual;

  /// grupos asignados por docente
  final Map<String, Set<String>> _gruposPorDocente = {};

  /// materia asignada por docente (para mostrar bajo el grupo)
  final Map<String, Materia?> _materiaPorDocente = {};

  String get docenteActual => _docenteActual ?? 'Docente';

  void setDocenteActual(String nombre) {
    _docenteActual = nombre;
    notifyListeners();
  }

  void asignarGrupos(String docente, Iterable<String> grupos) {
    final set = _gruposPorDocente.putIfAbsent(docente, () => <String>{});
    set.addAll(grupos);
    notifyListeners();
  }

  void asignarMateria(String docente, Materia? materia) {
    _materiaPorDocente[docente] = materia;
    notifyListeners();
  }

  Materia? materiaDeDocente(String docente) => _materiaPorDocente[docente];

  List<String> gruposDeDocente(String docente) {
    final set = _gruposPorDocente[docente];
    if (set == null) return <String>[];
    final list = set.toList()..sort();
    return list;
  }
}

/* =========================================================
 *                DATOS: DOCENTES / MATERIAS / GRUPOS
 * ========================================================= */

const List<String> kDocentes = [
  'Adrián Fermín Peña Delgado',
  'Alejandra Berenice Pantoja Calcáneo',
  'Alejandrina Antonio Antonio',
  'Amparo González Morales',
  'Andrea De La Fuente Marrufo',
  'Arturo César Martínez Arellano',
  'Audomaro Duran Bautista',
  'Carlos Mercadillo Aguilar',
  'David Judiel Altamirano Del Ángel',
  'Edgar Alberto González Morales',
  'Edgar Uxmal Maya Palacios',
  'Elvis Carrillo Ortega',
  'Felipe Duran Bautista',
  'Francisco Diego Hernández',
  'Francisco Rodríguez Rodríguez',
  'Gilberto Soriano Mar',
  'Hilda Lizeth Torres Espinosa',
  'Ingryt Karely Pedraza Vázquez',
  'Irma Leticia González Antonio',
  'Javier Rossete García',
  'Jesús Eduardo Pedraza Barrón',
  'Jesús Rafael Domínguez Torres',
  'Jorge Alberto González Charles',
  'José Alberto Mendoza Caudillo',
  'Jose Alfonso Sánchez Cortez',
  'José Antonio Rodríguez Ahumada',
  'Jose Genaro González Hernández',
  'José Luis Ocampo Casados',
  'Juan Alberto Moctezuma Aguilar',
  'Juan Enrique Mariño Fierros',
  'Juan José Ávila Vázquez',
  'Julio César Martínez Gómez',
  'Karla Cristina Córdoba Bond',
  'Lilia Gabriela Barrios Rodríguez',
  'Lucero Rodríguez Estrada',
  'Luis José Betancourt Juárez',
  'Marco Antonio Merino Treviño',
  'María Teresa González Barrón',
  'Mario Enrique Barrios Aguilar',
  'Marisela Alvarado Medellín',
  'Néstor Ramírez Morales',
  'Nicolas Torres Cruz',
  'Oscar Martínez Hernández',
  'Roberto Galindo Del Valle',
  'Rubén Loredo Amaro',
  'Sandra Edith Ramos Ramírez',
  'Sergio Paz Ramírez',
];

class Materia {
  final String nombre;
  final String clave;
  const Materia(this.nombre, this.clave);
}

const List<Materia> kMaterias = [
  Materia('Matemáticas Para Ingeniería II','592181'),
  Materia('Diseño De Sistemas','592182'),
  Materia('Ingeniería Económica','592183'),
  Materia('Aire Acondicionado Y Refrigeración','592184'),
  Materia('Inglés VII','592185'),
  Materia('Planeación Y Organización Del Trabajo','592186'),
  Materia('Matemáticas Para ingeniería I','612071'),
  Materia('Física Para Ingeniería','612072'),
  Materia('Instrumentación Virtual','612073'),
  Materia('Electricidad Industrial','612074'),
  Materia('Inglés VI','612075'),
  Materia('Administración Del Tiempo','612076'),
  Materia('Sistemas De Manufactura Flexible','612001'),
  Materia('Control Lógico Avanzado','612002'),
  Materia('Dispositivos Digitales Programables','612003'),
  Materia('Integradora','612004'),
  Materia('Inglés IX','612005'),
  Materia('Negociación Empresarial','612006'),
  Materia('Álgebra Lineal','41123'),
  Materia('Física','41223'),
  Materia('Electricidad Y Magnetismo','41323'),
  Materia('Herramientas Informáticas I4.0','41423'),
  Materia('Procesos Productivos','41523'),
  Materia('Elementos Dimensionales','41623'),
  Materia('Inglés I','41723'),
  Materia('Expresión Oral Y Escrita I','41823'),
  Materia('Formación Sociocultural I','41923'),
  Materia('Formación Sociocultural IV','44923'),
  Materia('Cálculo Integral','44123'),
  Materia('Estructura Y Propiedades De Los Materiales','44223'),
  Materia('Instrumentación Industrial','44323'),
  Materia('Análisis De Circuitos Eléctricos','44423'),
  Materia('Dispositivos Digitales','44523'),
  Materia('Lenguaje De Programación','44623'),
  Materia('Dispositivos Analógicos','44723'),
  Materia('Inglés IV','44823'),
  Materia('Funciones Matemáticas','541921'),
  Materia('Física','541922'),
  Materia('Termodinámica','541923'),
  Materia('Mecánica Industrial','541924'),
  Materia('Dibujo Industrial','541925'),
  Materia('Energías Renovables','541926'),
  Materia('Seguridad Industrial','541927'),
  Materia('Inglés II','541928'),
  Materia('Formación Sociocultural II','541929'),
  Materia('Gestión de la Energía','591951'),
  Materia('Instalaciones Eléctricas Industriales','591952'),
  Materia('Control de la Demanda','591953'),
  Materia('Automatización','591954'),
  Materia('Sistemas Fotovoltaicos','591955'),
  Materia('Integradora II','591956'),
  Materia('Inglés V','591957'),
  Materia('Expresión Oral y Escrita II','591958'),
  Materia('Tutoría','TUT'),
];

const List<String> kGrupos = [
  'IMEC-8A','IMEC-8B','IMEC-8C','IMEC-8D','IMEC-8E',
  'IMEC-11A','IMEC-11B','IMEC-11C','IMEC-11D','IMEC-11E',
  'IER-8A',
  'MEC-2A','MEC-2B','MEC-2C','MEC-2D','MEC-4E','MEC-2F','MEC-2G',
  'MEC-5A','MEC-5B','MEC-5C','MEC-5D','MEC-6E','MEC-5F','MEC-5G',
  'ER-2A','ER-2B','ER-5A',
];

/* ============================
 *           LOGIN
 * ============================ */
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final u = TextEditingController();
  final p = TextEditingController();
  String e = '';

  bool _valid() => u.text.trim() == 'admin' && p.text == 'admin';

  void _goTeacher() {
    if (_valid()) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const TeacherHomePage()));
    } else {
      setState(() => e = 'Usuario o contraseña incorrectos');
    }
  }

  void _goAdmin() {
    if (_valid()) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminHomePage()));
    } else {
      setState(() => e = 'Usuario o contraseña incorrectos');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // importante para reacomodar con el teclado
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 24, right: 24, top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const BannerUT(widthFactor: 0.70),
                      const SizedBox(height: 20),
                      const Icon(Icons.lock_outline, size: 80, color: colorGuinda),
                      const SizedBox(height: 20),
                      TextField(
                        controller: u,
                        decoration: const InputDecoration(labelText: 'Usuario'),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: p,
                        decoration: const InputDecoration(labelText: 'Contraseña'),
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _goTeacher(),
                      ),
                      const SizedBox(height: 12),
                      if (e.isNotEmpty)
                        Text(e, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 20),

                      // Botones adaptativos (sin overflow)
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 140),
                            child: ElevatedButton(
                              onPressed: _goTeacher,
                              child: const Text('Entrar (Docente)'),
                            ),
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 140),
                            child: OutlinedButton(
                              onPressed: _goAdmin,
                              child: const Text('Entrar (Administrador)'),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(), // ocupa altura y permite encoger
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/* ============================
 *       HOME DOCENTE
 * ============================ */
class TeacherHomePage extends StatefulWidget {
  const TeacherHomePage({super.key});

  @override
  State<TeacherHomePage> createState() => _TeacherHomePageState();
}

class _TeacherHomePageState extends State<TeacherHomePage> {
  @override
  void initState() {
    super.initState();
    AppSession.I.addListener(_refresh);
  }

  @override
  void dispose() {
    AppSession.I.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final nombre = AppSession.I.docenteActual;
    final grupos = AppSession.I.gruposDeDocente(nombre);
    final materia = AppSession.I.materiaDeDocente(nombre);

    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
        leading: IconButton(
          tooltip: 'Regresar al inicio',
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (route) => false,
            );
          },
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          const BannerUT(widthFactor: 0.60),
          const SizedBox(height: 12),
          const Text(
            'Mis Grupos',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: colorGuinda),
          ),
          const SizedBox(height: 8),
          Text(
            'Bienvenido Mtro. $nombre',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorGuinda),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: grupos.isEmpty
                ? const Center(child: Text('Aún no tienes grupos asignados'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: grupos.length,
                    itemBuilder: (ctx, i) => GrupoCard(
                      nombreGrupo: grupos[i],
                      materia: materia,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/* ============================
 *   CARD DE GRUPO (DESCARGA)
 * ============================ */
class GrupoCard extends StatefulWidget {
  final String nombreGrupo;
  final Materia? materia;
  const GrupoCard({super.key, required this.nombreGrupo, this.materia});

  @override
  State<GrupoCard> createState() => _GrupoCardState();
}

class _GrupoCardState extends State<GrupoCard> {
  bool open = false;

  String _slug(String s) {
    final out = s
        .toLowerCase()
        .replaceAll(RegExp(r'[áàä]'), 'a')
        .replaceAll(RegExp(r'[éèë]'), 'e')
        .replaceAll(RegExp(r'[íìï]'), 'i')
        .replaceAll(RegExp(r'[óòö]'), 'o')
        .replaceAll(RegExp(r'[úùü]'), 'u')
        .replaceAll(RegExp(r'ñ'), 'n')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')         // <-- corregido
        .replaceAll(RegExp(r'^_+|_+$'), '');    // <-- corregido
    return out.isEmpty ? 'sin_nombre' : out;
  }

  String _buildExcelFileName() {
    final grupoSlug = _slug(widget.nombreGrupo);
    final docenteSlug = _slug(AppSession.I.docenteActual);
    final materia = widget.materia;
    final materiaSlug = _slug(materia?.nombre ?? 'todas');
    return 'Pase_${grupoSlug}_materia_${materiaSlug}_docente_${docenteSlug}.xlsx';
  }

  Future<void> _descargarPlantilla() async {
    try {
      final d = ExcelDownloader(SERVER_BASE);
      final alive = await d.ping();
      if (!mounted) return;
      if (!alive) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Servidor no responde /ping en $SERVER_BASE')),
        );
        return;
      }

      final fileName = _buildExcelFileName();
      final where = await d.downloadAndOpen(fallbackFileName: fileName);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Excel descargado: $where')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al descargar: $e')),
      );
    }
  }

  void _subirFormato() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Subir plantilla (demo)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final materia = widget.materia;
    final subTitleText = materia == null
        ? 'Materia: (todas)'
        : 'Materia: ${materia.nombre}  •  Clave: ${materia.clave}';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ExpansionTile(
        initiallyExpanded: open,
        onExpansionChanged: (v) => setState(() => open = v),
        title: Text(
          widget.nombreGrupo,
          style: const TextStyle(color: colorGuinda, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subTitleText),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Descargar pase de lista',
                  style: TextStyle(color: colorGuinda, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _descargarPlantilla,
                      icon: const Icon(Icons.download),
                      label: const Text('Descargar plantilla'),
                    ),
                    ElevatedButton.icon(
                      onPressed: _subirFormato,
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Cargar plantilla'),
                    ),
                    const Text('Formato: .xlsx'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================
 *     ADMIN: SERVICIOS ESC.
 * ============================ */
class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Servicios escolares'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: const [
          SizedBox(height: 8),
          BannerUT(widthFactor: 0.60),
          SizedBox(height: 12),
          Text(
            'Asignación de grupos a docentes',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: colorGuinda),
          ),
          SizedBox(height: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _AsignadorPanel(),
            ),
          ),
        ],
      ),
    );
  }
}

class _AsignadorPanel extends StatefulWidget {
  const _AsignadorPanel({super.key});

  @override
  State<_AsignadorPanel> createState() => _AsignadorPanelState();
}

class _AsignadorPanelState extends State<_AsignadorPanel> {
  String? docenteSel;
  Materia? materiaSel;
  final Set<String> gruposSel = {};

  void _msg(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  void _elegirMateria() async {
    final chosen = await showModalBottomSheet<Materia>(
      context: context,
      showDragHandle: true,
      builder: (_) => ListView(
        children: kMaterias
            .map((m) => ListTile(
                  title: Text(m.nombre),
                  subtitle: Text('CLAVE: ${m.clave}'),
                  onTap: () => Navigator.pop(context, m),
                ))
            .toList(),
      ),
    );
    if (chosen != null) setState(() => materiaSel = chosen);
  }

  void _toggleGrupo(String g, bool v) {
    setState(() => v ? gruposSel.add(g) : gruposSel.remove(g));
  }

  void _asignar() {
    if (docenteSel == null || docenteSel!.isEmpty) {
      _msg('Selecciona un docente'); return;
    }
    if (materiaSel == null) {
      _msg('Elige una materia'); return;
    }
    if (gruposSel.isEmpty) {
      _msg('Selecciona al menos un grupo'); return;
    }

    AppSession.I.setDocenteActual(docenteSel!);
    AppSession.I.asignarGrupos(docenteSel!, gruposSel);
    AppSession.I.asignarMateria(docenteSel!, materiaSel);

    _msg('Asignado a $docenteSel: ${gruposSel.join(", ")} (Materia: ${materiaSel!.nombre})');
    setState(() {
      gruposSel.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DropdownButtonFormField<String>(
          value: docenteSel,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Docente', border: OutlineInputBorder() ),
          items: kDocentes.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
          onChanged: (v) {
            setState(() => docenteSel = v);
            if (v != null && v.isNotEmpty) AppSession.I.setDocenteActual(v);
          },
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: _elegirMateria,
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(
              materiaSel == null
                  ? 'Elegir materia (todas) • ver CLAVE'
                  : 'Materia: ${materiaSel!.nombre}  •  CLAVE: ${materiaSel!.clave}',
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('Grupos (todos)',
              style: TextStyle(color: colorGuinda, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView(
            children: kGrupos
                .map((g) => CheckboxListTile(
                      dense: true,
                      value: gruposSel.contains(g),
                      title: Text(g),
                      onChanged: (v) => _toggleGrupo(g, v ?? false),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _asignar,
            icon: const Icon(Icons.save),
            label: const Text('Guardar asignación'),
          ),
        ),
      ],
    );
  }
}

/* ============================
 *           PERFIL
 * ============================ */
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Uint8List? avatarBytes;
  final nombreCtrl = TextEditingController(text: AppSession.I.docenteActual);

  void _pickAvatarDisabled() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Subir imagen desactivado temporalmente')),
    );
  }

  void _guardarPerfil() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perfil guardado (pendiente de persistir)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 56,
                  backgroundColor: colorGuinda.withOpacity(0.2),
                  backgroundImage: avatarBytes != null ? MemoryImage(avatarBytes!) : null,
                  child: avatarBytes == null ? const Icon(Icons.person, size: 56, color: colorGuinda) : null,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickAvatarDisabled,
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Subir imagen de perfil'),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _guardarPerfil,
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
