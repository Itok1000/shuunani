require "test_helper"

class PostsControllerTest < ActionDispatch::IntegrationTest
  test "show renders metadata with an OGP image URL for a result type" do
    get post_path("kita_chan")

    assert_response :success
    assert_includes response.body, "images/ogp.png"
  end

  test "show renders a button for copying the result URL" do
    get post_path("kita_chan")

    assert_response :success
    assert_select 'button[type="button"][data-action="click->copy-url#copy"]', text: "結果のURLをコピー"
    assert_select '[role="status"][aria-live="polite"][data-copy-url-target="status"]'
  end
end
