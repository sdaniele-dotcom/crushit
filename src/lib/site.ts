/**
 * Crush Your Market — Agent Suite
 * Central configuration.
 *
 * Pre-filled with Crush Mortgage details pulled from crushmortgage.com.
 * ▶ Double-check the values marked `// TODO` and swap in anything more
 *   specific (e.g. your individual MLO NMLS or real social URLs).
 *   Everything on the site reads from this one file.
 */

export const site = {
  brand: "Crush Your Market",
  tagline: "The Agent Suite by Crush Mortgage",
  // Home-page title used for search results and social cards. Leads with
  // the domain name so the page matches searches for Crush Your Market.
  seoTitle: "Crush Your Market — Agent Suite by Crush Mortgage",
  shortDescription:
    "Crush Your Market is the agent suite from Crush Mortgage: mortgage calculators, loan-program matching, open house kits, and co-branded marketing.",

  // ─── Company / loan-officer details ───────────────────────────────
  // The trade name, for prose: "by Crush Mortgage", "Financing by …".
  company: "Crush Mortgage",
  /**
   * The registered entity, for the legal footer and anywhere a licence is
   * named. The two are not interchangeable: a disclosure has to name the
   * entity the licence is held in, and whatsapayment.com already prints
   * "Crush Mortgage Corp" for exactly that reason. This footer said
   * "Crush Mortgage", so the two sites disagreed on the licensee's name.
   */
  legalEntity: "Crush Mortgage Corp",
  loanOfficer: "Shannon Daniele",
  title: "Loan Officer",
  /**
   * WHICH NUMBER IS WHOSE. 169136 is Shannon Daniele's individual MLO
   * licence; 2332050 is Crush Mortgage Corp's company licence. They were
   * the other way round here until Shannon corrected it, which is worth
   * recording because the two are easy to swap and nothing in the code
   * can tell them apart — both are seven-digit NMLS IDs, and a disclosure
   * naming the wrong one still renders perfectly.
   */
  nmls: "169136", // Shannon Daniele (individual MLO)
  companyNmls: "2332050", // Crush Mortgage Corp (company)
  /**
   * The California broker licence. This site carried no DRE number at all
   * while whatsapayment.com printed one on every page — the same entity,
   * disclosed two different ways. Both numbers come from the What's a
   * Payment brand guide (v1, November 2026).
   *
   * ▶ UNVERIFIED AGAINST THE REGISTRY. Nobody has checked 02142680 against
   *   the DRE licence lookup. It is consistent across both sites, which is
   *   not the same as being right. Confirm it before any print run.
   */
  dreLicense: "02142680",
  caLicenseLine:
    "Real estate broker, California Department of Real Estate, License #02142680",
  /**
   * THE MAIN OFFICE LINE. Not Shannon's.
   *
   * Shannon's direct line is (562) 256-5779 and lives on her entry in
   * `team` in lib/data.ts, which is the only place it belongs. The two
   * numbers read as a contradiction when you meet them cold — one site-wide
   * phone, a different one on the founder's card — so: site.phone is the
   * company, team[].phone is the person. Confirmed by Shannon.
   */
  phone: "(562) 317-6112",
  email: "info@crushmortgage.com",
  website: "https://www.crushmortgage.com",
  // Online mortgage application / pre-approval portal (Floify). Every
  // "apply / get pre-approved" button links here.
  applyUrl: "https://crushmortgage.floify.com/",
  // The public home of this site (custom domain). Used for canonical URLs,
  // Open Graph tags, the sitemap, and robots.txt.
  siteUrl: "https://crushyourmarket.com",
  address: "3750 Schaufele Ave, Suite 270A, Long Beach, CA 90808",

  // Where the contact / pre-approval form submits. Uses FormSubmit
  // (no account needed) to deliver leads straight to this inbox.
  // ▶ To change the destination, edit the email below. To hide the
  //   address, activate the form once and swap in the FormSubmit alias
  //   hash: https://formsubmit.co/ajax/<your-hash>
  formEndpoint: "https://formsubmit.co/ajax/sdaniele@crushmortgage.com" as string,

  // Backend that generates co-branded property flyers (the crushmortgage
  // Vercel app's public API). Agents' info + a listing are POSTed here.
  flyerApiBase: "https://crushmortgage.vercel.app" as string,

  // Down Payment Connect — the CRMLS-provided Down Payment Resource tool,
  // subscribed under Shannon and branded "provided by Shannon Daniele" on the
  // page itself. A buyer answers a few questions about the property, the
  // household and their income, and it returns the assistance programs they
  // may qualify for.
  //
  // Embedded rather than linked (see DownPaymentTool). Set to "" to take the
  // section down everywhere at once — the pages that use it check for that.
  downPaymentToolUrl:
    "https://www.workforce-resource.com/dpr/pmt/CRMLS/SHANNON_DANIELE" as string,

  // Dedicated "Book the content room" form endpoint. Uses FormSubmit so every
  // booking emails the address below — SEPARATE from the pre-approval lead form.
  // ▶ IMPORTANT: the first time a booking is submitted, FormSubmit sends a
  //   one-time activation email to this address — click the link in it once to
  //   turn on notifications. Change the email to reroute booking alerts.
  contentRoomFormEndpoint: "https://formsubmit.co/ajax/amraj@crushmortgage.com" as string,

  // Social links — set real URLs to make them appear in the footer.
  // Any value left as a "[...]" placeholder is hidden automatically.
  social: {
    facebook: "[https://facebook.com/...]",
    instagram: "[https://instagram.com/...]",
    linkedin: "[https://linkedin.com/in/...]",
  },
} as const;

export type NavItem = { label: string; href: string };

export const navItems: NavItem[] = [
  { label: "Calculators", href: "/calculators" },
  { label: "Rent vs Own", href: "/rent-vs-own" },
  { label: "Loan Programs", href: "/loan-programs" },
  { label: "Resources", href: "/resources" },
  { label: "About", href: "/about" },
  { label: "Leaderboard", href: "/leaderboard" },
];
