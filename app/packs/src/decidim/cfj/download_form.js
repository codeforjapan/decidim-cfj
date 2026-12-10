// Keeps the submit button of a form that answers with a file download disabled
// while the request runs, and enables it again once the download starts.
//
// A download does not navigate away from the page, so the page cannot tell by
// itself when the request is over. The form sends a random token, and the
// server sets a cookie named after it along with the download (see
// DownloadTokenCookie); the page polls for that cookie. One cookie per token
// lets each tab see its own notice when several submit at once. An error
// response renders a new page instead, which comes with a fresh, enabled
// button.
//
// Markup: <form data-download-form="<cookie prefix>"> holding a hidden
// input[name=download_token]. A submit button may carry data-pending-text.

const POLL_INTERVAL = 500;

const hasCookie = (name) => document.cookie.split("; ").some((entry) => entry.startsWith(`${name}=`));

const clearCookie = (name) => {
  document.cookie = `${name}=; Max-Age=0; path=/`;
};

// Not a secret: it only has to tell this submission apart from earlier ones.
const randomToken = () => `${Date.now().toString(36)}-${Math.random().toString(36).slice(2)}`;

export const setupDownloadForm = (form) => {
  const cookiePrefix = form.dataset.downloadForm;
  const tokenInput = form.querySelector("input[name='download_token']");
  const buttons = Array.from(form.querySelectorAll("[type='submit']"));
  let timer = null;
  let cookieName = null;

  const setPending = (pending) => {
    buttons.forEach((button) => {
      button.disabled = pending;
      if (!button.dataset.pendingText) {
        return;
      }
      if (pending) {
        button.dataset.idleText = button.value;
        button.value = button.dataset.pendingText;
      } else if (button.dataset.idleText) {
        button.value = button.dataset.idleText;
      }
    });
  };

  const release = () => {
    clearInterval(timer);
    timer = null;
    clearCookie(cookieName);
    setPending(false);
  };

  form.addEventListener("submit", (event) => {
    if (event.defaultPrevented) {
      return;
    }
    if (timer) {
      event.preventDefault();
      return;
    }

    const token = randomToken();
    tokenInput.value = token;
    cookieName = `${cookiePrefix}_${token}`;
    setPending(true);

    timer = setInterval(() => {
      if (hasCookie(cookieName)) {
        release();
      }
    }, POLL_INTERVAL);
  });

  // Coming back to the page from the back/forward cache restores the
  // disabled button; nothing is running for it any more.
  window.addEventListener("pageshow", (event) => {
    if (event.persisted && timer) {
      release();
    }
  });
};

export default () => {
  document.querySelectorAll("form[data-download-form]").forEach(setupDownloadForm);
};
