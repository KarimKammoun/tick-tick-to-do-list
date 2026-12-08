/* TaskFlow - web preview (see styles.css for the token mapping).
 *
 * Renders exactly the screens of step 0 of the Flutter application:
 *   - the responsive shell (mobile bottom bar + drawer, desktop rail + sidebar
 *     + content + detail panel),
 *   - the task list placeholder and its "add task" bottom sheet,
 *   - the Calendar / Matrix / Focus / More / Profile placeholders,
 *   - Settings > Appearance (theme, accent, density, language), persisted in
 *     localStorage like `SharedPreferences` does on the device.
 *
 * The strings come from lib/l10n/app_{en,fr,ar}.arb and must stay identical to
 * them: this page is a comparison tool, not a second product.
 */

const STRINGS = {
  en: {
    appTitle: 'TaskFlow',
    shellTabTasks: 'Tasks', shellTabCalendar: 'Calendar', shellTabMatrix: 'Matrix',
    shellTabFocus: 'Focus', shellTabMore: 'More',
    navInbox: 'Inbox', navToday: 'Today', navNext7Days: 'Next 7 Days',
    navCompleted: 'Completed', navTrash: 'Trash', navLists: 'Lists',
    navNoLists: 'No list yet', navSettings: 'Settings', navProfile: 'Profile',
    navPremium: 'Premium',
    pageTasksTitle: 'Tasks', pageCalendarTitle: 'Calendar',
    pageMatrixTitle: 'Matrix', pageFocusTitle: 'Focus', pageMoreTitle: 'More',
    pageSettingsTitle: 'Settings', pageInboxTitle: 'Inbox',
    pageTodayTitle: 'Today', pageNext7DaysTitle: 'Next 7 Days',
    pageCompletedTitle: 'Completed', pageTaskDetailTitle: 'Task details',
    pageProfileTitle: 'Profile',
    placeholderBody: 'This screen arrives in a later step.',
    settingsAppearanceSection: 'Appearance', settingsThemeLight: 'Light',
    settingsThemeDark: 'Dark', settingsThemeSystem: 'System',
    settingsAccentSection: 'Accent colour',
    settingsAccentBlue: 'Blue', settingsAccentTeal: 'Turquoise',
    settingsAccentViolet: 'Violet', settingsAccentGreen: 'Green',
    settingsAccentAmber: 'Amber', settingsAccentRed: 'Red',
    settingsAccentPink: 'Pink', settingsAccentGraphite: 'Graphite',
    settingsDensitySection: 'Density',
    settingsDensityComfortable: 'Comfortable', settingsDensityCompact: 'Compact',
    settingsLanguageSection: 'Language',
    settingsLanguageSystem: 'System language',
    settingsLanguageFrench: 'Français', settingsLanguageEnglish: 'English',
    settingsLanguageArabic: 'العربية',
    settingsSoon: 'Coming in a later step', commonAddTask: 'Add task',
    errorGeneric: 'Something went wrong.',
  },
  fr: {
    appTitle: 'TaskFlow',
    shellTabTasks: 'Tâches', shellTabCalendar: 'Calendrier',
    shellTabMatrix: 'Matrice', shellTabFocus: 'Concentration',
    shellTabMore: 'Plus',
    navInbox: 'Boîte de réception', navToday: "Aujourd'hui",
    navNext7Days: '7 prochains jours', navCompleted: 'Terminées',
    navTrash: 'Corbeille', navLists: 'Listes', navNoLists: 'Aucune liste',
    navSettings: 'Paramètres', navProfile: 'Profil', navPremium: 'Premium',
    pageTasksTitle: 'Tâches', pageCalendarTitle: 'Calendrier',
    pageMatrixTitle: 'Matrice', pageFocusTitle: 'Concentration',
    pageMoreTitle: 'Plus', pageSettingsTitle: 'Paramètres',
    pageInboxTitle: 'Boîte de réception', pageTodayTitle: "Aujourd'hui",
    pageNext7DaysTitle: '7 prochains jours', pageCompletedTitle: 'Terminées',
    pageTaskDetailTitle: 'Détails de la tâche', pageProfileTitle: 'Profil',
    placeholderBody: "Cet écran arrive dans une étape ultérieure.",
    settingsAppearanceSection: 'Apparence', settingsThemeLight: 'Clair',
    settingsThemeDark: 'Sombre', settingsThemeSystem: 'Système',
    settingsAccentSection: "Couleur d'accentuation",
    settingsAccentBlue: 'Bleu', settingsAccentTeal: 'Turquoise',
    settingsAccentViolet: 'Violet', settingsAccentGreen: 'Vert',
    settingsAccentAmber: 'Ambre', settingsAccentRed: 'Rouge',
    settingsAccentPink: 'Rose', settingsAccentGraphite: 'Graphite',
    settingsDensitySection: 'Densité',
    settingsDensityComfortable: 'Confortable',
    settingsDensityCompact: 'Compact',
    settingsLanguageSection: 'Langue',
    settingsLanguageSystem: 'Langue du système',
    settingsLanguageFrench: 'Français', settingsLanguageEnglish: 'English',
    settingsLanguageArabic: 'العربية',
    settingsSoon: 'Disponible dans une étape ultérieure',
    commonAddTask: 'Ajouter une tâche',
    errorGeneric: 'Une erreur est survenue.',
  },
  ar: {
    appTitle: 'TaskFlow',
    shellTabTasks: 'المهام', shellTabCalendar: 'التقويم',
    shellTabMatrix: 'المصفوفة', shellTabFocus: 'التركيز',
    shellTabMore: 'المزيد',
    navInbox: 'صندوق الوارد', navToday: 'اليوم',
    navNext7Days: 'الأيام السبعة القادمة', navCompleted: 'المكتملة',
    navTrash: 'المهملات', navLists: 'القوائم', navNoLists: 'لا توجد قائمة',
    navSettings: 'الإعدادات', navProfile: 'الملف الشخصي',
    navPremium: 'بريميوم',
    pageTasksTitle: 'المهام', pageCalendarTitle: 'التقويم',
    pageMatrixTitle: 'المصفوفة', pageFocusTitle: 'التركيز',
    pageMoreTitle: 'المزيد', pageSettingsTitle: 'الإعدادات',
    pageInboxTitle: 'صندوق الوارد', pageTodayTitle: 'اليوم',
    pageNext7DaysTitle: 'الأيام السبعة القادمة',
    pageCompletedTitle: 'المكتملة', pageTaskDetailTitle: 'تفاصيل المهمة',
    pageProfileTitle: 'الملف الشخصي',
    placeholderBody: 'ستظهر هذه الشاشة في مرحلة لاحقة.',
    settingsAppearanceSection: 'المظهر', settingsThemeLight: 'فاتح',
    settingsThemeDark: 'داكن', settingsThemeSystem: 'النظام',
    settingsAccentSection: 'لون التمييز',
    settingsAccentBlue: 'أزرق', settingsAccentTeal: 'فيروزي',
    settingsAccentViolet: 'بنفسجي', settingsAccentGreen: 'أخضر',
    settingsAccentAmber: 'كهرماني', settingsAccentRed: 'أحمر',
    settingsAccentPink: 'وردي', settingsAccentGraphite: 'فحمي',
    settingsDensitySection: 'الكثافة',
    settingsDensityComfortable: 'مريح', settingsDensityCompact: 'مضغوط',
    settingsLanguageSection: 'اللغة', settingsLanguageSystem: 'لغة النظام',
    settingsLanguageFrench: 'Français', settingsLanguageEnglish: 'English',
    settingsLanguageArabic: 'العربية',
    settingsSoon: 'يتوفر في مرحلة لاحقة', commonAddTask: 'إضافة مهمة',
    errorGeneric: 'حدث خطأ ما.',
  },
};

/* AppRoutes (lib/app/router.dart). */
const ROUTES = {
  tasks: '/tasks', calendar: '/calendar', matrix: '/matrix', focus: '/focus',
  more: '/more', settings: '/settings', profile: '/profile',
  inbox: '/inbox', today: '/today', next7Days: '/next7-days',
  completed: '/completed',
};

/* ShellDestination: the five icons of the rail and of the bottom bar. */
const DESTINATIONS = [
  { route: ROUTES.tasks, icon: 'check_circle_outline', selectedIcon: 'check_circle', label: 'shellTabTasks' },
  { route: ROUTES.calendar, icon: 'calendar_today', selectedIcon: 'calendar_today', label: 'shellTabCalendar' },
  { route: ROUTES.matrix, icon: 'grid_view', selectedIcon: 'grid_view', label: 'shellTabMatrix' },
  { route: ROUTES.focus, icon: 'timer', selectedIcon: 'timer', label: 'shellTabFocus' },
  { route: ROUTES.more, icon: 'more_horiz', selectedIcon: 'more_horiz', label: 'shellTabMore' },
];

const ACCENTS = [
  { id: 'blue', color: '#4772fa', label: 'settingsAccentBlue' },
  { id: 'teal', color: '#3fa796', label: 'settingsAccentTeal' },
  { id: 'violet', color: '#7c5cfc', label: 'settingsAccentViolet' },
  { id: 'green', color: '#2e9e5b', label: 'settingsAccentGreen' },
  { id: 'amber', color: '#f59e0b', label: 'settingsAccentAmber' },
  { id: 'red', color: '#e5484d', label: 'settingsAccentRed' },
  { id: 'pink', color: '#ec6fa8', label: 'settingsAccentPink' },
  { id: 'graphite', color: '#6b7280', label: 'settingsAccentGraphite' },
];

/* AppSettings defaults: system theme, blue accent, comfortable, system
 * language. Persisted under the same keys as SharedPreferences. */
const DEFAULTS = { themeMode: 'system', accent: 'blue', density: 'comfortable', languageCode: null };
const STORAGE_KEY = 'taskflow.settings';

const settings = Object.assign({}, DEFAULTS, readSettings());

function readSettings() {
  try {
    return JSON.parse(localStorage.getItem(STORAGE_KEY) || '{}') || {};
  } catch (_) {
    return {};
  }
}

function saveSettings() {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(settings));
  } catch (_) {
    /* private mode: the preview still works, it just forgets */
  }
}

/* The language actually displayed: the override, otherwise the browser's
 * language, otherwise English - the same fallback as `_resolveLocale`. */
const SUPPORTED = ['fr', 'en', 'ar'];

function activeLanguage() {
  const wanted = settings.languageCode || (navigator.language || 'en').slice(0, 2).toLowerCase();
  return SUPPORTED.includes(wanted) ? wanted : 'en';
}

function t(key) {
  const language = activeLanguage();
  return (STRINGS[language] && STRINGS[language][key]) || STRINGS.en[key] || key;
}

/* The mode actually applied: `system` follows `prefers-color-scheme`. */
const darkQuery = window.matchMedia('(prefers-color-scheme: dark)');

function activeTheme() {
  if (settings.themeMode === 'light' || settings.themeMode === 'dark') {
    return settings.themeMode;
  }
  return darkQuery.matches ? 'dark' : 'light';
}

function applyAppearance() {
  const root = document.documentElement;
  root.dataset.theme = activeTheme();
  root.dataset.accent = settings.accent;
  root.dataset.density = settings.density;
  const language = activeLanguage();
  root.lang = language;
  root.dir = language === 'ar' ? 'rtl' : 'ltr';
  document.title = `${t('appTitle')} - ${t('pageTasksTitle')}`;
}

/* --------------------------------------------------------------- rendering */

const icon = (name, extra = '') => `<span class="mi ${extra}" aria-hidden="true">${name}</span>`;

function railItem(destination, current) {
  const active = current === destination.route;
  const glyph = active ? destination.selectedIcon : destination.icon;
  return `<button class="rail__item" data-go="${destination.route}"
      aria-current="${active ? 'page' : 'false'}"
      title="${t(destination.label)}" aria-label="${t(destination.label)}">${icon(glyph)}</button>`;
}

function rail(current) {
  return `<nav class="rail" aria-label="${t('shellTabTasks')}">
    ${DESTINATIONS.map((d) => railItem(d, current)).join('')}
    <span class="rail__spacer"></span>
    <button class="rail__item rail__settings" data-go="${ROUTES.settings}"
      aria-current="${current === ROUTES.settings ? 'page' : 'false'}"
      title="${t('navSettings')}" aria-label="${t('navSettings')}">${icon('settings')}</button>
  </nav>`;
}

function entry({ iconName, label, route, current, disabled = false, color = null }) {
  const active = route && current === route;
  const classes = `entry${color ? ' entry--custom' : ''}`;
  const style = color ? ` style="--dot-color:${color}"` : '';
  return `<button class="${classes}"${style}
      ${route ? `data-go="${route}"` : ''}
      aria-current="${active ? 'page' : 'false'}"
      ${disabled ? 'aria-disabled="true" disabled' : ''}>
      ${icon(iconName)}<span>${label}</span>
    </button>`;
}

function sidebarBody(current) {
  return `
    <div class="profile" data-go="${ROUTES.profile}" role="button" tabindex="0">
      <span class="profile__avatar">${icon('person')}</span>
      <span class="profile__body">
        <span class="profile__name">${t('navProfile')}</span>
        <span class="profile__plan">${t('navPremium')}</span>
      </span>
      ${icon('workspace_premium', 'profile__crown')}
    </div>
    <div class="divider"></div>
    ${entry({ iconName: 'inbox', label: t('navInbox'), route: ROUTES.inbox, current })}
    ${entry({ iconName: 'today', label: t('navToday'), route: ROUTES.today, current })}
    ${entry({ iconName: 'date_range', label: t('navNext7Days'), route: ROUTES.next7Days, current })}
    ${entry({ iconName: 'check_circle', label: t('navCompleted'), route: ROUTES.completed, current })}
    ${entry({ iconName: 'delete', label: t('navTrash'), route: null, current, disabled: true })}
    <div class="divider"></div>
    <div class="sidebar__section">${t('navLists')}</div>
    <div class="sidebar__message">${t('navNoLists')}</div>
    <div class="divider"></div>
    ${entry({ iconName: 'settings', label: t('navSettings'), route: ROUTES.settings, current })}
  `;
}

function sidebar(current) {
  return `<aside class="sidebar">${sidebarBody(current)}</aside>`;
}

function drawer(current) {
  return `<div class="drawer" role="dialog" aria-modal="true" aria-label="${t('navLists')}">${sidebarBody(current)}</div>`;
}

function bottomBar(current) {
  const index = DESTINATIONS.findIndex((d) => d.route === current);
  return `<nav class="bottom-bar" aria-label="${t('shellTabTasks')}">
    ${DESTINATIONS.map((d, i) => `<button data-tab="${i}"
      aria-current="${index === i ? 'page' : 'false'}"
      aria-label="${t(d.label)}" title="${t(d.label)}">
      ${icon(index === i ? d.selectedIcon : d.icon)}</button>`).join('')}
  </nav>`;
}

function emptyState(iconName) {
  return `<div class="empty">${icon(iconName)}<p>${t('placeholderBody')}</p></div>`;
}

function pageTasks(current) {
  const titleKey = {
    [ROUTES.inbox]: 'pageInboxTitle',
    [ROUTES.today]: 'pageTodayTitle',
    [ROUTES.next7Days]: 'pageNext7DaysTitle',
    [ROUTES.completed]: 'pageCompletedTitle',
  }[current] || 'pageTasksTitle';
  return `<section class="page" data-page>
    <div class="empty">${icon('playlist_add_check')}<p>${t('placeholderBody')}</p></div>
    <button class="fab" data-sheet="open" title="${t('commonAddTask')}"
      aria-label="${t('commonAddTask')}">${icon('add')}</button>
    <span hidden>${t(titleKey)}</span>
  </section>`;
}

function pageMore() {
  return `<section class="page" data-page>
    <div class="settings">
      <div class="card stack">
        <button class="tile" data-go="${ROUTES.settings}">
          ${icon('settings')}<span>${t('navSettings')}</span>
          <span style="margin-inline-start:auto">${icon('chevron_right')}</span>
        </button>
        <div class="divider"></div>
        <button class="tile" data-go="${ROUTES.profile}">
          ${icon('person')}
          <span>${t('navProfile')}<br><small style="color:var(--text-secondary)">${t('settingsSoon')}</small></span>
          <span style="margin-inline-start:auto">${icon('chevron_right')}</span>
        </button>
      </div>
    </div>
  </section>`;
}

function pageSettings() {
  const themeOptions = [
    { id: 'light', label: 'settingsThemeLight', iconName: 'light_mode' },
    { id: 'dark', label: 'settingsThemeDark', iconName: 'dark_mode' },
    { id: 'system', label: 'settingsThemeSystem', iconName: 'brightness_auto' },
  ];
  const densityOptions = [
    { id: 'comfortable', label: 'settingsDensityComfortable', iconName: 'view_agenda' },
    { id: 'compact', label: 'settingsDensityCompact', iconName: 'view_headline' },
  ];
  const languages = [
    { code: null, label: 'settingsLanguageSystem' },
    { code: 'fr', label: 'settingsLanguageFrench' },
    { code: 'en', label: 'settingsLanguageEnglish' },
    { code: 'ar', label: 'settingsLanguageArabic' },
  ];

  return `<section class="page" data-page>
    <div class="settings">
      <div class="section-title">${t('settingsAppearanceSection')}</div>
      <div class="card">
        <div class="segmented" role="group">
          ${themeOptions.map((o) => `<button data-theme-mode="${o.id}"
            aria-pressed="${settings.themeMode === o.id}">
            ${icon(o.iconName)}<span>${t(o.label)}</span></button>`).join('')}
        </div>
      </div>

      <div class="section-title">${t('settingsAccentSection')}</div>
      <div class="card">
        <div class="swatches">
          ${ACCENTS.map((a) => `<button class="swatch" data-accent-id="${a.id}"
            style="background:${a.color}"
            aria-pressed="${settings.accent === a.id}"
            title="${t(a.label)}" aria-label="${t(a.label)}">
            ${settings.accent === a.id ? icon('check') : ''}</button>`).join('')}
        </div>
      </div>

      <div class="section-title">${t('settingsDensitySection')}</div>
      <div class="card">
        <div class="segmented" role="group">
          ${densityOptions.map((o) => `<button data-density-id="${o.id}"
            aria-pressed="${settings.density === o.id}">
            ${icon(o.iconName)}<span>${t(o.label)}</span></button>`).join('')}
        </div>
      </div>

      <div class="section-title">${t('settingsLanguageSection')}</div>
      <div class="card stack">
        ${languages.map((l) => `<button class="tile" data-language="${l.code === null ? '' : l.code}"
          aria-selected="${settings.languageCode === l.code}">
          <span>${t(l.label)}</span>${icon('check')}</button>`).join('')}
      </div>
    </div>
  </section>`;
}

function pagePlaceholder(iconName) {
  return `<section class="page" data-page>${emptyState(iconName)}</section>`;
}

const TITLES = {
  [ROUTES.tasks]: 'pageTasksTitle',
  [ROUTES.calendar]: 'pageCalendarTitle',
  [ROUTES.matrix]: 'pageMatrixTitle',
  [ROUTES.focus]: 'pageFocusTitle',
  [ROUTES.more]: 'pageMoreTitle',
  [ROUTES.settings]: 'pageSettingsTitle',
  [ROUTES.profile]: 'pageProfileTitle',
  [ROUTES.inbox]: 'pageInboxTitle',
  [ROUTES.today]: 'pageTodayTitle',
  [ROUTES.next7Days]: 'pageNext7DaysTitle',
  [ROUTES.completed]: 'pageCompletedTitle',
};

function pageFor(current) {
  switch (current) {
    case ROUTES.tasks:
    case ROUTES.inbox:
    case ROUTES.today:
    case ROUTES.next7Days:
    case ROUTES.completed:
      return pageTasks(current);
    case ROUTES.calendar:
      return pagePlaceholder('calendar_today');
    case ROUTES.matrix:
      return pagePlaceholder('grid_view');
    case ROUTES.focus:
      return pagePlaceholder('timer');
    case ROUTES.more:
      return pageMore();
    case ROUTES.settings:
      return pageSettings();
    case ROUTES.profile:
      return pagePlaceholder('person');
    default:
      return pagePlaceholder('playlist_add_check');
  }
}

const APP = document.getElementById('app');

function render() {
  const current = normalizedRoute();
  applyAppearance();

  APP.innerHTML = `
    <div class="app">
      ${rail(current)}
      ${sidebar(current)}
      <main class="content">
        <header class="appbar">
          <h1 class="appbar__title">${t(TITLES[current] || 'pageTasksTitle')}</h1>
        </header>
        ${pageFor(current)}
      </main>
      <aside class="detail">
        <h2>${t('pageTaskDetailTitle')}</h2>
        <p>${t('placeholderBody')}</p>
      </aside>
      ${bottomBar(current)}
    </div>
    ${drawer(current)}
    <div class="scrim" data-sheet="close" data-drawer="close"></div>
    <div class="sheet" role="dialog" aria-modal="true" aria-label="${t('commonAddTask')}">
      <div class="sheet__handle"></div>
      <h2>${t('commonAddTask')}</h2>
      <p>${t('placeholderBody')}</p>
    </div>
    <div class="hint">web preview</div>
  `;

  document.body.classList.remove('drawer-open', 'sheet-open');
  document.title = `${t('appTitle')} - ${t(TITLES[current] || 'pageTasksTitle')}`;
}

/* --------------------------------------------------------------- navigation */

/* The route lives in the hash so that a reload keeps the screen, like
 * `GoRouter` keeps the location in the URL. */
function normalizedRoute() {
  const raw = (window.location.hash || '').replace(/^#/, '');
  const known = Object.values(ROUTES);
  return known.includes(raw) ? raw : ROUTES.tasks;
}

/* Set while `go()` writes the hash, so the `hashchange` listener that follows
 * does not render a second time: navigation must be synchronous, like a
 * `GoRouter` `context.go`. */
let ignoreNextHashChange = false;

function go(route) {
  if (window.location.hash !== `#${route}`) {
    ignoreNextHashChange = true;
    window.location.hash = route;
  }
  closeOverlays();
  render();
}

function closeOverlays() {
  document.body.classList.remove('drawer-open', 'sheet-open');
}

window.addEventListener('hashchange', () => {
  if (ignoreNextHashChange) {
    ignoreNextHashChange = false;
    return;
  }
  render();
});

/* ------------------------------------------------------------------ events */

document.addEventListener('click', (event) => {
  const target = event.target.closest('[data-go], [data-tab], [data-sheet], [data-drawer],' +
    '[data-theme-mode], [data-accent-id], [data-density-id], [data-language]');
  if (!target) {
    return;
  }

  if (target.dataset.go) {
    go(target.dataset.go);
    return;
  }

  /* The fifth icon of the bottom bar opens the drawer: it has no other entry
   * point on mobile (Annexe A.4). */
  if (target.dataset.tab !== undefined) {
    if (Number(target.dataset.tab) === DESTINATIONS.length - 1) {
      document.body.classList.add('drawer-open');
      return;
    }
    go(DESTINATIONS[Number(target.dataset.tab)].route);
    return;
  }

  if (target.dataset.sheet === 'open') {
    document.body.classList.add('sheet-open');
    return;
  }

  if (target.dataset.sheet === 'close' || target.dataset.drawer === 'close') {
    closeOverlays();
    return;
  }

  if (target.dataset.themeMode) {
    settings.themeMode = target.dataset.themeMode;
    saveSettings();
    render();
    return;
  }

  if (target.dataset.accentId) {
    settings.accent = target.dataset.accentId;
    saveSettings();
    render();
    return;
  }

  if (target.dataset.densityId) {
    settings.density = target.dataset.densityId;
    saveSettings();
    render();
    return;
  }

  if (target.dataset.language !== undefined) {
    settings.languageCode = target.dataset.language || null;
    saveSettings();
    render();
    return;
  }
});

document.addEventListener('keydown', (event) => {
  if (event.key === 'Escape') {
    closeOverlays();
  }
});

/* `themeMode: system` must follow the operating system while the page is
 * open, exactly like `MaterialApp` rebuilds on a brightness change. */
darkQuery.addEventListener('change', () => {
  if (settings.themeMode === 'system') {
    render();
  }
});

render();
