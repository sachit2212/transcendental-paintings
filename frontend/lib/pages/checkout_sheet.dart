import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/web_bridge.dart';
import '../state/app_state.dart';
import '../theme/brand_theme.dart';

void openCartCheckoutModal(BuildContext context, AppState state) {
  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: BrandColors.ivory,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: BrandColors.cobalt, width: 2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 740),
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

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addrCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pinCtrl.dispose();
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
            _error = 'Razorpay checkout was dismissed before completion.';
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
        _error = 'Sandbox payment declined by user simulation. You may retry.';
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
        gatewayPaymentId: 'pay_sandbox_${DateTime.now().millisecondsSinceEpoch}',
        signature: 'sandbox_verified',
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
    return AnimatedBuilder(
      animation: widget.state,
      builder: (ctx, _) {
        if (_completedOrder != null) {
          return Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.verified_outlined, size: 56, color: BrandColors.success),
                const SizedBox(height: 12),
                Text('Order Confirmed!', style: BrandTheme.displaySerif(size: 30)),
                const SizedBox(height: 8),
                Text('Order Number: ${_completedOrder!.orderNumber}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 4),
                Text('Payment ID: ${_completedOrder!.gatewayPaymentId} (${_completedOrder!.paymentGateway})'),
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
          return Padding(
            padding: const EdgeInsets.all(28),
            child: DoubleFrameBox(
              backgroundColor: BrandColors.parchmentBox,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('RAZORPAY STAGING SANDBOX CHECKOUT', style: BrandTheme.displaySerif(size: 22)),
                  const SizedBox(height: 8),
                  Text('Gateway Order: ${_pendingSandboxPayment!['gatewayOrderId']}'),
                  const SizedBox(height: 6),
                  Text('Amount Payable: ₹${(_pendingSandboxPayment!['amountInr'] as num).toStringAsFixed(0)} INR',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 14),
                  const Text(
                    'Running in Staging Sandbox Mode (connect RAZORPAY_KEY_ID & RAZORPAY_KEY_SECRET in Railway staging variables for live Razorpay Test popup).',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _submitting ? null : () => _completeSandboxPayment(true),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Simulate UPI / Card Payment Success'),
                      ),
                      OutlinedButton(
                        onPressed: _submitting ? null : () => _completeSandboxPayment(false),
                        child: const Text('Simulate Payment Declined'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('YOUR ART BAG (${widget.state.cartCount})', style: BrandTheme.displaySerif(size: 26)),
                  IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close)),
                ],
              ),
              const SizedBox(height: 10),
              if (widget.state.cart.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: Center(child: Text('Your art bag is empty. Add handcrafted pieces from the catalogue.')),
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
                          Image.network(item.product.imageUrl, width: 56, height: 56, fit: BoxFit.cover),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.product.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text('₹${item.product.priceInr.toStringAsFixed(0)} × ${item.quantity}'),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => widget.state.updateCartQty(item.product.id, item.quantity - 1),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('${item.quantity}'),
                          IconButton(
                            onPressed: () => widget.state.updateCartQty(item.product.id, item.quantity + 1),
                            icon: const Icon(Icons.add_circle_outline),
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
                          const Text('Shipping (Free above ₹999)'),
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
                      ? 'Preparing Gateway...'
                      : 'Proceed to Razorpay / Staging Checkout (₹${widget.state.cartTotal.toStringAsFixed(0)})'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
