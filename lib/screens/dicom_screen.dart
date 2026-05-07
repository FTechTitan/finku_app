import 'package:flutter/material.dart';

class DicomScreen extends StatefulWidget {
  const DicomScreen({super.key});

  @override
  State<DicomScreen> createState() => _DicomScreenState();
}

class _DicomScreenState extends State<DicomScreen> {
  static const _lima = Color(0xFFC8F55A);
  static const _green = Color(0xFF22C55E);
  static const _red = Color(0xFFEF4444);
  static const _cardBg = Color(0xFF1A2E45);

  // Deudas de ejemplo para el demo
  final List<_Deuda> _deudas = [
    _Deuda(
      acreedor: 'BancoEstado',
      monto: 1_250_000,
      fechaOrigen: DateTime(2018, 3, 15),
      tipo: 'ordinaria',
    ),
    _Deuda(
      acreedor: 'Ripley',
      monto: 430_000,
      fechaOrigen: DateTime(2020, 7, 1),
      tipo: 'ordinaria',
    ),
    _Deuda(
      acreedor: 'CMR Falabella',
      monto: 890_000,
      fechaOrigen: DateTime(2016, 11, 20),
      tipo: 'ejecutiva',
    ),
    _Deuda(
      acreedor: 'Caja Los Andes',
      monto: 2_100_000,
      fechaOrigen: DateTime(2023, 1, 10),
      tipo: 'ordinaria',
    ),
  ];

  String _formatMonto(int monto) {
    final str = monto.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return '\$${buffer.toString()}';
  }

  bool _esPrescrita(DateTime fecha, String tipo) {
    final now = DateTime.now();
    final anos = tipo == 'ejecutiva' ? 2 : 5;
    return now.difference(fecha).inDays > (anos * 365);
  }

  @override
  Widget build(BuildContext context) {
    final prescritas = _deudas.where(
      (d) => _esPrescrita(d.fechaOrigen, d.tipo),
    );
    final vigentes = _deudas.where(
      (d) => !_esPrescrita(d.fechaOrigen, d.tipo),
    );
    final totalPrescrito = prescritas.fold<int>(
      0,
      (sum, d) => sum + d.monto,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Salir de DICOM'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Banner prescripción
          if (prescritas.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _green.withAlpha(30),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _green.withAlpha(80)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: _green, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '${prescritas.length} deuda(s) PRESCRITA(S)',
                        style: TextStyle(
                          color: _green,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tienes ${_formatMonto(totalPrescrito)} en deudas que ya no son exigibles por ley (Art. 2515 Código Civil). Puedes solicitar su eliminación del registro.',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Cita legal
          _LegalBadge(
            label: 'Art. 2515 Código Civil',
            body:
                'Las deudas ordinarias prescriben en 5 años. Las ejecutivas en 2 años.',
          ),
          const SizedBox(height: 24),

          Text(
            'Tus deudas en DICOM',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),

          // Lista de deudas
          ..._deudas.map(
            (deuda) => _DeudaCard(
              deuda: deuda,
              prescrita: _esPrescrita(deuda.fechaOrigen, deuda.tipo),
              formatMonto: _formatMonto,
            ),
          ),

          const SizedBox(height: 24),

          // Botón carta prescripción
          if (prescritas.isNotEmpty)
            ElevatedButton.icon(
              onPressed: () => _mostrarCarta(context, prescritas.toList()),
              icon: const Icon(Icons.description_rounded),
              label: const Text('Generar Carta de Prescripción'),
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
            ),
        ],
      ),
    );
  }

  void _mostrarCarta(BuildContext context, List<_Deuda> prescritas) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A2E45),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, controller) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.white30,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'Carta de Prescripción',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Basada en Ley 19.628 y Art. 2515 CC',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  controller: controller,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _generarCarta(prescritas),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        height: 1.6,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close),
                label: const Text('Cerrar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white10,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _generarCarta(List<_Deuda> prescritas) {
    final now = DateTime.now();
    final meses = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
    ];
    final fecha =
        '${now.day} de ${meses[now.month - 1]} de ${now.year}';

    final detalles = prescritas
        .map(
          (d) =>
              '• ${d.acreedor}: ${_formatMonto(d.monto)} (${d.tipo == 'ejecutiva' ? '2' : '5'} años de prescripción)',
        )
        .join('\n');

    return '''Santiago, $fecha

A quien corresponda:
EMPRESA DICOM / EQUIFAX CHILE S.A.
Presente

De mi consideración:

Yo, [NOMBRE COMPLETO], RUT [XX.XXX.XXX-X], domiciliado en [DIRECCIÓN], mediante la presente carta vengo en solicitar la ELIMINACIÓN de los siguientes registros de morosidad de su base de datos, en virtud de la prescripción de las deudas que se detallan:

DEUDAS PRESCRITAS:
$detalles

FUNDAMENTO LEGAL:
1. Artículo 2515 del Código Civil: "Este tiempo es en general de tres años para las acciones ejecutivas y de cinco para las ordinarias."
2. Ley N° 19.628 sobre Protección de la Vida Privada, Art. 17: prohíbe mantener en registros datos relativos a obligaciones de carácter económico, financiero que hubieren sido extinguidas.
3. La deuda se encuentra prescrita conforme a la ley y por ende no puede seguir siendo objeto de cobro ni de registro negativo.

Se solicita respetuosamente proceder a la eliminación inmediata de los registros indicados y a certificar dicha eliminación a esta parte.

Atentamente,

[NOMBRE COMPLETO]
RUT: [XX.XXX.XXX-X]
Teléfono: [+56 9 XXXX XXXX]
Email: [correo@ejemplo.com]''';
  }
}

class _Deuda {
  final String acreedor;
  final int monto;
  final DateTime fechaOrigen;
  final String tipo;

  const _Deuda({
    required this.acreedor,
    required this.monto,
    required this.fechaOrigen,
    required this.tipo,
  });
}

class _DeudaCard extends StatelessWidget {
  final _Deuda deuda;
  final bool prescrita;
  final String Function(int) formatMonto;

  static const _green = Color(0xFF22C55E);
  static const _red = Color(0xFFEF4444);

  const _DeudaCard({
    required this.deuda,
    required this.prescrita,
    required this.formatMonto,
  });

  @override
  Widget build(BuildContext context) {
    final color = prescrita ? _green : _red;
    final label = prescrita ? 'PRESCRITA' : 'VIGENTE';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2E45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color.withAlpha(60),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deuda.acreedor,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatMonto(deuda.monto),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tipo: ${deuda.tipo} · ${deuda.fechaOrigen.year}',
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withAlpha(80)),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalBadge extends StatelessWidget {
  final String label;
  final String? body;

  const _LegalBadge({required this.label, this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2E45),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFC8F55A).withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFC8F55A),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (body != null) ...[
            const SizedBox(height: 4),
            Text(
              body!,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
