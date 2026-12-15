import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/whatsapp.dart';
import '../state/app_state.dart';
import '../theme/brand_theme.dart';

class SupportPage extends StatefulWidget {
  final AppState state;
  const SupportPage({super.key, required this.state});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _orderCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  String _category = 'custom_commission';
  bool _sending = false;
  SupportTicket? _created;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _orderCtrl.dispose();
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final t = await widget.state.api.submitPublicTicket(
        customerName: _nameCtrl.text.trim(),
        customerEmail: _emailCtrl.text.trim(),
        customerPhone: _phoneCtrl.text.trim(),
        orderNumber: _orderCtrl.text.trim(),
        subject: _subjectCtrl.text.trim(),
        category: _category,
        message: _messageCtrl.text.trim(),
      );
      setState(() {
        _created = t;
        _sending = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _sending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 580;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20, vertical: isMobile ? 16 : 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: DoubleFrameBox(
            padding: EdgeInsets.all(isMobile ? 16 : 28),
            child: _created != null
                ? Column(
                    children: [
                      const Icon(Icons.mark_email_read_outlined, size: 52, color: BrandColors.success),
                      const SizedBox(height: 12),
                      Text('Inquiry Logged with Drashti Studio Concierge',
                          textAlign: TextAlign.center,
                          style: BrandTheme.displaySerif(size: isMobile ? 22 : 26)),
                      const SizedBox(height: 8),
                      Text('Ticket Reference: ${_created!.ticketNumber}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 10),
                      const Text(
                        'Our Customer Success team reviews every custom painting commission, bulk gifting quote, and order care request within 24 hours.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton(
                        onPressed: () {
                          _subjectCtrl.clear();
                          _messageCtrl.clear();
                          setState(() => _created = null);
                        },
                        child: const Text('Submit Another Inquiry'),
                      ),
                    ],
                  )
                : LayoutBuilder(builder: (ctx, box) {
                    final narrow = box.maxWidth < 500;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('CUSTOMER SUCCESS & CUSTOM COMMISSIONS',
                            style: BrandTheme.displaySerif(size: isMobile ? 22 : 28)),
                        const SizedBox(height: 6),
                        const Text(
                          'Request bespoke colours & sizes, wedding/Diwali bulk hampers, order tracking, or care guidance directly from Drashti\'s studio team.',
                          style: TextStyle(color: BrandColors.cobaltMuted),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: BrandColors.parchmentBox,
                            border: Border.all(color: BrandColors.cobalt),
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Need instant help or custom colours?',
                                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                                  Text('WhatsApp Support: +91 9930643066',
                                      style: TextStyle(fontSize: 13, color: BrandColors.cobaltMuted)),
                                ],
                              ),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF25D366),
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => openWhatsAppSupport(),
                                icon: const Icon(Icons.chat, size: 18),
                                label: const Text('Chat on WhatsApp'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (narrow) ...[
                          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Your Name *')),
                          const SizedBox(height: 12),
                          TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone / WhatsApp')),
                        ] else
                          Row(
                            children: [
                              Expanded(child: TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Your Name *'))),
                              const SizedBox(width: 12),
                              Expanded(child: TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone / WhatsApp'))),
                            ],
                          ),
                        const SizedBox(height: 12),
                        if (narrow) ...[
                          TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email Address *')),
                          const SizedBox(height: 12),
                          TextField(controller: _orderCtrl, decoration: const InputDecoration(labelText: 'Order Number (optional)')),
                        ] else
                          Row(
                            children: [
                              Expanded(child: TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email Address *'))),
                              const SizedBox(width: 12),
                              Expanded(child: TextField(controller: _orderCtrl, decoration: const InputDecoration(labelText: 'Order Number (optional)'))),
                            ],
                          ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _category,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Inquiry Type'),
                          items: const [
                            DropdownMenuItem(value: 'custom_commission', child: Text('Custom Artwork Commission')),
                            DropdownMenuItem(value: 'bulk_gifting', child: Text('Wedding / Corporate Bulk Gifting')),
                            DropdownMenuItem(value: 'order_tracking', child: Text('Order Tracking & Dispatch')),
                            DropdownMenuItem(value: 'care_guide', child: Text('Care & Mounting Guidance')),
                            DropdownMenuItem(value: 'damage_replacement', child: Text('Transit Damage Replacement')),
                          ],
                          onChanged: (v) => setState(() => _category = v ?? 'custom_commission'),
                        ),
                        const SizedBox(height: 12),
                        TextField(controller: _subjectCtrl, decoration: const InputDecoration(labelText: 'Subject *')),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _messageCtrl,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Tell us your preferred colours, diameter, quantity or question *',
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 10),
                          Text(_error!, style: const TextStyle(color: BrandColors.danger)),
                        ],
                        const SizedBox(height: 18),
                        ElevatedButton(
                          onPressed: _sending ? null : _submit,
                          child: Text(_sending ? 'Sending...' : 'Send to Customer Success Desk'),
                        ),
                      ],
                    );
                  }),
          ),
        ),
      ),
    );
  }
}
