import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../services/clinical_parameters_service.dart';

class ClinicalSetupPage extends StatefulWidget {
  final bool isFirstTime;
  
  const ClinicalSetupPage({super.key, this.isFirstTime = false});

  @override
  State<ClinicalSetupPage> createState() => _ClinicalSetupPageState();
}

class _ClinicalSetupPageState extends State<ClinicalSetupPage> {
  final _formKey = GlobalKey<FormState>();
  final _icrController = TextEditingController();
  final _isfController = TextEditingController();
  final _targetController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentValues();
  }

  void _loadCurrentValues() {
    final clinicalParams = Provider.of<ClinicalParametersService>(context, listen: false);
    _icrController.text = clinicalParams.icr.toString();
    _isfController.text = clinicalParams.isf.toString();
    _targetController.text = clinicalParams.targetGlucose.toString();
  }

  @override
  void dispose() {
    _icrController.dispose();
    _isfController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _saveParameters() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final clinicalParams = Provider.of<ClinicalParametersService>(context, listen: false);
    
    try {
      await clinicalParams.updateAllParameters(
        icr: double.parse(_icrController.text),
        isf: double.parse(_isfController.text),
        targetGlucose: double.parse(_targetController.text),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Clinical parameters saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      if (widget.isFirstTime) {
        context.go('/home');
      } else {
        context.go('/home');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving parameters: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isFirstTime ? 'Setup Clinical Parameters' : 'Edit Clinical Parameters'),
        backgroundColor: const Color(0xFF4FC3F7),
        foregroundColor: Colors.white,
        leading: widget.isFirstTime ? null : IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.isFirstTime) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4FC3F7), Color(0xFF29B6F6)],
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Column(
                    children: [
                      FaIcon(FontAwesomeIcons.userDoctor, size: 40, color: Colors.white),
                      SizedBox(height: 15),
                      Text(
                        'Welcome to Insulin Manager!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Please set up your clinical parameters to get personalized insulin recommendations.',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
              
              _buildParameterCard(
                'Insulin-to-Carb Ratio (ICR)',
                'How many grams of carbs are covered by 1 unit of insulin',
                _icrController,
                'e.g., 15 (means 1:15 ratio)',
                FontAwesomeIcons.breadSlice,
                const Color(0xFFFFB74D),
                (value) {
                  if (value == null || value.isEmpty) return 'Please enter ICR';
                  final icr = double.tryParse(value);
                  if (icr == null || icr <= 0) return 'Please enter a valid number';
                  if (icr < 5 || icr > 50) return 'ICR should be between 5-50';
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              _buildParameterCard(
                'Insulin Sensitivity Factor (ISF)',
                'How much 1 unit of insulin lowers your glucose (mg/dL)',
                _isfController,
                'e.g., 50 (means 1 unit drops glucose by 50 mg/dL)',
                FontAwesomeIcons.syringe,
                const Color(0xFF64B5F6),
                (value) {
                  if (value == null || value.isEmpty) return 'Please enter ISF';
                  final isf = double.tryParse(value);
                  if (isf == null || isf <= 0) return 'Please enter a valid number';
                  if (isf < 20 || isf > 150) return 'ISF should be between 20-150';
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              _buildParameterCard(
                'Target Glucose',
                'Your desired glucose level (mg/dL)',
                _targetController,
                'e.g., 120',
                FontAwesomeIcons.bullseye,
                const Color(0xFF81C784),
                (value) {
                  if (value == null || value.isEmpty) return 'Please enter target glucose';
                  final target = double.tryParse(value);
                  if (target == null || target <= 0) return 'Please enter a valid number';
                  if (target < 80 || target > 150) return 'Target should be between 80-150 mg/dL';
                  return null;
                },
              ),
              
              const SizedBox(height: 40),
              
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveParameters,
                  icon: _isLoading 
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    _isLoading ? 'Saving...' : 'Save Parameters',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4FC3F7),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParameterCard(
    String title,
    String description,
    TextEditingController controller,
    String hint,
    IconData icon,
    Color color,
    String? Function(String?) validator,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: FaIcon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF212121),
                      ),
                    ),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF616161),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          TextFormField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            validator: validator,
          ),
        ],
      ),
    );
  }
}