import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/university.dart';
import '../services/university_service.dart';

/// Los cuatro estados de la pantalla de búsqueda.
enum SearchState {
  initial,
  loading,
  success,
  error,
}

class UniversitySearchScreen extends StatefulWidget {
  const UniversitySearchScreen({super.key});

  @override
  State<UniversitySearchScreen> createState() => _UniversitySearchScreenState();
}

class _UniversitySearchScreenState extends State<UniversitySearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final UniversityService _universityService = UniversityService();

  SearchState _currentState = SearchState.initial;
  List<University> _universities = [];
  String _errorMessage = '';
  String _lastSearchCountry = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Realiza la búsqueda llamando al servicio aislado.
  Future<void> _performSearch(String country) async {
    if (country.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Por favor, ingresa el nombre de un país.',
            style: GoogleFonts.outfit(),
          ),
          backgroundColor: Colors.amber[800],
        ),
      );
      return;
    }

    setState(() {
      _currentState = SearchState.loading;
      _lastSearchCountry = country.trim();
    });

    try {
      final results = await _universityService.fetchUniversities(country);
      setState(() {
        _universities = results;
        _currentState = SearchState.success;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _currentState = SearchState.error;
      });
    }
  }

  /// Carga datos locales (Mock) en caso de fallas de red o para demostración rápida.
  void _loadDemoData() {
    setState(() {
      _currentState = SearchState.loading;
    });

    // Simulamos un pequeño retraso para mantener la experiencia de usuario premium (feedback visual)
    Future.delayed(const Duration(milliseconds: 600), () {
      final String searchPattern = _searchController.text.trim().toLowerCase();
      final mockList = UniversityService.getMockData();
      
      final filtered = searchPattern.isEmpty
          ? mockList
          : mockList.where((uni) {
              return uni.country.toLowerCase().contains(searchPattern);
            }).toList();

      setState(() {
        _universities = filtered;
        _currentState = SearchState.success;
        _lastSearchCountry = searchPattern.isEmpty ? 'Todos (Mock)' : _searchController.text;
      });
    });
  }

  /// Muestra una alerta con el enlace o simula su apertura.
  void _handleWebsiteClick(University university) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            const Icon(Icons.language, color: Color(0xFF1E3C72)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Visitar Sitio Web',
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E3C72),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Universidad:',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            Text(
              university.name,
              style: GoogleFonts.outfit(fontSize: 15),
            ),
            const SizedBox(height: 12),
            Text(
              'Enlace:',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                university.website.isNotEmpty ? university.website : 'No disponible',
                style: GoogleFonts.firaCode(
                  fontSize: 13,
                  color: Colors.blue[800],
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cerrar',
              style: GoogleFonts.outfit(color: Colors.grey[600]),
            ),
          ),
          if (university.website.isNotEmpty)
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Simulando apertura de: ${university.website}',
                      style: GoogleFonts.outfit(),
                    ),
                    duration: const Duration(seconds: 2),
                    backgroundColor: const Color(0xFF2A5298),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3C72),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Abrir Enlace',
                style: GoogleFonts.outfit(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        // Fondo degradado sutil y premium
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF0F4F8),
              Color(0xFFE2E8F0),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header de la Aplicación
                _buildHeader(),
                const SizedBox(height: 20),

                // Caja de control de Búsqueda (TextField + ElevatedButton)
                _buildSearchCard(),
                const SizedBox(height: 24),

                // Área de Contenido (reacciona a los estados de la app)
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _buildStateView(theme),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Construye el encabezado de la pantalla
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3C72),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1E3C72).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.school_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'UniFinder',
              style: GoogleFonts.outfit(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1E3C72),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Buscador de Universidades Global',
          style: GoogleFonts.outfit(
            fontSize: 15,
            color: Colors.blueGrey[600],
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  /// Componente de búsqueda que contiene el TextField y ElevatedButton
  Widget _buildSearchCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Campo de Entrada (TextField)
          TextField(
            controller: _searchController,
            style: GoogleFonts.outfit(fontSize: 16),
            textInputAction: TextInputAction.search,
            onSubmitted: _performSearch,
            decoration: InputDecoration(
              hintText: 'Ingresa un país (ej. Colombia, Lithuania)',
              hintStyle: GoogleFonts.outfit(color: Colors.grey[400]),
              prefixIcon: const Icon(Icons.public, color: Color(0xFF1E3C72)),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                          _currentState = SearchState.initial;
                          _universities = [];
                        });
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey[200]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey[200]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF1E3C72), width: 1.8),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            onChanged: (text) {
              // Actualiza para mostrar/ocultar el botón de limpiar
              setState(() {});
            },
          ),
          const SizedBox(height: 12),

          // Botón de búsqueda (ElevatedButton)
          ElevatedButton(
            onPressed: () => _performSearch(_searchController.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3C72),
              foregroundColor: Colors.white,
              shadowColor: const Color(0xFF1E3C72).withValues(alpha: 0.4),
              elevation: 4,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.search_rounded, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Buscar Universidades',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Decide qué vista mostrar basada en el estado actual
  Widget _buildStateView(ThemeData theme) {
    switch (_currentState) {
      case SearchState.initial:
        return _buildInitialView();
      case SearchState.loading:
        return _buildLoadingView();
      case SearchState.success:
        return _buildResultsView();
      case SearchState.error:
        return _buildErrorView();
    }
  }

  /// VISTA: ESTADO INICIAL
  Widget _buildInitialView() {
    return Center(
      key: const ValueKey('initial'),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.blueGrey.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.search_rounded,
                size: 80,
                color: Color(0xFF2A5298),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '¿Listo para explorar?',
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E3C72),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: Text(
                'Escribe un país en la barra superior y descubre su oferta académica de forma inmediata.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: Colors.blueGrey[600],
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: () {
                _searchController.text = 'Colombia';
                _performSearch('Colombia');
              },
              icon: const Icon(Icons.lightbulb_outline, size: 18, color: Color(0xFF1E3C72)),
              label: Text(
                'Probar con "Colombia"',
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E3C72),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// VISTA: ESTADO DE CARGA
  Widget _buildLoadingView() {
    return Center(
      key: const ValueKey('loading'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                ),
              ],
            ),
            child: const CircularProgressIndicator(
              strokeWidth: 4,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1E3C72)),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Consultando base de datos...',
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1E3C72),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Esto tomará solo unos segundos.',
            style: GoogleFonts.outfit(
              fontSize: 13,
              color: Colors.blueGrey[400],
            ),
          ),
        ],
      ),
    );
  }

  /// VISTA: ESTADO DE RESULTADOS
  Widget _buildResultsView() {
    if (_universities.isEmpty) {
      return Center(
        key: const ValueKey('empty_results'),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.sentiment_dissatisfied_rounded,
                  size: 64,
                  color: Colors.amber[800],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Sin resultados para "$_lastSearchCountry"',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey[800],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),
                child: Text(
                  'No encontramos universidades asociadas a este país en nuestro servidor. Intenta buscando otro país.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: Colors.blueGrey[500],
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _loadDemoData,
                icon: const Icon(Icons.settings_backup_restore, size: 18),
                label: Text(
                  'Cargar datos de prueba (Mock)',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1E3C72),
                  side: const BorderSide(color: Color(0xFF1E3C72)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      key: const ValueKey('results_list'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Indicador de cantidad de resultados
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Resultados en "$_lastSearchCountry"',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.blueGrey[700],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3C72).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_universities.length} encontradas',
                  style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E3C72),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Lista dinámica (ListView.builder)
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: _universities.length,
            itemBuilder: (context, index) {
              final university = _universities[index];
              return _buildUniversityCard(university);
            },
          ),
        ),
      ],
    );
  }

  /// Tarjeta de universidad individual
  Widget _buildUniversityCard(University university) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _handleWebsiteClick(university),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Icono conceptual / decorativo de Universidad
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    color: Color(0xFF1E3C72),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),

                // Información de la universidad
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        university.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: Colors.grey[500],
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              university.country,
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Botón de acción rápido
                if (university.website.isNotEmpty)
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: Colors.grey[400],
                  )
                else
                  Icon(
                    Icons.link_off_rounded,
                    size: 16,
                    color: Colors.grey[300],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// VISTA: ESTADO DE ERROR
  Widget _buildErrorView() {
    return Center(
      key: const ValueKey('error'),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 64,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 16),
              Text(
                'Error de Conexión',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[900],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  color: Colors.grey[700],
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      _performSearch(_searchController.text);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1E3C72),
                      side: const BorderSide(color: Color(0xFF1E3C72)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'Reintentar',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _loadDemoData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3C72),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'Ver Demo Local',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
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
}
