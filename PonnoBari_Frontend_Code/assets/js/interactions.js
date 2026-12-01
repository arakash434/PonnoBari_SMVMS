/* Shared, non-invasive animations for all PonnoBari pages. */
(() => {
  const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (reduceMotion) return;

  // Add a subtle ripple to clickable controls without replacing their handlers.
  document.addEventListener('click', (event) => {
    const target = event.target.closest('button:not(:disabled), .btn, a, [role="button"]');
    if (!target || target.closest('input, select, textarea')) return;
    const rect = target.getBoundingClientRect();
    const diameter = Math.max(rect.width, rect.height) * 1.35;
    const ripple = document.createElement('span');
    ripple.className = 'pb-ripple';
    ripple.style.width = ripple.style.height = `${diameter}px`;
    ripple.style.left = `${event.clientX - rect.left - diameter / 2}px`;
    ripple.style.top = `${event.clientY - rect.top - diameter / 2}px`;
    if (getComputedStyle(target).position === 'static') target.style.position = 'relative';
    if (getComputedStyle(target).overflow === 'visible') target.style.overflow = 'hidden';
    target.appendChild(ripple);
    ripple.addEventListener('animationend', () => ripple.remove(), { once: true });
  });

  // Reveal content as it enters the viewport; dynamically-added content is observed too.
  const candidates = '.product,.cats button,.stat-card,.panel,.card,.section,.promo,.heroimg';
  const observe = (root = document) => {
    root.querySelectorAll?.(candidates).forEach((el) => {
      if (el.classList.contains('pb-reveal')) return;
      el.classList.add('pb-reveal');
      observer.observe(el);
    });
  };
  const observer = new IntersectionObserver((entries) => {
    entries.forEach((entry) => {
      if (entry.isIntersecting) {
        entry.target.classList.add('pb-visible');
        observer.unobserve(entry.target);
      }
    });
  }, { threshold: 0.08, rootMargin: '0px 0px -25px 0px' });

  observe();
  new MutationObserver((records) => records.forEach((record) =>
    record.addedNodes.forEach((node) => { if (node.nodeType === 1) observe(node); })
  )).observe(document.body, { childList: true, subtree: true });
})();
