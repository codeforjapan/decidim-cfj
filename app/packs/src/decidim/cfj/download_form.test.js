import { setupDownloadForm } from "src/decidim/cfj/download_form";

const COOKIE_PREFIX = "download_token";

// jsdom shares document.cookie across forms on the page, just as browser tabs
// share it, so two forms here stand in for two tabs.
const buildForms = (count) => {
  document.body.innerHTML = Array.from({ length: count }, () => `
    <form data-download-form="${COOKIE_PREFIX}" action="/issue" method="post">
      <input type="hidden" name="download_token">
      <input type="submit" value="Issue accounts" data-pending-text="Issuing…">
    </form>
  `).join("");
  const forms = Array.from(document.querySelectorAll("form"));
  forms.forEach(setupDownloadForm);
  return forms;
};

const submit = (form) => {
  const event = new Event("submit", { bubbles: true, cancelable: true });
  form.dispatchEvent(event);
  return event;
};

const tokenOf = (form) => form.querySelector("input[name='download_token']").value;

// What the server does along with the download (see DownloadTokenCookie).
const respond = (form) => {
  document.cookie = `${COOKIE_PREFIX}_${tokenOf(form)}=1; path=/`;
};

const buttonOf = (form) => form.querySelector("[type='submit']");

describe("setupDownloadForm", () => {
  let form = null;
  let button = null;

  beforeEach(() => {
    jest.useFakeTimers();
    [form] = buildForms(1);
    button = buttonOf(form);
  });

  afterEach(() => {
    document.cookie.split("; ").filter(Boolean).forEach((entry) => {
      document.cookie = `${entry.split("=")[0]}=; Max-Age=0; path=/`;
    });
    jest.useRealTimers();
  });

  it("disables the button and sends a token on submit", () => {
    submit(form);

    expect(button.disabled).toBe(true);
    expect(button.value).toBe("Issuing…");
    expect(tokenOf(form)).toMatch(/^[A-Za-z0-9-]+$/);
  });

  it("keeps the button disabled until the server responds", () => {
    submit(form);
    jest.advanceTimersByTime(2000);

    expect(button.disabled).toBe(true);
  });

  it("enables the button again once the download has started", () => {
    submit(form);
    respond(form);
    jest.advanceTimersByTime(500);

    expect(button.disabled).toBe(false);
    expect(button.value).toBe("Issue accounts");
    expect(document.cookie).not.toContain(`${COOKIE_PREFIX}_`);
  });

  it("ignores a cookie left over from an earlier submission", () => {
    submit(form);
    respond(form);
    jest.advanceTimersByTime(500);

    submit(form);
    document.cookie = `${COOKIE_PREFIX}_stale=1; path=/`;
    jest.advanceTimersByTime(2000);

    expect(button.disabled).toBe(true);
  });

  it("cancels a second submission while the first one runs", () => {
    submit(form);

    expect(submit(form).defaultPrevented).toBe(true);
  });

  it("enables each button when submissions from several tabs finish together", () => {
    const [first, second] = buildForms(2);
    submit(first);
    submit(second);
    respond(first);
    respond(second);
    jest.advanceTimersByTime(500);

    expect(buttonOf(first).disabled).toBe(false);
    expect(buttonOf(second).disabled).toBe(false);
  });

  it("keeps a tab waiting while only another tab has finished", () => {
    const [first, second] = buildForms(2);
    submit(first);
    submit(second);
    respond(second);
    jest.advanceTimersByTime(500);

    expect(buttonOf(first).disabled).toBe(true);
    expect(buttonOf(second).disabled).toBe(false);
  });
});
