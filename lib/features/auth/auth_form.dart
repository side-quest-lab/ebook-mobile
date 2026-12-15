import 'package:material_ui/material_ui.dart';

import '../../core/network/api_client.dart';
import '../../core/widgets/request_error.dart';

enum AuthField {
  firstName(
    'First name',
    'first_name',
    'Enter first name',
    AutofillHints.givenName,
  ),
  lastName(
    'Last name',
    'last_name',
    'Enter last name',
    AutofillHints.familyName,
  ),
  email(
    'Email address',
    'email',
    'Enter your email address',
    AutofillHints.email,
  ),
  password(
    'Password',
    'password',
    'Enter your password',
    AutofillHints.password,
  ),
  createPassword(
    'Password',
    'password',
    'Create a password',
    AutofillHints.newPassword,
  ),
  oldPassword(
    'Current password',
    'old_password',
    'Enter current password',
    AutofillHints.password,
  ),
  newPassword(
    'New password',
    'new_password',
    'Enter new password',
    AutofillHints.newPassword,
  ),
  confirmation(
    'Confirm password',
    'confirmation',
    'Enter new password again',
    AutofillHints.newPassword,
  ),
  link('Email link', 'link', 'Paste the link from your email', null);

  const AuthField(this.label, this.key, this.hint, this.autofill);

  final String label;
  final String key;
  final String hint;
  final String? autofill;

  bool get secret =>
      autofill == AutofillHints.password ||
      autofill == AutofillHints.newPassword;

  bool get autocorrect => !secret && this != email && this != link;

  TextInputType get keyboardType => switch (this) {
    email => TextInputType.emailAddress,
    link => TextInputType.url,
    _ => TextInputType.text,
  };

  TextCapitalization get textCapitalization =>
      this == firstName || this == lastName
      ? TextCapitalization.words
      : TextCapitalization.none;

  String? validate(String input, Map<String, String> values) {
    if (input.isEmpty || (!secret && input.trim().isEmpty)) {
      return 'Enter ${label.toLowerCase()}.';
    }
    return switch (this) {
      email
          when input.length > 254 ||
              !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(input.trim()) =>
        'Enter a valid email address.',
      firstName || lastName when input.trim().runes.length > 100 =>
        'Use 100 characters or fewer.',
      newPassword || createPassword when input.runes.length < 8 =>
        'Use at least 8 characters.',
      confirmation when input != values[newPassword.key] =>
        'Passwords don’t match.',
      _ => null,
    };
  }
}

class AuthForm extends StatefulWidget {
  const AuthForm({
    super.key,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    required this.busy,
    this.failure,
    this.email = '',
    this.beforeSubmit,
    this.footer,
  });

  final List<AuthField> fields;
  final String submitLabel;
  final ValueChanged<Map<String, String>> onSubmit;
  final bool busy;
  final ApiFailure? failure;
  final String email;
  final Widget? beforeSubmit;
  final Widget? footer;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _form = GlobalKey<FormState>();
  final _visible = <AuthField>{};
  final _edited = <AuthField>{};
  final _values = <String, String>{};

  @override
  void initState() {
    super.initState();
    if (widget.fields.contains(AuthField.email)) {
      _values[AuthField.email.key] = widget.email;
    }
  }

  @override
  void didUpdateWidget(covariant AuthForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.failure != oldWidget.failure) _edited.clear();
  }

  void _submit() {
    if (widget.busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.onSubmit(Map.of(_values)..remove(AuthField.confirmation.key));
  }

  Widget _field(AuthField field) {
    final visible = _visible.contains(field);
    final serverError = widget.failure?.fields[field.key];
    final autofill = field.autofill;
    return Padding(
      key: ValueKey(field),
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Text(
              field.label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 6),
          Semantics(
            label: field.label,
            child: TextFormField(
              key: ValueKey(field.key),
              initialValue: _values[field.key],
              enabled: !widget.busy,
              obscureText: field.secret && !visible,
              autocorrect: field.autocorrect,
              enableSuggestions: !field.secret,
              autofillHints: autofill == null ? null : [autofill],
              keyboardType: field.keyboardType,
              textInputAction: field == widget.fields.last
                  ? TextInputAction.done
                  : TextInputAction.next,
              textCapitalization: field.textCapitalization,
              validator: (value) => field.validate(value ?? '', _values),
              forceErrorText: !_edited.contains(field) && serverError is String
                  ? serverError
                  : null,
              onChanged: (input) {
                _values[field.key] = field.secret ? input : input.trim();
                if (serverError != null && !_edited.contains(field)) {
                  setState(() => _edited.add(field));
                }
              },
              onFieldSubmitted: field == widget.fields.last
                  ? (_) => _submit()
                  : null,
              decoration: InputDecoration(
                hintText: field.hint,
                suffixIcon: field.secret
                    ? IconButton(
                        tooltip: visible
                            ? 'Hide ${field.label.toLowerCase()}'
                            : 'Show ${field.label.toLowerCase()}',
                        onPressed: widget.busy
                            ? null
                            : () => setState(() {
                                if (visible) {
                                  _visible.remove(field);
                                } else {
                                  _visible.add(field);
                                }
                              }),
                        icon: Icon(
                          visible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fields = widget.fields;
    return AutofillGroup(
      onDisposeAction: AutofillContextAction.cancel,
      child: Form(
        key: _form,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide =
                fields.first == AuthField.firstName &&
                constraints.maxWidth >= 280 &&
                MediaQuery.textScalerOf(context).scale(14) < 19;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (sideBySide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _field(AuthField.firstName)),
                      const SizedBox(width: 12),
                      Expanded(child: _field(AuthField.lastName)),
                    ],
                  ),
                for (final field in sideBySide ? fields.skip(2) : fields)
                  _field(field),
                if (widget.failure case final failure?
                    when failure.fields.isEmpty)
                  RequestError(failure.message),
                ?widget.beforeSubmit,
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: widget.busy ? null : _submit,
                  child: widget.busy
                      ? Semantics(
                          liveRegion: true,
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            children: [
                              if (!MediaQuery.disableAnimationsOf(context))
                                const SizedBox.square(
                                  dimension: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              const Text('Please wait…'),
                            ],
                          ),
                        )
                      : Text(widget.submitLabel),
                ),
                if (widget.footer case final footer?) ...[
                  const SizedBox(height: 6),
                  footer,
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
