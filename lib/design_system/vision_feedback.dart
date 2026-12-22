import 'package:material_ui/material_ui.dart';

final _activeMessages = Expando<({Object key, Object token})>();
final _activeDialogs = Expando<bool>();

void showVisionMessage(BuildContext context, SnackBar message) {
  final messenger = ScaffoldMessenger.of(context);
  final content = message.content;
  final key = content is Text ? content.data ?? content : content;
  if (_activeMessages[messenger]?.key == key) return;

  final token = Object();
  _activeMessages[messenger] = (key: key, token: token);
  messenger.clearSnackBars();
  messenger.removeCurrentSnackBar();
  messenger.showSnackBar(message).closed.then((_) {
    if (identical(_activeMessages[messenger]?.token, token)) {
      _activeMessages[messenger] = null;
    }
  });
}

Future<T?> showVisionDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  if (_activeDialogs[navigator] == true) return null;
  _activeDialogs[navigator] = true;
  try {
    return await showDialog<T>(context: context, builder: builder);
  } finally {
    _activeDialogs[navigator] = null;
  }
}
