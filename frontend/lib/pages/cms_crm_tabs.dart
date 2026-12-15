import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/web_bridge.dart';
import '../state/app_state.dart';
import '../theme/brand_theme.dart';

const List<String> kCourierProviders = [
  'Unassigned',
  'Delhivery',
  'BlueDart',
  'DTDC',
  'India Post Speed Post',
  'Shiprocket',
  'Porter (Local)',
  'Self Studio Delivery',
];

const List<String> kDispatchStatuses = [
  'pending_dispatch',
  'packed',
  'handed_over',
  'in_transit',
  'out_for_delivery',
  'delivered',
  'rto_exception',
];

const List<String> kJourneyStages = [
  'discovered',
  'browsing',
  'engaged',
  'cart_active',
  'purchased',
  'repeat_collector',
  'advocate',
];

String prettyEnum(String raw) => raw.replaceAll('_', ' ').toUpperCase();

class CRMJourneysTab extends StatelessWidget {
  final AppState state;
  final bool isMobile;
  const CRMJourneysTab({super.key, required this.state, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('INTEGRATED CRM & USER JOURNEYS', style: BrandTheme.displaySerif(size: isMobile ? 20 : 24)),
              const SizedBox(height: 4),
              const Text(
                'Track acquisition channels, funnel stages, purchase milestones, dispatch events, and customer success health.',
                style: TextStyle(fontSize: 13, color: BrandColors.cobaltMuted),
              ),
              const SizedBox(height: 12),
              ...state.cmsCustomers.map((c) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: BrandColors.surface,
                      border: Border.all(color: BrandColors.cobalt),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            Text('${c.name}  ·  ${c.email}  ·  ${c.phone}',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                _pill(c.segment.toUpperCase(), BrandColors.parchmentBox, BrandColors.cobalt),
                                _pill('STAGE: ${prettyEnum(c.journeyStage)}', BrandColors.cobalt, BrandColors.ivory),
                                _pill(
                                  'HEALTH: ${c.healthScore}%',
                                  c.healthScore >= 80
                                      ? BrandColors.success.withOpacity(0.15)
                                      : BrandColors.warning.withOpacity(0.15),
                                  BrandColors.cobaltDark,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Channel: ${c.acquisitionChannel}  |  City: ${c.city}, ${c.state}  |  Orders: ${c.ordersCount}  |  LTV: ₹${c.lifetimeValueInr.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 13),
                        ),
                        if (c.notes.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text('Success Notes: ${c.notes}',
                                style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 13)),
                          ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          color: BrandColors.parchmentBox.withOpacity(0.65),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('USER JOURNEY TIMELINE (${c.journeyEvents.length} EVENTS)',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.9)),
                              const SizedBox(height: 6),
                              if (c.journeyEvents.isEmpty)
                                const Text('No journey events recorded yet.', style: TextStyle(fontSize: 12))
                              else
                                ...c.journeyEvents.reversed.take(5).map((ev) => Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text('◆ ', style: TextStyle(fontSize: 11, color: BrandColors.cobalt)),
                                          Expanded(
                                            child: Text(
                                              '${ev.title}${ev.details.isNotEmpty ? " — ${ev.details}" : ""}',
                                              style: const TextStyle(fontSize: 12.5),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => _openJourneyEventDialog(context, c),
                              icon: const Icon(Icons.timeline, size: 16),
                              label: const Text('Log Journey Event'),
                            ),
                            OutlinedButton(
                              onPressed: () => _openCustomerSuccessEditor(context, c),
                              child: const Text('Update Health, Stage & Notes'),
                            ),
                            TextButton(
                              onPressed: () async {
                                await state.api.cmsUpdateCustomerSuccess(c.id, {'markContacted': true});
                                await state.refreshCMSData();
                              },
                              child: const Text('Log Touchpoint'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 22),
              DiamondDivider(width: isMobile ? 180 : 280),
              const SizedBox(height: 14),
              Text('CUSTOMER SUCCESS TICKET INBOX', style: BrandTheme.displaySerif(size: isMobile ? 20 : 24)),
              const SizedBox(height: 10),
              ...state.cmsTickets.map((t) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: BrandColors.parchmentBox,
                      border: Border.all(color: BrandColors.cobalt),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Text('${t.ticketNumber} · ${t.subject}',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                            Text('${t.status.toUpperCase()} (${t.priority})',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${t.customerName} (${t.customerEmail}) · Category: ${t.category}'),
                        const Divider(),
                        ...t.messages.map((m) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text('[${m.sender}]: ${m.body}',
                                  style: TextStyle(
                                    color: m.role == 'success_team' ? BrandColors.cobalt : BrandColors.cobaltDark,
                                    fontWeight: m.role == 'success_team' ? FontWeight.w600 : FontWeight.normal,
                                  )),
                            )),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () => _openTicketReplyDialog(context, t),
                          icon: const Icon(Icons.reply, size: 16),
                          label: const Text('Reply / Update Status'),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openJourneyEventDialog(BuildContext context, Customer c) async {
    String stage = c.journeyStage.isNotEmpty ? c.journeyStage : 'engaged';
    final titleCtrl = TextEditingController();
    final detailsCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: BrandColors.ivory,
          title: Text('Log Journey Milestone: ${c.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: kJourneyStages.contains(stage) ? stage : 'engaged',
                  decoration: const InputDecoration(labelText: 'Journey Stage'),
                  items: kJourneyStages
                      .map((s) => DropdownMenuItem(value: s, child: Text(prettyEnum(s))))
                      .toList(),
                  onChanged: (v) => setLocal(() => stage = v ?? stage),
                ),
                const SizedBox(height: 10),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Event Title *')),
                const SizedBox(height: 10),
                TextField(controller: detailsCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Details')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                await state.api.cmsAddJourneyEvent(c.id, {
                  'stage': stage,
                  'eventType': 'manual_milestone',
                  'title': titleCtrl.text.trim(),
                  'details': detailsCtrl.text.trim(),
                });
                await state.refreshCMSData();
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Save Milestone'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openCustomerSuccessEditor(BuildContext context, Customer c) async {
    final notesCtrl = TextEditingController(text: c.notes);
    final channelCtrl = TextEditingController(text: c.acquisitionChannel);
    String segment = c.segment;
    String stage = kJourneyStages.contains(c.journeyStage) ? c.journeyStage : 'discovered';
    double health = c.healthScore.toDouble();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: BrandColors.ivory,
          title: Text('CRM Profile: ${c.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: segment,
                  decoration: const InputDecoration(labelText: 'Segment'),
                  items: const [
                    DropdownMenuItem(value: 'vip', child: Text('VIP')),
                    DropdownMenuItem(value: 'repeat', child: Text('Repeat')),
                    DropdownMenuItem(value: 'new', child: Text('New')),
                    DropdownMenuItem(value: 'at_risk', child: Text('At Risk')),
                  ],
                  onChanged: (v) => setLocal(() => segment = v ?? 'new'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: stage,
                  decoration: const InputDecoration(labelText: 'Journey Stage'),
                  items: kJourneyStages
                      .map((s) => DropdownMenuItem(value: s, child: Text(prettyEnum(s))))
                      .toList(),
                  onChanged: (v) => setLocal(() => stage = v ?? stage),
                ),
                const SizedBox(height: 10),
                TextField(controller: channelCtrl, decoration: const InputDecoration(labelText: 'Acquisition Channel')),
                const SizedBox(height: 10),
                Text('Health Score: ${health.round()}%'),
                Slider(
                  value: health,
                  min: 0,
                  max: 100,
                  divisions: 20,
                  onChanged: (v) => setLocal(() => health = v),
                ),
                TextField(controller: notesCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Success Notes')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                await state.api.cmsUpdateCustomerSuccess(c.id, {
                  'segment': segment,
                  'journeyStage': stage,
                  'acquisitionChannel': channelCtrl.text.trim(),
                  'healthScore': health.round(),
                  'notes': notesCtrl.text.trim(),
                  'markContacted': true,
                });
                await state.refreshCMSData();
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openTicketReplyDialog(BuildContext context, SupportTicket t) async {
    final replyCtrl = TextEditingController();
    String status = t.status;
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: BrandColors.ivory,
          title: Text('Reply to ${t.ticketNumber}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'Ticket Status'),
                  items: const [
                    DropdownMenuItem(value: 'open', child: Text('Open')),
                    DropdownMenuItem(value: 'in_progress', child: Text('In Progress')),
                    DropdownMenuItem(value: 'waiting_customer', child: Text('Waiting Customer')),
                    DropdownMenuItem(value: 'resolved', child: Text('Resolved')),
                  ],
                  onChanged: (v) => setLocal(() => status = v ?? t.status),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: replyCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Message from Drashti Studio Concierge'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                await state.api.cmsReplyTicket(t.id, replyCtrl.text.trim(), status);
                await state.refreshCMSData();
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Send Reply'),
            ),
          ],
        ),
      ),
    );
  }
}

class OrdersDispatchTab extends StatelessWidget {
  final AppState state;
  final bool isMobile;
  const OrdersDispatchTab({super.key, required this.state, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('ORDERS, DISPATCH & CONSIGNMENT TRACKING',
                  style: BrandTheme.displaySerif(size: isMobile ? 20 : 24)),
              const SizedBox(height: 4),
              const Text(
                'Manage studio crafting, delivery service providers (Delhivery, BlueDart, DTDC, India Post), AWB numbers, and consignment status.',
                style: TextStyle(fontSize: 13, color: BrandColors.cobaltMuted),
              ),
              const SizedBox(height: 14),
              ...state.cmsOrders.map((o) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: BrandColors.surface,
                      border: Border.all(color: BrandColors.cobalt),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            Text('${o.orderNumber} · ${o.customerName} (${o.customerEmail})',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                            Wrap(
                              spacing: 6,
                              children: [
                                _pill(prettyEnum(o.fulfillmentStatus), BrandColors.parchmentBox, BrandColors.cobalt),
                                _pill(prettyEnum(o.dispatchStatus), BrandColors.cobalt, BrandColors.ivory),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('Amount: ₹${o.totalInr.toStringAsFixed(0)} · Items: ${o.itemsCount} · Payment: ${o.paymentGateway} (${o.paymentStatus})'),
                        const SizedBox(height: 4),
                        Text(
                          'Service Provider: ${o.courierProvider}'
                          '${o.trackingNumber.isNotEmpty ? " · AWB: ${o.trackingNumber}" : ""}'
                          '${o.estimatedDelivery.isNotEmpty ? " · ETA: ${o.estimatedDelivery}" : ""}',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        if (o.dispatchNotes.isNotEmpty)
                          Text('Dispatch Notes: ${o.dispatchNotes}',
                              style: const TextStyle(fontSize: 12.5, color: BrandColors.cobaltMuted)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _openDispatchDialog(context, o),
                              icon: const Icon(Icons.local_shipping_outlined, size: 17),
                              label: const Text('Update Dispatch & Courier'),
                            ),
                            if (o.trackingUrl.isNotEmpty)
                              OutlinedButton.icon(
                                onPressed: () => openExternalUrl(o.trackingUrl),
                                icon: const Icon(Icons.open_in_new, size: 16),
                                label: const Text('Track Consignment'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openDispatchDialog(BuildContext context, OrderRecord o) async {
    String fulfillment = o.fulfillmentStatus;
    String dispatch = kDispatchStatuses.contains(o.dispatchStatus) ? o.dispatchStatus : 'pending_dispatch';
    String courier = kCourierProviders.contains(o.courierProvider) ? o.courierProvider : 'Delhivery';
    final awbCtrl = TextEditingController(text: o.trackingNumber);
    final urlCtrl = TextEditingController(text: o.trackingUrl);
    final etaCtrl = TextEditingController(text: o.estimatedDelivery);
    final notesCtrl = TextEditingController(text: o.dispatchNotes);

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: BrandColors.ivory,
          title: Text('Dispatch & Tracking: ${o.orderNumber}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: fulfillment,
                  decoration: const InputDecoration(labelText: 'Order Fulfillment'),
                  items: const [
                    DropdownMenuItem(value: 'placed', child: Text('Placed')),
                    DropdownMenuItem(value: 'crafting', child: Text('Crafting')),
                    DropdownMenuItem(value: 'shipped', child: Text('Shipped')),
                    DropdownMenuItem(value: 'delivered', child: Text('Delivered')),
                    DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                  ],
                  onChanged: (v) => setLocal(() => fulfillment = v ?? fulfillment),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: dispatch,
                  decoration: const InputDecoration(labelText: 'Dispatch Status'),
                  items: kDispatchStatuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(prettyEnum(s))))
                      .toList(),
                  onChanged: (v) => setLocal(() => dispatch = v ?? dispatch),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: courier,
                  decoration: const InputDecoration(labelText: 'Delivery Service Provider'),
                  items: kCourierProviders
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setLocal(() => courier = v ?? courier),
                ),
                const SizedBox(height: 10),
                TextField(controller: awbCtrl, decoration: const InputDecoration(labelText: 'AWB / Consignment Tracking #')),
                const SizedBox(height: 10),
                TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'Custom Tracking URL (auto-built if blank)')),
                const SizedBox(height: 10),
                TextField(controller: etaCtrl, decoration: const InputDecoration(labelText: 'Estimated Delivery (e.g. 2026-12-22)')),
                const SizedBox(height: 10),
                TextField(controller: notesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Dispatch / Packaging Notes')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                await state.api.cmsUpdateOrderDispatch(o.id, {
                  'fulfillmentStatus': fulfillment,
                  'dispatchStatus': dispatch,
                  'courierProvider': courier,
                  'trackingNumber': awbCtrl.text.trim(),
                  'trackingUrl': urlCtrl.text.trim(),
                  'estimatedDelivery': etaCtrl.text.trim(),
                  'dispatchNotes': notesCtrl.text.trim(),
                });
                await state.refreshCMSData();
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Save Consignment'),
            ),
          ],
        ),
      ),
    );
  }
}

class SpecialCommissionsTab extends StatefulWidget {
  final AppState state;
  final bool isMobile;
  const SpecialCommissionsTab({super.key, required this.state, required this.isMobile});

  @override
  State<SpecialCommissionsTab> createState() => _SpecialCommissionsTabState();
}

class _SpecialCommissionsTabState extends State<SpecialCommissionsTab> {
  String _typeFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final items = widget.state.cmsSpecialOrders.where((s) {
      if (_typeFilter != 'all' && s.orderType != _typeFilter) return false;
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(widget.isMobile ? 12 : 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SPECIAL COMMISSIONS & BULK ORDERS',
                          style: BrandTheme.displaySerif(size: widget.isMobile ? 20 : 24)),
                      const Text(
                        'Dedicated fulfillment & consignment pipeline for bespoke artwork commissions and bulk wedding/corporate orders.',
                        style: TextStyle(fontSize: 13, color: BrandColors.cobaltMuted),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: _openCreateDialog,
                    icon: const Icon(Icons.add_box_outlined),
                    label: const Text('New Commission / Bulk Order'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _typeFilter == 'all',
                    onSelected: (_) => setState(() => _typeFilter = 'all'),
                  ),
                  ChoiceChip(
                    label: const Text('Special Commissions'),
                    selected: _typeFilter == 'special_commission',
                    onSelected: (_) => setState(() => _typeFilter = 'special_commission'),
                  ),
                  ChoiceChip(
                    label: const Text('Bulk Orders'),
                    selected: _typeFilter == 'bulk_order',
                    onSelected: (_) => setState(() => _typeFilter = 'bulk_order'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...items.map((sp) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: BrandColors.surface,
                      border: Border.all(color: BrandColors.cobalt, width: 1.2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            Text('${sp.referenceNumber} · ${sp.title}',
                                style: BrandTheme.displaySerif(size: widget.isMobile ? 17.5 : 20)),
                            Wrap(
                              spacing: 6,
                              children: [
                                _pill(
                                  sp.orderType == 'bulk_order' ? 'BULK ORDER' : 'COMMISSION',
                                  BrandColors.parchmentBox,
                                  BrandColors.cobalt,
                                ),
                                _pill(prettyEnum(sp.stage), BrandColors.cobalt, BrandColors.ivory),
                                _pill(prettyEnum(sp.dispatchStatus), BrandColors.success.withOpacity(0.15), BrandColors.cobaltDark),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('Client: ${sp.customerName} (${sp.customerEmail} · ${sp.customerPhone})'),
                        Text(
                          'Qty: ${sp.quantity}  |  Quoted: ₹${sp.quotedAmountInr.toStringAsFixed(0)}  |  Advance Paid: ₹${sp.advancePaidInr.toStringAsFixed(0)}  |  Target: ${sp.targetDate}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text('Specs: ${sp.customSpecs}', style: const TextStyle(fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(
                          'Fulfillment: ${prettyEnum(sp.fulfillmentStatus)}  ·  Courier: ${sp.courierProvider}'
                          '${sp.trackingNumber.isNotEmpty ? "  ·  AWB: ${sp.trackingNumber}" : ""}',
                          style: const TextStyle(fontSize: 12.5, color: BrandColors.cobaltMuted),
                        ),
                        if (sp.notes.isNotEmpty)
                          Text('Studio Notes: ${sp.notes}', style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12.5)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _openFulfillmentDialog(sp),
                              icon: const Icon(Icons.edit_note, size: 18),
                              label: const Text('Manage Fulfillment & Dispatch'),
                            ),
                            if (sp.trackingUrl.isNotEmpty)
                              OutlinedButton.icon(
                                onPressed: () => openExternalUrl(sp.trackingUrl),
                                icon: const Icon(Icons.open_in_new, size: 16),
                                label: const Text('Track Shipment'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openCreateDialog() async {
    String orderType = 'special_commission';
    final titleCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final specsCtrl = TextEditingController();
    final quotedCtrl = TextEditingController(text: '3500');
    final advanceCtrl = TextEditingController(text: '1500');
    final targetCtrl = TextEditingController(text: '2026-12-30');
    String courier = 'Delhivery';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: BrandColors.ivory,
          title: const Text('New Special Commission / Bulk Order'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: orderType,
                  decoration: const InputDecoration(labelText: 'Order Type'),
                  items: const [
                    DropdownMenuItem(value: 'special_commission', child: Text('Special Commission')),
                    DropdownMenuItem(value: 'bulk_order', child: Text('Bulk Order')),
                  ],
                  onChanged: (v) => setLocal(() => orderType = v ?? orderType),
                ),
                const SizedBox(height: 10),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Project / Batch Title *')),
                const SizedBox(height: 10),
                TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity *')),
                const SizedBox(height: 10),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Client Name *')),
                const SizedBox(height: 10),
                TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Client Email *')),
                const SizedBox(height: 10),
                TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Client Phone')),
                const SizedBox(height: 10),
                TextField(controller: specsCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Custom Size / Colours / Packaging Specs')),
                const SizedBox(height: 10),
                TextField(controller: quotedCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quoted Amount (INR)')),
                const SizedBox(height: 10),
                TextField(controller: advanceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Advance Paid (INR)')),
                const SizedBox(height: 10),
                TextField(controller: targetCtrl, decoration: const InputDecoration(labelText: 'Target Delivery Date')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: courier,
                  decoration: const InputDecoration(labelText: 'Preferred Delivery Provider'),
                  items: kCourierProviders.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setLocal(() => courier = v ?? courier),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                await widget.state.api.cmsCreateSpecialOrder({
                  'orderType': orderType,
                  'title': titleCtrl.text.trim(),
                  'quantity': int.tryParse(qtyCtrl.text.trim()) ?? 1,
                  'customerName': nameCtrl.text.trim(),
                  'customerEmail': emailCtrl.text.trim(),
                  'customerPhone': phoneCtrl.text.trim(),
                  'customSpecs': specsCtrl.text.trim(),
                  'quotedAmountInr': double.tryParse(quotedCtrl.text.trim()) ?? 0,
                  'advancePaidInr': double.tryParse(advanceCtrl.text.trim()) ?? 0,
                  'targetDate': targetCtrl.text.trim(),
                  'courierProvider': courier,
                });
                await widget.state.refreshCMSData();
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Create Entry'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openFulfillmentDialog(SpecialOrder sp) async {
    const stages = [
      'inquiry',
      'quoted',
      'approved_deposit',
      'crafting',
      'quality_check',
      'ready_to_ship',
      'dispatched',
      'delivered',
    ];
    const fulfillments = ['pending', 'in_production', 'packed', 'dispatched', 'delivered'];

    String stage = stages.contains(sp.stage) ? sp.stage : 'inquiry';
    String fulfillment = fulfillments.contains(sp.fulfillmentStatus) ? sp.fulfillmentStatus : 'pending';
    String dispatch = kDispatchStatuses.contains(sp.dispatchStatus) ? sp.dispatchStatus : 'pending_dispatch';
    String courier = kCourierProviders.contains(sp.courierProvider) ? sp.courierProvider : 'Delhivery';
    final awbCtrl = TextEditingController(text: sp.trackingNumber);
    final advanceCtrl = TextEditingController(text: sp.advancePaidInr.toStringAsFixed(0));
    final notesCtrl = TextEditingController(text: sp.notes);

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: BrandColors.ivory,
          title: Text('Fulfillment: ${sp.referenceNumber}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: stage,
                  decoration: const InputDecoration(labelText: 'Commission / Bulk Stage'),
                  items: stages.map((s) => DropdownMenuItem(value: s, child: Text(prettyEnum(s)))).toList(),
                  onChanged: (v) => setLocal(() => stage = v ?? stage),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: fulfillment,
                  decoration: const InputDecoration(labelText: 'Fulfillment Status'),
                  items: fulfillments.map((s) => DropdownMenuItem(value: s, child: Text(prettyEnum(s)))).toList(),
                  onChanged: (v) => setLocal(() => fulfillment = v ?? fulfillment),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: dispatch,
                  decoration: const InputDecoration(labelText: 'Dispatch Status'),
                  items: kDispatchStatuses.map((s) => DropdownMenuItem(value: s, child: Text(prettyEnum(s)))).toList(),
                  onChanged: (v) => setLocal(() => dispatch = v ?? dispatch),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: courier,
                  decoration: const InputDecoration(labelText: 'Delivery Service Provider'),
                  items: kCourierProviders.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setLocal(() => courier = v ?? courier),
                ),
                const SizedBox(height: 10),
                TextField(controller: awbCtrl, decoration: const InputDecoration(labelText: 'AWB / Consignment Tracking #')),
                const SizedBox(height: 10),
                TextField(controller: advanceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Advance / Paid Amount (INR)')),
                const SizedBox(height: 10),
                TextField(controller: notesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Production & Dispatch Notes')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                await widget.state.api.cmsUpdateSpecialOrder(sp.id, {
                  'stage': stage,
                  'fulfillmentStatus': fulfillment,
                  'dispatchStatus': dispatch,
                  'courierProvider': courier,
                  'trackingNumber': awbCtrl.text.trim(),
                  'advancePaidInr': double.tryParse(advanceCtrl.text.trim()) ?? sp.advancePaidInr,
                  'notes': notesCtrl.text.trim(),
                });
                await widget.state.refreshCMSData();
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Update Fulfillment'),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _pill(String label, Color bg, Color fg) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      border: Border.all(color: BrandColors.cobaltMuted.withOpacity(0.5)),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg, letterSpacing: 0.5),
    ),
  );
}
