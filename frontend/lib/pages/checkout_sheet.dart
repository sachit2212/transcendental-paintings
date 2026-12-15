import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/web_bridge.dart';
import '../state/app_state.dart';
import '../theme/brand_theme.dart';

void openCartCheckoutModal(BuildContext context, AppState state) {
  final screenW = MediaQuery.of(context).size.width;
  final screenH = MediaQuery.of(context).size.height;
  final isMobile = screenW < 640;

  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: BrandColors.ivory,
      insetPadding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 40, vertical: isMobile ? 16 : 24),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: BrandColors.cobalt, width: 2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 680, maxHeight: screenH * 0.9),
        child: _CartCheckoutContent(state: state),
      ),
    ),
  );
}

class _CartCheckoutContent extends StatefulWidget {
  final AppState state;
  const _CartCheckoutContent({required this.state});

  @override
  State<_CartCheckoutContent> createState() => _CartCheckoutContentState();
}

class _CartCheckoutContentState extends State<_CartCheckoutContent> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addrCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();

  bool _submitting = false;
  String? _error;
  OrderRecord? _completedOrder;
  Map<String, dynamic>? _pendingSandboxPayment;
  String _emuMethod = 'upi';
  final _upiCtrl = TextEditingController(text: 'collector@okaxis');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addrCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pinCtrl.dispose();
    _upiCtrl.dispose();
    super.dispose();
  }

  Future<void> _startCheckout() async {
    if (_nameCtrl.text.trim().isEmpty || _emailCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please enter your name, email, and phone number.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final res = await widget.state.api.createCheckoutOrder(
        customerName: _nameCtrl.text.trim(),
        customerEmail: _emailCtrl.text.trim(),
        customerPhone: _phoneCtrl.text.trim(),
        shippingAddress: _addrCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        state: _stateCtrl.text.trim(),
        pincode: _pinCtrl.text.trim(),
        items: widget.state.cart,
      );
      final payment = Map<String, dynamic>.from(res['payment']);
      final sandboxMode = payment['sandboxMode'] == true;

      if (!sandboxMode && (payment['keyId'] ?? '').toString().isNotEmpty) {
        final rzpResult = await launchRazorpayWeb(
          keyId: payment['keyId'].toString(),
          orderId: payment['gatewayOrderId'].toString(),
          amountPaise: (payment['amountPaise'] as num).toInt(),
          customerName: _nameCtrl.text.trim(),
          customerEmail: _emailCtrl.text.trim(),
          customerPhone: _phoneCtrl.text.trim(),
        );
        if (rzpResult == null) {
          setState(() {
            _submitting = false;
            _error = 'Payment window was dismissed before completion.';
          });
          return;
        }
        final verifiedOrder = await widget.state.api.verifyPayment(
          gatewayOrderId: rzpResult['razorpay_order_id']!,
          gatewayPaymentId: rzpResult['razorpay_payment_id']!,
          signature: rzpResult['razorpay_signature']!,
        );
        widget.state.clearCart();
        setState(() {
          _completedOrder = verifiedOrder;
          _submitting = false;
        });
      } else {
        setState(() {
          _pendingSandboxPayment = payment;
          _submitting = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _submitting = false;
      });
    }
  }

  Future<void> _completeSandboxPayment(bool succeed) async {
    final p = _pendingSandboxPayment;
    if (p == null) return;
    if (!succeed) {
      setState(() {
        _pendingSandboxPayment = null;
        _error = 'Emulated payment declined. You may retry.';
      });
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final gwOrderId = p['gatewayOrderId'].toString();
      final verified = await widget.state.api.verifyPayment(
        gatewayOrderId: gwOrderId,
        gatewayPaymentId: 'pay_emu_${_emuMethod}_${DateTime.now().millisecondsSinceEpoch}',
        signature: 'emulated_verified',
      );
      widget.state.clearCart();
      setState(() {
        _pendingSandboxPayment = null;
        _completedOrder = verified;
        _submitting = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 560;
    return AnimatedBuilder(
      animation: widget.state,
      builder: (ctx, _) {
        if (_completedOrder != null) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 20 : 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.verified_outlined, size: 56, color: BrandColors.success),
                const SizedBox(height: 12),
                Text('Order Confirmed!', style: BrandTheme.displaySerif(size: isMobile ? 26 : 30)),
                const SizedBox(height: 8),
                Text('Order Number: ${_completedOrder!.orderNumber}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 4),
                Text('Payment ID: ${_completedOrder!.gatewayPaymentId} (${_completedOrder!.paymentGateway})',
                    textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text('Total Paid: ₹${_completedOrder!.totalInr.toStringAsFixed(0)}'),
                const SizedBox(height: 16),
                const Text(
                  'Thank you for supporting handcrafted Indian art. Drashti Studio Concierge will dispatch your piece with multi-layer protective packaging.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Return to Storefront'),
                ),
              ],
            ),
          );
        }

        if (_pendingSandboxPayment != null) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: DoubleFrameBox(
              backgroundColor: BrandColors.parchmentBox,
              padding: EdgeInsets.all(isMobile ? 14 : 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('EMULATED STUDIO PAYMENT',
                      style: BrandTheme.displaySerif(size: isMobile ? 20 : 24),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 6),
                  Text('Order Ref: ${_pendingSandboxPayment!['gatewayOrderId']}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12.5)),
                  const SizedBox(height: 6),
                  Text(
                    'Amount Payable: ₹${(_pendingSandboxPayment!['amountInr'] as num).toStringAsFixed(0)} INR',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  const Text('Choose Emulated Payment Method', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('UPI / QR'),
                        selected: _emuMethod == 'upi',
                        onSelected: (_) => setState(() => _emuMethod = 'upi'),
                      ),
                      ChoiceChip(
                        label: const Text('Card (Visa/RuPay)'),
                        selected: _emuMethod == 'card',
                        onSelected: (_) => setState(() => _emuMethod = 'card'),
                      ),
                      ChoiceChip(
                        label: const Text('NetBanking'),
                        selected: _emuMethod == 'netbanking',
                        onSelected: (_) => setState(() => _emuMethod = 'netbanking'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_emuMethod == 'upi')
                    TextField(
                      controller: _upiCtrl,
                      decoration: const InputDecoration(labelText: 'Emulated UPI ID', isDense: true),
                    )
                  else if (_emuMethod == 'card')
                    Container(
                      padding: const EdgeInsets.all(12),
                      color: BrandColors.surface,
                      child: const Text('Emulated Test Card: 4242 •••• •••• 4242 · Exp 12/29 · CVV 424'),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(12),
                      color: BrandColors.surface,
                      child: const Text('Emulated Bank: HDFC / ICICI / SBI Instant Transfer'),
                    ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _submitting ? null : () => _completeSandboxPayment(true),
                        icon: const Icon(Icons.check_circle_outline),
                        label: Text(_submitting ? 'Authorizing...' : 'Authorize & Complete Payment'),
                      ),
                      OutlinedButton(
                        onPressed: _submitting ? null : () => _completeSandboxPayment(false),
                        child: const Text('Simulate Declined'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: LayoutBuilder(builder: (ctx, box) {
            final narrow = box.maxWidth < 480;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text('YOUR ART BAG (${widget.state.cartCount})',
                          style: BrandTheme.displaySerif(size: isMobile ? 22 : 26)),
                    ),
                    IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close)),
                  ],
                ),
                const SizedBox(height: 10),
                if (widget.state.cart.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 36),
                    child: Center(
                      child: Text(
                        'Your art bag is empty. Add handcrafted pieces from the catalogue.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else ...[
                  ...widget.state.cart.map((item) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: BrandColors.surface,
                          border: Border.all(color: BrandColors.borderLight),
                        ),
                        child: Row(
                          children: [
                            Image.network(item.product.imageUrl, width: 52, height: 52, fit: BoxFit.cover),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                                  Text('₹${item.product.priceInr.toStringAsFixed(0)} × ${item.quantity}'),
                                ],
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => widget.state.updateCartQty(item.product.id, item.quantity - 1),
                              icon: const Icon(Icons.remove_circle_outline, size: 20),
                            ),
                            Text('${item.quantity}'),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => widget.state.updateCartQty(item.product.id, item.quantity + 1),
                              icon: const Icon(Icons.add_circle_outline, size: 20),
                            ),
                          ],
                        ),
                      )),
                  Container(
                    padding: const EdgeInsets.all(12),
                    color: BrandColors.parchmentBox,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Subtotal'),
                            Text('₹${widget.state.cartSubtotal.toStringAsFixed(0)}'),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Flexible(child: Text('Shipping (Free above ₹999)')),
                            Text(widget.state.cartShipping == 0
                                ? 'FREE'
                                : '₹${widget.state.cartShipping.toStringAsFixed(0)}'),
                          ],
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Payable', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                            Text('₹${widget.state.cartTotal.toStringAsFixed(0)}',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('SHIPPING & PAYMENT DETAILS', style: BrandTheme.displaySerif(size: 20)),
                  const SizedBox(height: 10),
                  if (narrow) ...[
                    TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name *')),
                    const SizedBox(height: 10),
                    TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone *')),
                  ] else
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name *'))),
                        const SizedBox(width: 10),
                        Expanded(child: TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone *'))),
                      ],
                    ),
                  const SizedBox(height: 10),
                  TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email Address *')),
                  const SizedBox(height: 10),
                  TextField(controller: _addrCtrl, decoration: const InputDecoration(labelText: 'Street Address')),
                  const SizedBox(height: 10),
                  if (narrow) ...[
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _cityCtrl, decoration: const InputDecoration(labelText: 'City'))),
                        const SizedBox(width: 8),
                        Expanded(child: TextField(controller: _stateCtrl, decoration: const InputDecoration(labelText: 'State'))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(controller: _pinCtrl, decoration: const InputDecoration(labelText: 'Pincode')),
                  ] else
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _cityCtrl, decoration: const InputDecoration(labelText: 'City'))),
                        const SizedBox(width: 8),
                        Expanded(child: TextField(controller: _stateCtrl, decoration: const InputDecoration(labelText: 'State'))),
                        const SizedBox(width: 8),
                        Expanded(child: TextField(controller: _pinCtrl, decoration: const InputDecoration(labelText: 'Pincode'))),
                      ],
                    ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!, style: const TextStyle(color: BrandColors.danger)),
                  ],
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _submitting ? null : _startCheckout,
                    icon: const Icon(Icons.lock_outline),
                    label: Text(_submitting
                        ? 'Preparing Checkout...'
                        : 'Proceed to Payment (₹${widget.state.cartTotal.toStringAsFixed(0)})'),
                  ),
                ],
              ],
            );
          }),
        );
      },
    );
  }
}
