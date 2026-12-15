// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:html' as html;
import 'dart:js' as js;
import 'dart:typed_data';

Future<({String name, Uint8List bytes})?> pickImageBytes() {
  final completer = Completer<({String name, Uint8List bytes})?>();
  final input = html.FileUploadInputElement()..accept = 'image/*';
  input.onChange.listen((_) {
    final file = input.files?.isNotEmpty == true ? input.files!.first : null;
    if (file == null) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    final reader = html.FileReader();
    reader.readAsArrayBuffer(file);
    reader.onLoadEnd.listen((_) {
      final result = reader.result;
      if (result is ByteBuffer) {
        completer.complete((name: file.name, bytes: Uint8List.view(result)));
      } else if (result is Uint8List) {
        completer.complete((name: file.name, bytes: result));
      } else {
        completer.complete(null);
      }
    });
  });
  input.click();
  return completer.future;
}

Future<Map<String, String>?> launchRazorpayWeb({
  required String keyId,
  required String orderId,
  required int amountPaise,
  required String customerName,
  required String customerEmail,
  required String customerPhone,
}) {
  final completer = Completer<Map<String, String>?>();
  final rzpCtor = js.context['Razorpay'];
  if (rzpCtor == null) {
    completer.complete(null);
    return completer.future;
  }

  final options = js.JsObject.jsify({
    'key': keyId,
    'amount': amountPaise,
    'currency': 'INR',
    'name': 'Transcendental Paintings',
    'description': 'Handcrafted Art by Drashti',
    'order_id': orderId,
    'prefill': {
      'name': customerName,
      'email': customerEmail,
      'contact': customerPhone,
    },
    'theme': {'color': '#123985'},
    'handler': js.allowInterop((dynamic resp) {
      if (!completer.isCompleted) {
        completer.complete({
          'razorpay_order_id': (resp['razorpay_order_id'] ?? orderId).toString(),
          'razorpay_payment_id': (resp['razorpay_payment_id'] ?? '').toString(),
          'razorpay_signature': (resp['razorpay_signature'] ?? '').toString(),
        });
      }
    }),
    'modal': {
      'ondismiss': js.allowInterop(() {
        if (!completer.isCompleted) completer.complete(null);
      }),
    },
  });

  final instance = js.JsObject(rzpCtor as js.JsFunction, [options]);
  instance.callMethod('open');
  return completer.future;
}

void openExternalUrl(String url) {
  html.window.open(url, '_blank');
}

String currentBrowserHref() => html.window.location.href;
