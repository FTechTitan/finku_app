import 'package:flutter/material.dart';

class BeneficiosScreen extends StatefulWidget {
  const BeneficiosScreen({super.key});

  @override
  State<BeneficiosScreen> createState() => _BeneficiosScreenState();
}

class _BeneficiosScreenState extends State<BeneficiosScreen> {
  String _filtro = 'todos';
  static const _lima = Color(0xFFC8F55A);
  static const _blue = Color(0xFF3B82F6);

  final List<_Beneficio> _beneficios = const [
    _Beneficio(
      nombre: 'Bono Invierno',
      monto: 120_000,
      descripcion: 'Para pensionados y personas mayores de 65 años.',
      requisitos: 'Pensión en el sistema previsional · Edad ≥ 65 años',
      entidad: 'IPS / ChileAtiende',
      categoria: 'pension',
      icono: Icons.ac_unit_rounded,
    ),
    _Beneficio(
      nombre: 'PGU — Pensión Garantizada Universal',
      monto: 214_296,
      descripcion: 'Pensión base garantizada por el Estado para personas mayores de 65 años.',
      requisitos: 'Residencia ≥ 20 años en Chile · Edad ≥ 65 · No pensión AFP >800 UF',
      entidad: 'IPS',
      categoria: 'pension',
      icono: Icons.elderly_rounded,
    ),
    _Beneficio(
      nombre: 'Subsidio Habitacional DS49',
      monto: 400_000,
      descripcion: 'Subsidio para familias vulnerables para comprar o construir vivienda.',
      requisitos: 'RSH ≤ 40% · Sin propiedad · Ahorro previo',
      entidad: 'MINVU / SERVIU',
      categoria: 'vivienda',
      icono: Icons.home_rounded,
    ),
    _Beneficio(
      nombre: 'Subsidio DS1 Clase Media',
      monto: 350_000,
      descripcion: 'Subsidio habitacional para sectores medios.',
      requisitos: 'RSH 40%–80% · Sin propiedad · Capacidad de crédito',
      entidad: 'MINVU / SERVIU',
      categoria: 'vivienda',
      icono: Icons.house_rounded,
    ),
    _Beneficio(
      nombre: 'FONASA Gratuito',
      monto: 0,
      descripcion: 'Atención de salud gratuita para personas sin trabajo formal.',
      requisitos: 'Sin previsión de salud · Inscribirse en FONASA',
      entidad: 'FONASA',
      categoria: 'salud',
      icono: Icons.health_and_safety_rounded,
    ),
    _Beneficio(
      nombre: 'Bono Trabajo Mujer',
      monto: 50_000,
      descripcion: 'Subsidio mensual para incentivar el trabajo femenino.',
      requisitos: 'Mujer entre 25–59 años · RSH ≤ 45% · Contrato formal',
      entidad: 'SII / Tesorería',
      categoria: 'trabajo',
      icono: Icons.woman_rounded,
    ),
    _Beneficio(
      nombre: 'Ingreso Mínimo Garantizado (IMG)',
      monto: 120_000,
      descripcion: 'Complemento al sueldo para trabajadores de bajos ingresos.',
      requisitos: 'Contrato formal · Sueldo < 590.000 · RSH ≤ 60%',
      entidad: 'SII',
      categoria: 'trabajo',
      icono: Icons.attach_money_rounded,
    ),
    _Beneficio(
      nombre: 'IFE Laboral',
      monto: 90_000,
      descripcion: 'Ingreso para personas en búsqueda de empleo.',
      requisitos: 'Desempleado · Cotizaciones previas · RSH ≤ 60%',
      entidad: 'AFC Chile',
      categoria: 'trabajo',
      icono: Icons.work_off_rounded,
    ),
  ];

  List<_Beneficio> get _filtrados {
    if (_filtro == 'todos') return _beneficios;
    return _beneficios.where((b) => b.categoria == _filtro).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beneficios del Estado'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Filtros
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                _FiltroChip(
                  label: 'Todos',
                  selected: _filtro == 'todos',
                  onTap: () => setState(() => _filtro = 'todos'),
                ),
                const SizedBox(width: 8),
                _FiltroChip(
                  label: 'Pensión',
                  selected: _filtro == 'pension',
                  onTap: () => setState(() => _filtro = 'pension'),
                ),
                const SizedBox(width: 8),
                _FiltroChip(
                  label: 'Vivienda',
                  selected: _filtro == 'vivienda',
                  onTap: () => setState(() => _filtro = 'vivienda'),
                ),
                const SizedBox(width: 8),
                _FiltroChip(
                  label: 'Salud',
                  selected: _filtro == 'salud',
                  onTap: () => setState(() => _filtro = 'salud'),
                ),
                const SizedBox(width: 8),
                _FiltroChip(
                  label: 'Trabajo',
                  selected: _filtro == 'trabajo',
                  onTap: () => setState(() => _filtro = 'trabajo'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              itemCount: _filtrados.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final b = _filtrados[i];
                return _BeneficioCard(beneficio: b);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FiltroChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  static const _lima = Color(0xFFC8F55A);
  static const _navy = Color(0xFF0D1B2A);

  const _FiltroChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? _lima : const Color(0xFF1A2E45),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? _lima : Colors.white24,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? _navy : Colors.white70,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _BeneficioCard extends StatefulWidget {
  final _Beneficio beneficio;
  const _BeneficioCard({required this.beneficio});

  @override
  State<_BeneficioCard> createState() => _BeneficioCardState();
}

class _BeneficioCardState extends State<_BeneficioCard> {
  bool _expanded = false;

  String _formatMonto(int monto) {
    if (monto == 0) return 'Gratuito';
    final str = monto.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return '\$${buffer.toString()}/mes';
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.beneficio;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2E45),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _expanded
                ? const Color(0xFFC8F55A).withAlpha(80)
                : Colors.white.withAlpha(15),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withAlpha(30),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(b.icono, color: const Color(0xFF3B82F6), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        b.nombre,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatMonto(b.monto),
                        style: const TextStyle(
                          color: Color(0xFFC8F55A),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: Colors.white38,
                ),
              ],
            ),
            if (_expanded) ...[
              const SizedBox(height: 14),
              const Divider(color: Colors.white12),
              const SizedBox(height: 10),
              Text(
                b.descripcion,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Requisitos',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                b.requisitos,
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.account_balance_rounded,
                    color: Colors.white38,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    b.entidad,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Beneficio {
  final String nombre;
  final int monto;
  final String descripcion;
  final String requisitos;
  final String entidad;
  final String categoria;
  final IconData icono;

  const _Beneficio({
    required this.nombre,
    required this.monto,
    required this.descripcion,
    required this.requisitos,
    required this.entidad,
    required this.categoria,
    required this.icono,
  });
}
