require "test_helpers/system_test_helpers/session_helper"
require "test_helpers/system_test_helpers/message_helper"

module CommonHelper
  include SessionHelper
  include MessageHelper

  def attempt_register(**attrs)
    user = build_user(**attrs)

    visit register_path
    assert_selector "h1.title", text: "Register"

    fill_in "Full name", with: user.full_name
    fill_in "Email", with: user.email
    fill_in "Password", with: user.password

    click_button "Continue"
  end

  # Cuprite's `#set` dispatches individual CDP keystroke events for every character,
  # which exceeds Ferrum's 5-second command timeout on long strings (e.g., 1,000+ chars).
  # For long text in contenteditable elements, set `textContent` directly and dispatch
  # a bubbling `InputEvent` so Stimulus `input` actions still fire without timing out.
  def set_contenteditable_text(field, text)
    el = find(field)

    if text.length > 100
      el.execute_script(<<~JS, text)
        this.focus();
        this.textContent = arguments[0];
        this.dispatchEvent(new InputEvent('input', {
          bubbles: true,
          data: arguments[0]
        }));
      JS
    else
      el.set(text)
    end
  end
end
