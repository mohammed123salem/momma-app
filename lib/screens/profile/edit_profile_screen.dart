import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../services/app_exception.dart';
import '../../services/auth_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final user = AuthService.instance.currentUser;
    _name.text = user?.name ?? '';
    _phone.text = user?.phone ?? '';
    _address.text = user?.address ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await AuthService.instance.updateProfile(
        name: _name.text,
        phone: _phone.text,
        address: _address.text,
      );
      if (!mounted) return;
      showMessage(context, context.tr('saved'));
      Navigator.pop(context);
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showMessage(context, context.tr(e.messageKey));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: context.tr('edit_profile')),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    AppTextField(
                      label: context.tr('full_name'),
                      hint: context.tr('name_hint'),
                      controller: _name,
                      validator: (value) => checkRequired(context, value),
                      autofill: AutofillHints.name,
                    ),
                    AppTextField(
                      label: context.tr('phone'),
                      hint: context.tr('phone_hint'),
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      autofill: AutofillHints.telephoneNumber,
                    ),
                    AppTextField(
                      label: context.tr('address'),
                      hint: context.tr('address_hint'),
                      controller: _address,
                      autofill: AutofillHints.fullStreetAddress,
                      isLast: true,
                      onSubmit: _save,
                    ),
                  ],
                ),
              ),
            ),
            BottomPanel(
              children: [
                AppButton(
                  label: context.tr('save'),
                  loading: _loading,
                  onPressed: _save,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
