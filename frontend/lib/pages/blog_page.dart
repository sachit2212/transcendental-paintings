import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/brand_theme.dart';

class BlogPage extends StatefulWidget {
  final AppState state;
  const BlogPage({super.key, required this.state});

  @override
  State<BlogPage> createState() => _BlogPageState();
}

class _BlogPageState extends State<BlogPage> {
  BlogPost? _selectedPost;

  @override
  Widget build(BuildContext context) {
    final posts = widget.state.publishedBlogs;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 720;

    if (_selectedPost != null) {
      return _ArticleReader(
        post: _selectedPost!,
        onBack: () => setState(() => _selectedPost = null),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20, vertical: isMobile ? 16 : 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('THE STUDIO JOURNAL & ART GUIDES',
                  style: BrandTheme.displaySerif(size: isMobile ? 24 : 32)),
              const SizedBox(height: 6),
              const Text(
                'Heritage guides on Lippan Kaam, Mirror Mosaic lighting, Vastu placement, gifting & care — structured for readers, search engines, and AI answer assistants.',
                style: TextStyle(fontSize: 14.5, color: BrandColors.cobaltMuted),
              ),
              const SizedBox(height: 14),
              DiamondDivider(width: isMobile ? 180 : 260),
              const SizedBox(height: 20),
              if (posts.isEmpty)
                const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('No published articles yet.')))
              else if (isMobile)
                Column(
                  children: posts
                      .map((post) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _mobileBlogCard(post),
                          ))
                      .toList(),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 18,
                    mainAxisSpacing: 18,
                    childAspectRatio: 1.25,
                  ),
                  itemCount: posts.length,
                  itemBuilder: (ctx, i) {
                    final post = posts[i];
                    return InkWell(
                      onTap: () => setState(() => _selectedPost = post),
                      child: Container(
                        decoration: BoxDecoration(
                          color: BrandColors.surface,
                          border: Border.all(color: BrandColors.cobalt, width: 1.1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 5,
                              child: Image.network(
                                post.coverImageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(color: BrandColors.parchmentBox),
                              ),
                            ),
                            Expanded(
                              flex: 6,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${post.category.toUpperCase()}  ·  ${post.readingMinutes} MIN READ',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        letterSpacing: 1.1,
                                        fontWeight: FontWeight.w700,
                                        color: BrandColors.cobaltMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      post.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: BrandTheme.displaySerif(size: 20),
                                    ),
                                    const SizedBox(height: 8),
                                    Expanded(
                                      child: Text(
                                        post.excerpt,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 13.5, height: 1.5),
                                      ),
                                    ),
                                    const Text(
                                      'Read Full Guide & FAQs →',
                                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mobileBlogCard(BlogPost post) {
    return InkWell(
      onTap: () => setState(() => _selectedPost = post),
      child: Container(
        decoration: BoxDecoration(
          color: BrandColors.surface,
          border: Border.all(color: BrandColors.cobalt, width: 1.1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.network(
              post.coverImageUrl,
              height: 190,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(height: 190, color: BrandColors.parchmentBox),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${post.category.toUpperCase()}  ·  ${post.readingMinutes} MIN READ',
                    style: const TextStyle(
                      fontSize: 10.5,
                      letterSpacing: 1.0,
                      fontWeight: FontWeight.w700,
                      color: BrandColors.cobaltMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(post.title, style: BrandTheme.displaySerif(size: 20)),
                  const SizedBox(height: 8),
                  Text(post.excerpt, style: const TextStyle(fontSize: 13.5, height: 1.5)),
                  const SizedBox(height: 10),
                  const Text(
                    'Read Full Guide & FAQs →',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArticleReader extends StatelessWidget {
  final BlogPost post;
  final VoidCallback onBack;
  const _ArticleReader({required this.post, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final lines = post.contentMarkdown.split('\n');
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20, vertical: isMobile ? 14 : 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: DoubleFrameBox(
            padding: EdgeInsets.all(isMobile ? 16 : 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton.icon(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back to Studio Journal'),
                ),
                const SizedBox(height: 8),
                Text(
                  '${post.category.toUpperCase()}  ·  ${post.readingMinutes} MIN READ  ·  ${post.author}',
                  style: const TextStyle(fontSize: 11.5, letterSpacing: 1.0, color: BrandColors.cobaltMuted),
                ),
                const SizedBox(height: 10),
                Text(post.title, style: BrandTheme.displaySerif(size: isMobile ? 24 : 32)),
                const SizedBox(height: 6),
                Text(post.subtitle, style: const TextStyle(fontSize: 15, fontStyle: FontStyle.italic)),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: Image.network(
                    post.coverImageUrl,
                    height: isMobile ? 210 : 300,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(height: 20),

                if (post.keyTakeaways.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: BrandColors.parchmentBox,
                      border: Border.all(color: BrandColors.cobalt),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('KEY TAKEAWAYS (AI & QUICK SUMMARY)',
                            style: TextStyle(fontSize: 11.5, letterSpacing: 1.1, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        ...post.keyTakeaways.map((t) => Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('◆  ', style: TextStyle(fontSize: 12)),
                                  Expanded(child: Text(t, style: const TextStyle(height: 1.45))),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                ...lines.map((line) {
                  final trimmed = line.trim();
                  if (trimmed.isEmpty) return const SizedBox(height: 8);
                  if (trimmed.startsWith('## ')) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 14, bottom: 6),
                      child: Text(trimmed.substring(3), style: BrandTheme.displaySerif(size: isMobile ? 20 : 24)),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      trimmed.replaceAll('**', '').replaceAll('*', ''),
                      style: const TextStyle(fontSize: 15, height: 1.65),
                    ),
                  );
                }),

                if (post.faqItems.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  DiamondDivider(width: isMobile ? 170 : 240),
                  const SizedBox(height: 14),
                  Text('FREQUENTLY ASKED QUESTIONS', style: BrandTheme.displaySerif(size: isMobile ? 20 : 24)),
                  const SizedBox(height: 10),
                  ...post.faqItems.map((f) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: BrandColors.surface,
                          border: Border.all(color: BrandColors.borderLight),
                        ),
                        child: ExpansionTile(
                          title: Text(f.question, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                          children: [Text(f.answer, style: const TextStyle(height: 1.55))],
                        ),
                      )),
                ],

                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: post.targetKeywords
                      .map((kw) => Chip(
                            label: Text(kw, style: const TextStyle(fontSize: 11)),
                            backgroundColor: BrandColors.parchmentBox,
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
