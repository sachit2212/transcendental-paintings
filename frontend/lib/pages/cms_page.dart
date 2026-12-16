import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/web_bridge.dart';
import '../state/app_state.dart';
import '../theme/brand_theme.dart';
import 'cms_crm_tabs.dart';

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
    _tabs = TabController(length: 5, vsync: this);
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
                    Tab(text: 'CRM & Journeys (${widget.state.cmsCustomers.length})'),
                    Tab(text: 'Orders & Dispatch (${widget.state.cmsOrders.length})'),
                    Tab(text: 'Commissions & Bulk (${widget.state.cmsSpecialOrders.length})'),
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
              CRMJourneysTab(state: widget.state, isMobile: isMobile),
              OrdersDispatchTab(state: widget.state, isMobile: isMobile),
              SpecialCommissionsTab(state: widget.state, isMobile: isMobile),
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
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _openInfinityBlipStudio,
                        icon: const Icon(Icons.auto_awesome, size: 17),
                        label: const Text('Infinity Blip Brief Studio'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _openBlogCreator,
                        icon: const Icon(Icons.post_add),
                        label: const Text('New SEO/AEO Article'),
                      ),
                    ],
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

  Future<void> _openInfinityBlipStudio() async {
    Map<String, dynamic>? status;
    try {
      status = await widget.state.api.cmsInfinityBlipStatus();
    } catch (_) {}

    final goalCtrl = TextEditingController(
      text: 'Create an SEO & AEO campaign brief for handcrafted Lippan Art Diwali gifting',
    );
    String role = 'brand_art_director';
    String crazy = 'A';
    String resultText = '';
    bool busy = false;
    final configured = status?['configured'] == true;
    final isMobile = MediaQuery.of(context).size.width < 600;

    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Dialog(
          backgroundColor: BrandColors.ivory,
          insetPadding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 40, vertical: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isMobile ? 16 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('∞ INFINITY BLIP STUDIO', style: BrandTheme.displaySerif(size: isMobile ? 20 : 24)),
                  const SizedBox(height: 6),
                  Text(
                    configured
                        ? 'Connector: LIVE (${status?['connectorStatus']})'
                        : 'Preview Mode (0 Qx) · Add INFINITY_BLIP_MCP_URL in Railway/env to enable live Qx brief runs.',
                    style: const TextStyle(fontSize: 12.5, color: BrandColors.cobaltMuted),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: role,
                    decoration: const InputDecoration(labelText: 'Prompt Atom Role'),
                    items: const [
                      DropdownMenuItem(value: 'brand_art_director', child: Text('Brand Art Director')),
                      DropdownMenuItem(value: 'visual_director', child: Text('Visual Director')),
                      DropdownMenuItem(value: 'seo_strategist', child: Text('SEO & AEO Strategist')),
                      DropdownMenuItem(value: 'customer_concierge', child: Text('Customer Success Concierge')),
                    ],
                    onChanged: (v) => setLocal(() => role = v ?? role),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: crazy,
                    decoration: const InputDecoration(labelText: 'Reasoning Dial (A=1 Qx, B-Z=2 Qx when live)'),
                    items: const [
                      DropdownMenuItem(value: 'A', child: Text('A — Usual Studio Role')),
                      DropdownMenuItem(value: 'K', child: Text('K — Flow-Shift Creative')),
                      DropdownMenuItem(value: 'M', child: Text('M — Open Synthesis')),
                      DropdownMenuItem(value: 'Z', child: Text('Z — Unconventional')),
                    ],
                    onChanged: (v) => setLocal(() => crazy = v ?? crazy),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: goalCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Goal / Campaign Prompt'),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: busy
                            ? null
                            : () async {
                                setLocal(() => busy = true);
                                try {
                                  final res = await widget.state.api.cmsInfinityBlipBrief(
                                    goal: goalCtrl.text.trim(),
                                    role: role,
                                    crazy: crazy,
                                    confirmQx: 0,
                                  );
                                  setLocal(() => resultText = (res['briefText'] ?? '').toString());
                                } finally {
                                  setLocal(() => busy = false);
                                }
                              },
                        child: Text(busy ? 'Generating...' : 'Preview Studio Brief (0 Qx)'),
                      ),
                      if (configured)
                        ElevatedButton(
                          onPressed: busy
                              ? null
                              : () async {
                                  setLocal(() => busy = true);
                                  try {
                                    final qx = crazy == 'A' ? 1 : 2;
                                    final res = await widget.state.api.cmsInfinityBlipBrief(
                                      goal: goalCtrl.text.trim(),
                                      role: role,
                                      crazy: crazy,
                                      confirmQx: qx,
                                    );
                                    setLocal(() => resultText = (res['briefText'] ?? '').toString());
                                  } finally {
                                    setLocal(() => busy = false);
                                  }
                                },
                          child: Text('Run Live Infinity Blip (${crazy == 'A' ? 1 : 2} Qx)'),
                        ),
                    ],
                  ),
                  if (resultText.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      color: BrandColors.parchmentBox,
                      child: SelectableText(resultText, style: const TextStyle(fontSize: 12.5, height: 1.5)),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
