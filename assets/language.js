(() => {
  const script = document.currentScript;
  const page = script?.dataset.page;
  const currentLanguage = script?.dataset.currentLanguage;

  // data-page="" marks the home page; a missing attribute means "do nothing".
  if (page === undefined || !currentLanguage) return;

  const params = new URLSearchParams(window.location.search);
  const explicitLanguage = params.get("lang");
  let preferredLanguage;

  if (explicitLanguage === "zh" || explicitLanguage === "en") {
    preferredLanguage = explicitLanguage;
    try {
      window.localStorage.setItem("site-language", preferredLanguage);
    } catch {
      // Continue with the current request when storage is unavailable.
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
