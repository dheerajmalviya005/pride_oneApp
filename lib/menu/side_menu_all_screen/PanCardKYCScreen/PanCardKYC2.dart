import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/colors.dart';
import '../../../widgets/app_scaffold.dart';
import '../../../core/constants/assets.dart';

class PanCardKyc2Screen extends StatefulWidget {
  const PanCardKyc2Screen({super.key});

  @override
  State<PanCardKyc2Screen> createState() => _PanCardKyc2ScreenState();
}

class _PanCardKyc2ScreenState extends State<PanCardKyc2Screen> {
  final _fullName = TextEditingController();
  final _fatherName = TextEditingController();
  final _altMobile = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();
  final _pincode = TextEditingController();
  final _occupation = TextEditingController();

  String dob = "";
  String nationality = "";
  String gender = "";
  String maritalStatus = "";
  String selectedState = "";

  final List<String> stateOptions = ["Madhya Pradesh", "Maharashtra", "Delhi"];

  @override
  void dispose() {
    _fullName.dispose();
    _fatherName.dispose();
    _altMobile.dispose();
    _city.dispose();
    _address.dispose();
    _pincode.dispose();
    _occupation.dispose();
    super.dispose();
  }

  String _fmtYmd(DateTime d) {
    String two(int n) => n.toString().padLeft(2, "0");
    return "${d.year}-${two(d.month)}-${two(d.day)}";
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final initial = dob.isNotEmpty ? (DateTime.tryParse(dob) ?? now) : now;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: now,
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary)),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        dob = _fmtYmd(picked);
      });
    }
  }

  Future<void> _openStateSheet() async {
    final res = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
      builder: (_) {
        return _StateBottomSheet(options: stateOptions, selected: selectedState);
      },
    );

    if (res != null) setState(() => selectedState = res);
  }

  @override
  Widget build(BuildContext context) {
    final brand = AppColors.primary;
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);
    final card = AppColors.card(context);

    return AppScaffold(
      title: "KYC",
      menuKey: "kyc",
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark, statusBarBrightness: Brightness.light),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            child: Column(
              children: [
                _StepperRowStep2(brand: brand),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: brand, width: 1),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Personal",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: text),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Please enter your personal details",
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: subText),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.80,
                          height: 150,
                          child: Image.asset(AppAssets.kycIllustration1, fit: BoxFit.contain),
                        ),
                      ),

                      _Input(controller: _fullName, hint: "Full Name"),
                      _Input(controller: _fatherName, hint: "Father Name"),
                      _Input(controller: _altMobile, hint: "Alternate Mobile (Optional)", keyboardType: TextInputType.phone, inputFormatters: [FilteringTextInputFormatter.digitsOnly]),

                      // DOB
                      InkWell(
                        onTap: _pickDob,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(dob.isNotEmpty ? dob : "DOB", style: TextStyle(fontSize: 12, color: dob.isNotEmpty ? Colors.black : const Color(0xFF999999))),
                              const Icon(Icons.calendar_today, size: 20, color: Color(0xFF666666)),
                            ],
                          ),
                        ),
                      ),

                      _SingleSelectDropdown(label: "Select Nationality", options: const ["Indian", "Other"], selected: nationality, onChange: (v) => setState(() => nationality = v)),
                      _SingleSelectDropdown(label: "Select Gender", options: const ["Male", "Female", "Other"], selected: gender, onChange: (v) => setState(() => gender = v)),
                      _SingleSelectDropdown(label: "Select Marital Status", options: const ["Single", "Married"], selected: maritalStatus, onChange: (v) => setState(() => maritalStatus = v)),

                      InkWell(
                        onTap: _openStateSheet,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
                          ),
                          child: Text(selectedState.isNotEmpty ? selectedState : "Select State", style: TextStyle(fontSize: 12, color: selectedState.isNotEmpty ? Colors.black : const Color(0xFF999999))),
                        ),
                      ),

                      _Input(controller: _city, hint: "City"),
                      _Input(controller: _address, hint: "Address"),
                      _Input(controller: _pincode, hint: "Pincode", keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)]),
                      _Input(controller: _occupation, hint: "Occupation"),

                      const SizedBox(height: 8),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, "/kyc/pan-step-3");
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brand,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text(
                            "Submit",
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepperRowStep2 extends StatelessWidget {
  final Color brand;
  const _StepperRowStep2({required this.brand});

  @override
  Widget build(BuildContext context) {
    const inactiveLine = Color(0xFFE0E0E0);

    Widget circle({required String n, required bool active}) {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: active ? brand : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: active ? brand : const Color(0xFFD0D0D0), width: 2),
        ),
        alignment: Alignment.center,
        child: Text(
          n,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.black),
        ),
      );
    }

    Widget labelFlex(String s, TextAlign align) {
      return Expanded(
        child: Text(
          s,
          textAlign: align,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF444444)),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 40,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                left: 15,
                right: 15,
                top: 15,
                child: Container(
                  height: 5,
                  decoration: BoxDecoration(color: inactiveLine, borderRadius: BorderRadius.circular(3)),
                ),
              ),

              Positioned(
                left: 15,
                top: 15,
                child: LayoutBuilder(
                  builder: (context, c) {
                    final w = MediaQuery.of(context).size.width - (16 * 2);
                    final trackW = w - 30;
                    final segW = (trackW * 0.5);
                    return Container(
                      width: segW,
                      height: 5,
                      decoration: BoxDecoration(color: brand, borderRadius: BorderRadius.circular(3)),
                    );
                  },
                ),
              ),

              Positioned.fill(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    circle(n: "1", active: true),
                    circle(n: "2", active: true),
                    circle(n: "3", active: false),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Row(children: [labelFlex("Pan Card", TextAlign.left), labelFlex("Personal Details", TextAlign.center), labelFlex("Photo", TextAlign.right)]),
      ],
    );
  }
}

class _Input extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _Input({required this.controller, required this.hint, this.keyboardType, this.inputFormatters});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        style: const TextStyle(fontSize: 12, color: Colors.black),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF999999)),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(10),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppColors.primary, width: 1.2),
          ),
        ),
      ),
    );
  }
}

class _SingleSelectDropdown extends StatefulWidget {
  final String label;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onChange;

  const _SingleSelectDropdown({required this.label, required this.options, required this.selected, required this.onChange});

  @override
  State<_SingleSelectDropdown> createState() => _SingleSelectDropdownState();
}

class _SingleSelectDropdownState extends State<_SingleSelectDropdown> {
  bool open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => open = !open),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            margin: EdgeInsets.only(bottom: open ? 6 : 12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(widget.selected.isNotEmpty ? widget.selected : widget.label, style: TextStyle(fontSize: 12, color: widget.selected.isNotEmpty ? Colors.black : const Color(0xFF999999))),
                ),
                Icon(open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 22, color: const Color(0xFF666666)),
              ],
            ),
          ),
        ),

        if (open)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFAFAFA),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
            ),
            child: Column(
              children: widget.options.map((opt) {
                final selected = widget.selected == opt;

                return InkWell(
                  onTap: () {
                    widget.onChange(opt);
                    setState(() => open = false);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF666666), width: 1),
                            color: selected ? AppColors.primary : Colors.transparent,
                          ),
                        ),
                        Expanded(
                          child: Text(opt, style: const TextStyle(fontSize: 14, color: Color(0xFF333333))),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}

/* =========================
   State Bottom Sheet
========================= */
class _StateBottomSheet extends StatelessWidget {
  final List<String> options;
  final String selected;

  const _StateBottomSheet({required this.options, required this.selected});

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Container(
        height: h * 0.40,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    "Select State",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, size: 22, color: Color(0xFF333333)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: options.length,
                itemBuilder: (_, i) {
                  final opt = options[i];
                  final isSel = opt == selected;

                  return InkWell(
                    onTap: () => Navigator.pop(context, opt),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            margin: const EdgeInsets.only(right: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSel ? AppColors.primary : Colors.transparent,
                              border: Border.all(color: isSel ? AppColors.primary : const Color(0xFF666666), width: 1),
                            ),
                            child: isSel
                                ? const Text(
                                    "✓",
                                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                                  )
                                : null,
                          ),
                          Expanded(
                            child: Text(opt, style: const TextStyle(fontSize: 14, color: Color(0xFF333333))),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
