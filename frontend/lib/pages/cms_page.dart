import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/web_bridge.dart';
import '../state/app_state.dart';
import '../theme/brand_theme.dart';

class CMSPage extends StatefulWidget {
  final AppState state;
  final VoidCallback? onHideCMS;
  const CMSPage({super.key, required this.state, this.onHideCMS});

  @override
  State<CMSPage> createState() => _CMSPageState();
}

class _CMSPageState extends State<CMSPage> with SingleTickerProviderStateMixin {
  final _passCtrl = TextEditingController();
  bool _loggingIn = false;
  String? _loginErr;
  late TabController _tabs;
  String _prodSearch = '';
  String _prodFilter = 'all'; // all | listed | delisted

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _passCtrl.dispose();
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _doLogin(String pass) async {
    setState(() {
      _loggingIn = true;
      _loginErr = null;
    });
    try {
      await widget.state.loginCMS(pass);
    } catch (e) {
      setState(() => _loginErr = e.toString());
    } finally {
      if (mounted) setState(() => _loggingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    if (!widget.state.cmsAuthenticated) {
      return Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: DoubleFrameBox(
              padding: EdgeInsets.all(isMobile ? 18 : 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('STUDIO CMS & CUSTOMER SUCCESS',
                      textAlign: TextAlign.center,
                      style: BrandTheme.displaySerif(size: isMobile ? 21 : 24)),
                  const SizedBox(height: 8),
                  const Text(
                    'Sign in to upload, view, edit, list/delist products, manage customers & support tickets, and publish SEO/AEO blogs.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: BrandColors.cobaltMuted),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _passCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Studio Passcode'),
                    onSubmitted: _doLogin,
                  ),
                  if (_loginErr != null) ...[
                    const SizedBox(height: 8),
                    Text(_loginErr!, style: const TextStyle(color: BrandColors.danger)),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loggingIn ? null : () => _doLogin(_passCtrl.text.trim()),
                      child: Text(_loggingIn ? 'Signing In...' : 'Enter Studio CMS'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _loggingIn ? null : () => _doLogin('drashti-studio-2026'),
                      child: const Text('Quick Staging Access (Demo Passcode)'),
                    ),
                  ),
                  if (widget.onHideCMS != null) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: widget.onHideCMS,
                      icon: const Icon(Icons.visibility_off_outlined, size: 15),
                      label: const Text('Hide Studio Login'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Container(
          color: BrandColors.parchmentBox,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Expanded(
                child: TabBar(
                  controller: _tabs,
                  isScrollable: true,
                  labelColor: BrandColors.cobalt,
                  indicatorColor: BrandColors.cobalt,
                  tabs: [
                    Tab(text: 'Products (${widget.state.cmsProducts.length})'),
                    Tab(text: 'Customers (${widget.state.cmsCustomers.length})'),
                    Tab(text: 'Orders (${widget.state.cmsOrders.length})'),
                    Tab(text: 'Blogs (${widget.state.cmsBlogs.length})'),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Refresh CMS Data',
                onPressed: widget.state.refreshCMSData,
                icon: const Icon(Icons.refresh, color: BrandColors.cobalt),
              ),
              if (widget.onHideCMS != null)
                IconButton(
                  tooltip: 'Lock & Hide Studio Login',
                  onPressed: widget.onHideCMS,
                  icon: const Icon(Icons.visibility_off_outlined, color: BrandColors.cobaltMuted),
                ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _buildProductsTab(isMobile),
              _buildCustomersSuccessTab(isMobile),
              _buildOrdersTab(isMobile),
              _buildBlogsTab(isMobile),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductsTab(bool isMobile) {
    final filtered = widget.state.cmsProducts.where((p) {
      if (_prodFilter == 'listed' && !p.isListed) return false;
      if (_prodFilter == 'delisted' && p.isListed) return false;
      if (_prodSearch.trim().isNotEmpty) {
        final q = _prodSearch.toLowerCase();
        return p.title.toLowerCase().contains(q) ||
            p.collection.toLowerCase().contains(q) ||
            p.sku.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: isMobile ? 210 : 250,
                        child: TextField(
                          decoration: const InputDecoration(
                            hintText: 'Search SKU, title, collection',
                            prefixIcon: Icon(Icons.search),
                            isDense: true,
                          ),
                          onChanged: (v) => setState(() => _prodSearch = v),
                        ),
                      ),
                      DropdownButton<String>(
                        value: _prodFilter,
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Products')),
                          DropdownMenuItem(value: 'listed', child: Text('Listed Only')),
                          DropdownMenuItem(value: 'delisted', child: Text('Delisted Only')),
                        ],
                        onChanged: (v) => setState(() => _prodFilter = v ?? 'all'),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openProductEditor(null),
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: const Text('Upload New Product'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...filtered.map((p) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.isListed ? BrandColors.surface : BrandColors.parchmentBox.withOpacity(0.7),
                      border: Border.all(
                        color: p.isListed ? BrandColors.cobalt : BrandColors.borderLight,
                      ),
                    ),
                    child: LayoutBuilder(builder: (ctx, box) {
                      final narrow = box.maxWidth < 600;
                      final badge = Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        color: p.isListed ? BrandColors.success : BrandColors.warning,
                        child: Text(
                          p.isListed ? 'LISTED' : 'DELISTED',
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                        ),
                      );
                      final controls = Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: p.isListed,
                            activeColor: BrandColors.success,
                            onChanged: (val) async {
                              await widget.state.api.cmsToggleListing(p.id, val);
                              await widget.state.refreshCMSData();
                            },
                          ),
                          Text(p.isListed ? 'Listed' : 'Delisted', style: const TextStyle(fontSize: 11.5)),
                          const SizedBox(width: 6),
                          IconButton(
                            tooltip: 'View / Edit Product',
                            icon: const Icon(Icons.edit_outlined, color: BrandColors.cobalt),
                            onPressed: () => _openProductEditor(p),
                          ),
                          IconButton(
                            tooltip: 'Delete Product',
                            icon: const Icon(Icons.delete_outline, color: BrandColors.danger),
                            onPressed: () async {
                              await widget.state.api.cmsDeleteProduct(p.id);
                              await widget.state.refreshCMSData();
                            },
                          ),
                        ],
                      );

                      final details = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(p.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: BrandTheme.displaySerif(size: narrow ? 17 : 19)),
                              ),
                              const SizedBox(width: 8),
                              badge,
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('${p.collection} · ${p.size} · SKU ${p.sku} · Stock: ${p.stock}',
                              style: const TextStyle(fontSize: 12.5)),
                          Text('₹${p.priceInr.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                        ],
                      );

                      if (narrow) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Image.network(
                                  p.imageUrl,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const SizedBox(width: 60, height: 60, child: Icon(Icons.image)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: details),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Align(alignment: Alignment.centerRight, child: controls),
                          ],
                        );
                      }

                      return Row(
                        children: [
                          Image.network(
                            p.imageUrl,
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox(width: 68, height: 68, child: Icon(Icons.image)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(child: details),
                          const SizedBox(width: 10),
                          controls,
                        ],
                      );
                    }),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openProductEditor(Product? existing) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final skuCtrl = TextEditingController(text: existing?.sku ?? '');
    final colCtrl = TextEditingController(text: existing?.collection ?? 'Mandala Collection');
    final catCtrl = TextEditingController(text: existing?.category ?? 'Wall & Easel Art');
    final sizeCtrl = TextEditingController(text: existing?.size ?? '8 inches (diameter)');
    final medCtrl = TextEditingController(text: existing?.medium ?? 'Lippan art, mirror mosaic, dot art');
    final priceCtrl = TextEditingController(text: existing != null ? existing.priceInr.toStringAsFixed(0) : '990');
    final stockCtrl = TextEditingController(text: existing != null ? '${existing.stock}' : '5');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final imgCtrl = TextEditingController(text: existing?.imageUrl ?? '/assets/catalog/brand-mandala-logo.jpg');
    final seoTitleCtrl = TextEditingController(text: existing?.seoTitle ?? '');
    final seoDescCtrl = TextEditingController(text: existing?.seoDescription ?? '');
    bool isListed = existing?.isListed ?? true;
    bool featured = existing?.featured ?? false;
    bool uploading = false;

    final isMobile = MediaQuery.of(context).size.width < 600;
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Dialog(
          backgroundColor: BrandColors.ivory,
          insetPadding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 40, vertical: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isMobile ? 16 : 24),
              child: LayoutBuilder(builder: (ctx, box) {
                final narrow = box.maxWidth < 480;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(existing == null ? 'UPLOAD NEW PRODUCT' : 'VIEW & EDIT PRODUCT',
                        style: BrandTheme.displaySerif(size: isMobile ? 21 : 24)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Image.network(
                          imgCtrl.text,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 72,
                            height: 72,
                            color: BrandColors.parchmentBox,
                            child: const Icon(Icons.image),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(controller: imgCtrl, decoration: const InputDecoration(labelText: 'Image URL', isDense: true)),
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                onPressed: uploading
                                    ? null
                                    : () async {
                                        final picked = await pickImageBytes();
                                        if (picked == null) return;
                                        setLocal(() => uploading = true);
                                        try {
                                          final url = await widget.state.api.cmsUploadImage(picked.name, picked.bytes);
                                          setLocal(() {
                                            imgCtrl.text = url;
                                            uploading = false;
                                          });
                                        } catch (_) {
                                          setLocal(() => uploading = false);
                                        }
                                      },
                                icon: const Icon(Icons.upload_file),
                                label: Text(uploading ? 'Uploading...' : 'Upload Image File'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Product Title *')),
                    const SizedBox(height: 10),
                    if (narrow) ...[
                      TextField(controller: colCtrl, decoration: const InputDecoration(labelText: 'Collection')),
                      const SizedBox(height: 10),
                      TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Category')),
                      const SizedBox(height: 10),
                      TextField(controller: sizeCtrl, decoration: const InputDecoration(labelText: 'Size')),
                      const SizedBox(height: 10),
                      TextField(controller: skuCtrl, decoration: const InputDecoration(labelText: 'SKU')),
                      const SizedBox(height: 10),
                      TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price (INR) *')),
                      const SizedBox(height: 10),
                      TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stock Qty')),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(child: TextField(controller: colCtrl, decoration: const InputDecoration(labelText: 'Collection'))),
                          const SizedBox(width: 10),
                          Expanded(child: TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Category'))),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: TextField(controller: sizeCtrl, decoration: const InputDecoration(labelText: 'Size'))),
                          const SizedBox(width: 10),
                          Expanded(child: TextField(controller: skuCtrl, decoration: const InputDecoration(labelText: 'SKU'))),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price (INR) *'))),
                          const SizedBox(width: 10),
                          Expanded(child: TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stock Qty'))),
                        ],
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextField(controller: medCtrl, decoration: const InputDecoration(labelText: 'Medium')),
                    const SizedBox(height: 10),
                    TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
                    const SizedBox(height: 10),
                    TextField(controller: seoTitleCtrl, decoration: const InputDecoration(labelText: 'SEO Title (optional)')),
                    const SizedBox(height: 10),
                    TextField(controller: seoDescCtrl, decoration: const InputDecoration(labelText: 'SEO Meta Description (optional)')),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(value: isListed, onChanged: (v) => setLocal(() => isListed = v)),
                            const Text('Listed on Storefront'),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(value: featured, onChanged: (v) => setLocal(() => featured = v)),
                            const Text('Featured'),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () async {
                            final payload = {
                              'title': titleCtrl.text.trim(),
                              'sku': skuCtrl.text.trim(),
                              'collection': colCtrl.text.trim(),
                              'category': catCtrl.text.trim(),
                              'size': sizeCtrl.text.trim(),
                              'medium': medCtrl.text.trim(),
                              'priceInr': double.tryParse(priceCtrl.text.trim()) ?? 990,
                              'stock': int.tryParse(stockCtrl.text.trim()) ?? 5,
                              'description': descCtrl.text.trim(),
                              'imageUrl': imgCtrl.text.trim(),
                              'galleryUrls': [imgCtrl.text.trim()],
                              'isListed': isListed,
                              'featured': featured,
                              'seoTitle': seoTitleCtrl.text.trim(),
                              'seoDescription': seoDescCtrl.text.trim(),
                            };
                            if (existing == null) {
                              await widget.state.api.cmsCreateProduct(payload);
                            } else {
                              await widget.state.api.cmsUpdateProduct(existing.id, payload);
                            }
                            await widget.state.refreshCMSData();
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          },
                          child: Text(existing == null ? 'Create & Save' : 'Save Changes'),
                        ),
                      ],
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomersSuccessTab(bool isMobile) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('CUSTOMER MANAGEMENT (CRM)', style: BrandTheme.displaySerif(size: isMobile ? 20 : 24)),
              const SizedBox(height: 10),
              ...widget.state.cmsCustomers.map((c) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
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
                              spacing: 8,
                              children: [
                                Chip(
                                  label: Text(c.segment.toUpperCase(), style: const TextStyle(fontSize: 11)),
                                  backgroundColor: BrandColors.parchmentBox,
                                ),
                                Chip(
                                  label: Text('Health: ${c.healthScore}%', style: const TextStyle(fontSize: 11)),
                                  backgroundColor: c.healthScore >= 80
                                      ? BrandColors.success.withOpacity(0.15)
                                      : BrandColors.warning.withOpacity(0.15),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('City: ${c.city}, ${c.state}  |  Orders: ${c.ordersCount}  |  Lifetime Value: ₹${c.lifetimeValueInr.toStringAsFixed(0)}'),
                        if (c.notes.isNotEmpty) Text('Success Notes: ${c.notes}', style: const TextStyle(fontStyle: FontStyle.italic)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            OutlinedButton(
                              onPressed: () => _openCustomerSuccessEditor(c),
                              child: const Text('Update Health & Notes'),
                            ),
                            TextButton(
                              onPressed: () async {
                                await widget.state.api.cmsUpdateCustomerSuccess(c.id, {'markContacted': true});
                                await widget.state.refreshCMSData();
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
              ...widget.state.cmsTickets.map((t) => Container(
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
                          onPressed: () => _openTicketReplyDialog(t),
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

  Future<void> _openCustomerSuccessEditor(Customer c) async {
    final notesCtrl = TextEditingController(text: c.notes);
    String segment = c.segment;
    double health = c.healthScore.toDouble();
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          backgroundColor: BrandColors.ivory,
          title: Text('Customer Success: ${c.name}'),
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
                const SizedBox(height: 12),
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
                await widget.state.api.cmsUpdateCustomerSuccess(c.id, {
                  'segment': segment,
                  'healthScore': health.round(),
                  'notes': notesCtrl.text.trim(),
                  'markContacted': true,
                });
                await widget.state.refreshCMSData();
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openTicketReplyDialog(SupportTicket t) async {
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
                await widget.state.api.cmsReplyTicket(t.id, replyCtrl.text.trim(), status);
                await widget.state.refreshCMSData();
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Send Reply'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersTab(bool isMobile) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('ORDERS & PAYMENT LEDGER', style: BrandTheme.displaySerif(size: isMobile ? 20 : 24)),
              const SizedBox(height: 12),
              ...widget.state.cmsOrders.map((o) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: BrandColors.surface,
                      border: Border.all(color: BrandColors.cobalt),
                    ),
                    child: LayoutBuilder(builder: (ctx, box) {
                      final narrow = box.maxWidth < 560;
                      final info = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${o.orderNumber} · ${o.customerName} (${o.customerEmail})',
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text('Amount: ₹${o.totalInr.toStringAsFixed(0)} · Items: ${o.itemsCount} · ${o.paymentGateway} (${o.paymentStatus})'),
                          Text('Ref: ${o.gatewayOrderId} ${o.gatewayPaymentId.isNotEmpty ? "· ${o.gatewayPaymentId}" : ""}',
                              style: const TextStyle(fontSize: 12, color: BrandColors.cobaltMuted)),
                        ],
                      );
                      final dd = DropdownButton<String>(
                        value: o.fulfillmentStatus,
                        items: const [
                          DropdownMenuItem(value: 'placed', child: Text('Placed')),
                          DropdownMenuItem(value: 'crafting', child: Text('Crafting')),
                          DropdownMenuItem(value: 'shipped', child: Text('Shipped')),
                          DropdownMenuItem(value: 'delivered', child: Text('Delivered')),
                          DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                        ],
                        onChanged: (val) async {
                          if (val == null) return;
                          await widget.state.api.cmsUpdateOrderFulfillment(o.id, val);
                          await widget.state.refreshCMSData();
                        },
                      );
                      if (narrow) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [info, const SizedBox(height: 8), Align(alignment: Alignment.centerRight, child: dd)],
                        );
                      }
                      return Row(children: [Expanded(child: info), const SizedBox(width: 12), dd]);
                    }),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBlogsTab(bool isMobile) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  Text('SEO & AEO BLOG MANAGER', style: BrandTheme.displaySerif(size: isMobile ? 20 : 24)),
                  ElevatedButton.icon(
                    onPressed: _openBlogCreator,
                    icon: const Icon(Icons.post_add),
                    label: const Text('New SEO/AEO Article'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...widget.state.cmsBlogs.map((b) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: BrandColors.surface,
                      border: Border.all(color: BrandColors.cobalt),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(b.title, style: BrandTheme.displaySerif(size: isMobile ? 17 : 19)),
                              Text('${b.category} · /blog/${b.slug} · ${b.faqItems.length} FAQs'),
                              Text('Keywords: ${b.targetKeywords.join(", ")}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12, color: BrandColors.cobaltMuted)),
                            ],
                          ),
                        ),
                        Switch(
                          value: b.published,
                          activeColor: BrandColors.success,
                          onChanged: (val) async {
                            await widget.state.api.cmsToggleBlogPublish(b.id, val);
                            await widget.state.refreshCMSData();
                          },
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

  Future<void> _openBlogCreator() async {
    final titleCtrl = TextEditingController();
    final subCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'Art Heritage & Craft');
    final kwCtrl = TextEditingController(text: 'lippan art, handmade decor india');
    final bodyCtrl = TextEditingController();
    final faqQCtrl = TextEditingController();
    final faqACtrl = TextEditingController();

    final isMobile = MediaQuery.of(context).size.width < 600;
    await showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: BrandColors.ivory,
        insetPadding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 40, vertical: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('NEW SEO & AEO BLOG ARTICLE', style: BrandTheme.displaySerif(size: isMobile ? 20 : 24)),
                const SizedBox(height: 12),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title *')),
                const SizedBox(height: 10),
                TextField(controller: subCtrl, decoration: const InputDecoration(labelText: 'Subtitle')),
                const SizedBox(height: 10),
                TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Category')),
                const SizedBox(height: 10),
                TextField(controller: kwCtrl, decoration: const InputDecoration(labelText: 'Target Keywords (comma separated)')),
                const SizedBox(height: 10),
                TextField(controller: bodyCtrl, maxLines: 5, decoration: const InputDecoration(labelText: 'Markdown Content *')),
                const SizedBox(height: 10),
                TextField(controller: faqQCtrl, decoration: const InputDecoration(labelText: 'AEO FAQ Question (Schema.org FAQPage)')),
                const SizedBox(height: 8),
                TextField(controller: faqACtrl, decoration: const InputDecoration(labelText: 'AEO FAQ Answer')),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () async {
                        final kws = kwCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
                        await widget.state.api.cmsUpsertBlog({
                          'title': titleCtrl.text.trim(),
                          'subtitle': subCtrl.text.trim(),
                          'excerpt': subCtrl.text.trim().isNotEmpty ? subCtrl.text.trim() : titleCtrl.text.trim(),
                          'contentMarkdown': bodyCtrl.text.trim(),
                          'category': catCtrl.text.trim(),
                          'tags': kws,
                          'coverImageUrl': '/assets/catalog/mandala-royal-cobalt.jpg',
                          'seoTitle': titleCtrl.text.trim(),
                          'seoDescription': subCtrl.text.trim(),
                          'targetKeywords': kws,
                          'keyTakeaways': [subCtrl.text.trim()],
                          'faqItems': faqQCtrl.text.trim().isNotEmpty
                              ? [{'question': faqQCtrl.text.trim(), 'answer': faqACtrl.text.trim()}]
                              : [],
                          'readingMinutes': 4,
                          'published': true,
                        });
                        await widget.state.refreshCMSData();
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      child: const Text('Publish Article'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
