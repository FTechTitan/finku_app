import 'package:flutter/material.dart';

class ReclamosScreen extends StatefulWidget {
  const ReclamosScreen({super.key});

  @override
  State<ReclamosScreen> createState() => _ReclamosScreenState();
}

class _ReclamosScreenState extends State<ReclamosScreen> {
  int _step = 0;
  String? _institucion;
  String? _tipoReclamo;
  final _descripcionController = TextEditingController();
  final _nombreController = TextEditingController();
  final _emailController = TextEditingController();
  final _rutController = TextEditingController();

  static const _lima = Color(0xFFC8F55A);
  static const _amber = Color(0xFFF59E0B);
  static const _navy = Color(0xFF0D1B2A);

  final List<String> _instituciones = [
    'BancoEstado',
    'Banco Santander',
    'Banco de Chile',
    'Banco BCI',
    'Caja Los Andes',
    'CMR Falabella',
    'Ripley',
    'Paris / Cencosud',
    'Empresa de telecomunicaciones',
    'Isapre',
    'AFP',
    'Otra institución',
  ];

  final List<String> _tiposReclamo = [
    'Cobro indebido o no autorizado',
    'Deuda prescrita — no me eliminan del DICOM',
    'Prepago de crédito rechazado',
    'Tasa de interés mayor a la pactada',
    'Producto financiero no solicitado',
    'Problema con seguros asociados',
    'Negativa de portabilidad financiera',
    'Otro',
  ];

  @override
  void dispose() {
    _descripcionController.dispose();
    _nombreController.dispose();
    _emailController.dispose();
    _rutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reclamos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () {
            if (_step > 0) {
              setState(() => _step--);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: Column(
        children: [
          // Indicador de pasos
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: List.generate(4, (i) {
                final active = i == _step;
                final done = i < _step;
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                    height: 4,
                    decoration: BoxDecoration(
                      color: done
                          ? _lima
                          : active
                              ? _amber
                              : Colors.white12,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'Paso ${_step + 1} de 4',
                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _buildStep(),
          ),
        ],
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _StepInstitucion(
          instituciones: _instituciones,
          selected: _institucion,
          onSelect: (inst) {
            setState(() {
              _institucion = inst;
              _step = 1;
            });
          },
        );
      case 1:
        return _StepTipoReclamo(
          tipos: _tiposReclamo,
          selected: _tipoReclamo,
          onSelect: (tipo) {
            setState(() {
              _tipoReclamo = tipo;
              _step = 2;
            });
          },
        );
      case 2:
        return _StepDescripcion(
          controller: _descripcionController,
          onNext: () => setState(() => _step = 3),
        );
      case 3:
        return _StepDatos(
          nombreController: _nombreController,
          emailController: _emailController,
          rutController: _rutController,
          institucion: _institucion ?? '',
          tipoReclamo: _tipoReclamo ?? '',
          descripcion: _descripcionController.text,
          onSubmit: () => setState(() => _step = 4),
        );
      default:
        return _StepExito(
          nombre: _nombreController.text,
          institucion: _institucion ?? '',
        );
    }
  }
}

// --- Paso 1: Institución ---
class _StepInstitucion extends StatelessWidget {
  final List<String> instituciones;
  final String? selected;
  final ValueChanged<String> onSelect;

  const _StepInstitucion({
    required this.instituciones,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            '¿Contra qué institución\nquieres reclamar?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: instituciones.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (ctx, i) {
              final inst = instituciones[i];
              final isSelected = selected == inst;
              return GestureDetector(
                onTap: () => onSelect(inst),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFC8F55A).withAlpha(20)
                        : const Color(0xFF1A2E45),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFC8F55A)
                          : Colors.white12,
                    ),
                  ),
                  child: Text(
                    inst,
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFFC8F55A)
                          : Colors.white,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// --- Paso 2: Tipo de reclamo ---
class _StepTipoReclamo extends StatelessWidget {
  final List<String> tipos;
  final String? selected;
  final ValueChanged<String> onSelect;

  const _StepTipoReclamo({
    required this.tipos,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            '¿Cuál es el tipo\nde tu reclamo?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: tipos.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (ctx, i) {
              final tipo = tipos[i];
              final isSelected = selected == tipo;
              return GestureDetector(
                onTap: () => onSelect(tipo),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFC8F55A).withAlpha(20)
                        : const Color(0xFF1A2E45),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFC8F55A)
                          : Colors.white12,
                    ),
                  ),
                  child: Text(
                    tipo,
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFFC8F55A)
                          : Colors.white,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// --- Paso 3: Descripción ---
class _StepDescripcion extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onNext;

  const _StepDescripcion({
    required this.controller,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Describe tu situación',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Sé específico: fechas, montos, referencias.',
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Ejemplo: El banco me cobró $45.000 en comisiones que no autoricé en marzo de 2026...',
                hintStyle: const TextStyle(color: Colors.white30),
                filled: true,
                fillColor: const Color(0xFF1A2E45),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: controller.text.isNotEmpty ? onNext : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC8F55A),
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
            child: const Text('Continuar'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// --- Paso 4: Datos de contacto ---
class _StepDatos extends StatelessWidget {
  final TextEditingController nombreController;
  final TextEditingController emailController;
  final TextEditingController rutController;
  final String institucion;
  final String tipoReclamo;
  final String descripcion;
  final VoidCallback onSubmit;

  const _StepDatos({
    required this.nombreController,
    required this.emailController,
    required this.rutController,
    required this.institucion,
    required this.tipoReclamo,
    required this.descripcion,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tus datos de contacto',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Para hacer seguimiento de tu reclamo.',
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 24),
          _CampoTexto(
            label: 'Nombre completo',
            controller: nombreController,
            hint: 'Juan Pérez González',
          ),
          const SizedBox(height: 14),
          _CampoTexto(
            label: 'Email',
            controller: emailController,
            hint: 'juan@ejemplo.com',
            keyboard: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          _CampoTexto(
            label: 'RUT',
            controller: rutController,
            hint: '12.345.678-9',
          ),
          const SizedBox(height: 28),
          // Resumen
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A2E45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Resumen de tu reclamo',
                  style: TextStyle(
                    color: Color(0xFFC8F55A),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _ResumenItem(label: 'Institución', value: institucion),
                _ResumenItem(label: 'Tipo', value: tipoReclamo),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC8F55A),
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
            child: const Text('Enviar Reclamo'),
          ),
        ],
      ),
    );
  }
}

class _CampoTexto extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboard;

  const _CampoTexto({
    required this.label,
    required this.controller,
    required this.hint,
    this.keyboard = TextInputType.text,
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
          keyboardType: keyboard,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white30),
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

class _ResumenItem extends StatelessWidget {
  final String label;
  final String value;

  const _ResumenItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Paso éxito ---
class _StepExito extends StatelessWidget {
  final String nombre;
  final String institucion;

  const _StepExito({required this.nombre, required this.institucion});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E).withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF22C55E),
              size: 48,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            '¡Reclamo enviado!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Tu reclamo contra $institucion fue enviado.\nDeberían responderte en máximo 15 días hábiles (Ley 19.496, Art. 58).',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A2E45),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFC8F55A).withAlpha(60),
              ),
            ),
            child: const Column(
              children: [
                Text(
                  'Ley 19.496 Art. 58',
                  style: TextStyle(
                    color: Color(0xFFC8F55A),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'SERNAC tiene 15 días hábiles para mediar. Si no resuelven, puedes ir a arbitraje o al juzgado de policía local.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Volver al inicio',
              style: TextStyle(
                color: Color(0xFFC8F55A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
