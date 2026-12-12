const capabilities = [
  {
    number: "01",
    title: "A shared inbox for every conversation",
    description:
      "Bring supported customer conversations into one workspace. Keep the thread visible and make human handoff explicit.",
    detail: "Shared Inbox",
  },
  {
    number: "02",
    title: "Customer context that stays connected",
    description:
      "Review customer identities, conversations, leads, follow-ups and orders together instead of switching between disconnected records.",
    detail: "Customer 360",
  },
  {
    number: "03",
    title: "Business data before sales claims",
    description:
      "Keep product, price and availability answers grounded in approved business data. Missing information should stay missing—not become a guess.",
    detail: "Verified commerce context",
  },
];

const channelNames = [
  "WhatsApp",
  "Website",
  "Shopify",
  "WooCommerce",
  "Instagram",
  "Facebook",
  "Email",
  "Google Sheets",
  "CRM",
  "POS",
  "Custom API",
];

// Snapshot of active public plan configuration verified from public.plans on 2026-12-12.
const plans = [
  { name: "Free / Trial", price: "0", setup: "0", agents: "1 AI agent", channels: "2 channels", conversations: "100 conversations", orders: "50 orders", messages: "10,000 AI messages", note: "7-day trial", featured: false },
  { name: "Silver", price: "12,000", setup: "15,000", agents: "1 AI agent", channels: "2 channels", conversations: "2,000 conversations", orders: "500 orders", messages: "10,000 AI messages", note: "Starter plan", featured: false },
  { name: "Gold", price: "18,000", setup: "25,000", agents: "3 AI agents", channels: "6 channels", conversations: "3,000 conversations", orders: "2,500 orders", messages: "20,000 AI messages", note: "Growth plan", featured: true },
  { name: "Diamond", price: "35,000", setup: "50,000", agents: "10 AI agents", channels: "50 channels", conversations: "5,000 conversations", orders: "10,000 orders", messages: "50,000 AI messages", note: "Full platform", featured: false },
];

export default function Home() {
  return (
    <main className="marketing">
      <a className="marketing-skip" href="#main">Skip to content</a>
      <header className="marketing-nav">
        <a className="marketing-brand" href="/" aria-label="EasyReach home">
          <span className="marketing-mark" aria-hidden="true">e</span>
          <span>easyreach</span>
        </a>
        <nav aria-label="Main navigation">
          <a href="#platform">Platform</a>
          <a href="#workflow">How it works</a>
          <a href="#channels">Channels</a>
          <a href="#pricing">Pricing</a>
        </nav>
        <div className="marketing-nav-actions">
          <a className="marketing-signin" href="/signin">Sign in</a>
          <a className="marketing-button marketing-button-small" href="/signup">Create workspace <span aria-hidden="true">↗</span></a>
        </div>
      </header>

      <section className="marketing-hero" id="main" data-enter>
        <div className="marketing-hero-copy">
          <div className="marketing-kicker"><span /> AI SALES WORKSPACE FOR GROWING BUSINESSES</div>
          <h1>Every customer conversation has a <em>next step.</em></h1>
          <p className="marketing-lede">
            EasyReach brings customer channels, business context and your team into one place—so every response is more informed and every handoff is clear.
          </p>
          <div className="marketing-actions">
            <a className="marketing-button" href="/signup">Create your workspace <span aria-hidden="true">↗</span></a>
            <a className="marketing-text-link" href="#platform">Explore the platform <span aria-hidden="true">↓</span></a>
          </div>
          <div className="marketing-proofline">
            <span>One connected workspace</span>
            <span>Real business data</span>
            <span>Human control built in</span>
          </div>
        </div>

        <div className="product-preview" aria-label="Illustration of the EasyReach workspace interface">
          <div className="preview-topbar">
            <div className="preview-window-dots"><i /><i /><i /></div>
            <span>YOUR BUSINESS WORKSPACE</span>
            <span className="preview-live"><b /> WORKSPACE VIEW</span>
          </div>
          <div className="preview-body">
            <aside className="preview-rail" aria-label="Workspace sections">
              <span className="preview-rail-logo">e</span>
              <span className="preview-rail-item selected">◫</span>
              <span className="preview-rail-item">◎</span>
              <span className="preview-rail-item">▤</span>
              <span className="preview-rail-item">⌘</span>
            </aside>
            <div className="preview-main">
              <div className="preview-heading">
                <div><small>WORKSPACE / OVERVIEW</small><strong>Business control center</strong></div>
                <span className="preview-avatar">ER</span>
              </div>
              <div className="preview-stat-row">
                <div className="preview-stat"><small>CHANNELS</small><strong>Connect</strong><span>Bring customer touchpoints together</span></div>
                <div className="preview-stat"><small>CUSTOMERS</small><strong>Understand</strong><span>Keep context with each customer</span></div>
                <div className="preview-stat"><small>TEAM</small><strong>Respond</strong><span>Coordinate AI and human support</span></div>
              </div>
              <div className="preview-lower">
                <div className="preview-inbox">
                  <div className="preview-section-title"><strong>Shared Inbox</strong><span>CONVERSATION WORKSPACE</span></div>
                  <div className="preview-conversation active"><i /> <span><b>Customer conversation</b><small>Channel message · Customer context</small></span><em>Open</em></div>
                  <div className="preview-conversation"><i /> <span><b>Human handoff</b><small>Team review · Clear ownership</small></span><em>Ready</em></div>
                  <div className="preview-conversation"><i /> <span><b>Order context</b><small>Verified commerce information</small></span><em>Linked</em></div>
                </div>
                <div className="preview-context">
                  <small>CUSTOMER CONTEXT</small>
                  <strong>One complete view</strong>
                  <div className="context-line"><span>Identity</span><b>Connected</b></div>
                  <div className="context-line"><span>Conversation</span><b>In context</b></div>
                  <div className="context-line"><span>Human control</span><b>Available</b></div>
                  <div className="context-note">No invented customer, order or performance data.</div>
                </div>
              </div>
            </div>
          </div>
          <div className="preview-caption"><span>ONE WORKSPACE</span><span>CHANNELS · CUSTOMERS · CONVERSATIONS · ORDERS</span></div>
        </div>
      </section>

      <section className="marketing-intro" id="workflow">
        <div className="marketing-section-label">THE WORKFLOW</div>
        <div className="marketing-intro-grid">
          <h2>From first message to a better-informed decision.</h2>
          <p>Customer context should travel with the conversation. EasyReach connects the operational pieces your team needs to respond, follow through and take control when a person should step in.</p>
        </div>
        <div className="workflow-line">
          <article><span>01 / CONNECT</span><h3>Bring channels together</h3><p>Connect the business touchpoints your customers already use.</p></article>
          <article><span>02 / UNDERSTAND</span><h3>Keep the full context</h3><p>Bring customer identity, business data and conversation history into view.</p></article>
          <article><span>03 / RESPOND</span><h3>Move the work forward</h3><p>Support the next response, follow-up or human handoff with clear ownership.</p></article>
        </div>
      </section>

      <section className="marketing-platform" id="platform">
        <div className="marketing-section-label">THE PLATFORM</div>
        <div className="marketing-platform-head">
          <h2>One operating view.<br /><em>Three connected capabilities.</em></h2>
          <p>Designed around the work a sales and service team actually does—not a collection of disconnected dashboards.</p>
        </div>
        <div className="capability-list">
          {capabilities.map((item) => (
            <article className="capability-row" key={item.number}>
              <span className="capability-number">{item.number}</span>
              <div><h3>{item.title}</h3><p>{item.description}</p></div>
              <span className="capability-detail">{item.detail}</span>
            </article>
          ))}
        </div>
      </section>

      <section className="marketing-channels" id="channels">
        <div className="marketing-section-label">CONNECTED BUSINESS</div>
        <div className="marketing-channels-grid">
          <div><h2>Meet customers on the channels they already use.</h2><p>EasyReach includes guided connection paths for the channels and business systems below. Actual availability depends on provider credentials, authorization and successful connection verification.</p></div>
          <div className="channel-name-grid">{channelNames.map((name) => <span key={name}>{name}</span>)}</div>
        </div>
      </section>

      <section className="marketing-pricing" id="pricing">
        <div className="marketing-section-label">PLANS & PRICING · PKR</div>
        <div className="marketing-pricing-head">
          <h2>Start with the essentials.<br /><em>Scale with your operation.</em></h2>
          <p>Current EasyReach plan limits and fees, configured for the Pakistan market. Monthly subscription and one-time setup fees are shown separately.</p>
        </div>
        <div className="pricing-grid">
          {plans.map((plan) => (
            <article className={`pricing-card ${plan.featured ? "featured" : ""}`} key={plan.name}>
              <div className="pricing-card-top"><span>{plan.name}</span>{plan.featured ? <b>GROWTH</b> : null}</div>
              <p className="pricing-note">{plan.note}</p>
              <div className="pricing-price"><strong>{plan.price === "0" ? "Free" : `₨${plan.price}`}</strong><span>{plan.price === "0" ? "7 days" : "/ month"}</span></div>
              <div className="pricing-setup">{plan.setup === "0" ? "No setup fee" : `₨${plan.setup} one-time setup`}</div>
              <ul>
                <li>{plan.agents}</li>
                <li>{plan.channels}</li>
                <li>{plan.conversations}</li>
                <li>{plan.orders}</li>
                <li>{plan.messages}</li>
              </ul>
              <a className={plan.featured ? "marketing-button" : "pricing-link"} href="/signup">Choose {plan.name} <span aria-hidden="true">↗</span></a>
            </article>
          ))}
        </div>
        <p className="pricing-footnote">Prices and limits reflect the active EasyReach plan configuration checked on 12 December 2026. Provider fees, taxes and any future plan changes are not represented here.</p>
      </section>

      <section className="marketing-close">
        <div className="marketing-section-label">START WITH YOUR WORKSPACE</div>
        <h2>Give every conversation<br /><em>a clear way forward.</em></h2>
        <p>Create your business workspace and connect the systems you rely on.</p>
        <div className="marketing-actions">
          <a className="marketing-button" href="/signup">Create your workspace <span aria-hidden="true">↗</span></a>
          <a className="marketing-text-link" href="/signin">Already have an account? Sign in</a>
        </div>
      </section>

      <footer className="marketing-footer">
        <a className="marketing-brand" href="/"><span className="marketing-mark" aria-hidden="true">e</span><span>easyreach</span></a>
        <span>AI sales workforce for connected businesses.</span>
        <div><a href="/signin">Sign in</a><a href="/signup">Create workspace</a></div>
      </footer>
    </main>
  );
}
