// ============================================================
// My Madec — Figma Plugin Script
// Generates ALL 22 missing pages in one run
// Run in Figma: Plugins → Development → New Plugin → paste → Run
// ============================================================

(async () => {
  const PAGE = figma.currentPage;
  const W = 414; // Mobile width
  const H = 892; // Standard height

  // Load fonts
  await figma.loadFontAsync({ family: "Inter", style: "Regular" });
  await figma.loadFontAsync({ family: "Inter", style: "Medium" });
  await figma.loadFontAsync({ family: "Inter", style: "Semi Bold" });
  await figma.loadFontAsync({ family: "Inter", style: "Bold" });
  await figma.loadFontAsync({ family: "Inter", style: "Extra Bold" });

  // Colors
  const C = {
    primary:    { r: 0, g: 0.341, b: 0.561 },       // #00578F
    primaryL:   { r: 0.251, g: 0.745, b: 0.933 },    // #40BEEE
    secondary:  { r: 0.894, g: 0.937, b: 0.965 },    // #E4EFF6
    bg:         { r: 0.973, g: 0.973, b: 0.973 },     // #F8F8F8
    surface:    { r: 1, g: 1, b: 1 },                 // #FFFFFF
    error:      { r: 0.922, g: 0, b: 0.106 },         // #EB001B
    success:    { r: 0.263, g: 0.627, b: 0.278 },     // #43A047
    warning:    { r: 0.984, g: 0.549, b: 0 },         // #FB8C00
    textPri:    { r: 0.094, g: 0.090, b: 0.145 },     // #181725
    textSec:    { r: 0.486, g: 0.486, b: 0.486 },     // #7C7C7C
    textMuted:  { r: 0.592, g: 0.592, b: 0.592 },     // #979797
    border:     { r: 0.937, g: 0.945, b: 0.961 },     // #EFF1F5
    hint:       { r: 0.392, g: 0.455, b: 0.545 },     // #64748B
    inputBdr:   { r: 0.886, g: 0.910, b: 0.878 },     // #E2E8F0
    dark:       { r: 0.145, g: 0.145, b: 0.145 },     // #252525
    title:      { r: 0.122, g: 0.122, b: 0.122 },     // #1F2024
    white:      { r: 1, g: 1, b: 1 },
    black:      { r: 0, g: 0, b: 0 },
    unreadBg:   { r: 0.910, g: 0.957, b: 0.988 },     // #E8F4FC
    successBg:  { r: 0.773, g: 0.922, b: 0.792 },     // #C5EBCA
    successBdr: { r: 0.020, g: 0.624, b: 0.090 },     // #059F17
  };

  let xOffset = 16000;

  // ==================== HELPERS ====================
  function hex(c) { return c; }

  function createText(txt, size, weight, color, opts = {}) {
    const t = figma.createText();
    t.characters = txt;
    t.fontSize = size;
    const styleMap = { 400: "Regular", 500: "Medium", 600: "Semi Bold", 700: "Bold", 800: "Extra Bold" };
    t.fontName = { family: "Inter", style: styleMap[weight] || "Regular" };
    t.fills = [{ type: "SOLID", color }];
    if (opts.width) { t.resize(opts.width, t.height); t.textAutoResize = "HEIGHT"; }
    if (opts.align) t.textAlignHorizontal = opts.align;
    if (opts.lineHeight) t.lineHeight = { value: opts.lineHeight * 100, unit: "PERCENT" };
    return t;
  }

  function createFrame(name, w, h, fills, opts = {}) {
    const f = figma.createFrame();
    f.name = name;
    f.resize(w, h);
    f.fills = fills ? [{ type: "SOLID", color: fills, ...(opts.opacity != null ? { opacity: opts.opacity } : {}) }] : [];
    if (opts.radius) f.cornerRadius = opts.radius;
    if (opts.layout) {
      f.layoutMode = opts.layout;
      f.primaryAxisSizingMode = opts.pSize || "AUTO";
      f.counterAxisSizingMode = opts.cSize || "FIXED";
    }
    if (opts.padding) {
      f.paddingLeft = opts.padding[0] || 0;
      f.paddingRight = opts.padding[1] || 0;
      f.paddingTop = opts.padding[2] || 0;
      f.paddingBottom = opts.padding[3] || 0;
    }
    if (opts.gap != null) f.itemSpacing = opts.gap;
    if (opts.cAlign) f.counterAxisAlignItems = opts.cAlign;
    if (opts.pAlign) f.primaryAxisAlignItems = opts.pAlign;
    f.clipsContent = opts.clip !== false;
    return f;
  }

  function createRect(name, w, h, color, opts = {}) {
    const r = figma.createRectangle();
    r.name = name;
    r.resize(w, h);
    r.fills = [{ type: "SOLID", color, ...(opts.opacity != null ? { opacity: opts.opacity } : {}) }];
    if (opts.radius) r.cornerRadius = opts.radius;
    return r;
  }

  function createCircle(name, size, color, opts = {}) {
    const e = figma.createEllipse();
    e.name = name;
    e.resize(size, size);
    e.fills = [{ type: "SOLID", color, ...(opts.opacity != null ? { opacity: opts.opacity } : {}) }];
    if (opts.strokeColor) {
      e.strokes = [{ type: "SOLID", color: opts.strokeColor }];
      e.strokeWeight = opts.strokeWidth || 2;
    }
    return e;
  }

  function addAppBar(parent, title, y, opts = {}) {
    const bar = createFrame("AppBar", W, 56, opts.bgColor || C.bg, { layout: "HORIZONTAL", padding: [16, 16, 0, 0], gap: 12, cAlign: "CENTER" });
    bar.y = y || 0;

    // Back button
    const back = createFrame("Back Button", 36, 36, C.bg, { radius: 18, layout: "HORIZONTAL", pAlign: "CENTER", cAlign: "CENTER" });
    back.fills = [{ type: "SOLID", color: opts.backBg || C.bg }];
    const arrow = createText("←", 20, 600, C.primary);
    back.appendChild(arrow);
    bar.appendChild(back);

    // Title
    const t = createText(title, 20, 600, C.primary);
    t.layoutGrow = 1;
    t.layoutAlign = "INHERIT";
    bar.appendChild(t);

    parent.appendChild(bar);
    return bar;
  }

  function addInput(parent, hint, y, opts = {}) {
    const input = createFrame("Input - " + hint, W - 32, 52, C.surface, {
      radius: 8, layout: "HORIZONTAL", padding: [16, 16, 0, 0], cAlign: "CENTER"
    });
    input.strokes = [{ type: "SOLID", color: C.inputBdr }];
    input.strokeWeight = 1;
    input.y = y;
    input.x = 16;

    const h = createText(hint, 16, 400, C.hint);
    input.appendChild(h);
    parent.appendChild(input);
    return input;
  }

  function addButton(parent, text, y, opts = {}) {
    const btn = createFrame("Button - " + text, W - 32, 56, opts.outlined ? null : C.primary, {
      radius: 8, layout: "HORIZONTAL", pAlign: "CENTER", cAlign: "CENTER"
    });
    if (opts.outlined) {
      btn.fills = [];
      btn.strokes = [{ type: "SOLID", color: opts.borderColor || C.primary }];
      btn.strokeWeight = 1;
    }
    if (opts.gradient) {
      btn.fills = [{
        type: "GRADIENT_LINEAR",
        gradientStops: [
          { color: { ...C.primary, a: 1 }, position: 0 },
          { color: { ...C.primaryL, a: 1 }, position: 1 }
        ],
        gradientTransform: [[1, 0, 0], [0, 1, 0]]
      }];
    }
    btn.y = y;
    btn.x = 16;

    const t = createText(text, 16, 600, opts.outlined ? (opts.textColor || C.primary) : C.white);
    btn.appendChild(t);
    parent.appendChild(btn);
    return btn;
  }

  function addDivider(parent, y, indent) {
    const d = createRect("Divider", W - (indent || 0) * 2, 1, C.border);
    d.x = indent || 0;
    d.y = y;
    parent.appendChild(d);
    return d;
  }

  function createPage(name, h, bgColor) {
    const f = createFrame(name, W, h || H, bgColor || C.bg, { clip: true });
    f.x = xOffset;
    f.y = 7178;
    xOffset += W + 50;
    PAGE.appendChild(f);
    return f;
  }

  // ==================== 1. SIDE DRAWER ====================
  (() => {
    const dw = 373;
    const f = createFrame("Side Drawer", dw, H, C.surface, { clip: true });
    f.x = xOffset; f.y = 7178; xOffset += dw + 50;
    PAGE.appendChild(f);

    // Header
    const hdr = createFrame("Header", dw, 200, C.primary, { layout: "VERTICAL", padding: [20, 12, 20, 20], gap: 0 });
    f.appendChild(hdr);

    // Logo row
    const lr = createFrame("Logo Row", dw - 32, 40, null, { layout: "HORIZONTAL", pAlign: "SPACE_BETWEEN", cAlign: "CENTER" });
    lr.fills = [];
    const logo = createText("Madec", 24, 700, C.white);
    lr.appendChild(logo);
    const closeBtn = createFrame("Close", 40, 40, C.white, { radius: 20, opacity: 0.15, layout: "HORIZONTAL", pAlign: "CENTER", cAlign: "CENTER" });
    const closeX = createText("✕", 18, 400, C.white);
    closeBtn.appendChild(closeX);
    lr.appendChild(closeBtn);
    hdr.appendChild(lr);

    const sp1 = createFrame("sp", dw - 32, 20, null); sp1.fills = []; hdr.appendChild(sp1);

    // Avatar
    const av = createCircle("Avatar", 56, C.white, { opacity: 0.2 });
    hdr.appendChild(av);
    const avL = createText("M", 22, 700, C.white);
    avL.x = 38; avL.y = 96;
    f.appendChild(avL);

    const sp2 = createFrame("sp", dw - 32, 12, null); sp2.fills = []; hdr.appendChild(sp2);
    const nm = createText("Maryem Ansari", 18, 700, C.white);
    hdr.appendChild(nm);
    const sp3 = createFrame("sp", dw - 32, 4, null); sp3.fills = []; hdr.appendChild(sp3);
    const em = createText("maryem.ansari@madec.ma", 13, 400, C.white);
    em.opacity = 0.85;
    hdr.appendChild(em);

    addDivider(f, 200, 0);

    // Menu items
    const items = [
      "Accueil", "Catégories", "Promotions", "Liquidations", "Recherche", "Panier",
      "---",
      "Informations personnelles", "Notifications", "Historique des commandes", "Moyens de paiement", "Mode sombre"
    ];
    let y = 209;
    for (const item of items) {
      if (item === "---") {
        addDivider(f, y + 4, 16);
        y += 9;
        continue;
      }
      const row = createFrame("Item - " + item, dw, 48, null, { layout: "HORIZONTAL", padding: [20, 20, 0, 0], gap: 16, cAlign: "CENTER" });
      row.fills = [];
      row.y = y;
      const ic = createFrame("Icon", 24, 24, null); ic.fills = []; ic.cornerRadius = 4;
      const dot = createRect("dot", 24, 24, C.primary, { radius: 4, opacity: 0.15 });
      ic.appendChild(dot);
      row.appendChild(ic);
      const lb = createText(item, 16, 600, C.primary);
      lb.layoutGrow = 1;
      row.appendChild(lb);
      if (item === "Mode sombre") {
        const sw = createRect("Switch", 40, 22, C.inputBdr, { radius: 11 });
        row.appendChild(sw);
        const knob = createCircle("Knob", 18, C.white);
        knob.x = dw - 20 - 38; knob.y = y + 15;
        f.appendChild(knob);
      }
      f.appendChild(row);
      y += 48;
    }

    addDivider(f, H - 56, 0);
    const logout = createFrame("Logout", dw, 40, null, { layout: "HORIZONTAL", padding: [20, 20, 0, 0], gap: 16, cAlign: "CENTER" });
    logout.fills = [];
    logout.y = H - 52;
    const li = createRect("icon", 20, 20, C.error, { radius: 4, opacity: 0.15 });
    logout.appendChild(li);
    const ll = createText("Se déconnecter", 14, 600, C.error);
    logout.appendChild(ll);
    f.appendChild(logout);
  })();

  // ==================== 2. SEARCH ====================
  (() => {
    const f = createPage("Search", H);

    // AppBar placeholder
    const bar = createFrame("AppBar", W, 68, C.bg);
    f.appendChild(bar);

    // Search field
    const sf = createFrame("Search Field", W - 32, 44, C.surface, {
      radius: 30, layout: "HORIZONTAL", padding: [16, 16, 0, 0], gap: 8, cAlign: "CENTER"
    });
    sf.strokes = [{ type: "SOLID", color: C.border }]; sf.strokeWeight = 1;
    sf.x = 16; sf.y = 76;
    const si = createText("🔍", 16, 400, C.primary);
    sf.appendChild(si);
    const sh = createText("Rechercher un produit...", 14, 400, { r: 0.678, g: 0.737, b: 0.765 });
    sh.layoutGrow = 1;
    sf.appendChild(sh);
    f.appendChild(sf);

    // Results text
    const rt = createText("3 résultats pour \"Jessy's\"", 13, 500, C.textMuted);
    rt.x = 16; rt.y = 132;
    f.appendChild(rt);

    // Product cards placeholder
    for (let i = 0; i < 3; i++) {
      const card = createRect("Product Card", W - 32, 100, C.surface, { radius: 9 });
      card.x = 16; card.y = 160 + i * 116;
      f.appendChild(card);
    }
  })();

  // ==================== 3. NOTIFICATIONS ====================
  (() => {
    const f = createPage("Notifications", H);
    addAppBar(f, "Notifications", 0, { bgColor: C.surface });

    // Mark all read
    const mar = createText("Tout marquer comme lu", 14, 600, C.primary);
    mar.x = W - 200; mar.y = 18;
    f.appendChild(mar);

    // Notification tiles
    const notifs = [
      { title: "Nouvelle promotion", body: "Découvrez nos offres spéciales cette semaine!", unread: true },
      { title: "Commande livrée", body: "Votre commande #SMD0035 a été livrée avec succès.", unread: true },
      { title: "Bienvenue", body: "Bienvenue sur My Madec! Explorez notre catalogue.", unread: false },
    ];
    let y = 72;
    for (const n of notifs) {
      const tile = createFrame("Notif - " + n.title, W - 32, 100, n.unread ? C.unreadBg : C.surface, {
        radius: 12, layout: "VERTICAL", padding: [16, 16, 16, 16], gap: 8
      });
      tile.x = 16; tile.y = y;
      const titleRow = createFrame("TitleRow", W - 64, 20, null, { layout: "HORIZONTAL", gap: 8, cAlign: "CENTER" });
      titleRow.fills = [];
      if (n.unread) {
        const dot = createCircle("Unread", 8, C.primary);
        titleRow.appendChild(dot);
      }
      const tt = createText(n.title, 16, n.unread ? 700 : 600, C.primary);
      titleRow.appendChild(tt);
      tile.appendChild(titleRow);

      const bd = createText(n.body, 14, 400, C.dark, { width: W - 64 });
      tile.appendChild(bd);
      const dt = createText("Il y a 2 heures", 12, 400, C.hint);
      tile.appendChild(dt);
      f.appendChild(tile);
      y += 116;
    }
  })();

  // ==================== 4. ORDER HISTORY ====================
  (() => {
    const f = createPage("Historique des commandes", H);
    addAppBar(f, "Historique des commandes", 0);

    const orders = [
      { code: "SMD0035090", status: "Livrée", total: "153,53 DH", date: "14/02/24", statusColor: C.success },
      { code: "SMD0035089", status: "En cours", total: "85,65 DH", date: "12/02/24", statusColor: C.warning },
      { code: "SMD0035088", status: "Annulée", total: "50,65 DH", date: "10/02/24", statusColor: C.error },
    ];
    let y = 72;
    for (const o of orders) {
      const card = createFrame("Order - " + o.code, W - 32, 120, C.surface, {
        radius: 12, layout: "VERTICAL", padding: [16, 16, 16, 16], gap: 8
      });
      card.x = 16; card.y = y;

      const row1 = createFrame("Row1", W - 64, 20, null, { layout: "HORIZONTAL", pAlign: "SPACE_BETWEEN", cAlign: "CENTER" });
      row1.fills = [];
      row1.appendChild(createText("N° " + o.code, 16, 600, C.primary));
      // Status badge
      const badge = createFrame("Badge", 80, 24, o.statusColor, { radius: 12, layout: "HORIZONTAL", pAlign: "CENTER", cAlign: "CENTER", opacity: 0.15 });
      const bt = createText(o.status, 12, 600, o.statusColor);
      badge.appendChild(bt);
      row1.appendChild(badge);
      card.appendChild(row1);

      card.appendChild(createText(o.total, 18, 700, C.textPri));
      const dateRow = createFrame("Date", W - 64, 18, null, { layout: "HORIZONTAL", gap: 8, cAlign: "CENTER" });
      dateRow.fills = [];
      dateRow.appendChild(createText("📅", 14, 400, C.textMuted));
      dateRow.appendChild(createText(o.date, 14, 500, C.textMuted));
      card.appendChild(dateRow);
      f.appendChild(card);
      y += 136;
    }
  })();

  // ==================== 5. ORDER DETAIL ====================
  (() => {
    const f = createPage("Order Detail", 1226);
    // Header image
    const hdr = createRect("Header BG", W, 200, C.primary, { radius: 0 });
    f.appendChild(hdr);
    // Back button
    const back = createFrame("Back", 36, 36, C.bg, { radius: 18, opacity: 0.85, layout: "HORIZONTAL", pAlign: "CENTER", cAlign: "CENTER" });
    back.x = 16; back.y = 54;
    back.appendChild(createText("←", 20, 600, C.primary));
    f.appendChild(back);

    // Order info card
    const card = createFrame("Order Card", W - 32, 300, C.surface, { radius: 16, layout: "VERTICAL", padding: [24, 24, 24, 24], gap: 16 });
    card.x = 16; card.y = 160;
    card.appendChild(createText("Commande livrée", 24, 600, C.primary, { width: W - 64 }));
    card.appendChild(createText("N° SMD0035090_MADEC", 16, 500, { r: 0.161, g: 0.6, b: 0.816 }));
    card.appendChild(createText("Le 14 février 2024 à 11H34", 14, 500, C.textPri));
    addDivider(card, 140, 0);
    card.appendChild(createText("Votre commande", 20, 600, C.primary));
    card.appendChild(createText("2 produits", 16, 500, { r: 0.161, g: 0.6, b: 0.816 }));
    f.appendChild(card);
  })();

  // ==================== 6. ORDER TRACKING ====================
  (() => {
    const f = createPage("Suivi commande", 1226);
    const hdr = createRect("Header BG", W, 284, C.primary);
    f.appendChild(hdr);
    const back = createFrame("Back", 36, 36, C.white, { radius: 18, opacity: 0.2, layout: "HORIZONTAL", pAlign: "CENTER", cAlign: "CENTER" });
    back.x = 16; back.y = 54;
    back.appendChild(createText("←", 20, 600, C.white));
    f.appendChild(back);

    // Progress bar
    for (let i = 0; i < 4; i++) {
      const seg = createRect("Progress " + i, 88, 6, i < 2 ? C.primary : C.black, { radius: 50, opacity: i < 2 ? 1 : 0.1 });
      seg.x = 32 + i * 92; seg.y = 240;
      f.appendChild(seg);
    }

    // Card
    const card = createFrame("Tracking Card", W - 32, 400, C.surface, { radius: 20, layout: "VERTICAL", padding: [32, 32, 32, 32], gap: 16 });
    card.x = 16; card.y = 270;
    card.effects = [{ type: "DROP_SHADOW", color: { r: 0, g: 0, b: 0, a: 0.14 }, offset: { x: 0, y: 12 }, radius: 20, visible: true }];
    card.appendChild(createText("Votre commande a bien\nété reçue.", 24, 600, C.primary, { width: W - 96 }));
    card.appendChild(createText("N° SMD0035090_MADEC", 16, 700, { r: 0.161, g: 0.6, b: 0.816 }));
    card.appendChild(createText("Le 14 février 2024 à 11H34", 14, 500, C.textPri));
    card.appendChild(createText("Merci de votre patience !", 14, 500, C.textSec));
    f.appendChild(card);
  })();

  // ==================== 7. WELCOME ====================
  (() => {
    const f = createPage("Welcome", H, C.primary);
    // Blurred circle
    const c1 = createCircle("Blur Circle", 228, C.white, { opacity: 0.22 });
    c1.x = -50; c1.y = 200;
    c1.effects = [{ type: "LAYER_BLUR", radius: 75, visible: true }];
    f.appendChild(c1);
    const c2 = createCircle("Blur Circle 2", 228, C.white, { opacity: 0.22 });
    c2.x = 250; c2.y = 500;
    c2.effects = [{ type: "LAYER_BLUR", radius: 75, visible: true }];
    f.appendChild(c2);
    // Logo
    const logo = createText("Madec", 36, 700, C.white, { align: "CENTER" });
    logo.x = (W - 100) / 2; logo.y = H / 2 - 20;
    f.appendChild(logo);
  })();

  // ==================== 8. FORGOT PASSWORD ====================
  (() => {
    const f = createPage("Forgot Password", 917);
    // BG
    const bg = createRect("BG", W, 917, C.primary);
    f.appendChild(bg);
    // Logo
    const logo = createText("Madec", 28, 700, C.white, { align: "CENTER" });
    logo.x = (W - 80) / 2; logo.y = 130;
    f.appendChild(logo);
    // White card
    const card = createFrame("Form Card", W, 917 - 248, C.surface, { radius: 0, layout: "VERTICAL", padding: [32, 16, 16, 16], gap: 0 });
    card.y = 248;
    card.topLeftRadius = 20; card.topRightRadius = 20; card.bottomLeftRadius = 0; card.bottomRightRadius = 0;
    card.appendChild(createText("Mot de passe oublié", 24, 600, C.dark, { align: "CENTER", width: W - 32 }));
    const sp = createFrame("sp", W - 32, 12, null); sp.fills = []; card.appendChild(sp);
    card.appendChild(createText("Entrez votre email pour\nréinitialiser votre mot de passe.", 14, 400, C.hint, { align: "CENTER", width: W - 32 }));
    const sp2 = createFrame("sp", W - 32, 32, null); sp2.fills = []; card.appendChild(sp2);
    f.appendChild(card);

    addInput(f, "Email", 350);
    addButton(f, "Envoyer", 420);
  })();

  // ==================== 9. PERSONAL INFO ====================
  (() => {
    const f = createPage("Informations personnelles", H);
    addAppBar(f, "Informations personnelles", 0, { bgColor: C.surface });

    const items = [
      { icon: "👤", label: "Nom complet", value: "Maryem Ansari" },
      { icon: "📧", label: "Email", value: "maryem.ansari@madec.ma" },
      { icon: "📱", label: "Téléphone", value: "0661435187", hasArrow: true },
      { icon: "🏢", label: "Société", value: "MADEC" },
      { icon: "🏪", label: "Magasin", value: "Magasin Central" },
      { icon: "💰", label: "Plafond mensuel", value: "1 500 DH" },
      { icon: "🔒", label: "Modifier le mot de passe", hasArrow: true },
    ];
    let y = 80;
    for (const item of items) {
      const row = createFrame("Info - " + item.label, W - 32, 56, null, {
        layout: "HORIZONTAL", padding: [0, 0, 0, 0], gap: 16, cAlign: "CENTER"
      });
      row.fills = []; row.x = 16; row.y = y;
      row.appendChild(createText(item.icon, 20, 400, C.primary));
      const col = createFrame("Col", 280, 44, null, { layout: "VERTICAL", gap: 2 });
      col.fills = []; col.layoutGrow = 1;
      col.appendChild(createText(item.label, 16, 600, C.primary));
      if (item.value) col.appendChild(createText(item.value, 14, 400, C.textSec));
      row.appendChild(col);
      if (item.hasArrow) row.appendChild(createText("›", 20, 400, C.primary));
      f.appendChild(row);

      const div = createRect("div", W - 32, 1, { r: 0.945, g: 0.945, b: 0.945 });
      div.x = 16; div.y = y + 56;
      f.appendChild(div);
      y += 72;
    }
  })();

  // ==================== 10. EDIT PHONE ====================
  (() => {
    const f = createPage("Telephone", H);
    addAppBar(f, "Numéro de téléphone", 0, { bgColor: C.surface });
    const t1 = createText("Saisissez votre numéro\nde téléphone", 24, 600, C.textPri, { width: W - 64 });
    t1.x = 16; t1.y = 88;
    f.appendChild(t1);
    const t2 = createText("Nous enverrons un code de vérification à\n5 chiffres sur ce numéro.", 16, 500, C.dark, { width: W - 48 });
    t2.x = 16; t2.y = 152;
    f.appendChild(t2);
    addInput(f, "Téléphone", 220);
    addButton(f, "WhatsApp", 300);
    addButton(f, "SMS", 372, { outlined: true });
  })();

  // ==================== 11. NEW PHONE ====================
  (() => {
    const f = createPage("Nouveau telephone", H);
    addAppBar(f, "", 0, { bgColor: C.surface });
    const t1 = createText("Saisissez votre nouveau\nnuméro de téléphone", 24, 600, C.textPri, { width: W - 48 });
    t1.x = 16; t1.y = 88;
    f.appendChild(t1);
    addInput(f, "Nouveau téléphone", 168);
    addButton(f, "Enregistrer", 248);
  })();

  // ==================== 12. VERIFY PHONE (OTP) ====================
  (() => {
    const f = createPage("Telephone otp", H);
    addAppBar(f, "", 0, { bgColor: C.surface });
    const t1 = createText("Saisissez le code", 24, 600, C.textPri);
    t1.x = 16; t1.y = 88;
    f.appendChild(t1);
    const t2 = createText("Insérez le code à 5 chiffres que vous\navez reçu par SMS au 0661435187", 16, 500, C.dark, { width: W - 48 });
    t2.x = 16; t2.y = 128;
    f.appendChild(t2);

    // OTP cells
    for (let i = 0; i < 5; i++) {
      const cell = createFrame("OTP " + i, 56, 62, C.surface, {
        radius: 8, layout: "HORIZONTAL", pAlign: "CENTER", cAlign: "CENTER"
      });
      cell.strokes = [{ type: "SOLID", color: C.inputBdr }]; cell.strokeWeight = 1.6;
      cell.x = 16 + i * 72; cell.y = 200;
      if (i === 0) {
        cell.appendChild(createText("5", 20, 500, C.dark));
      }
      f.appendChild(cell);
    }

    const resend = createText("Renvoyer le code", 14, 600, C.primary);
    resend.x = 16; resend.y = 290;
    f.appendChild(resend);
  })();

  // ==================== 13. CHANGE PASSWORD ====================
  (() => {
    const f = createPage("Modifier le mot de passe", H);
    addAppBar(f, "Modifier le mot de passe", 0, { bgColor: C.surface });
    const t1 = createText("Choisissez un nouveau\nmot de passe", 24, 600, C.textPri, { width: W - 48 });
    t1.x = 16; t1.y = 88;
    f.appendChild(t1);
    const t2 = createText("Entrez votre nouveau mot de passe.", 16, 500, C.dark, { width: W - 48 });
    t2.x = 16; t2.y = 152;
    f.appendChild(t2);
    addInput(f, "Mot de passe actuel", 200);
    addInput(f, "Nouveau mot de passe", 268);
    addInput(f, "Confirmer le mot de passe", 336);
    addButton(f, "Enregistrer", 420);
  })();

  // ==================== 14. SAVED CARDS ====================
  (() => {
    const f = createPage("Moyens paiement", H);
    addAppBar(f, "Moyens de paiement", 0, { bgColor: C.surface });
    // Empty state
    const icon = createText("💳", 60, 400, C.textMuted);
    icon.x = W / 2 - 30; icon.y = H / 2 - 80;
    f.appendChild(icon);
    const t = createText("Aucune carte enregistrée", 18, 500, C.textPri, { align: "CENTER", width: W });
    t.y = H / 2;
    f.appendChild(t);
  })();

  // ==================== 15. ADD CARD ====================
  (() => {
    const f = createPage("Ajouter une nouvelle carte", H);
    addAppBar(f, "Ajouter une carte", 0, { bgColor: C.surface });
    addInput(f, "Titulaire de la carte", 88);
    addInput(f, "Numéro de carte", 156);

    // Expiry + CVC row
    const expiry = createFrame("Expiry", 188, 52, C.surface, { radius: 8, layout: "HORIZONTAL", padding: [16, 16, 0, 0], cAlign: "CENTER" });
    expiry.strokes = [{ type: "SOLID", color: C.inputBdr }]; expiry.strokeWeight = 1;
    expiry.x = 16; expiry.y = 224;
    expiry.appendChild(createText("MM/AA", 16, 400, C.hint));
    f.appendChild(expiry);

    const cvc = createFrame("CVC", 154, 52, C.surface, { radius: 8, layout: "HORIZONTAL", padding: [16, 16, 0, 0], cAlign: "CENTER" });
    cvc.strokes = [{ type: "SOLID", color: C.inputBdr }]; cvc.strokeWeight = 1;
    cvc.x = 220; cvc.y = 224;
    cvc.appendChild(createText("CVC", 16, 400, C.hint));
    f.appendChild(cvc);

    addInput(f, "Libellé (optionnel)", 292);

    // Card logos
    const logos = ["VISA", "Mastercard", "AMEX"];
    let lx = (W - logos.length * 70) / 2;
    for (const logo of logos) {
      const lb = createFrame(logo, 60, 36, C.surface, { radius: 4, layout: "HORIZONTAL", pAlign: "CENTER", cAlign: "CENTER" });
      lb.strokes = [{ type: "SOLID", color: { r: 0.953, g: 0.953, b: 0.953 } }]; lb.strokeWeight = 1;
      lb.x = lx; lb.y = 380;
      lb.appendChild(createText(logo, 10, 600, C.textPri));
      f.appendChild(lb);
      lx += 70;
    }

    addButton(f, "Enregistrer la carte", H - 88);
  })();

  // ==================== 16. PROMOTIONS LIST ====================
  (() => {
    const f = createPage("Promotions", H);
    // AppBar
    const bar = createFrame("AppBar", W, 68, C.bg);
    f.appendChild(bar);
    // Category filter
    const filter = createFrame("Category Filter", W, 100, { r: 0.969, g: 0.969, b: 0.976 });
    filter.y = 68;
    f.appendChild(filter);
    // Product grid
    for (let row = 0; row < 2; row++) {
      for (let col = 0; col < 2; col++) {
        const card = createFrame("Promo Card", 183, 310, C.surface, { radius: 9, layout: "VERTICAL", padding: [16, 16, 16, 16], gap: 8 });
        card.x = 16 + col * 199;
        card.y = 184 + row * 326;
        // Image placeholder
        const img = createRect("Image", 151, 115, C.bg, { radius: 6 });
        card.appendChild(img);
        // Discount badge
        const bdg = createFrame("Badge", 60, 22, { r: 1, g: 0.816, b: 0.816 }, { radius: 3, layout: "HORIZONTAL", pAlign: "CENTER", cAlign: "CENTER" });
        bdg.appendChild(createText("-2,06 DH", 12, 600, { r: 1, g: 0, b: 0 }));
        card.appendChild(bdg);
        card.appendChild(createText("PRODUIT " + (row * 2 + col + 1), 14, 600, C.title));
        card.appendChild(createText("Marque", 14, 500, C.textMuted));
        card.appendChild(createText("50,65 DH", 16, 600, C.primary));
        // Add button
        const add = createFrame("Add", 151, 32, { r: 0.910, g: 0.953, b: 0.984 }, { radius: 8, layout: "HORIZONTAL", pAlign: "CENTER", cAlign: "CENTER" });
        add.appendChild(createText("+", 20, 600, C.primary));
        card.appendChild(add);
        f.appendChild(card);
      }
    }
  })();

  // ==================== 17. LIQUIDATIONS ====================
  (() => {
    const f = createPage("Liquidations", H);
    addAppBar(f, "Liquidations", 0);
    // Same grid as promotions
    for (let row = 0; row < 2; row++) {
      for (let col = 0; col < 2; col++) {
        const card = createFrame("Liq Card", 183, 310, C.surface, { radius: 9, layout: "VERTICAL", padding: [16, 16, 16, 16], gap: 8 });
        card.x = 16 + col * 199; card.y = 84 + row * 326;
        card.appendChild(createRect("Image", 151, 115, C.bg, { radius: 6 }));
        card.appendChild(createText("PRODUIT", 14, 600, C.title));
        card.appendChild(createText("Marque", 14, 500, C.textMuted));
        card.appendChild(createText("50,65 DH", 16, 600, C.primary));
        const add = createFrame("Add", 151, 32, { r: 0.910, g: 0.953, b: 0.984 }, { radius: 8, layout: "HORIZONTAL", pAlign: "CENTER", cAlign: "CENTER" });
        add.appendChild(createText("+", 20, 600, C.primary));
        card.appendChild(add);
        f.appendChild(card);
      }
    }
  })();

  // ==================== 18. CATEGORY DETAIL ====================
  (() => {
    const f = createPage("Category Detail", 1400);
    const bar = createFrame("AppBar", W, 68, C.bg);
    f.appendChild(bar);
    // Subcategory tabs
    const tabs = createFrame("Tabs", W, 40, C.surface, { layout: "HORIZONTAL", padding: [16, 16, 0, 0], gap: 12, cAlign: "CENTER" });
    tabs.y = 68;
    const tabNames = ["Tous", "Sauces", "Epices", "Conserves"];
    for (const tn of tabNames) {
      const tab = createFrame("Tab " + tn, 80, 32, tn === "Tous" ? C.primary : C.secondary, { radius: 16, layout: "HORIZONTAL", pAlign: "CENTER", cAlign: "CENTER" });
      tab.appendChild(createText(tn, 13, 600, tn === "Tous" ? C.white : C.primary));
      tabs.appendChild(tab);
    }
    f.appendChild(tabs);

    // Section title
    const st = createText("Sauces et condiments", 20, 500, C.textPri);
    st.x = 16; st.y = 124;
    f.appendChild(st);

    // Product grid
    for (let row = 0; row < 3; row++) {
      for (let col = 0; col < 2; col++) {
        const card = createRect("Product Card", 183, 310, C.surface, { radius: 9 });
        card.x = 16 + col * 199; card.y = 160 + row * 326;
        f.appendChild(card);
      }
    }
  })();

  // ==================== 19. BRAND DETAIL ====================
  (() => {
    const f = createPage("Brand Detail", H);
    const bar = createFrame("AppBar", W, 68, C.bg);
    f.appendChild(bar);
    const title = createText("Star", 22, 600, C.textPri);
    title.x = 16; title.y = 84;
    f.appendChild(title);
    for (let row = 0; row < 2; row++) {
      for (let col = 0; col < 2; col++) {
        const card = createRect("Product Card", 183, 310, C.surface, { radius: 9 });
        card.x = 16 + col * 199; card.y = 120 + row * 326;
        f.appendChild(card);
      }
    }
  })();

  // ==================== 20. BRANDS LIST ====================
  (() => {
    const f = createPage("Brands List", H);
    const bar = createFrame("AppBar", W, 68, C.bg);
    f.appendChild(bar);
    const title = createText("Marques", 24, 600, C.textPri);
    title.x = 16; title.y = 84;
    f.appendChild(title);
    const brands = ["Star", "Amada", "Nooco", "Ozmo", "Greta", "Ideal"];
    for (let i = 0; i < brands.length; i++) {
      const row = Math.floor(i / 2);
      const col = i % 2;
      const card = createFrame("Brand - " + brands[i], 183, 83, C.surface, {
        radius: 9, layout: "HORIZONTAL", pAlign: "CENTER", cAlign: "CENTER"
      });
      card.strokes = [{ type: "SOLID", color: C.border }]; card.strokeWeight = 1;
      card.x = 16 + col * 199; card.y = 120 + row * 99;
      card.appendChild(createText(brands[i], 16, 600, C.primary));
      f.appendChild(card);
    }
  })();

  // ==================== 21. THANK YOU ====================
  (() => {
    const f = createPage("Validee", H);
    // Success circle
    const circle = createCircle("Success Circle", 150, C.successBg, { strokeColor: C.successBdr, strokeWidth: 3 });
    circle.x = (W - 150) / 2; circle.y = 200;
    f.appendChild(circle);
    const check = createText("✓", 60, 700, C.successBdr);
    check.x = (W - 30) / 2; check.y = 245;
    f.appendChild(check);

    const t1 = createText("Commande validée !", 24, 600, C.textPri, { align: "CENTER", width: W });
    t1.y = 390;
    f.appendChild(t1);
    const t2 = createText("N° SMD0035090 • 153,53 DH", 14, 400, C.textSec, { align: "CENTER", width: W });
    t2.y = 430;
    f.appendChild(t2);

    // Bottom buttons
    const bottom = createFrame("Bottom", W, 150, C.surface, { layout: "VERTICAL", padding: [16, 16, 32, 16], gap: 12 });
    bottom.y = H - 150;
    f.appendChild(bottom);
    addButton(f, "Voir mes commandes", H - 130);
    addButton(f, "Retour à l'accueil", H - 62, { outlined: true });
  })();

  // ==================== 22. CART EMPTY STATE ====================
  (() => {
    const f = createPage("Panier Vide", H);
    addAppBar(f, "Panier", 0);
    // Empty state
    const cartIcon = createText("🛒", 60, 400, C.textMuted);
    cartIcon.x = W / 2 - 30; cartIcon.y = H / 2 - 100;
    f.appendChild(cartIcon);
    const t1 = createText("Votre panier est vide", 18, 500, C.textPri, { align: "CENTER", width: W });
    t1.y = H / 2 - 10;
    f.appendChild(t1);
    const t2 = createText("Ajoutez des produits pour commencer", 14, 400, C.textSec, { align: "CENTER", width: W });
    t2.y = H / 2 + 20;
    f.appendChild(t2);
  })();

  figma.notify("✅ 22 pages created successfully!");
  figma.closePlugin();
})();
