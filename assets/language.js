(() => {
  const script = document.currentScript;
  const page = script?.dataset.page;
  const currentLanguage = script?.dataset.currentLanguage;

  // data-page="" marks the home page; a missing attribute means "do nothing".
  if (page === undefined || !currentLanguage) return;

  const saveLanguage = language => {
    try {
      window.localStorage.setItem("site-language", language);
      return true;
    } catch {
      return false;
    }
  };

  // Language switch links point at the plain page (/en/, /dawnary/, ...).
  // Saving the choice on click keeps "?lang=" out of the address bar. Only
  // when storage is unavailable does the link carry the choice in the URL.
  document.addEventListener(
    "click",
    event => {
      const link = event.target.closest?.("a[data-set-language]");
      if (!link) return;
      const language = link.dataset.setLanguage;
      if (language !== "zh" && language !== "en") return;
      if (!saveLanguage(language)) {
        const url = new URL(link.href);
        url.searchParams.set("lang", language);
        link.href = url.href;
      }
    },
    true,
  );

  const params = new URLSearchParams(window.location.search);
  const explicitLanguage = params.get("lang");
  let preferredLanguage;

  // Older links (and links from the app documents) still carry ?lang=.
  // Honour and save it, then tidy it out of the address bar.
  if (explicitLanguage === "zh" || explicitLanguage === "en") {
    preferredLanguage = explicitLanguage;
    if (saveLanguage(preferredLanguage)) {
      params.delete("lang");
      const query = params.toString();
      try {
        window.history.replaceState(
          window.history.state,
          "",
          `${window.location.pathname}${query ? `?${query}` : ""}${window.location.hash}`,
        );
      } catch {
        // Leave the address as it is.
      }
    }
  }

  if (!preferredLanguage) {
    try {
      preferredLanguage = window.localStorage.getItem("site-language") || undefined;
    } catch {
      // Fall back to the default language when storage is unavailable.
    }
  }

  // English is the site's default. Chinese is shown only after the visitor
  // picks it with the language switch, which saves the choice above.
  if (preferredLanguage !== "zh" && preferredLanguage !== "en") {
    preferredLanguage = "en";
  }

  document.documentElement.lang = currentLanguage === "zh" ? "zh-CN" : "en";

  if (preferredLanguage !== currentLanguage) {
    const base = page ? `/${page}/` : "/";
    const destination = preferredLanguage === "en" ? `${base}en/` : base;
    window.location.replace(`${destination}${window.location.hash}`);
  }
})();
