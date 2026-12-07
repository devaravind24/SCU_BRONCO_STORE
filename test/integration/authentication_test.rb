require "test_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  test "visitor can sign up and is logged in" do
    get signup_path
    assert_response :success

    assert_difference("User.count") do
      post users_path, params: { user: { name: "New Bronco", email: "new@scu.edu", password: "secret123", password_confirmation: "secret123" } }
    end

    assert_redirected_to root_path
    follow_redirect!
    assert_select ".account-chip", text: /New/
  end

  test "invalid sign up shows errors" do
    assert_no_difference("User.count") do
      post users_path, params: { user: { name: "", email: "bad", password: "123", password_confirmation: "456" } }
    end

    assert_response :unprocessable_entity
    assert_select ".error-summary li", minimum: 3
  end

  test "user can log in, stay logged in and log out" do
    user = create_user(name: "Maya Chen")

    get login_path
    assert_response :success

    log_in_as(user)
    assert_redirected_to root_path

    get products_path
    assert_select ".account-chip", text: /Maya/

    get account_path
    assert_response :success
    assert_select "h1", text: "Maya Chen"

    delete logout_path
    assert_redirected_to root_path

    get account_path
    assert_redirected_to login_path
  end

  test "wrong password is rejected" do
    user = create_user
    post login_path, params: { email: user.email, password: "wrong" }
    assert_response :unprocessable_entity
    assert_select ".flash-alert", text: "Invalid email or password."
  end

  test "login returns the user to the page they wanted" do
    user = create_user
    get favorites_path
    assert_redirected_to login_path

    log_in_as(user)
    assert_redirected_to favorites_path
  end
end
