import { mutation } from "./_generated/server";

const SEED_PRODUCTS = [
  {
    slug: "the-royal-couple-heritage-pair",
    sku: "TP-ROY-001",
    title: "The Royal Couple — Heritage Pair",
    collection: "Royal Collection",
    category: "Tabletop & Easel Art",
    description:
      "Timeless symbols of royalty, handcrafted with tradition and a touch of art. Two 4-inch circular pieces featuring regal silhouettes adorned with intricate dot work and mirror accents.",
    priceInr: 850,
    compareAtInr: 1050,
    size: "4 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 8,
    imageUrl: "/assets/catalog/royal-couple-king.jpg",
    galleryUrls: ["/assets/catalog/royal-couple-king.jpg", "/assets/catalog/royal-couple-queen.jpg"],
    isListed: true,
    featured: true,
    tags: ["royal", "couple", "gift", "4-inch", "dot-art"],
    seoTitle: "The Royal Couple Handcrafted Lippan & Dot Art Pair | Transcendental Paintings",
    seoDescription:
      "Shop The Royal Couple 4-inch handcrafted Indian heritage art pair by Drashti. Crafted with Lippan, mirror mosaic, and delicate dot work.",
  },
  {
    slug: "royal-ceremonial-elephant",
    sku: "TP-ROY-002",
    title: "Royal Ceremonial Elephant",
    collection: "Royal Collection",
    category: "Tabletop & Easel Art",
    description:
      "A celebration of symmetry, colour and mindful craftsmanship. Handcrafted royal blue medallion featuring a ceremonial elephant framed in luminous dot art and mirror detailing.",
    priceInr: 490,
    compareAtInr: 620,
    size: "4 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 12,
    imageUrl: "/assets/catalog/royal-elephant.jpg",
    galleryUrls: ["/assets/catalog/royal-elephant.jpg"],
    isListed: true,
    featured: true,
    tags: ["elephant", "royal-blue", "dot-art", "vastu"],
    seoTitle: "Royal Ceremonial Elephant Dot & Lippan Art 4-Inch | Transcendental Paintings",
    seoDescription:
      "Handcrafted 4-inch Royal Elephant painting in deep cobalt blue with traditional Indian dot art and mirror detailing by Drashti.",
  },
  {
    slug: "mandala-mint-sage-mirror",
    sku: "TP-MAN-001",
    title: "Mint & Sage Mirror Mandala",
    collection: "Mandala Collection",
    category: "Wall & Easel Mandala",
    description:
      "Serene pastel mint and sage 8-inch mandala layered with hand-placed mirrors and concentric dot patterns, designed to bring calm symmetry to living spaces.",
    priceInr: 1250,
    compareAtInr: 1500,
    size: "8 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 6,
    imageUrl: "/assets/catalog/mandala-mint-sage.jpg",
    galleryUrls: ["/assets/catalog/mandala-mint-sage.jpg"],
    isListed: true,
    featured: false,
    tags: ["mandala", "mint", "8-inch", "mirror-work"],
  },
  {
    slug: "mandala-royal-cobalt-silver",
    sku: "TP-MAN-002",
    title: "Royal Cobalt & Silver Mirror Mandala",
    collection: "Mandala Collection",
    category: "Wall & Easel Mandala",
    description:
      "Signature Transcendental Paintings indigo-blue and ivory mandala inspired by classic Indian royal geometry and radiant hand-cut mirrors.",
    priceInr: 1350,
    compareAtInr: 1650,
    size: "8 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 5,
    imageUrl: "/assets/catalog/mandala-royal-cobalt.jpg",
    galleryUrls: ["/assets/catalog/mandala-royal-cobalt.jpg"],
    isListed: true,
    featured: true,
    tags: ["mandala", "cobalt", "signature", "8-inch"],
  },
  {
    slug: "mandala-pink-lotus-pond",
    sku: "TP-MAN-003",
    title: "Pink Lotus Pond Mandala",
    collection: "Mandala Collection",
    category: "Wall & Easel Mandala",
    description:
      "Blossom-inspired 8-inch artwork featuring hand-painted pink lotuses framed by an intricate mirror-studded earthy border.",
    priceInr: 1290,
    compareAtInr: 1550,
    size: "8 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 7,
    imageUrl: "/assets/catalog/mandala-pink-lotus.jpg",
    galleryUrls: ["/assets/catalog/mandala-pink-lotus.jpg"],
    isListed: true,
    featured: false,
    tags: ["lotus", "pink", "mandala", "8-inch"],
  },
  {
    slug: "mandala-cobalt-marigold-floral",
    sku: "TP-MAN-004",
    title: "Cobalt & Marigold Floral Mandala",
    collection: "Mandala Collection",
    category: "Wall & Easel Mandala",
    description:
      "Vibrant royal blue base illuminated with golden marigold petals, delicate white dot filigree, and faceted mirrors.",
    priceInr: 1250,
    compareAtInr: 1500,
    size: "8 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 9,
    imageUrl: "/assets/catalog/mandala-cobalt-marigold.jpg",
    galleryUrls: ["/assets/catalog/mandala-cobalt-marigold.jpg"],
    isListed: true,
    featured: false,
    tags: ["cobalt", "marigold", "mandala", "8-inch"],
  },
  {
    slug: "mirror-mosaic-sunburst-yellow",
    sku: "TP-MOS-001",
    title: "Sunburst Yellow Mirror Mosaic (8\")",
    collection: "Mirror Mosaic",
    category: "Mirror Mosaic Art",
    description:
      "Carefully arranged reflective mirror pieces set on a sunny yellow base that comes alive with every shift of daylight and warm evening glow.",
    priceInr: 990,
    compareAtInr: 1200,
    size: "8 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 10,
    imageUrl: "/assets/catalog/mosaic-sunburst-yellow.jpg",
    galleryUrls: ["/assets/catalog/mosaic-sunburst-yellow.jpg"],
    isListed: true,
    featured: false,
    tags: ["mirror-mosaic", "yellow", "8-inch"],
  },
  {
    slug: "mirror-mosaic-pearl-white",
    sku: "TP-MOS-002",
    title: "Pearl White Mirror Mosaic (8\")",
    collection: "Mirror Mosaic",
    category: "Mirror Mosaic Art",
    description:
      "Crisp ivory-white mosaic art balancing geometry and shimmer, crafted to brighten modern minimalist interiors.",
    priceInr: 990,
    compareAtInr: 1200,
    size: "8 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 10,
    imageUrl: "/assets/catalog/mosaic-pearl-white.jpg",
    galleryUrls: ["/assets/catalog/mosaic-pearl-white.jpg"],
    isListed: true,
    featured: true,
    tags: ["mirror-mosaic", "white", "8-inch"],
  },
  {
    slug: "mirror-mosaic-terracotta-peach",
    sku: "TP-MOS-003",
    title: "Terracotta Peach Mirror Mosaic (8\")",
    collection: "Mirror Mosaic",
    category: "Mirror Mosaic Art",
    description:
      "Warm earthy peach mirror mosaic inspired by traditional Rajasthani and Kutchi decorative geometry.",
    priceInr: 990,
    compareAtInr: 1200,
    size: "8 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 7,
    imageUrl: "/assets/catalog/mosaic-terracotta.jpg",
    galleryUrls: ["/assets/catalog/mosaic-terracotta.jpg"],
    isListed: true,
    featured: false,
    tags: ["mirror-mosaic", "terracotta", "8-inch"],
  },
  {
    slug: "mirror-mosaic-emerald-green",
    sku: "TP-MOS-004",
    title: "Emerald Green Mirror Mosaic (8\")",
    collection: "Mirror Mosaic",
    category: "Mirror Mosaic Art",
    description:
      "Deep emerald green radial mirror work creating jewel-toned reflections across hallways, shelves, and meditation corners.",
    priceInr: 990,
    compareAtInr: 1200,
    size: "8 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 8,
    imageUrl: "/assets/catalog/mosaic-emerald-green.jpg",
    galleryUrls: ["/assets/catalog/mosaic-emerald-green.jpg"],
    isListed: true,
    featured: false,
    tags: ["mirror-mosaic", "emerald", "8-inch"],
  },
  {
    slug: "mirror-mosaic-blush-pink",
    sku: "TP-MOS-005",
    title: "Blush Pink Mirror Mosaic (8\")",
    collection: "Mirror Mosaic",
    category: "Mirror Mosaic Art",
    description:
      "Playful rose-pink concentric mirror mosaic crafted for warm contemporary bedrooms and gifting.",
    priceInr: 990,
    compareAtInr: 1200,
    size: "8 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 9,
    imageUrl: "/assets/catalog/mosaic-blush-pink.jpg",
    galleryUrls: ["/assets/catalog/mosaic-blush-pink.jpg"],
    isListed: true,
    featured: false,
    tags: ["mirror-mosaic", "pink", "8-inch"],
  },
  {
    slug: "mirror-mosaic-violet-indigo",
    sku: "TP-MOS-006",
    title: "Violet Indigo Mirror Mosaic (8\")",
    collection: "Mirror Mosaic",
    category: "Mirror Mosaic Art",
    description:
      "Rich twilight violet mosaic that catches ambient light in sparkling silver facets.",
    priceInr: 990,
    compareAtInr: 1200,
    size: "8 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 6,
    imageUrl: "/assets/catalog/mosaic-violet-indigo.jpg",
    galleryUrls: ["/assets/catalog/mosaic-violet-indigo.jpg"],
    isListed: true,
    featured: false,
    tags: ["mirror-mosaic", "violet", "8-inch"],
  },
  {
    slug: "mirror-mosaic-saffron-amber",
    sku: "TP-MOS-007",
    title: "Saffron Amber Mirror Mosaic (8\")",
    collection: "Mirror Mosaic",
    category: "Mirror Mosaic Art",
    description:
      "Warm golden-amber mosaic mandala blending mirror geometry with radiant festive warmth.",
    priceInr: 990,
    compareAtInr: 1200,
    size: "8 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 8,
    imageUrl: "/assets/catalog/mosaic-saffron-amber.jpg",
    galleryUrls: ["/assets/catalog/mosaic-saffron-amber.jpg"],
    isListed: true,
    featured: false,
    tags: ["mirror-mosaic", "amber", "8-inch"],
  },
  {
    slug: "mirror-mosaic-mini-4in",
    sku: "TP-MOS-008",
    title: "Mirror Mosaic Mini Edition (4\")",
    collection: "Mirror Mosaic",
    category: "Mirror Mosaic Art",
    description:
      "Compact 4-inch handcrafted Mirror Mosaic disk priced at our signature studio entry tier — ideal for return gifts, desk styling, and gallery clusters.",
    priceInr: 130,
    compareAtInr: 180,
    size: "4 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 30,
    imageUrl: "/assets/catalog/mosaic-emerald-green.jpg",
    galleryUrls: [
      "/assets/catalog/mosaic-emerald-green.jpg",
      "/assets/catalog/mosaic-blush-pink.jpg",
      "/assets/catalog/mosaic-violet-indigo.jpg",
      "/assets/catalog/mosaic-saffron-amber.jpg",
    ],
    isListed: true,
    featured: true,
    tags: ["mirror-mosaic", "4-inch", "gifting", "budget"],
  },
  {
    slug: "jarokha-saffron-yellow",
    sku: "TP-JAR-001",
    title: "Saffron Yellow Illuminated Jarokha",
    collection: "Jarokha",
    category: "Illuminated Wall & Shelf Decor",
    description:
      "Contemporary take on the timeless Indian jarokha, handcrafted with intricate mirror work and golden mandala motif. Includes warm LED tea-light glow reflection.",
    priceInr: 1850,
    compareAtInr: 2200,
    size: "12 X 8 inches",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 4,
    imageUrl: "/assets/catalog/jarokha-saffron-yellow.jpg",
    galleryUrls: ["/assets/catalog/jarokha-saffron-yellow.jpg"],
    isListed: true,
    featured: true,
    tags: ["jarokha", "tea-light", "arch", "12x8"],
  },
  {
    slug: "jarokha-emerald-green",
    sku: "TP-JAR-002",
    title: "Emerald Green Illuminated Jarokha",
    collection: "Jarokha",
    category: "Illuminated Wall & Shelf Decor",
    description:
      "Handcrafted emerald-green wooden jarokha alcove framed with mirror mosaic arches and gold stencil medallion.",
    priceInr: 1850,
    compareAtInr: 2200,
    size: "12 X 8 inches",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 5,
    imageUrl: "/assets/catalog/jarokha-emerald-green.jpg",
    galleryUrls: ["/assets/catalog/jarokha-emerald-green.jpg"],
    isListed: true,
    featured: false,
    tags: ["jarokha", "emerald", "12x8"],
  },
  {
    slug: "jarokha-magenta-rose",
    sku: "TP-JAR-003",
    title: "Magenta Rose Illuminated Jarokha",
    collection: "Jarokha",
    category: "Illuminated Wall & Shelf Decor",
    description:
      "Festive magenta-rose jarokha whose mirror-lined arch multiplies the warm shimmer of an electric tea light.",
    priceInr: 1850,
    compareAtInr: 2200,
    size: "12 X 8 inches",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 5,
    imageUrl: "/assets/catalog/jarokha-magenta-rose.jpg",
    galleryUrls: ["/assets/catalog/jarokha-magenta-rose.jpg"],
    isListed: true,
    featured: false,
    tags: ["jarokha", "magenta", "festive", "12x8"],
  },
  {
    slug: "small-coaster-pink-lotus",
    sku: "TP-SMP-001",
    title: "Pink Lotus Lippan Coaster",
    collection: "Small Pieces",
    category: "Coasters & Mini Art",
    description:
      "Functional yet decorative 4-inch coaster showcasing a hand-sculpted pink lotus surrounded by indigo dot art and mirror rim.",
    priceInr: 280,
    compareAtInr: 350,
    size: "4 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 18,
    imageUrl: "/assets/catalog/coaster-pink-lotus.jpg",
    galleryUrls: ["/assets/catalog/coaster-pink-lotus.jpg"],
    isListed: true,
    featured: false,
    tags: ["coaster", "lotus", "small-pieces", "4-inch"],
  },
  {
    slug: "small-coaster-mint-elephant",
    sku: "TP-SMP-002",
    title: "Mint Elephant Lippan Coaster",
    collection: "Small Pieces",
    category: "Coasters & Mini Art",
    description:
      "Charming mint-green elephant motif in tactile Lippan clay relief encircled by shimmering mini mirrors.",
    priceInr: 280,
    compareAtInr: 350,
    size: "4 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 15,
    imageUrl: "/assets/catalog/coaster-mint-elephant.jpg",
    galleryUrls: ["/assets/catalog/coaster-mint-elephant.jpg"],
    isListed: true,
    featured: false,
    tags: ["coaster", "elephant", "mint", "4-inch"],
  },
  {
    slug: "small-coaster-obsidian-mirror",
    sku: "TP-SMP-003",
    title: "Obsidian & Silver Mirror Lippan Coaster",
    collection: "Small Pieces",
    category: "Coasters & Mini Art",
    description:
      "Dramatic charcoal-black Lippan medallion studded with teardrop mirrors and golden beadwork.",
    priceInr: 320,
    compareAtInr: 390,
    size: "4 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 14,
    imageUrl: "/assets/catalog/coaster-obsidian-mirror.jpg",
    galleryUrls: ["/assets/catalog/coaster-obsidian-mirror.jpg"],
    isListed: true,
    featured: false,
    tags: ["coaster", "obsidian", "mirror-work", "4-inch"],
  },
  {
    slug: "tlight-teal-mosaic",
    sku: "TP-TLG-001",
    title: "Teal Mosaic Mirror T-Light Holder",
    collection: "T-Light Holders",
    category: "Festive & Table Lighting",
    description:
      "Handcrafted 4-inch T-light holder combining teal mirror mosaic segments with warm candlelight reflection.",
    priceInr: 260,
    compareAtInr: 340,
    size: "4 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 20,
    imageUrl: "/assets/catalog/tlight-teal-mosaic.jpg",
    galleryUrls: ["/assets/catalog/tlight-teal-mosaic.jpg"],
    isListed: true,
    featured: false,
    tags: ["t-light", "diwali", "teal", "4-inch"],
  },
  {
    slug: "tlight-terracotta-lotus",
    sku: "TP-TLG-002",
    title: "Terracotta Lotus T-Light Holder",
    collection: "T-Light Holders",
    category: "Festive & Table Lighting",
    description:
      "Vibrant terracotta orange T-light pedestal with lotus petals lined in sparkling mirror shards.",
    priceInr: 260,
    compareAtInr: 340,
    size: "4 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 20,
    imageUrl: "/assets/catalog/tlight-terracotta-lotus.jpg",
    galleryUrls: ["/assets/catalog/tlight-terracotta-lotus.jpg"],
    isListed: true,
    featured: false,
    tags: ["t-light", "lotus", "terracotta"],
  },
  {
    slug: "tlight-mustard-geometric",
    sku: "TP-TLG-003",
    title: "Mustard & Crimson Geometric T-Light Holder",
    collection: "T-Light Holders",
    category: "Festive & Table Lighting",
    description:
      "Festive mustard and crimson folk-art geometric T-light holder with tiny mirror border.",
    priceInr: 260,
    compareAtInr: 340,
    size: "4 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 16,
    imageUrl: "/assets/catalog/tlight-mustard-geometric.jpg",
    galleryUrls: ["/assets/catalog/tlight-mustard-geometric.jpg"],
    isListed: true,
    featured: false,
    tags: ["t-light", "mustard", "festive"],
  },
  {
    slug: "tlight-midnight-gold",
    sku: "TP-TLG-004",
    title: "Midnight Navy & Gold Mirror T-Light Holder",
    collection: "T-Light Holders",
    category: "Festive & Table Lighting",
    description:
      "Deep navy circular holder accented with golden dot mandalas and diamond mirrors.",
    priceInr: 280,
    compareAtInr: 360,
    size: "4 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 18,
    imageUrl: "/assets/catalog/tlight-midnight-gold.jpg",
    galleryUrls: ["/assets/catalog/tlight-midnight-gold.jpg"],
    isListed: true,
    featured: true,
    tags: ["t-light", "navy", "gold"],
  },
  {
    slug: "tlight-ivory-crimson",
    sku: "TP-TLG-005",
    title: "Ivory & Crimson Chevron T-Light Holder",
    collection: "T-Light Holders",
    category: "Festive & Table Lighting",
    description:
      "Crisp ivory and deep red chevron mirror pattern crafted for dining tables and puja altars.",
    priceInr: 260,
    compareAtInr: 340,
    size: "4 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 18,
    imageUrl: "/assets/catalog/tlight-ivory-crimson.jpg",
    galleryUrls: ["/assets/catalog/tlight-ivory-crimson.jpg"],
    isListed: true,
    featured: false,
    tags: ["t-light", "ivory", "crimson"],
  },
  {
    slug: "wall-clock-peacock-14in",
    sku: "TP-CLK-001",
    title: "Peacock Duo Heritage Lippan Wall Clock (14\")",
    collection: "Wall Clock",
    category: "Functional Wall Art",
    description:
      "A 14-inch statement piece bringing together the timeless beauty of Lippan art with the everyday rhythm of time. Features twin royal peacocks, emerald plumage mirrors, and silent sweep movement.",
    priceInr: 2650,
    compareAtInr: 3200,
    size: "14 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 4,
    imageUrl: "/assets/catalog/clock-peacock-14in.jpg",
    galleryUrls: ["/assets/catalog/clock-peacock-14in.jpg"],
    isListed: true,
    featured: true,
    tags: ["wall-clock", "peacock", "14-inch", "lippan"],
    seoTitle: "Peacock Duo Lippan Art Wall Clock 14-Inch | Transcendental Paintings",
    seoDescription:
      "Handcrafted 14-inch Peacock Lippan Art wall clock with mirror mosaic detailing by Drashti. Functional Indian folk wall decor.",
  },
  {
    slug: "wall-clock-noir-mirror-8in",
    sku: "TP-CLK-002",
    title: "Noir & Silver Mirror Mosaic Wall Clock (8\")",
    collection: "Wall Clock",
    category: "Functional Wall Art",
    description:
      "Sleek 8-inch black and silver Mirror Mosaic clock with radiating teardrop mirrors and golden numerals.",
    priceInr: 1450,
    compareAtInr: 1750,
    size: "8 inches (diameter)",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 6,
    imageUrl: "/assets/catalog/clock-noir-mirror-8in.jpg",
    galleryUrls: ["/assets/catalog/clock-noir-mirror-8in.jpg"],
    isListed: true,
    featured: true,
    tags: ["wall-clock", "mirror-mosaic", "8-inch", "black"],
  },
  {
    slug: "wall-hanging-two-tier-collection",
    sku: "TP-WHG-001",
    title: "Two-Tiered Handcrafted Wall Hanging (12\")",
    collection: "Wall Hanging",
    category: "Layered Wall Decor",
    description:
      "Handcrafted two-layered 12-inch wall hanging blending traditional motifs (Lotus, Peacock, Elephant, Tree of Life, Sunburst) with jute cord and natural tassel.",
    priceInr: 950,
    compareAtInr: 1150,
    size: "12 inches",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 10,
    imageUrl: "/assets/catalog/wall-hanging-collection.jpg",
    galleryUrls: ["/assets/catalog/wall-hanging-collection.jpg"],
    isListed: true,
    featured: true,
    tags: ["wall-hanging", "tassel", "12-inch", "two-tier"],
  },
  {
    slug: "wall-hanging-shubh-labh-ganesha",
    sku: "TP-WHG-002",
    title: "Shubh Labh Festive Ganesha Pair Wall Hanging",
    collection: "Wall Hanging",
    category: "Layered Wall Decor",
    description:
      "Auspicious crimson and gold two-tiered Shubh & Labh door hangings adorned with Ganesha medallions, mirror borders, and silk tassels.",
    priceInr: 1150,
    compareAtInr: 1400,
    size: "12 inches",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 9,
    imageUrl: "/assets/catalog/wall-hanging-shubh-labh.jpg",
    galleryUrls: ["/assets/catalog/wall-hanging-shubh-labh.jpg"],
    isListed: true,
    featured: true,
    tags: ["shubh-labh", "ganesha", "diwali", "wall-hanging", "12-inch"],
  },
  {
    slug: "religious-ganesha-mirror-mandala",
    sku: "TP-REL-001",
    title: "Lord Ganesha Emerald & Mirror Mandala (10\")",
    collection: "Religious Pieces",
    category: "Spiritual Wall Decor",
    description:
      "Beautifully handcrafted spiritual decor inspired by Lord Ganesha on deep emerald green, surrounded by lotus petals, mirror work, and golden dot borders.",
    priceInr: 1650,
    compareAtInr: 1990,
    size: "10 inches",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 5,
    imageUrl: "/assets/catalog/religious-ganesha.jpg",
    galleryUrls: ["/assets/catalog/religious-ganesha.jpg"],
    isListed: true,
    featured: true,
    tags: ["ganesha", "spiritual", "10-inch", "puja-room"],
  },
  {
    slug: "religious-jagannath-mirror-mandala",
    sku: "TP-REL-002",
    title: "Lord Jagannath Vibrant Mirror Mandala (10\")",
    collection: "Religious Pieces",
    category: "Spiritual Wall Decor",
    description:
      "Divine 10-inch spiritual wall piece depicting Lord Jagannath framed by flame-petal mirrors and golden rim detailing.",
    priceInr: 1650,
    compareAtInr: 1990,
    size: "10 inches",
    medium: "Lippan art, mirror mosaic, dot art",
    stock: 5,
    imageUrl: "/assets/catalog/religious-jagannath.jpg",
    galleryUrls: ["/assets/catalog/religious-jagannath.jpg"],
    isListed: true,
    featured: false,
    tags: ["jagannath", "spiritual", "10-inch", "temple-art"],
  },
];

const SEED_BLOGS = [
  {
    slug: "what-is-lippan-art-kutch-mud-mirror-craft-guide",
    title: "What Is Lippan Art? Origins, Techniques & How to Style Mud-Mirror Art at Home",
    subtitle: "From the desert bhungas of Kutch to contemporary Indian living rooms",
    excerpt:
      "Discover the living heritage of Lippan Kaam—traditional Kutchi mud and mirror work—and learn how contemporary handcrafted Lippan paintings by Drashti bring texture, light, and Vastu harmony to modern interiors.",
    contentMarkdown: `## What Is Lippan Art (Lippan Kaam)?

**Lippan Art**—traditionally known as *Lippan Kaam*—is a centuries-old mural craft originating from the **Kutch region of Gujarat, India**. Artisans originally sculpted raised geometric and nature-inspired reliefs using local clay mixed with natural binders, then embedded hand-cut mirrors (*abhla*) that bounce light across cool earthen walls.

At **Transcendental Paintings**, artist **Drashti** reimagines this tactile folk tradition onto archival circular MDF panels, Jarokha alcoves, coasters, and functional wall clocks—combining **Lippan clay relief, mirror mosaic, and fine dot art**.

## Key Elements of Authentic Handcrafted Lippan Art

1. **Raised Relief Linework**: Hand-piped clay coils forming symmetrical petals, peacocks, elephants, and mandala geometry.
2. **Reflective Mirror Mosaic**: Diamond, circular, and teardrop mirrors placed to catch natural morning sun and evening tea-light shimmer.
3. **Precision Dot Art**: Layered acrylic dot detailing that adds visual rhythm and colour depth.

## How to Style Lippan Art in Modern Homes

- **Entryway Statement**: Pair an 8-inch *Royal Cobalt & Silver Mirror Mandala* or a 12-inch *Shubh Labh Wall Hanging* near the main entrance.
- **Warm Alcove Lighting**: Place a 12x8-inch *Illuminated Jarokha* on a console table with a flameless LED tea light to multiply reflections.
- **Gallery Cluster**: Combine 4-inch *Royal Collection* and *Mirror Mosaic* medallions at staggered heights.`,
    author: "Drashti · Transcendental Paintings",
    category: "Art Heritage & Craft",
    tags: ["lippan art", "kutch craft", "mud mirror art", "indian wall decor"],
    coverImageUrl: "/assets/catalog/mandala-royal-cobalt.jpg",
    seoTitle: "What Is Lippan Art? Complete Guide to Kutch Mud-Mirror Craft & Home Styling",
    seoDescription:
      "Learn what Lippan Art (Lippan Kaam) is, its Kutch Gujarat origins, materials used, and how to style handcrafted Lippan paintings, wall clocks, and Jarokhas in modern homes.",
    targetKeywords: [
      "what is lippan art",
      "lippan kaam wall decor",
      "handcrafted mirror mosaic india",
      "lippan art paintings online",
    ],
    keyTakeaways: [
      "Lippan Art (Lippan Kaam) originates from Kutch, Gujarat and pairs sculpted relief work with embedded mirrors.",
      "Modern archival Lippan pieces use moisture-sealed MDF bases, durable relief paste, acrylic pigments, and glass mirrors.",
      "Mirror placement makes Lippan artworks dynamic—shifting character from morning daylight to warm evening LED tea lights.",
    ],
    faqItems: [
      {
        question: "What is Lippan art made of today?",
        answer:
          "Contemporary studio Lippan art uses seasoned MDF or wood boards, sculpted clay-resin relief paste, weather-resistant acrylic paints, real glass mirrors, and a protective matte or satin sealant.",
      },
      {
        question: "How do you clean and care for Lippan mirror art?",
        answer:
          "Dust gently using a soft dry microfiber brush or makeup brush. Avoid soaking in water or spraying harsh glass cleaners directly onto painted clay relief.",
      },
      {
        question: "Does Transcendental Paintings take custom size or colour orders?",
        answer:
          "Yes—Drashti crafts custom colour palettes, housewarming sets, and corporate/wedding return-gift batches on request via our Customer Success desk or +91 9930643066.",
      },
    ],
    readingMinutes: 5,
    published: true,
  },
  {
    slug: "mirror-mosaic-art-lighting-interior-styling-guide",
    title: "Mirror Mosaic Art for Modern Interiors: Light, Geometry & Wall Placement Guide",
    subtitle: "How reflective geometric art transforms compact apartments and bright corridors",
    excerpt:
      "Mirror mosaic wall art brings kinetic light to flat walls without visual clutter. Explore colour psychology, optimal lighting angles, and size pairing for 4-inch and 8-inch mosaic pieces.",
    contentMarkdown: `## Why Mirror Mosaic Art Works in Every Room

Unlike flat canvas prints, **Mirror Mosaic Art** interacts continuously with its environment. As sunlight moves across the room—or as an evening lamp turns on—dozens of angled mirror facets scatter gentle highlights across adjacent walls.

## Choosing the Right Diameter & Colour Palette

- **4-Inch Mini Editions (₹130)**: Ideal for bookshelves, study desks, return-gift hampers, and multi-piece geometric clusters.
- **8-Inch Statement Discs**: Best suited for dining nooks, hallway pillars, and wooden easel displays.
- **Colour Pairing**: Choose *Pearl White* or *Sunburst Yellow* for Scandinavian/boho spaces, *Emerald Green* and *Saffron Amber* for warm wood furniture, and *Violet Indigo* for moody accent walls.

## Placement Tips for Maximum Shimmer

1. Mount opposite—never directly facing—a window so oblique rays catch the mirror bevels.
2. Pair with warm 2700K–3000K accent spotlights or tea-light holders underneath.`,
    author: "Drashti · Transcendental Paintings",
    category: "Interior Styling",
    tags: ["mirror mosaic", "interior design", "wall art", "home styling"],
    coverImageUrl: "/assets/catalog/mosaic-pearl-white.jpg",
    seoTitle: "Mirror Mosaic Wall Art Styling Guide | Light, Sizing & Placement",
    seoDescription:
      "How to choose and place handcrafted Mirror Mosaic wall art in modern apartments. Compare 4-inch and 8-inch sizes, colour palettes, and lighting tips.",
    targetKeywords: [
      "mirror mosaic wall art",
      "handcrafted mosaic decor india",
      "small mirror wall art 8 inch",
    ],
    keyTakeaways: [
      "Oblique natural or 2700K warm lighting unlocks the shimmer of hand-cut mirror mosaic facets.",
      "4-inch mosaic medallions excel in clusters and gifting, while 8-inch discs anchor shelves and corridors.",
      "Neutral Pearl White and Terracotta palettes blend effortlessly with both minimalist and traditional interiors.",
    ],
    faqItems: [
      {
        question: "Are Mirror Mosaic pieces heavy to hang on apartment walls?",
        answer:
          "No. Both 4-inch and 8-inch discs are lightweight and can be displayed on a wooden tabletop easel or hung using a single small picture hook or heavy-duty adhesive strip.",
      },
      {
        question: "What is the difference between Lippan art and Mirror Mosaic art?",
        answer:
          "Lippan art emphasizes raised sculpted clay patterns accented with mirrors, whereas Mirror Mosaic focuses on dense geometric arrangements of reflective mirror tiles across the surface.",
      },
    ],
    readingMinutes: 4,
    published: true,
  },
  {
    slug: "indian-jarokha-decor-warm-tea-light-styling",
    title: "The Timeless Indian Jarokha: Reimagining Royal Architectural Windows for Modern Homes",
    subtitle: "How handcrafted 12x8 mirror Jarokhas bring Rajasthani heritage and warm glow indoors",
    excerpt:
      "Inspired by ornate palace overhanging balconies, our 12x8 handcrafted Jarokhas pair intricate mirror borders with golden mandala motifs and electric tea lights.",
    contentMarkdown: `## What Is a Jarokha?

Historically, a **Jharokha** (Jarokha) is an overhanging enclosed balcony prominent in Rajasthani, Gujarati, and Mughal architecture. It framed courtyard views while filtering harsh desert sunlight into soft ambient patterns.

## Bringing the Jarokha Into Contemporary Spaces

Our **12 × 8 inch Handcrafted Jarokha** translates that architectural silhouette into an intimate wall or console alcove:

- **Mirror-Lined Cusped Arch**: Reflects the flicker of an electric LED tea light upward and outward.
- **Gold Mandala Backplate**: Anchors the visual centre with sacred symmetry.
- **Jewel-Toned Finishes**: Available in *Saffron Yellow*, *Emerald Green*, and *Magenta Rose*.

## Where to Place Your Illuminated Jarokha

Place it in a foyer console, beside your reading armchair, or as a serene focal point in a puja/meditation corner.`,
    author: "Drashti · Transcendental Paintings",
    category: "Architectural Decor",
    tags: ["jarokha", "jharokha", "tea light", "festive decor", "rajasthani art"],
    coverImageUrl: "/assets/catalog/jarokha-saffron-yellow.jpg",
    seoTitle: "Indian Jarokha Wall Decor Guide | Illuminated Mirror Jharokha Styling",
    seoDescription:
      "Explore the heritage of Indian Jarokha decor and how 12x8 handcrafted mirror Jharokhas with LED tea lights elevate foyers, living rooms, and festive spaces.",
    targetKeywords: [
      "handcrafted jarokha decor",
      "wooden jharokha with mirror work",
      "tea light jarokha wall shelf",
    ],
    keyTakeaways: [
      "A Jarokha brings classic Rajasthani cusped-arch geometry into compact shelf or wall decor.",
      "Always pair handcrafted mirror Jarokhas with flameless LED tea lights for safe, soot-free brilliance.",
      "Saffron, Emerald, and Magenta finishes suit Diwali, housewarmings, and year-round ambient lighting.",
    ],
    faqItems: [
      {
        question: "Can I use a real wax candle inside the wooden Jarokha?",
        answer:
          "We strongly recommend using a flameless electric/LED tea light so the wooden frame, acrylic finish, and mirror adhesive stay pristine without soot or heat damage.",
      },
      {
        question: "What are the exact dimensions of the Transcendental Paintings Jarokha?",
        answer: "Each handcrafted Jarokha measures 12 inches tall by 8 inches wide.",
      },
    ],
    readingMinutes: 4,
    published: true,
  },
  {
    slug: "vastu-spiritual-wall-art-ganesha-jagannath-shubh-labh",
    title: "Vastu & Spiritual Wall Art Guide: Placement for Ganesha, Jagannath & Shubh Labh Hangings",
    subtitle: "Mindful placement for auspicious handcrafted Indian sacred art",
    excerpt:
      "Where should you hang a Ganesha mirror mandala or Shubh Labh doorway hanging? Read our practical guide combining Vastu principles, colour symbolism, and handcrafted care.",
    contentMarkdown: `## Sacred Geometry Meets Handcrafted Art

In Indian homes, doorways and prayer corners set the emotional tone for everyone entering. Handcrafted pieces featuring **Lord Ganesha**, **Lord Jagannath**, **Peacocks**, **Elephants**, and **Shubh Labh** carry deep cultural resonance alongside artisanal beauty.

## Practical Placement Guidelines

1. **Main Entrance (North / East / Northeast facing)**: Hang the *Shubh Labh Festive Ganesha Pair* on either side of the doorway to welcome auspicious energy (*Shubh* = goodness, *Labh* = prosperity).
2. **Puja & Meditation Space**: Mount the 10-inch *Lord Ganesha Emerald Mandala* or *Lord Jagannath Vibrant Mandala* at eye level on a clean, uncluttered wall.
3. **Living Room Focal Wall**: A *14-inch Peacock Lippan Wall Clock* or *Royal Elephant* brings grace, movement, and vibrant colour balance.

## Thoughtful Gifting Occasions

Spiritual mirror mandalas and Shubh Labh wall hangings are cherished for **Griha Pravesh (housewarming)**, Diwali gifting, weddings, and milestone anniversaries.`,
    author: "Drashti · Transcendental Paintings",
    category: "Vastu & Gifting",
    tags: ["vastu", "ganesha", "jagannath", "shubh labh", "griha pravesh gifts"],
    coverImageUrl: "/assets/catalog/religious-ganesha.jpg",
    seoTitle: "Vastu Spiritual Wall Art Guide | Ganesha, Jagannath & Shubh Labh Placement",
    seoDescription:
      "Practical Vastu and styling guide for handcrafted Ganesha mandalas, Lord Jagannath art, and Shubh Labh wall hangings in Indian homes and Griha Pravesh gifts.",
    targetKeywords: [
      "vastu wall art india",
      "handcrafted ganesha wall hanging",
      "shubh labh lippan art",
      "griha pravesh handmade gifts",
    ],
    keyTakeaways: [
      "Hang Shubh Labh wall hangings symmetrically flanking the main doorway.",
      "10-inch Ganesha and Jagannath mirror mandalas fit cleanly into home mandirs and meditation nooks.",
      "Handcrafted spiritual decor makes meaningful, heirloom-grade housewarming and Diwali gifts.",
    ],
    faqItems: [
      {
        question: "What makes handcrafted spiritual art better than mass-printed posters for gifting?",
        answer:
          "Each Lippan and mirror mosaic piece carries hours of individual handwork, tactile relief, and reflective light—making it a lasting heirloom rather than a disposable print.",
      },
      {
        question: "How big are the Religious Pieces in the catalog?",
        answer:
          "Our Lord Ganesha and Lord Jagannath mandalas are 10 inches in diameter; Shubh Labh two-tiered wall hangings are 12 inches tall.",
      },
    ],
    readingMinutes: 4,
    published: true,
  },
  {
    slug: "handcrafted-indian-gifting-guide-diwali-weddings-housewarming",
    title: "Handcrafted Indian Gifting Guide: Coasters, T-Light Holders & Wall Hangings by Budget",
    subtitle: "Thoughtful handmade art gifts starting at ₹130 for return gifts, Diwali & weddings",
    excerpt:
      "Looking for authentic handmade Indian return gifts or luxury housewarming art? Compare our 4-inch Mirror Mosaic minis, Lippan coasters, T-light holders, and Peacock Wall Clocks.",
    contentMarkdown: `## Gifting That Supports Artisanal Craft

Whether you are curating 50 festive hampers or selecting one unforgettable housewarming centrepiece, handcrafted Lippan and Mirror Mosaic art bridges tradition and everyday utility.

## Curated Gift Tiers from Transcendental Paintings

- **Under ₹350 (Return Gifts & Festive Hampers)**: *Mirror Mosaic Mini Edition (4", ₹130)*, *T-Light Holders (₹260–₹280)*, and *Small Lippan Coasters (₹280–₹320)*.
- **₹490 – ₹1,150 (Birthdays & Festive Door Decor)**: *Royal Elephant (₹490)*, *The Royal Couple Pair (₹850)*, and *Two-Tiered Wall Hangings (₹950–₹1,150)*.
- **₹1,250 – ₹2,650 (Housewarmings & Milestone Weddings)**: *8-inch Mandalas (₹1,250+)*, *Illuminated Jarokhas (₹1,850)*, and the *14-inch Peacock Lippan Wall Clock (₹2,650)*.

## Bulk & Custom Colour Orders

Planning wedding favours or corporate Diwali gifting? Submit a **Bulk Gifting** request in our Customer Support portal for custom colour coordination and studio pricing.`,
    author: "Drashti · Transcendental Paintings",
    category: "Gifting Guide",
    tags: ["handmade gifts india", "diwali return gifts", "lippan coasters", "t-light holders"],
    coverImageUrl: "/assets/catalog/tlight-midnight-gold.jpg",
    seoTitle: "Handmade Indian Art Gifting Guide | Lippan Coasters, T-Lights & Clocks",
    seoDescription:
      "Curated guide to handcrafted Indian art gifts starting at ₹130—Mirror Mosaic minis, Lippan coasters, T-light holders, Jarokhas, and wall clocks by Drashti.",
    targetKeywords: [
      "handmade return gifts india",
      "lippan art coasters price",
      "handcrafted t-light holder diwali",
    ],
    keyTakeaways: [
      "Studio gifting spans ₹130 Mirror Mosaic minis up to ₹2,650 statement Peacock Wall Clocks.",
      "Functional pieces like coasters, T-light holders, and clocks ensure your gift is used daily.",
      "Bulk custom orders can be requested directly through our Customer Success desk.",
    ],
    faqItems: [
      {
        question: "Do you offer bulk discounts for wedding favours or corporate Diwali hampers?",
        answer:
          "Yes! Orders of 15+ units qualify for studio bulk pricing and coordinated colour palettes. Raise a Bulk Gifting ticket on the Support page or call +91 9930643066.",
      },
    ],
    readingMinutes: 4,
    published: true,
  },
  {
    slug: "how-to-care-for-handcrafted-lippan-mirror-dot-art",
    title: "Care & Longevity Guide for Handcrafted Lippan, Mirror Mosaic & Dot Art",
    subtitle: "Simple rituals to keep mirrors sparkling and clay relief pristine for years",
    excerpt:
      "Keep your handcrafted Transcendental Paintings artworks radiant for decades with these moisture, sunlight, and gentle dusting best practices.",
    contentMarkdown: `## Built to Last, Easy to Maintain

Every piece from **Transcendental Paintings** is sealed to protect the pigments and clay relief against everyday indoor humidity. A few simple habits preserve that studio-fresh finish:

1. **Gentle Dry Dusting**: Use a soft bristled brush or dry lint-free cloth to lift dust from around mirrors and raised Lippan borders.
2. **Avoid Direct Rain or Steam**: Display indoors away from open monsoon windows, shower steam, or direct stove splatter.
3. **Spot-Clean Mirrors Carefully**: If a mirror facet smudges, dab lightly with a slightly damp cotton swab—avoid pooling liquid on the painted base.
4. **Safe Wall Mounting**: Use proper wall hooks rated for the piece diameter (especially for our 14-inch Peacock Wall Clock).`,
    author: "Drashti · Transcendental Paintings",
    category: "Care & Maintenance",
    tags: ["art care", "lippan maintenance", "dot art preservation"],
    coverImageUrl: "/assets/catalog/clock-peacock-14in.jpg",
    seoTitle: "How to Care for Lippan Art, Mirror Mosaic & Dot Art Paintings",
    seoDescription:
      "Step-by-step care guide for handcrafted Lippan clay relief, mirror mosaic art, and dot paintings so mirrors stay bright and colours never fade.",
    targetKeywords: [
      "how to clean lippan art",
      "lippan art care guide",
      "preserve mirror mosaic wall art",
    ],
    keyTakeaways: [
      "Always dust with a soft dry brush rather than wet cloths or chemical sprays.",
      "Keep indoor pieces away from direct monsoon moisture or heavy kitchen steam.",
      "Use cotton swabs lightly to polish individual mirrors without wetting surrounding paint.",
    ],
    faqItems: [
      {
        question: "What if a mirror loosens during shipping?",
        answer:
          "We pack every piece in multi-layer protective cushioning. In the rare case of transit damage, open a Damage Replacement ticket in our Customer Success portal within 48 hours of delivery for a complimentary replacement.",
      },
    ],
    readingMinutes: 3,
    published: true,
  },
];

export const seedAll = mutation({
  args: {},
  handler: async (ctx) => {
    const now = Date.now();
    let productsInserted = 0;
    for (const p of SEED_PRODUCTS) {
      const existing = await ctx.db
        .query("products")
        .withIndex("by_slug", (q) => q.eq("slug", p.slug))
        .unique();
      if (!existing) {
        await ctx.db.insert("products", {
          ...p,
          createdAt: now,
          updatedAt: now,
        });
        productsInserted++;
      }
    }

    let blogsInserted = 0;
    for (const b of SEED_BLOGS) {
      const existing = await ctx.db
        .query("blogPosts")
        .withIndex("by_slug", (q) => q.eq("slug", b.slug))
        .unique();
      if (!existing) {
        await ctx.db.insert("blogPosts", {
          ...b,
          publishedAt: now,
          updatedAt: now,
        });
        blogsInserted++;
      }
    }

    const existingCustomers = await ctx.db.query("customers").collect();
    let customersInserted = 0;
    if (existingCustomers.length === 0) {
      const cust1 = await ctx.db.insert("customers", {
        name: "Ananya Mehta",
        email: "ananya.mehta@example.com",
        phone: "9820112233",
        city: "Mumbai",
        state: "Maharashtra",
        address: "402 Sea Breeze Apartments, Bandra West",
        segment: "vip",
        lifetimeValueInr: 5650,
        ordersCount: 3,
        healthScore: 96,
        successOwner: "Drashti Studio Concierge",
        notes: "Loves Royal Cobalt mandalas & festive Jarokha sets. Interested in Diwali bulk hampers.",
        journeyStage: "advocate",
        acquisitionChannel: "Instagram (@transcendental_paintings)",
        journeyEvents: [
          {
            stage: "discovered",
            eventType: "channel_entry",
            title: "Discovered via Instagram Reel",
            details: "Saved Royal Cobalt Mandala post",
            timestamp: now - 86400000 * 30,
          },
          {
            stage: "purchased",
            eventType: "order_paid",
            title: "Placed Order TP-ORD-202601",
            details: "₹3,200 · Royal Cobalt Mandala + Saffron Jarokha",
            timestamp: now - 86400000 * 4,
          },
          {
            stage: "repeat_collector",
            eventType: "dispatch_update",
            title: "Dispatched via BlueDart (AWB BD88492011IN)",
            details: "Handed over from Mumbai studio",
            timestamp: now - 86400000 * 2,
          },
          {
            stage: "advocate",
            eventType: "special_order_created",
            title: "Requested 25 Sangeet Return Gifts (TP-BLK-1001)",
            details: "Custom cobalt & gold Mirror Mosaic 4-inch batch",
            timestamp: now - 86400000 * 1,
          },
        ],
        lastContactedAt: now - 86400000 * 2,
        createdAt: now - 86400000 * 30,
        updatedAt: now - 86400000 * 2,
      });

      await ctx.db.insert("customers", {
        name: "Rohan Deshmukh",
        email: "rohan.deshmukh@example.com",
        phone: "9819445566",
        city: "Pune",
        state: "Maharashtra",
        address: "18 Koregaon Park Lane 4",
        segment: "repeat",
        lifetimeValueInr: 3140,
        ordersCount: 2,
        healthScore: 88,
        successOwner: "Drashti Studio Concierge",
        notes: "Ordered Peacock Wall Clock + Royal Elephant for housewarming.",
        journeyStage: "repeat_collector",
        acquisitionChannel: "Google Search (Lippan Art Clock)",
        journeyEvents: [
          {
            stage: "discovered",
            eventType: "blog_read",
            title: "Read 'What Is Lippan Art?' Journal",
            details: "Landed via organic search",
            timestamp: now - 86400000 * 15,
          },
          {
            stage: "repeat_collector",
            eventType: "order_paid",
            title: "Purchased Peacock 14\" Wall Clock & Royal Elephant",
            details: "Delivered via Delhivery",
            timestamp: now - 86400000 * 5,
          },
        ],
        lastContactedAt: now - 86400000 * 5,
        createdAt: now - 86400000 * 15,
        updatedAt: now - 86400000 * 5,
      });

      const cust3 = await ctx.db.insert("customers", {
        name: "Kavita Iyer",
        email: "kavita.iyer@example.com",
        phone: "9845098765",
        city: "Bengaluru",
        state: "Karnataka",
        address: "72 Indiranagar 12th Main",
        segment: "new",
        lifetimeValueInr: 1650,
        ordersCount: 1,
        healthScore: 82,
        successOwner: "Drashti Studio Concierge",
        notes: "Purchased Ganesha Mandala; requested care tips & custom 18-inch puja centerpiece quote.",
        journeyStage: "purchased",
        acquisitionChannel: "AI Search (Perplexity / AEO)",
        journeyEvents: [
          {
            stage: "discovered",
            eventType: "blog_read",
            title: "Visited Vastu & Spiritual Art Guide",
            details: "Discovered via AI assistant citation",
            timestamp: now - 86400000 * 4,
          },
          {
            stage: "purchased",
            eventType: "order_paid",
            title: "Ordered Lord Ganesha Emerald Mandala (10\")",
            details: "₹1,650 · Delivered safely",
            timestamp: now - 86400000 * 2,
          },
        ],
        lastContactedAt: now - 86400000 * 1,
        createdAt: now - 86400000 * 4,
        updatedAt: now - 86400000 * 1,
      });

      customersInserted = 3;

      await ctx.db.insert("specialOrders", {
        referenceNumber: "TP-BLK-1001",
        orderType: "bulk_order",
        customerId: cust1,
        customerName: "Ananya Mehta",
        customerEmail: "ananya.mehta@example.com",
        customerPhone: "9820112233",
        title: "25 Custom Cobalt & Gold 4\" Mirror Mosaic Sangeet Return Gifts",
        quantity: 25,
        customSpecs: "4-inch diameter Mirror Mosaic in Royal Cobalt + Antique Gold rim, ivory keepsake boxes with Drashti care card.",
        quotedAmountInr: 4250,
        advancePaidInr: 2000,
        targetDate: "2026-12-28",
        stage: "crafting",
        fulfillmentStatus: "in_production",
        dispatchStatus: "pending_dispatch",
        courierProvider: "BlueDart",
        trackingNumber: "",
        trackingUrl: "",
        estimatedDelivery: "2026-12-27",
        notes: "Batch 1 of 25 mirrors cured; gift ribbons approved by Ananya on WhatsApp.",
        createdAt: now - 86400000 * 2,
        updatedAt: now - 86400000 * 1,
      });

      await ctx.db.insert("specialOrders", {
        referenceNumber: "TP-COM-1002",
        orderType: "special_commission",
        customerId: cust3,
        customerName: "Kavita Iyer",
        customerEmail: "kavita.iyer@example.com",
        customerPhone: "9845098765",
        title: "20-inch Bespoke Peacock & Lotus Puja Room Lippan Centerpiece",
        quantity: 1,
        customSpecs: "20-inch circular teak-finish MDF, emerald & gold Lippan clay relief with teardrop silver mirrors and heavy brass hook.",
        quotedAmountInr: 5800,
        advancePaidInr: 5800,
        targetDate: "2026-12-22",
        stage: "dispatched",
        fulfillmentStatus: "dispatched",
        dispatchStatus: "in_transit",
        courierProvider: "Delhivery",
        trackingNumber: "DLV77401928IN",
        trackingUrl: "https://www.delhivery.com/track/package/DLV77401928IN",
        estimatedDelivery: "2026-12-18",
        notes: "Double foam-crated wooden box dispatch from Mumbai hub.",
        createdAt: now - 86400000 * 6,
        updatedAt: now - 86400000 * 1,
      });

      await ctx.db.insert("supportTickets", {
        ticketNumber: "TP-CS-100421",
        customerId: cust1,
        customerName: "Ananya Mehta",
        customerEmail: "ananya.mehta@example.com",
        customerPhone: "9820112233",
        orderNumber: "TP-ORD-202601",
        subject: "Custom royal blue & gold palette for 25 wedding return gifts",
        category: "bulk_gifting",
        priority: "high",
        status: "in_progress",
        assignedTo: "Drashti Studio Concierge",
        messages: [
          {
            sender: "Ananya Mehta",
            role: "customer",
            body: "Hi Drashti! Could we customize 25 Mirror Mosaic 4-inch pieces in royal cobalt and gold with gift boxes for our sangeet?",
            timestamp: now - 86400000 * 2,
          },
          {
            sender: "Drashti Studio Concierge",
            role: "success_team",
            body: "Namaste Ananya! Yes, we can craft 25 custom cobalt & gold 4-inch Mirror Mosaic pieces within 10 days with ivory keepsake boxes.",
            timestamp: now - 86400000 * 1,
          },
        ],
        createdAt: now - 86400000 * 2,
        updatedAt: now - 86400000 * 1,
      });
    }

    return {
      productsInserted,
      blogsInserted,
      customersInserted,
    };
  },
});
