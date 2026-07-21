import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:train/providers/booking_provider.dart';
import 'package:train/providers/auth_provider.dart';

class PassengerFormScreen extends StatefulWidget {
  const PassengerFormScreen({super.key});

  @override
  State<PassengerFormScreen> createState() => _PassengerFormScreenState();
}

class _PassengerFormScreenState extends State<PassengerFormScreen> {
  final Map<int, GlobalKey<FormState>> _formKeys = {};
  final Map<int, TextEditingController> _nameControllers = {};
  final Map<int, TextEditingController> _nationalIdControllers = {};
  final Map<int, TextEditingController> _phoneControllers = {};
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    final bookingProvider = context.read<BookingProvider>();
    for (final passenger in bookingProvider.passengers) {
      final seatId = passenger['seat_id'] as int;
      _formKeys[seatId] = GlobalKey<FormState>();
      _nameControllers[seatId] = TextEditingController(
        text: passenger['name'] as String? ?? '',
      );
      _nationalIdControllers[seatId] = TextEditingController(
        text: passenger['national_id'] as String? ?? '',
      );
      _phoneControllers[seatId] = TextEditingController(
        text: passenger['phone'] as String? ?? '',
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _nameControllers.values) {
      controller.dispose();
    }
    for (final controller in _nationalIdControllers.values) {
      controller.dispose();
    }
    for (final controller in _phoneControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _useMyData(int seatId) {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    setState(() {
      _nameControllers[seatId]!.text = user.name;
      _nationalIdControllers[seatId]!.text = user.nationalId;
      _phoneControllers[seatId]!.text = user.phone;
    });
  }

  bool _validateStep(int seatId) {
    return _formKeys[seatId]?.currentState?.validate() ?? false;
  }

  void _handleNext(BookingProvider bookingProvider) {
    final passengers = bookingProvider.passengers;
    final seatId = passengers[_currentStep]['seat_id'] as int;

    if (!_validateStep(seatId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى ملء بيانات الراكب بشكل صحيح')),
      );
      return;
    }

    bookingProvider.updatePassenger(
      seatId,
      _nameControllers[seatId]!.text.trim(),
      _nationalIdControllers[seatId]!.text.trim(),
      _phoneControllers[seatId]!.text.trim(),
    );

    if (_currentStep < passengers.length - 1) {
      setState(() => _currentStep++);
    } else {
      Navigator.of(context).pushNamed('/booking_confirmation');
    }
  }

  void _handleBackStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    } else {
      Navigator.pop(context);
    }
  }

  void _handleContinue() {
    final bookingProvider = context.read<BookingProvider>();

    // Validate all forms
    bool allValid = true;
    for (final formKey in _formKeys.values) {
      if (!(formKey.currentState?.validate() ?? false)) {
        allValid = false;
        break;
      }
    }

    if (!allValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى ملء بيانات جميع الركاب بشكل صحيح')),
      );
      return;
    }

    // Update all passengers
    for (final seatId in _nameControllers.keys) {
      bookingProvider.updatePassenger(
        seatId,
        _nameControllers[seatId]!.text.trim(),
        _nationalIdControllers[seatId]!.text.trim(),
        _phoneControllers[seatId]!.text.trim(),
      );
    }

    Navigator.of(context).pushNamed('/booking_confirmation');
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F7),
      body: SafeArea(
        child: Consumer<BookingProvider>(
          builder: (context, bookingProvider, _) {
            final isMultiple = bookingProvider.passengers.length > 1;
            return Column(
              children: [
                _buildHeader(context, primary),
                if (isMultiple) _buildStepIndicator(bookingProvider, primary),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'أدخل بيانات الركاب',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Enter passenger details',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (isMultiple)
                          _buildCurrentStepForm(context, bookingProvider, primary)
                        else
                          ..._buildPassengerForms(context, bookingProvider, primary),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
                isMultiple
                    ? _buildSteppedBottomBar(context, bookingProvider, primary)
                    : _buildBottomBar(context, bookingProvider, primary),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStepIndicator(BookingProvider bookingProvider, Color primary) {
    final total = bookingProvider.passengers.length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Text(
              'الراكب ${_currentStep + 1} من $total',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          Row(
            children: List.generate(total, (i) {
              final active = i == _currentStep;
              return Container(
                margin: const EdgeInsets.only(left: 6),
                width: active ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: active ? primary : primary.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStepForm(BuildContext context, BookingProvider bookingProvider, Color primary) {
    final passenger = bookingProvider.passengers[_currentStep];
    final seatId = passenger['seat_id'] as int;
    final seatNumber = passenger['seat_number'] as String;
    final carriageName = passenger['carriage_name'] as String;

    return _buildPassengerForm(
      passenger,
      _currentStep + 1,
      seatId,
      seatNumber,
      carriageName,
      primary,
    );
  }

  Widget _buildSteppedBottomBar(BuildContext context, BookingProvider bookingProvider, Color primary) {
    final isLast = _currentStep == bookingProvider.passengers.length - 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _handleBackStep,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: primary),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'رجوع',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: () => _handleNext(bookingProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  isLast ? 'التالي' : 'الراكب التالي',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Color primary) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.arrow_back_rounded, color: primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'بيانات الركاب',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Passenger Information',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPassengerForms(BuildContext context, BookingProvider bookingProvider, Color primary) {
    return bookingProvider.passengers.asMap().entries.map((entry) {
      final index = entry.key;
      final passenger = entry.value;
      final seatId = passenger['seat_id'] as int;
      final seatNumber = passenger['seat_number'] as String;
      final carriageName = passenger['carriage_name'] as String;

      return Padding(
        padding: EdgeInsets.only(bottom: index < bookingProvider.passengers.length - 1 ? 16 : 0),
        child: _buildPassengerForm(
          passenger,
          index + 1,
          seatId,
          seatNumber,
          carriageName,
          primary,
          showUseMyData: bookingProvider.passengers.length == 1,
        ),
      );
    }).toList();
  }

  Widget _buildPassengerForm(
    Map<String, dynamic> passenger,
    int number,
    int seatId,
    String seatNumber,
    String carriageName,
    Color primary, {
    bool showUseMyData = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: primary,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      number.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الراكب $number',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '$carriageName - مقعد $seatNumber',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (showUseMyData) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _useMyData(seatId),
                icon: Icon(Icons.person_pin_rounded, color: primary, size: 18),
                label: Text(
                  'استخدم بياناتك المسجلة',
                  style: TextStyle(color: primary, fontWeight: FontWeight.w600, fontSize: 13),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: primary.withOpacity(0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Form(
            key: _formKeys[seatId],
            child: Column(
              children: [
                _buildTextField(
                  controller: _nameControllers[seatId]!,
                  label: 'الاسم الكامل',
                  hint: 'أدخل الاسم الكامل',
                  icon: Icons.person_rounded,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'يرجى إدخال الاسم';
                    }
                    return null;
                  },
                  primary: primary,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _nationalIdControllers[seatId]!,
                  label: 'الرقم القومي',
                  hint: 'أدخل الرقم القومي',
                  icon: Icons.badge_rounded,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'يرجى إدخال الرقم القومي';
                    }
                    if (value!.length != 14) {
                      return 'يجب أن يكون 14 رقم';
                    }
                    return null;
                  },
                  primary: primary,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _phoneControllers[seatId]!,
                  label: 'رقم الهاتف',
                  hint: 'أدخل رقم الهاتف',
                  icon: Icons.phone_rounded,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'يرجى إدخال رقم الهاتف';
                    }
                    return null;
                  },
                  primary: primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    required Color primary,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            prefixIcon: Icon(icon, color: primary, size: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: const Color(0xFFF0E9E1),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context, BookingProvider bookingProvider, Color primary) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: primary),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'رجوع',
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _handleContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'التالي',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}