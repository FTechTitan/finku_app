import 'dart:math';
import 'package:flutter/material.dart';

class PensionesScreen extends StatefulWidget {
  const PensionesScreen({super.key});

  @override
  State<PensionesScreen> createState() => _PensionesScreenState();
}

class _PensionesScreenState extends State<PensionesScreen> {
  static const _lima = Color(0xFFC8F55A);
  static const _purple = Color(0xFFA855F7);

  // Datos reales Ley 21.735
  static const double _pgu = 214296;
  static const double _rendimientoAnual = 0.045;

  final _sueldoController = TextEditingController(text: '800000');
  final _edadController = TextEditingController(text: '35');
  final _ahorroController = TextEditingController(text: '12000000');

  String _afp = 'AFP Uno';
  double? _pensionEstimada;

  final Map<String, double> _comisionesAfp = {
    'AFP Uno': 0.0049,
    'Cuprum': 0.0143,
    'Habitat': 0.0095,
    'Planvital': 0.0080,
    'ProVida': 0.0117,
    'Capital': 0.0144,
  };

  void _calcular() {
    final sueldo = double.tryParse(
      _sueldoController.text.replaceAll('.', ''),
    );
    final edad = int.tryParse(_edadController.text);
    final ahorro = double.tryParse(
      _ahorroController.text.replaceAll('.', ''),
    );

    if (sueldo == null || edad == null || ahorro == null) return;

    final anosRestantes = max(0, 65 - edad);
    final comision = _comisionesAfp[_afp] ?? 0.01;
    final cotizacionMensual = sueldo * 0.10;
    final cotizacionAnual = cotizacionMensual * 12;

    // Valor futuro del ahorro actual
    final vfAhorroActual =
        ahorro * pow(1 + _rendimientoAnual, anosRestantes);

    // Valor futuro de las cotizaciones futuras
    double vfCotizaciones = 0;
    if (anosRestantes > 0) {
      vfCotizaciones =
          cotizacionAnual * ((pow(1 + _rendimientoAnual, anosRestantes) - 1) / _rendimientoAnual);
    }

    final capitalAcumulado =
        (vfAhorroActual + vfCotizaciones) * (1 - comision);

    // Pensión mensual con expectativa de vida 20 años post-jubilación
    final mesesRetiro = 20 * 12;
    final pensionMensual = capitalAcumulado / mesesRetiro;

    setState(() {
      _pensionEstimada = pensionMensual;
    });
  }

  String _formatMonto(double monto) {
    final str = monto.toInt().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return '\$${buffer.toString()}';
  }

  String _semaforo(double pension, double sueldo) {
    final tasa = pension / sueldo;
    if (tasa >= 0.70) return 'green';
    if (tasa >= 0.50) return 'yellow';
    return 'red';
  }

  @override
  void dispose() {
    _sueldoController.dispose();
    _edadController.dispose();
    _ahorroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sueldo = double.tryParse(
      _sueldoController.text.replaceAll('.', ''),
    ) ?? 800000;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Pensión'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // PGU info
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _purple.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _purple.withAlpha(60)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, color: _purple, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'PGU mínima garantizada: ${_formatMonto(_pgu)}/mes (Ley 21.735)',
                    style: TextStyle(
                      color: _purple,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Calculadora de Pensión',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),

          _CampoNumerico(
            label: 'Sueldo bruto mensual',
            controller: _sueldoController,
            prefix: '\$',
          ),
          const SizedBox(height: 14),
          _CampoNumerico(
            label: 'Edad actual',
            controller: _edadController,
            suffix: 'años',
          ),
          const SizedBox(height: 14),
          _CampoNumerico(
            label: 'Ahorro acumulado en AFP',
            controller: _ahorroController,
            prefix: '\$',
          ),
          const SizedBox(height: 14),

          // Selector AFP
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'AFP',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2E45),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _afp,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF1A2E45),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    items: _comisionesAfp.keys.map((afp) {
                      final comision = (_comisionesAfp[afp]! * 100)
                          .toStringAsFixed(2);
                      return DropdownMenuItem(
                        value: afp,
                        child: Text('$afp ($comision% comisión)'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _afp = val);
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: _calcular,
            style: ElevatedButton.styleFrom(
              backgroundColor: _lima,
              foregroundColor: const Color(0xFF0D1B2A),
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            child: const Text('Calcular mi Pensión'),
          ),

          if (_pensionEstimada != null) ...[
            const SizedBox(height: 28),
            _ResultadoPension(
              pension: _pensionEstimada!,
              sueldo: sueldo,
              pgu: _pgu,
              formatMonto: _formatMonto,
              semaforo: _semaforo(_pensionEstimada!, sueldo),
            ),
          ],

          const SizedBox(height: 32),
          const _AccionesRecomendadas(),
        ],
      ),
    );
  }
}

class _CampoNumerico extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? prefix;
  final String? suffix;

  const _CampoNumerico({
    required this.label,
    required this.controller,
    this.prefix,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white, fontFamily: 'monospace'),
          decoration: InputDecoration(
            prefixText: prefix,
            prefixStyle: const TextStyle(color: Colors.white54),
            suffixText: suffix,
            suffixStyle: const TextStyle(color: Colors.white54),
            filled: true,
            fillColor: const Color(0xFF1A2E45),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultadoPension extends StatelessWidget {
  final double pension;
  final double sueldo;
  final double pgu;
  final String Function(double) formatMonto;
  final String semaforo;

  const _ResultadoPension({
    required this.pension,
    required this.sueldo,
    required this.pgu,
    required this.formatMonto,
    required this.semaforo,
  });

  Color get _color {
    switch (semaforo) {
      case 'green':
        return const Color(0xFF22C55E);
      case 'yellow':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFFEF4444);
    }
  }

  String get _emoji {
    switch (semaforo) {
      case 'green':
        return '✅ Excelente';
      case 'yellow':
        return '⚠️ Moderada';
      default:
        return '🔴 Baja';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasa = (pension / sueldo * 100).toStringAsFixed(1);
    final pensionTotal = max(pension, pgu);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2E45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _color.withAlpha(80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _emoji,
            style: TextStyle(
              color: _color,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tu pensión estimada',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                formatMonto(pensionTotal),
                style: TextStyle(
                  color: _color,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tasa de reemplazo',
                style: TextStyle(color: Colors.white38, fontSize: 12),
              ),
              Text(
                '$tasa% del sueldo',
                style: TextStyle(color: _color, fontSize: 13),
              ),
            ],
          ),
          if (pension < pgu) ...[
            const SizedBox(height: 8),
            Text(
              'Con PGU garantizada: ${formatMonto(pgu)}/mes',
              style: const TextStyle(
                color: Color(0xFFA855F7),
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 16),
          // Barra comparativa
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Sueldo actual',
                    style: TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                  Text(
                    formatMonto(sueldo),
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: 1.0,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white24),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pensión estimada ($tasa%)',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                  Text(
                    formatMonto(pensionTotal),
                    style: TextStyle(
                      color: _color,
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: (pensionTotal / sueldo).clamp(0.0, 1.0),
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation<Color>(_color),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccionesRecomendadas extends StatelessWidget {
  const _AccionesRecomendadas();

  @override
  Widget build(BuildContext context) {
    const acciones = [
      ('Cotiza sin lagunas', 'Cada mes sin cotizar reduce tu pensión. Formaliza tu trabajo.'),
      ('Cambia a AFP Uno', 'La comisión más baja del mercado (0.49%). Ahorra más.'),
      ('Ahorra con APV', 'El APV tiene beneficio tributario. Hasta \$600k/año exento.'),
      ('Posterga la jubilación', 'Cada año extra trabajando aumenta la pensión ~5-8%.'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Acciones para mejorar tu pensión',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        ...acciones.map(
          (accion) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1A2E45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFC8F55A),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        accion.$1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        accion.$2,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
