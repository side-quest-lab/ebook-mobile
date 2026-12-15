enum AuthLinkType {
  verify('verify-email'),
  reset('reset-password');

  const AuthLinkType(this.action);
  final String action;
}

typedef AuthLink = ({AuthLinkType type, String? token});

AuthLink? parseAuthLink(Uri uri, {bool fromPlatform = true}) {
  if (fromPlatform && uri.scheme.isNotEmpty && uri.scheme != 'elibrary') {
    return null;
  }
  final action = uri.pathSegments.lastOrNull ?? uri.host;
  for (final type in AuthLinkType.values) {
    if (action != type.action) continue;
    try {
      final values = uri.queryParametersAll['token'];
      final token = values?.length == 1 ? values!.single : '';
      return (
        type: type,
        token: RegExp(r'^[A-Za-z0-9_-]{1,256}$').hasMatch(token) ? token : null,
      );
    } on FormatException {
      return (type: type, token: null);
    }
  }
  return null;
}
